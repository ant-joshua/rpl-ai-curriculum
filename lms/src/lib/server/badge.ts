/**
 * SVG Badge Generator (Academic Flat style)
 * Generates Shields-compatible badges with flat borders and zero blur.
 */
export function generateSvgBadge(options: {
	leftLabel?: string;
	rightLabel: string;
	leftBg?: string;
	rightBg?: string;
	icon?: string;
}): string {
	const leftLabel = options.leftLabel ?? '⚡ NextWork';
	const rightLabel = options.rightLabel;
	const leftBg = options.leftBg ?? '#0f172a';
	const rightBg = options.rightBg ?? '#2d7a4f';

	// Approximate char widths for 11px Inter/Segoe UI
	const charWidth = 7.2;
	const leftWidth = Math.max(70, Math.round(leftLabel.length * charWidth + 18));
	const rightWidth = Math.max(65, Math.round(rightLabel.length * charWidth + 18));
	const totalWidth = leftWidth + rightWidth;
	const height = 22;

	const leftCenter = leftWidth / 2;
	const rightCenter = leftWidth + rightWidth / 2;

	return `<svg xmlns="http://www.w3.org/2000/svg" width="${totalWidth}" height="${height}" viewBox="0 0 ${totalWidth} ${height}" role="img" aria-label="${escapeXml(leftLabel)}: ${escapeXml(rightLabel)}">
  <title>${escapeXml(leftLabel)}: ${escapeXml(rightLabel)}</title>
  <rect width="${leftWidth}" height="${height}" fill="${leftBg}" />
  <rect x="${leftWidth}" width="${rightWidth}" height="${height}" fill="${rightBg}" />
  <rect width="${totalWidth}" height="${height}" fill="none" stroke="#0f172a" stroke-width="1" />
  <g fill="#ffffff" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif" font-size="11" font-weight="600">
    <text x="${leftCenter}" y="15" fill="#f8f6f1">${escapeXml(leftLabel)}</text>
    <text x="${rightCenter}" y="15" fill="#ffffff">${escapeXml(rightLabel)}</text>
  </g>
</svg>`;
}

function escapeXml(unsafe: string): string {
	return unsafe
		.replace(/&/g, '&amp;')
		.replace(/</g, '&lt;')
		.replace(/>/g, '&gt;')
		.replace(/"/g, '&quot;')
		.replace(/'/g, '&apos;');
}
