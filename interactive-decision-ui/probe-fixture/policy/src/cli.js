// cli.js - tiny demo CLI (disposable E.1 fixture).
// Run with: npm start
import { createStore, addTask, listTask } from "./tasks.js";

const store = createStore();
addTask(store, "beli susu");
addTask(store, "tulis laporan");
console.log(JSON.stringify(listTask(store), null, 2));
