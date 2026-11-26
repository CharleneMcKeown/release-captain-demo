import { existsSync, readFileSync, writeFileSync } from "node:fs";

export function load(file) {
  return existsSync(file) ? JSON.parse(readFileSync(file, "utf8")) : [];
}

export function save(file, notes) {
  writeFileSync(file, `${JSON.stringify(notes, null, 2)}\n`);
}

export function add(notes, text, now = new Date()) {
  return [...notes, { id: notes.length + 1, text, createdAt: now.toISOString() }];
}

// Pages start at 1.
export function paginate(notes, page = 1, pageSize = 10) {
  const start = (page - 1) * pageSize;
  return notes.slice(start, start + pageSize);
}

export function pageCount(total, pageSize = 10) {
  return Math.max(1, Math.ceil(total / pageSize));
}
