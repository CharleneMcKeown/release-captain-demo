import assert from "node:assert/strict";
import { test } from "node:test";
import { add, paginate } from "../src/notes.js";

test("add appends a note with the next id", () => {
  const now = new Date("2026-01-01T00:00:00Z");
  const notes = add(add([], "first", now), "second", now);
  assert.deepEqual(
    notes.map((n) => n.id),
    [1, 2],
  );
  assert.equal(notes[1].text, "second");
});

test("paginate returns the requested page", () => {
  const notes = Array.from({ length: 25 }, (_, i) => ({ id: i + 1 }));
  assert.equal(paginate(notes, 1)[0].id, 1);
  assert.equal(paginate(notes, 3).length, 5);
});
