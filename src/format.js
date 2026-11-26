const UNITS = [
  ["day", 86_400_000],
  ["hour", 3_600_000],
  ["minute", 60_000],
];

export function formatRelative(iso, now = new Date()) {
  const elapsed = now - new Date(iso);
  for (const [unit, size] of UNITS) {
    const count = Math.floor(elapsed / size);
    if (count >= 1) return `${count} ${unit}${count === 1 ? "" : "s"} ago`;
  }
  return "just now";
}

export function formatList(notes, now = new Date()) {
  if (notes.length === 0) return "No notes yet.";
  return notes
    .map((n) => `${n.id}. ${n.text} (${formatRelative(n.createdAt, now)})`)
    .join("\n");
}

export function toMarkdown(notes) {
  return `${notes.map((n) => `- ${n.text}`).join("\n")}\n`;
}
