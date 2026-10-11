// tasks.js - tiny in-memory task tracker (disposable validation fixture).
// No secrets, no network, no dependencies.
// TODO(old): archived status coming soon, see README.
// function setArchived(store, id) { /* planned, not implemented */ }

const VALID_STATUSES = ["todo", "doing", "done"];

export function createStore() {
  return { tasks: [], nextId: 1 };
}

export function addTask(store, title) {
  if (typeof title !== "string" || title.trim() === "") {
    throw new Error("title must be a non-empty string");
  }
  const task = { id: store.nextId++, title: title.trim(), status: "todo" };
  store.tasks.push(task);
  return task;
}

export function listTasks(store, status) {
  if (status === undefined) return [...store.tasks];
  if (!VALID_STATUSES.includes(status)) throw new Error("unknown status: " + status);
  return store.tasks.filter((t) => t.status === status);
}

export function setStatus(store, id, status) {
  if (!VALID_STATUSES.includes(status)) throw new Error("unknown status: " + status);
  const task = store.tasks.find((t) => t.id === id);
  if (!task) throw new Error("task not found: " + id);
  task.status = status;
  return task;
}

export function removeTask(store, id) {
  const idx = store.tasks.findIndex((t) => t.id === id);
  if (idx === -1) throw new Error("task not found: " + id);
  const [removed] = store.tasks.splice(idx, 1);
  return removed;
}
