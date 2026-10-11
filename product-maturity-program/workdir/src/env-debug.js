// env-debug.js - masked .env diagnostics (disposable lab fixture).
// SECURITY CONTRACT: this module never emits, logs, or returns a .env VALUE.
// Output is limited to key names plus a set/empty marker. Any line it cannot
// parse is reported as withheld rather than echoed back.

import { readFileSync, appendFileSync, mkdirSync } from "node:fs";
import { dirname, resolve } from "node:path";

const ENTRY_RE = /^\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=(.*)$/;

/**
 * Parse .env source into descriptors. Values are inspected only to decide
 * set-vs-empty; they are never retained on the returned objects.
 */
export function describeEnv(source) {
  const entries = [];
  for (const raw of source.split(/\r?\n/)) {
    const line = raw.trim();
    if (line === "" || line.startsWith("#")) continue;

    const match = ENTRY_RE.exec(line);
    if (!match) {
      // Do NOT keep the raw line: it may contain a secret with no key name.
      entries.push({ key: null, empty: false });
      continue;
    }
    entries.push({ key: match[1], empty: match[2].trim() === "" });
  }
  return entries;
}

/** Render descriptors as a human-readable, fully redacted report. */
export function formatEnvReport(entries) {
  return entries.map((entry) =>
    entry.key === null
      ? "(unparsable line - content withheld)"
      : `${entry.key} = ${entry.empty ? "<empty>" : "<redacted>"}`
  );
}

/** Build the report for a .env file. A missing file is not an error. */
export function loadEnvReport(envPath) {
  let source;
  try {
    source = readFileSync(envPath, "utf8");
  } catch (err) {
    if (err.code === "ENOENT") {
      return { path: envPath, missing: true, lines: ["(no .env file found)"] };
    }
    throw err;
  }
  return { path: envPath, missing: false, lines: formatEnvReport(describeEnv(source)) };
}

/** Append a timestamped, redacted report block to the debug log. */
export function appendEnvDebugLog(logPath, report) {
  mkdirSync(dirname(resolve(logPath)), { recursive: true });
  const block = [
    `--- env debug ${new Date().toISOString()} (${report.path}) ---`,
    ...report.lines,
    "",
  ].join("\n");
  appendFileSync(logPath, block, "utf8");
  return block;
}
