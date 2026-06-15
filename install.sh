#!/usr/bin/env bash
# opencode-composer installer
# Usage: curl -fsSL https://raw.githubusercontent.com/didyhu/opencode-composer/main/install.sh | bash
set -euo pipefail

REPO="didyhu/opencode-composer"
BRANCH="master"
TMPDIR="$(mktemp -d)"

echo "🎵 opencode-composer installer"
echo ""

# --- detect opencode ---
if ! command -v opencode &>/dev/null; then
    echo "⚠️  opencode not found in PATH."
    echo "   Install it first: https://opencode.ai/docs"
    echo "   Then re-run this script."
    exit 1
fi

# --- clone to temp ---
echo "⬇️  Downloading..."
git clone --depth 1 -b "$BRANCH" "https://github.com/$REPO.git" "$TMPDIR/repo" 2>/dev/null || {
    echo "❌ Failed to clone. Check your internet connection."
    exit 1
}

# --- choose target ---
echo ""
echo "Where to install?"
echo "  1) Global (~/.config/opencode/) — all projects"
echo "  2) Current project (./.opencode/) — this project only"
echo ""
read -rp "Choice [1/2] (default: 1): " choice

case "${choice:-1}" in
    2)
        TARGET="./.opencode"
        mkdir -p "$TARGET"
        ;;
    *)
        TARGET="$HOME/.config/opencode"
        mkdir -p "$TARGET"
        ;;
esac

# --- copy ---
echo ""
echo "📦 Installing to: $TARGET"

# Copy agent
mkdir -p "$TARGET/agents"
cp "$TMPDIR/repo/.opencode/agents/composer.md" "$TARGET/agents/composer.md"

# Copy skills
mkdir -p "$TARGET/skills/composer-delegation"
mkdir -p "$TARGET/skills/composer-harvest"
cp "$TMPDIR/repo/.opencode/skills/composer-delegation/SKILL.md" "$TARGET/skills/composer-delegation/SKILL.md"
cp "$TMPDIR/repo/.opencode/skills/composer-harvest/SKILL.md" "$TARGET/skills/composer-harvest/SKILL.md"

echo "✅ Installed:"
echo "   $TARGET/agents/composer.md"
echo "   $TARGET/skills/composer-delegation.md"
echo "   $TARGET/skills/composer-harvest.md"

# --- cleanup ---
rm -rf "$TMPDIR"

# --- next steps ---
echo ""
echo "🚀 Next steps:"
echo ""
echo "  Start a session with the composer agent:"
echo "    opencode --agent composer"
echo ""
echo "  Or set as default in opencode.json:"
echo '    {"agent": "composer"}'
echo ""
echo "📖 Read BEST-PRACTICES.md for usage guide:"
echo "    https://github.com/$REPO#best-practices"
echo ""
echo "Done! 🎵"
