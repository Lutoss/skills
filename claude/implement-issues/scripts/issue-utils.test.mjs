// Regression tests for issue-utils.mjs. Run: node --test scripts/issue-utils.test.mjs
import { test } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { parseIssue, buildParallelBatches } from "./issue-utils.mjs";

function tempDir(t) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "issue-utils-"));
  t.after(() => fs.rmSync(dir, { recursive: true, force: true }));
  return dir;
}

function writeIssue(dir, name, text) {
  const file = path.join(dir, name);
  fs.writeFileSync(file, text);
  return parseIssue(file, dir);
}

test("an issue whose worker set Implementation: needs-info leaves the work batches", (t) => {
  const dir = tempDir(t);
  const asked = writeIssue(dir, "01-asked.md", "# Asked\nStatus: ready-for-agent\nImplementation: needs-info\n");
  const open = writeIssue(dir, "02-open.md", "# Open\nStatus: ready-for-agent\n");
  const batches = buildParallelBatches([asked, open]);
  assert.deepEqual(batches.map((b) => b.map((i) => i.stem)), [["02-open"]]);
});

test("priority keywords match at word starts, not inside other words", (t) => {
  const dir = tempDir(t);
  const rank = (title) => writeIssue(dir, "01-x.md", `# ${title}\nStatus: ready-for-agent\n`).priority;
  assert.equal(rank("Add requirements parser"), 3);
  assert.equal(rank("Show latest results"), 3);
  assert.equal(rank("Menütest anzeigen"), 3);
  assert.equal(rank("Menütest anzeigen"), 3); // ü as u + combining diaeresis
  assert.equal(rank("Fix smoke_test"), 3);
  assert.equal(rank("⚠️Bug beim Login"), 1); // emoji variation selector is no letter
  assert.equal(rank("\u{1F6E0}️Build reparieren"), 2);
  assert.equal(rank("Polish UI spacing"), 4);
  assert.equal(rank("Fix login bug"), 1);
  assert.equal(rank("Add tests for parser"), 2);
});
