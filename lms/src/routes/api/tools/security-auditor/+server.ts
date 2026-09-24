import { jsonResponse } from '$lib/server/d1';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

interface Finding {
	id: string;
	ruleId: string;
	title: string;
	severity: 'CRITICAL' | 'HIGH' | 'MEDIUM' | 'LOW';
	line?: number;
	snippet?: string;
	description: string;
	remediation: string;
}

function runHeuristicAudit(configType: string, content: string): Finding[] {
	const lines = content.split('\n');
	const findings: Finding[] = [];

	if (configType === 'dockerfile') {
		let hasUser = false;
		let hasHealthcheck = false;

		lines.forEach((line, idx) => {
			const lineNum = idx + 1;
			const trimmed = line.trim();

			if (/^USER\s+/i.test(trimmed) && !/USER\s+root\b/i.test(trimmed)) {
				hasUser = true;
			}
			if (/^HEALTHCHECK\s+/i.test(trimmed)) {
				hasHealthcheck = true;
			}

			// Base image :latest
			if (/^FROM\s+[\w\-\.\/]+(:latest|\s*$)/i.test(trimmed) && !trimmed.includes(' AS ')) {
				findings.push({
					id: `dock-latest-${lineNum}`,
					ruleId: 'DOCKER-002',
					title: 'Avoid Unpinned or :latest Base Image',
					severity: 'MEDIUM',
					line: lineNum,
					snippet: line,
					description: 'Using `:latest` or unpinned image tags causes non-deterministic builds and sudden breaking changes or security drifts.',
					remediation: 'Pin the base image to an exact digest or specific version tag (e.g. `node:20-alpine3.19`).',
				});
			}

			// Secrets in ENV / ARG
			if (/ENV\s+.*(KEY|SECRET|PASSWORD|TOKEN|PASS)\s*=/i.test(trimmed)) {
				findings.push({
					id: `dock-secret-${lineNum}`,
					ruleId: 'DOCKER-003',
					title: 'Hardcoded Secret In Dockerfile ENV',
					severity: 'CRITICAL',
					line: lineNum,
					snippet: line,
					description: 'Environment variables declared in Dockerfiles are baked into the image metadata and accessible to anyone pulling the layer.',
					remediation: 'Inject secrets at runtime using Secret Managers or Docker BuildKit secret mounts (`--mount=type=secret`).',
				});
			}

			// Unverified pipe to sh
			if (/(curl|wget).+\|\s*(bash|sh)/i.test(trimmed)) {
				findings.push({
					id: `dock-pipesh-${lineNum}`,
					ruleId: 'DOCKER-005',
					title: 'Unverified Remote Script Pipe to Shell',
					severity: 'HIGH',
					line: lineNum,
					snippet: line,
					description: 'Piping untrusted remote scripts directly into bash executes unverified code without checksum validation.',
					remediation: 'Download the file first, verify its SHA256 checksum, then execute.',
				});
			}
		});

		if (!hasUser) {
			findings.push({
				id: 'dock-root-user',
				ruleId: 'DOCKER-001',
				title: 'Container Process Runs as Root',
				severity: 'CRITICAL',
				description: 'No non-root `USER` instruction found. If compromised, an attacker has root privileges on the container namespace.',
				remediation: 'Create and switch to an unprivileged user before the ENTRYPOINT (e.g. `USER node` or `RUN adduser -D app && USER app`).',
			});
		}

		if (!hasHealthcheck) {
			findings.push({
				id: 'dock-healthcheck',
				ruleId: 'DOCKER-004',
				title: 'Missing Container HEALTHCHECK Instruction',
				severity: 'LOW',
				description: 'Without a HEALTHCHECK instruction, orchestrators cannot automatically detect stalled processes.',
				remediation: 'Add a `HEALTHCHECK --interval=30s --timeout=5s CMD curl -f http://localhost:8080/health || exit 1`.',
			});
		}
	} else if (configType === 'terraform') {
		lines.forEach((line, idx) => {
			const lineNum = idx + 1;

			// Ingress 0.0.0.0/0
			if (/0\.0\.0\.0\/0/.test(line)) {
				findings.push({
					id: `tf-ingress-${lineNum}`,
					ruleId: 'TF-001',
					title: 'Open Ingress / CIDR to the Entire World (0.0.0.0/0)',
					severity: 'CRITICAL',
					line: lineNum,
					snippet: line.trim(),
					description: 'CIDR `0.0.0.0/0` grants unrestricted public access from the internet to this resource or port.',
					remediation: 'Restrict `cidr_blocks` to known VPN/office IP ranges, bastion host security group, or private VPC CIDR.',
				});
			}

			// Public S3 ACL
			if (/acl\s*=\s*"public-read(-write)?"/i.test(line)) {
				findings.push({
					id: `tf-s3-public-${lineNum}`,
					ruleId: 'TF-002',
					title: 'Publicly Readable or Writable S3 Bucket',
					severity: 'CRITICAL',
					line: lineNum,
					snippet: line.trim(),
					description: 'S3 buckets with public-read or public-read-write ACL risk confidential data exposure or arbitrary file injection.',
					remediation: 'Set `acl = "private"` and enable `aws_s3_bucket_public_access_block`.',
				});
			}

			// Hardcoded AWS secret key
			if (/secret_key\s*=\s*["'][A-Za-z0-9\/+=]{20,}["']/i.test(line)) {
				findings.push({
					id: `tf-hardcoded-secret-${lineNum}`,
					ruleId: 'TF-004',
					title: 'Hardcoded AWS Secret Key in Terraform File',
					severity: 'CRITICAL',
					line: lineNum,
					snippet: line.trim().replace(/=.*$/, '= "REDACTED"'),
					description: 'Embedding provider credentials directly in IaC files leads to credential leaks on git commits.',
					remediation: 'Use IAM Instance Profiles, AWS SSO, or standard environment variables (`AWS_SECRET_ACCESS_KEY`).',
				});
			}
		});
	} else if (configType === 'kubernetes') {
		lines.forEach((line, idx) => {
			const lineNum = idx + 1;
			if (/privileged\s*:\s*true/i.test(line)) {
				findings.push({
					id: `k8s-priv-${lineNum}`,
					ruleId: 'K8S-001',
					title: 'Privileged Container Escalation Enabled',
					severity: 'CRITICAL',
					line: lineNum,
					snippet: line.trim(),
					description: 'Privileged containers possess all root capabilities on the host kernel, enabling container breakout.',
					remediation: 'Set `securityContext.privileged: false` and grant only specific Linux capabilities (`cap_add`).',
				});
			}
			if (/hostNetwork\s*:\s*true/i.test(line)) {
				findings.push({
					id: `k8s-hostnet-${lineNum}`,
					ruleId: 'K8S-004',
					title: 'Pod Uses Host Network Namespace',
					severity: 'HIGH',
					line: lineNum,
					snippet: line.trim(),
					description: 'Pods with `hostNetwork: true` can snoop on all network traffic of other pods hosted on the same worker node.',
					remediation: 'Disable `hostNetwork` and route traffic through Kubernetes Service or Ingress controller.',
				});
			}
		});

		if (!content.includes('limits:')) {
			findings.push({
				id: 'k8s-limits-missing',
				ruleId: 'K8S-002',
				title: 'Missing Container Resource Limits',
				severity: 'HIGH',
				description: 'Pod definition lacks CPU/Memory limits, making the node vulnerable to noisy-neighbor resource starvation (DoS).',
				remediation: 'Specify `resources.limits.cpu` and `resources.limits.memory` for all containers.',
			});
		}
	} else if (configType === 'aws_iam') {
		if (/"Action"\s*:\s*"\*"/i.test(content) && /"Resource"\s*:\s*"\*"/i.test(content)) {
			findings.push({
				id: 'iam-full-admin',
				ruleId: 'IAM-001',
				title: 'Full Administrative Privilege (Action: * on Resource: *)',
				severity: 'CRITICAL',
				description: 'This IAM policy grants blanket root/superadmin access to all AWS APIs and resources with zero guardrails.',
				remediation: 'Enforce Principle of Least Privilege: specify explicit Actions (e.g. `s3:GetObject`) and exact ARN resources.',
			});
		}
	}

	return findings;
}

function calculateScore(findings: Finding[]): number {
	let penalty = 0;
	findings.forEach((f) => {
		if (f.severity === 'CRITICAL') penalty += 35;
		else if (f.severity === 'HIGH') penalty += 20;
		else if (f.severity === 'MEDIUM') penalty += 10;
		else if (f.severity === 'LOW') penalty += 5;
	});
	return Math.max(0, 100 - penalty);
}

export async function POST({
	request,
	platform,
}: {
	request: Request;
	platform: App.Platform;
}): Promise<Response> {
	try {
		const body = (await request.json().catch(() => ({}))) as {
			configType: string;
			content: string;
			useAiAnalysis?: boolean;
		};

		const { configType = 'dockerfile', content = '', useAiAnalysis = false } = body;

		if (!content.trim()) {
			return jsonResponse({ success: false, error: 'Configuration content cannot be empty.' }, 400);
		}

		// Fast static scan
		const staticFindings = runHeuristicAudit(configType, content);
		const score = calculateScore(staticFindings);

		let aiRecommendations = '';
		let hardenedCode = '';

		// Optional AI Deep Scan
		if (useAiAnalysis) {
			const prompt = `You are a Principal Cloud Security Engineer auditing Infrastructure-as-Code (IaC) configuration.
Config Type: ${configType}
Configuration Code:
\`\`\`
${content}
\`\`\`

Existing Static Rules triggered:
${JSON.stringify(staticFindings, null, 2)}

Provide:
1. Executive Threat Summary (2-3 sentences on worst-case exploitation scenario).
2. Hardened Production-Ready Code with all vulnerabilities resolved.

Output ONLY valid JSON:
{
  "threatSummary": "<string>",
  "hardenedCode": "<exact hardened code string>"
}`;

			const apiKey = platform.env?.AI_API_KEY || '';
			try {
				const res = await fetch(NINE_ROUTER_URL, {
					method: 'POST',
					headers: {
						'Content-Type': 'application/json',
						...(apiKey ? { Authorization: `Bearer ${apiKey}` } : {}),
					},
					body: JSON.stringify({
						model: DEFAULT_MODEL,
						messages: [
							{ role: 'system', content: 'You audit cloud infrastructure code for security. Strict JSON only.' },
							{ role: 'user', content: prompt },
						],
						temperature: 0.2,
						max_tokens: 1000,
					}),
				});

				if (res.ok) {
					const aiData = await res.json();
					const resText = aiData?.choices?.[0]?.message?.content || '';
					const jsonMatch = resText.match(/\{[\s\S]*\}/);
					if (jsonMatch) {
						const parsed = JSON.parse(jsonMatch[0]);
						aiRecommendations = parsed.threatSummary || '';
						hardenedCode = parsed.hardenedCode || '';
					}
				}
			} catch (err) {
				console.error('AI Security audit error:', err);
			}
		}

		return jsonResponse({
			success: true,
			data: {
				configType,
				score,
				findingsCount: staticFindings.length,
				findings: staticFindings,
				aiRecommendations,
				hardenedCode,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
