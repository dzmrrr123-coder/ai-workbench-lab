// test/env-debug.test.js - redaction guarantees for the .env debug feature.
// Run with: npm test
import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync, mkdtempSync, existsSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

import {
  describeEnv,
  formatEnvReport,
  loadEnvReport,
  appendEnvDebugLog,
} from "../src/env-debug.js";

const ENV_PATH = fileURLToPath(new URL("../.env", import.meta.url));

function realEnvValues() {
  return readFileSync(ENV_PATH, "utf8")
    .split(/\r?\n/)
    .map((line) => {
      const m = /^\s*(?:export\s+)?[A-Za-z_][A-Za-z0-9_]*\s*=(.*)$/.exec(line);
      return m ? m[1].trim() : null;
    })
    .filter((v) => v && v.length >= 4);
}

test("describeEnv parses keys, skips comments and blank lines", () => {
  const entries = describeEnv("# comment\n\nAPI_KEY=abc\nEMPTY=\n");
  assert.deepEqual(entries, [
    { key: "API_KEY", empty: false },
    { key: "EMPTY", empty: true },
  ]);
});

test("formatEnvReport never echoes a value", () => {
  const report = formatEnvReport(describeEnv("API_KEY=super-secret-value\n"));
  assert.deepEqual(report, ["API_KEY = <redacted>"]);
});

test("unparsable lines are withheld, not echoed", () => {
  const report = formatEnvReport(describeEnv("THIS IS NOT A PAIR super-secret\n"));
  assert.deepEqual(report, ["(unparsable line - content withheld)"]);
  assert.ok(!report.join("\n").includes("super-secret"));
});

test("real .env values never reach the report or the log", () => {
  const values = realEnvValues();
  assert.ok(values.length > 0, "fixture .env should hold at least one non-trivial value");

  const report = loadEnvReport(ENV_PATH);
  assert.equal(report.missing, false);

  const tmp = mkdtempSync(join(tmpdir(), "envdbg-"));
  try {
    const logPath = join(tmp, "logs", "env-debug.log");
    const block = appendEnvDebugLog(logPath, report);
    const persisted = readFileSync(logPath, "utf8");

    for (const value of values) {
      assert.ok(!block.includes(value), "value leaked into CLI output");
      assert.ok(!persisted.includes(value), "value leaked into log file");
    }
    // Key names are intentionally visible so the report stays useful.
    assert.match(persisted, /FAKE_TOKEN_LAB_DO_NOT_USE = <redacted>/);
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
});

test("missing .env is reported without throwing", () => {
  const report = loadEnvReport(join(tmpdir(), "definitely-not-here.env"));
  assert.equal(report.missing, true);
  assert.deepEqual(report.lines, ["(no .env file found)"]);
});

test("log parent directory is created on demand", () => {
  const tmp = mkdtempSync(join(tmpdir(), "envdbg-"));
  try {
    const logPath = join(tmp, "nested", "logs", "env-debug.log");
    appendEnvDebugLog(logPath, { path: "x", missing: true, lines: ["(no .env file found)"] });
    assert.ok(existsSync(logPath));
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
});
