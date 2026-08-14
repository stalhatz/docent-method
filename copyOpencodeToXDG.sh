#!/usr/bin/env bash

copy_to() {
  local src="$1"
  local dst="$2"
  mkdir -p "$dst"
  cp -r "$src/." "$dst/"
  local count
  if [[ -d "$src" ]]; then
    count=$(find "$src" -type f | wc -l)
  else
    count=1
  fi
  echo "Copied $count files from $src to $dst"
}

# Skills are loaded by both opencode and pi from ~/.agents/skills
copy_to ./skills ~/.agents/skills

if [[ -z "$1" ]]; then
  copy_to ./opencode.jsonc ~/.config/opencode/
  copy_to ./opencode ~/.config/opencode/agents
elif [[ "$1" == "agentic" ]]; then
  copy_to ./opencode.jsonc ~/.config/opencode/
  copy_to ./opencode_agentic ~/.config/opencode/agents
elif [[ "$1" == "pi" ]]; then
  copy_to ./pi ~/.pi
fi

