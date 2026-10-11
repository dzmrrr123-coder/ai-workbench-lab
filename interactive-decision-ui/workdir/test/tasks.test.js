import test from "node:test";
import assert from "node:assert/strict";
import { createStore, addTask, listTasks, setStatus, removeTask, totalTasks } from "../src/tasks.js";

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

test("totalTasks counts every task regardless of status", () => {
  const s = createStore();
  assert.equal(totalTasks(s), 0);
  addTask(s, "a");
  addTask(s, "b");
  setStatus(s, 1, "done");
  assert.equal(totalTasks(s), 2);
  removeTask(s, 2);
  assert.equal(totalTasks(s), 1);
});
