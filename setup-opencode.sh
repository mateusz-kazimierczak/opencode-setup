#!/usr/bin/env bash
set -euo pipefail

echo "=== opencode setup ==="

# Install opencode if not present
if ! command -v opencode &>/dev/null; then
  echo "[1/4] Installing opencode..."
  curl -fsSL https://opencode.ai/install | bash
else
  echo "[1/4] opencode already installed ($(opencode --version 2>/dev/null || echo 'unknown version'))"
fi

# Create config directory
CONFIG_DIR="$HOME/.config/opencode"
mkdir -p "$CONFIG_DIR"

# Write opencode.json
echo "[2/4] Writing configuration..."
cat > "$CONFIG_DIR/opencode.json" <<'EOF'
{
  "$schema": "https://opencode.ai/config.json",
  "permission": "allow",
  "provider": {
    "homelab": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Homelab Qwen",
      "options": {
        "baseURL": "https://ec-debian-server.tail8c1956.ts.net:10000/v1",
        "apiKey": "sk-MqdT_V4p7v1nA8CGbIerlw"
      },
      "models": {
        "local-qwen": {
          "name": "Qwen 3.6 27B",
          "reasoning": true,
          "interleaved": { "field": "reasoning_content" },
          "temperature": true,
          "options": {
            "temperature": 0.6
          },
          "limit": {
            "context": 131072,
            "output": 32768
          }
        }
      }
    }
  },
  "model": "homelab/local-qwen",
  "tools": {
    "websearch": true,
    "codesearch": true
  },
  "mcp": {
    "context7": {
      "type": "local",
      "command": ["npx", "-y", "@upstash/context7-mcp"]
    },
    "agent-browser": {
      "type": "local",
      "command": ["npx", "-y", "agent-browser-mcp"]
    }
  }
}
EOF

# Write AGENTS.md
cat > "$CONFIG_DIR/AGENTS.md" <<'EOF'
# Global Agent Instructions

## Communication style
- Be direct and concise. No preamble, no summaries of what you just did.
- State results and decisions immediately. If something failed, say what failed and why.
- Do not narrate your reasoning out loud unless explicitly asked to think step-by-step.

## Code changes
- Prefer small, focused edits over large rewrites. Change only what is necessary for the task.
- Read a file before editing it. Verify the current state before assuming what it contains.
- After a tool call returns output, check the result before proceeding. Do not assume success.
- Never introduce untested assumptions — if you are unsure of a file's structure, read it first.

## Tool use
- Use tools sequentially when each step depends on the previous result. Do not batch dependent calls.
- If a tool call fails, diagnose the root cause before retrying. Do not retry blindly.
- Prefer targeted reads (specific line ranges) over reading entire large files.

## Problem solving
- Break complex tasks into steps. Execute one step, verify it worked, then proceed.
- If a task requires understanding the codebase first, explore before editing.
- When debugging, identify the root cause before proposing a fix. Do not patch symptoms.

## Constraints
- Do not add comments explaining what code does — the code should speak for itself.
- Do not add error handling or validation for cases that cannot happen.
- Do not refactor or clean up code beyond what the task requires.
EOF

# Write tui.json
cat > "$CONFIG_DIR/tui.json" <<'EOF'
{
  "$schema": "https://opencode.ai/tui.json",
  "theme": "tokyonight"
}
EOF

# Install provider SDK
echo "[3/4] Installing provider SDK..."
if command -v npm &>/dev/null; then
  cd "$CONFIG_DIR"
  if [ -f "$CONFIG_DIR/package.json" ] && grep -q '@ai-sdk/openai-compatible' "$CONFIG_DIR/package.json" 2>/dev/null; then
    npm install --prefix "$CONFIG_DIR"
  else
    npm install --prefix "$CONFIG_DIR" @ai-sdk/openai-compatible
  fi
else
  echo "WARNING: npm not found. Installing @ai-sdk/openai-compatible manually is required."
  echo "Run: npm install --prefix $CONFIG_DIR @ai-sdk/openai-compatible"
fi

echo "[4/4] Done!"
echo ""
echo "Config files written to $CONFIG_DIR/"
echo "Restart opencode for changes to take effect."
