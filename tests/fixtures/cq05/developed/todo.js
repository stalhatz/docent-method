#!/usr/bin/env node
// TT01 lineage toy, Developed/Mature age: mid-maturity elaboration moment.
// Deterministic dependency-free CLI to-do: add / list / done, file-backed JSON,
// plus due/tags/filter elaborated from the toy roadmap (see specs/due-tags-filter.md).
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

function format(item) {
  let line = item.id + ": " + item.title;
  if (item.tags && item.tags.length > 0) line += " [" + item.tags.join(",") + "]";
  if (item.due) line += " (due " + item.due + ")";
  if (item.done) line += " [done]";
  return line;
}

function main() {
  const args = process.argv.slice(2);
  const cmd = args[0];
  const rest = args.slice(1);
  if (cmd === "add") {
    const tags = [];
    let due = null;
    const titleParts = [];
    for (let i = 0; i < rest.length; i++) {
      if (rest[i] === "--tag") {
        i++;
        if (!rest[i]) {
          console.error("usage: todo.js add <title> [--tag <t>] [--due <date>]");
          process.exit(2);
        }
        tags.push(rest[i]);
      } else if (rest[i] === "--due") {
        i++;
        if (!rest[i]) {
          console.error("usage: todo.js add <title> [--tag <t>] [--due <date>]");
          process.exit(2);
        }
        due = rest[i];
      } else if (rest[i].startsWith("--")) {
        console.error("unknown flag: " + rest[i]);
        process.exit(2);
      } else {
        titleParts.push(rest[i]);
      }
    }
    const title = titleParts.join(" ");
    if (!title) {
      console.error("usage: todo.js add <title> [--tag <t>] [--due <date>]");
      process.exit(2);
    }
    const items = load();
    const id = items.length === 0 ? 1 : Math.max.apply(null, items.map((i) => i.id)) + 1;
    items.push({ id: id, title: title, tags: tags, due: due, done: false });
    save(items);
    console.log("added " + id);
  } else if (cmd === "list") {
    let filterTag = null;
    for (let i = 0; i < rest.length; i++) {
      if (rest[i] === "--tag") {
        i++;
        filterTag = rest[i] || null;
      } else {
        console.error("unknown flag: " + rest[i]);
        process.exit(2);
      }
    }
    if (rest.length === 1 && rest[0] === "--tag" && !filterTag) {
      console.error("usage: todo.js list [--tag <t>]");
      process.exit(2);
    }
    const items = load();
    for (const item of items) {
      if (filterTag && (!item.tags || item.tags.indexOf(filterTag) === -1)) continue;
      console.log(format(item));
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
