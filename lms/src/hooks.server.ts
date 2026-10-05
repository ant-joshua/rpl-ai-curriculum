import { getSession, getBearerToken, getTokenFromRequest } from '$lib/server/auth';
import { getDB, jsonResponse } from '$lib/server/d1';
import { cachedDbFirst } from '$lib/server/cache';
import { logActivity } from '$lib/server/analytics';
import { rateLimit, getClientIp, rateLimitResponse } from '$lib/server/rate-limit';
import { logError } from '$lib/server/error-logger';

// Allow admin roles — superadmin and admin have full access
const ADMIN_ROLES = ['superadmin', 'admin'];

// Instructor-accessible API paths (instructors can also access these)
const INSTRUCTOR_API_PREFIX = '/api/instructor/';
const GURU_API_PREFIX = '/api/guru/';
const TUTOR_API_PREFIX = '/api/tutor/';
const BIMBEL_API_PREFIX = '/api/bimbel/';
const DOSEN_API_PREFIX = '/api/dosen/';
const MAHASISWA_API_PREFIX = '/api/mahasiswa/';
const KAPRODI_API_PREFIX = '/api/kaprodi/';

export async function handle({ event, resolve }: {
	event: { request: Request; platform: App.Platform; locals: Record<string, any> };
	resolve: (event: any) => Promise<Response>;
}): Promise<Response> {
	const url = new URL(event.request.url);
	let path = url.pathname;

	// Redirect legacy auth URLs
	if (path === '/auth/login') {
		const redirectUrl = new URL(event.request.url);
		redirectUrl.pathname = '/login';
		return Response.redirect(redirectUrl.toString(), 301);
	}
	if (path === '/auth/register') {
		const redirectUrl = new URL(event.request.url);
		redirectUrl.pathname = '/register';
		return Response.redirect(redirectUrl.toString(), 301);
	}

	// Legacy standalone AI-course reader — course now lives in the catalog + D1.
	if (path === '/ai-course' || path.startsWith('/ai-course/')) {
		const redirectUrl = new URL(event.request.url);
		redirectUrl.pathname = '/catalog';
		redirectUrl.search = '';
		return Response.redirect(redirectUrl.toString(), 301);
	}

	// Rate limiting for API routes (skip static files)
	// Method-aware: mutations (POST/PATCH/DELETE) get a stricter limit
	if (path.startsWith('/api/')) {
		const ip = getClientIp(event.request);
		const isMutation = !['GET', 'HEAD', 'OPTIONS'].includes(event.request.method);
		const result = rateLimit(ip, isMutation ? 30 : 100);
		if (!result.allowed) {
			return addSecurityHeaders(rateLimitResponse(result.retryAfter));
		}
	}

	// Tenant resolution: /t/[slug]/... → resolve tenant, REWRITE URL path
	const tenantMatch = path.match(/^\/t\/([^\/]+)(\/.*)?$/);
	if (tenantMatch) {
		const slug = tenantMatch[1];
		try {
			const db = getDB(event.platform);
			const tenant = await cachedDbFirst<any>(db, 'SELECT * FROM tenants WHERE slug = ? AND is_active = 1', [slug], 120_000);
			if (!tenant) {
				return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Tenant not found' }), {
					status: 404,
					headers: { 'Content-Type': 'application/json' },
				}));
			}
			event.locals = event.locals || {};
			event.locals.tenant = tenant;

			// Rewrite URL: /t/[slug]/path → /path via client-friendly redirect with tenant cookie
			const rewrittenUrl = event.request.url.replace(/\/t\/[^\/]+(\/|$)/, '/');
			// Redirect to clean URL with tenant cookie for subsequent requests
			// Hooks will read cookie to set locals.tenant on clean URLs
			return new Response(null, {
				status: 302,
				headers: {
					'Location': rewrittenUrl,
					'Set-Cookie': `tenant=${tenant.id}; Path=/; Max-Age=86400; SameSite=Lax`,
				},
			});
		} catch (e) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Internal server error' }), {
				status: 500,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
	} else {
		// No /t/ prefix — try cookie first, then fallback to default tenant
		try {
			const cookieHeader = event.request.headers.get('cookie') || '';
			const tenantCookie = cookieHeader.split(';').find(c => c.trim().startsWith('tenant='));
			if (tenantCookie) {
				const tenantId = tenantCookie.split('=')[1]?.trim();
				if (tenantId) {
					const db = getDB(event.platform);
					const tenant = await cachedDbFirst<any>(db, 'SELECT * FROM tenants WHERE id = ? AND is_active = 1', [tenantId], 120_000);
					if (tenant) {
						event.locals = event.locals || {};
						event.locals.tenant = tenant;
					}
				}
			} else {
				// Default tenant fallback (cached 2 mins)
				const db = getDB(event.platform);
				const defaultTenant = await cachedDbFirst<any>(db, 'SELECT * FROM tenants WHERE slug = ? AND is_active = 1', ['default'], 120_000);
				if (defaultTenant) {
					event.locals = event.locals || {};
					event.locals.tenant = defaultTenant;
					// Set cookie if not already set (browser handles silently)
				}
			}
		} catch {
			// best-effort
		}
	}

	// Resolve authentication once for all routes (cookie, Bearer, or query token)
	let currentUser: any = null;
	const token = getBearerToken(event.request);
	if (token) {
		try {
			const session = await getSession(event.platform, token);
			if (session) {
				const db = getDB(event.platform);
				currentUser = await db.prepare('SELECT * FROM users WHERE id = ?').bind(session.user.id).first<any>();
				event.locals = event.locals || {};
				event.locals.session = session;
				event.locals.user = currentUser || session.user;
			}
		} catch {
			// best-effort
		}
	}

	// Admin API auth guard
	if (path.startsWith('/api/admin/')) {
		if (!token) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Unauthorized — login required' }), {
				status: 401,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
		if (!currentUser) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Unauthorized — invalid or expired token' }), {
				status: 401,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
		if (!ADMIN_ROLES.includes(currentUser.role)) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Forbidden — admin role required' }), {
				status: 403,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
	}

	// Instructor API auth guard
	if (path.startsWith(INSTRUCTOR_API_PREFIX) || path.startsWith(GURU_API_PREFIX) || path.startsWith(TUTOR_API_PREFIX) || path.startsWith(BIMBEL_API_PREFIX) || path.startsWith(DOSEN_API_PREFIX) || path.startsWith(MAHASISWA_API_PREFIX) || path.startsWith(KAPRODI_API_PREFIX)) {
		if (!token) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Unauthorized — login required' }), {
				status: 401,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
		if (!currentUser) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Unauthorized — invalid or expired token' }), {
				status: 401,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
		if (!['superadmin', 'admin', 'instructor'].includes(currentUser.role)) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Forbidden — instructor role required' }), {
				status: 403,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
	}

	// Parent API auth guard
	if (path.startsWith('/api/parent/')) {
		if (!token) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Unauthorized — login required' }), {
				status: 401,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
		if (!currentUser) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Unauthorized — invalid or expired token' }), {
				status: 401,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
		if (!['parent', 'superadmin', 'admin'].includes(currentUser.role)) {
			return addSecurityHeaders(new Response(JSON.stringify({ success: false, error: 'Forbidden — parent role required' }), {
				status: 403,
				headers: { 'Content-Type': 'application/json' },
			}));
		}
	}

	// Activity logging — capture full HTTP metadata
	const method = event.request.method;
	const startTime = Date.now();

	// Wrap resolve in try-catch to catch API errors and return proper JSON
	let response: Response;
	try {
		response = await resolve(event);
	} catch (err) {
		const msg = err instanceof Error ? err.message : 'Internal Server Error';
		const status = 500;

		// Log to error_logs DB
		logError(event.platform, {
			level: 'critical',
			message: msg,
			stack: err instanceof Error ? err.stack : undefined,
			url: path,
			method,
			userId: currentUser?.id || null,
			userAgent: event.request.headers.get('user-agent') || undefined,
			ipAddress: event.request.headers.get('cf-connecting-ip') || event.request.headers.get('x-forwarded-for') || undefined,
			tenantId: event.locals?.tenant?.id || 'default',
		});

		if (path.startsWith('/api/')) {
			response = addSecurityHeaders(new Response(JSON.stringify({ success: false, error: msg }), {
				status,
				headers: { 'Content-Type': 'application/json' },
			}));
		} else {
			throw err; // Re-throw non-API errors for SvelteKit's default error handling
		}
	}

	const durationMs = Date.now() - startTime;

	if (currentUser) {
		// Fire-and-forget rich activity logging
		logActivityAsync(event.platform, currentUser, method, path, response.status, durationMs, event.request);
	}

	return addSecurityHeaders(response);
}

/**
 * Fire-and-forget activity logging with full HTTP metadata.
 * Runs after response is sent — never blocks the main request.
 */
async function logActivityAsync(
	platform: App.Platform,
	user: any,
	method: string,
	path: string,
	statusCode: number,
	durationMs: number,
	request: Request,
) {
	try {
		// Determine action type from method + path
		let action: string | null = null;
		let entityType: string | undefined;
		let entityId: string | undefined;

		// Try to classify the request by method + path pattern
		if (statusCode >= 400) {
			action = 'error';
		} else if (method === 'GET' && path.includes('/api/')) {
			action = 'read';
		} else if (method === 'POST' && path.includes('/api/')) {
			action = 'create';
		} else if (method === 'PUT' || method === 'PATCH' && path.includes('/api/')) {
			action = 'update';
		} else if (method === 'DELETE' && path.includes('/api/')) {
			action = 'delete';
		} else if (method === 'POST' && path === '/api/auth/login') {
			action = 'login';
		} else if (method === 'POST' && path === '/api/auth/logout') {
			action = 'logout';
		} else {
			action = method;
		}

		await logActivity(platform, user.id, action, entityType, entityId, undefined, {
			path,
			method,
			statusCode,
			durationMs,
			ipAddress: request.headers.get('cf-connecting-ip') || request.headers.get('x-forwarded-for') || undefined,
			userAgent: request.headers.get('user-agent') || undefined,
		});
	} catch {
		// analytics logging is best-effort
	}
}

/**
 * Add security headers to every response.
 * Called after resolve() and on rate-limit early returns.
 */
function addSecurityHeaders(response: Response): Response {
	const headers = new Headers(response.headers);
	headers.set('Content-Security-Policy', "default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https:; connect-src 'self' https:; font-src 'self' data:; frame-src 'self'; object-src 'none'");
	headers.set('X-Content-Type-Options', 'nosniff');
	headers.set('X-Frame-Options', 'DENY');
	headers.set('Referrer-Policy', 'strict-origin-when-cross-origin');
	headers.set('Permissions-Policy', 'camera=(), microphone=(), geolocation=()');
	headers.set('Strict-Transport-Security', 'max-age=31536000; includeSubDomains; preload');
	headers.set('Cross-Origin-Opener-Policy', 'same-origin-allow-popups');
	headers.set('X-XSS-Protection', '1; mode=block');
	return new Response(response.body, {
		status: response.status,
		statusText: response.statusText,
		headers,
	});
}

/**
 * Global error handler — SvelteKit's handleError hook.
 * Called automatically when an unexpected error is thrown during request handling.
 * Logs to error_logs table and returns sanitized JSON for API routes.
 */
export function handleError({ error, event, status, message }: {
	error: unknown;
	event: { request: Request; locals: Record<string, any>; url: URL; platform: App.Platform };
	status: number;
	message: string;
}): void {
	// Extract context from the event
	const url = event.url?.pathname || '';
	const method = event.request?.method || '';
	const userId = event.locals?.user?.id || null;
	const userAgent = event.request?.headers?.get('user-agent') || undefined;
	const ip = event.request?.headers?.get('cf-connecting-ip') || event.request?.headers?.get('x-forwarded-for') || undefined;
	const tenantId = event.locals?.tenant?.id || 'default';

	// Fire-and-forget DB logging — never blocks the response
	logError(event.platform, {
		level: status >= 500 ? 'critical' : 'error',
		message: message || (error instanceof Error ? error.message : String(error)),
		stack: error instanceof Error ? error.stack : undefined,
		url,
		method,
		userId,
		userAgent,
		ipAddress: ip,
		tenantId,
	}).catch(() => { /* best-effort */ });
}
