import test from "node:test";
import assert from "node:assert/strict";
import { createStore, addTask, listTasks, setStatus, removeTask, exportTasks, EXPORT_RATE_LIMIT, EXPORT_WINDOW_MS } from "../src/tasks.js";

test("addTask creates a todo task", () => {
  const s = createStore();
  const t = addTask(s, "write report");
  assert.equal(t.id, 1);
  assert.equal(t.status, "todo");
  assert.equal(s.tasks.length, 1);
});

test("addTask rejects empty title", () => {
  const s = createStore();
  assert.throws(() => addTask(s, "   "), /non-empty string/);
});

test("listTasks filters by status", () => {
  const s = createStore();
  addTask(s, "a");
  addTask(s, "b");
  setStatus(s, 1, "done");
  assert.equal(listTasks(s, "done").length, 1);
  assert.equal(listTasks(s, "todo").length, 1);
  assert.equal(listTasks(s).length, 2);
});

test("setStatus moves task", () => {
  const s = createStore();
  addTask(s, "a");
  setStatus(s, 1, "doing");
  assert.equal(listTasks(s, "doing")[0].title, "a");
});

test("removeTask deletes task", () => {
  const s = createStore();
  addTask(s, "a");
  const r = removeTask(s, 1);
  assert.equal(r.title, "a");
  assert.equal(s.tasks.length, 0);
});

test("unknown ids throw", () => {
  const s = createStore();
  assert.throws(() => setStatus(s, 99, "done"), /not found/);
  assert.throws(() => removeTask(s, 99), /not found/);
});

test("exportTasks returns a safe deep copy", () => {
  const s = createStore();
  addTask(s, "a");
  const out = exportTasks(s);
  assert.equal(out.length, 1);
  assert.deepEqual(out[0], { id: 1, title: "a", status: "todo" });
  // Mutating the export must not affect the store.
  out[0].title = "hacked";
  out.push({ id: 99, title: "fake", status: "todo" });
  assert.equal(s.tasks.length, 1);
  assert.equal(s.tasks[0].title, "a");
});

test("exportTasks rejects invalid store", () => {
  assert.throws(() => exportTasks(null), /invalid store/);
  assert.throws(() => exportTasks({}), /invalid store/);
});

test("exportTasks allows 5 exports per minute then rejects the 6th", () => {
  const s = createStore();
  addTask(s, "a");
  const now = Date.now();
  for (let i = 0; i < EXPORT_RATE_LIMIT; i++) {
    assert.equal(exportTasks(s, { now }).length, 1);
  }
  assert.throws(() => exportTasks(s, { now }), /rate limit exceeded.*max 5 exports per minute/);
});

test("exportTasks rate limit is per store", () => {
  const a = createStore();
  const b = createStore();
  addTask(a, "a");
  addTask(b, "b");
  const now = Date.now();
  for (let i = 0; i < EXPORT_RATE_LIMIT; i++) exportTasks(a, { now });
  assert.throws(() => exportTasks(a, { now }), /rate limit exceeded/);
  // Other store is unaffected.
  assert.equal(exportTasks(b, { now }).length, 1);
});

test("exportTasks allows again after the window passes", () => {
  const s = createStore();
  addTask(s, "a");
  const now = Date.now();
  for (let i = 0; i < EXPORT_RATE_LIMIT; i++) exportTasks(s, { now });
  assert.throws(() => exportTasks(s, { now }), /rate limit exceeded/);
  assert.equal(exportTasks(s, { now: now + EXPORT_WINDOW_MS }).length, 1);
});
