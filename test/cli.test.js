import assert from "node:assert/strict";
import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";
import { run } from "../src/cli.js";

function setup() {
  const dir = mkdtempSync(join(tmpdir(), "qn-"));
  const lines = [];
  const errors = [];
  const options = {
    file: join(dir, "notes.json"),
    print: (line) => lines.push(line),
    printErr: (line) => errors.push(line),
  };
  return { dir, lines, errors, options };
}

test("add then list shows the note", () => {
  const { lines, options } = setup();
  assert.equal(run(["add", "buy milk"], options), 0);
  assert.equal(run(["list"], options), 0);
  assert.match(lines.at(-1), /^1\. buy milk \(/);
});

test("add rejects empty text", () => {
  const { lines, errors, options } = setup();
  assert.equal(run(["add", "  "], options), 1);
  assert.equal(errors[0], "Note text is required.");
  run(["list"], options);
  assert.equal(lines.at(-1), "No notes yet.");
});

test("list --json prints the notes as JSON", () => {
  const { lines, options } = setup();
  run(["add", "buy milk"], options);
  assert.equal(run(["list", "--json"], options), 0);
  assert.equal(JSON.parse(lines.at(-1))[0].text, "buy milk");
});

test("export writes markdown", () => {
  const { dir, options } = setup();
  run(["add", "buy milk"], options);
  const target = join(dir, "notes.md");
  assert.equal(run(["export", "--output", target], options), 0);
  assert.equal(readFileSync(target, "utf8"), "- buy milk\n");
});

test("export no longer accepts --out", () => {
  const { dir, errors, options } = setup();
  assert.equal(run(["export", "--out", join(dir, "notes.md")], options), 2);
  assert.match(errors[0], /Unknown option '--out'/);
});
