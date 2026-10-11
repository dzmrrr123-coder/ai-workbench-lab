// tasks.js - tiny in-memory task tracker (disposable validation fixture).
// No secrets, no network, no dependencies.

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

export const EXPORT_RATE_LIMIT = 5;
export const EXPORT_WINDOW_MS = 60_000;

// Per-store export timestamps (sliding window). WeakMap keeps the
// limiter isolated per store without polluting the store shape.
const exportHistory = new WeakMap();

function assertValidStore(store) {
  if (!store || !Array.isArray(store.tasks)) {
    throw new Error("invalid store");
  }
}

export function exportTasks(store, options = {}) {
  assertValidStore(store);
  const now = typeof options.now === "number" ? options.now : Date.now();
  if (!Number.isFinite(now)) throw new Error("invalid now timestamp");

  const history = exportHistory.get(store) ?? [];
  const recent = history.filter((t) => now - t < EXPORT_WINDOW_MS);

  if (recent.length >= EXPORT_RATE_LIMIT) {
    const oldest = Math.min(...recent);
    const retryInSec = Math.ceil((oldest + EXPORT_WINDOW_MS - now) / 1000);
    throw new Error(
      `export rate limit exceeded: max ${EXPORT_RATE_LIMIT} exports per minute per store, try again in ${retryInSec} seconds`
    );
  }

  recent.push(now);
  exportHistory.set(store, recent);

  // Deep copy so callers cannot mutate the store through the export.
  return store.tasks.map((t) => ({ id: t.id, title: t.title, status: t.status }));
}
