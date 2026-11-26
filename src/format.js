export function formatList(notes) {
  if (notes.length === 0) return "No notes yet.";
  return notes.map((n) => `${n.id}. ${n.text} (${n.createdAt})`).join("\n");
}

export function toMarkdown(notes) {
  return `${notes.map((n) => `- ${n.text}`).join("\n")}\n`;
}
