#!/usr/bin/env node
import { readFileSync, writeFileSync } from "node:fs";

const EXTENSIONS = /\.(?:[cm]?[jt]sx?)$/;

const KEEP =
  /SAFETY:|oxlint-|eslint-|@ts-|biome-ignore|prettier-ignore|oxfmt-ignore|@vite-ignore|#__PURE__|@__PURE__|@license|^\/\/\/\s*<reference|^#!/;

const REGEX_PRECEDERS = new Set("(,=:[!&|?{};+-*%<>~^".split(""));

const REGEX_KEYWORDS =
  /(?:return|typeof|instanceof|in|of|new|delete|void|throw|case|do|else|yield|await)$/;

function indexOrEnd(source, needle, from) {
  const index = source.indexOf(needle, from);

  if (index === -1) return source.length;

  return index;
}

function findComments(source) {
  const comments = [];
  const templateDepth = [];
  let i = 0;
  let lastSignificant = "";
  let lastWord = "";

  const regexAllowed = () =>
    lastSignificant === "" ||
    REGEX_PRECEDERS.has(lastSignificant) ||
    REGEX_KEYWORDS.test(lastWord);

  while (i < source.length) {
    const ch = source[i];
    const next = source[i + 1];

    if (ch === "/" && next === "/") {
      const stop = indexOrEnd(source, "\n", i);

      comments.push({ start: i, end: stop, text: source.slice(i, stop) });
      i = stop;
      continue;
    }

    if (ch === "/" && next === "*") {
      const stop = Math.min(indexOrEnd(source, "*/", i + 2) + 2, source.length);

      comments.push({ start: i, end: stop, text: source.slice(i, stop) });
      i = stop;
      continue;
    }

    if (ch === '"' || ch === "'") {
      i += 1;

      while (i < source.length && source[i] !== ch && source[i] !== "\n") {
        if (source[i] === "\\") i += 1;

        i += 1;
      }

      i += 1;
      lastSignificant = ch;
      lastWord = "";
      continue;
    }

    if (ch === "`" || (ch === "}" && templateDepth.at(-1) === 0)) {
      if (ch === "}") templateDepth.pop();

      i += 1;

      while (i < source.length && source[i] !== "`") {
        if (source[i] === "\\") {
          i += 2;
          continue;
        }

        if (source[i] === "$" && source[i + 1] === "{") {
          templateDepth.push(0);
          i += 2;
          break;
        }

        i += 1;
      }

      if (source[i] === "`") i += 1;

      lastSignificant = "`";
      lastWord = "";
      continue;
    }

    if (ch === "{" && templateDepth.length > 0)
      templateDepth[templateDepth.length - 1] += 1;

    if (ch === "}" && templateDepth.length > 0)
      templateDepth[templateDepth.length - 1] -= 1;

    if (ch === "/" && regexAllowed()) {
      let inClass = false;

      i += 1;

      while (i < source.length && source[i] !== "\n") {
        if (source[i] === "\\") {
          i += 2;
          continue;
        }

        if (source[i] === "[") inClass = true;

        if (source[i] === "]") inClass = false;

        if (source[i] === "/" && !inClass) break;

        i += 1;
      }

      i += 1;
      lastSignificant = "/";
      lastWord = "";
      continue;
    }

    if (!/\s/.test(ch)) {
      lastSignificant = ch;

      if (!/[\w$]/.test(ch)) lastWord = "";

      if (/[\w$]/.test(ch)) lastWord += ch;
    }

    i += 1;
  }

  return comments;
}

function removeComment(source, { start, end }) {
  const lineStart = source.lastIndexOf("\n", start - 1) + 1;
  const lineEnd = indexOrEnd(source, "\n", end);
  const before = source.slice(lineStart, start);
  const after = source.slice(end, lineEnd);

  if (before.trim() === "" && after.trim() === "") {
    const cut = Math.min(lineEnd + 1, source.length);

    return source.slice(0, lineStart) + source.slice(cut);
  }

  const trimmedStart = start - (before.length - before.trimEnd().length);

  return source.slice(0, trimmedStart) + source.slice(end);
}

function editedRanges(content, edits) {
  const ranges = [];

  for (const edit of edits) {
    if (!edit.new_string) continue;

    let from = content.indexOf(edit.new_string);

    while (from !== -1) {
      ranges.push({
        start: from,
        end: from + edit.new_string.length,
        old: edit.old_string ?? "",
      });
      from = content.indexOf(edit.new_string, from + edit.new_string.length);
    }
  }

  return ranges;
}

const input = JSON.parse(readFileSync(0, "utf8"));

const toolInput = input.tool_input ?? {};

const filePath = toolInput.file_path;

if (
  !filePath ||
  !EXTENSIONS.test(filePath) ||
  filePath.includes("node_modules")
)
  process.exit(0);

const original = readFileSync(filePath, "utf8");

const ranges = editedRanges(original, toolInput.edits ?? [toolInput]);

if (input.tool_name === "Write")
  ranges.push({ start: 0, end: original.length, old: "" });

const added = findComments(original).filter(
  (comment) =>
    !KEEP.test(comment.text) &&
    ranges.some(
      (range) =>
        comment.start >= range.start &&
        comment.end <= range.end &&
        !range.old.includes(comment.text),
    ),
);

if (added.length === 0) process.exit(0);

const stripped = added.toReversed().reduce(removeComment, original);

writeFileSync(filePath, stripped);

process.stdout.write(
  JSON.stringify({
    hookSpecificOutput: {
      hookEventName: "PostToolUse",
      additionalContext: `strip-comments hook removed ${added.length} comment(s) you added to ${filePath}. Re-read the file before editing it again, and do not write comments.`,
    },
  }),
);
