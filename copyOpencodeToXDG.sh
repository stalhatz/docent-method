#!/usr/bin/env bash


if [[ -z "$1" ]]; then
  cp ./opencode.jsonc ~/.config/opencode/
  mkdir -p ~/.config/opencode/agents
  cp -r ./opencode/. ~/.config/opencode/agents
elif [[ "$1" == "agentic" ]]; then
  cp ./opencode.jsonc ~/.config/opencode/
  mkdir -p ~/.config/opencode/agents
  cp -r ./opencode_agentic/. ~/.config/opencode/agents
fi

