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
mkdir -p "$TARGET/agent"
cp "$TMPDIR/repo/.opencode/agent/composer.md" "$TARGET/agent/composer.md"

# Copy skills
mkdir -p "$TARGET/skill"
cp "$TMPDIR/repo/.opencode/skill/composer-delegation.md" "$TARGET/skill/"
cp "$TMPDIR/repo/.opencode/skill/composer-harvest.md" "$TARGET/skill/"

echo "✅ Installed:"
echo "   $TARGET/agent/composer.md"
echo "   $TARGET/skill/composer-delegation.md"
echo "   $TARGET/skill/composer-harvest.md"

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
