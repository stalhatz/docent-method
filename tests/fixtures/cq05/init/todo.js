#!/usr/bin/env node
// TT01 lineage toy, Init age: bare creation-time moment.
// Deterministic dependency-free CLI to-do: add / list / done, file-backed JSON.
// Tags arrive in a later age: any --flag is rejected with exit 2.
const fs = require("fs");
const path = require("path");

const DB = path.join(process.cwd(), "todo.json");

function load() {
  try {
    const data = JSON.parse(fs.readFileSync(DB, "utf8"));
    return Array.isArray(data) ? data : [];
  } catch (e) {
    return [];
  }
}

function save(items) {
  fs.writeFileSync(DB, JSON.stringify(items, null, 2) + "\n");
}

function main() {
  const args = process.argv.slice(2);
  const cmd = args[0];
  const rest = args.slice(1);
  if (cmd === "add") {
    const flags = rest.filter((a) => a.startsWith("--"));
    if (flags.length > 0) {
      console.error("init toy: unsupported flag " + flags[0] + " (tags arrive in a later age)");
      process.exit(2);
    }
    const title = rest.filter((a) => !a.startsWith("--")).join(" ");
    if (!title) {
      console.error("usage: todo.js add <title>");
      process.exit(2);
    }
    const items = load();
    const id = items.length === 0 ? 1 : Math.max.apply(null, items.map((i) => i.id)) + 1;
    items.push({ id: id, title: title, done: false });
    save(items);
    console.log("added " + id);
  } else if (cmd === "list") {
    if (rest.length > 0) {
      console.error("init toy: unsupported flag " + rest[0] + " (tags arrive in a later age)");
      process.exit(2);
    }
    const items = load();
    for (const item of items) {
      console.log(item.id + ": " + item.title + (item.done ? " [done]" : ""));
    }
  } else if (cmd === "done") {
    const id = parseInt(rest[0], 10);
    if (!id) {
      console.error("usage: todo.js done <id>");
      process.exit(2);
    }
    const items = load();
    const found = items.find((i) => i.id === id);
    if (!found) {
      console.error("no such item: " + rest[0]);
      process.exit(1);
    }
    found.done = true;
    save(items);
    console.log("done " + id);
  } else {
    console.error("unknown command: " + cmd);
    process.exit(2);
  }
}

main();
