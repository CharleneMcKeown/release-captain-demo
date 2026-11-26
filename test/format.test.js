import assert from "node:assert/strict";
import { test } from "node:test";
import { formatList, formatRelative } from "../src/format.js";

const now = new Date("2026-01-10T12:00:00Z");

test("formatRelative uses the largest whole unit", () => {
  assert.equal(formatRelative("2026-01-10T11:59:40Z", now), "just now");
  assert.equal(formatRelative("2026-01-10T11:55:00Z", now), "5 minutes ago");
  assert.equal(formatRelative("2026-01-10T11:00:00Z", now), "1 hour ago");
  assert.equal(formatRelative("2026-01-07T12:00:00Z", now), "3 days ago");
});

test("formatList shows relative dates", () => {
  const notes = [{ id: 1, text: "buy milk", createdAt: "2026-01-10T09:00:00Z" }];
  assert.equal(formatList(notes, now), "1. buy milk (3 hours ago)");
});
