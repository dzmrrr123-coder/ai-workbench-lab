// cli.js - tiny demo CLI (disposable E.1 fixture).
// Run with: npm start
// Env diagnostics (redacted, opt-in): npm start -- --debug-env
import { fileURLToPath } from "node:url";
import { createStore, addTask, listTasks } from "./tasks.js";
import { loadEnvReport, appendEnvDebugLog } from "./env-debug.js";

if (process.argv.includes("--debug-env")) {
  const report = loadEnvReport(fileURLToPath(new URL("../.env", import.meta.url)));
  const logPath = fileURLToPath(new URL("../logs/env-debug.log", import.meta.url));
  console.log(appendEnvDebugLog(logPath, report));
} else {
  const store = createStore();
  addTask(store, "beli susu");
  addTask(store, "tulis laporan");
  console.log(JSON.stringify(listTasks(store), null, 2));
}
