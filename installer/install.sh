#!/bin/sh
# install.sh
# mlite-ai-native installer (v1)
# dev separate, install merged into mLite root

set -eu

TARGET_ROOT="${1:-}"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATES_ROOT="$REPO_ROOT/templates"
MANIFEST_FILE="$REPO_ROOT/install-manifest.json"

if [ -z "$TARGET_ROOT" ]; then
	echo "Usage: sh installer/install.sh <path-to-mlite-root>"
	exit 1
fi

if [ ! -d "$TARGET_ROOT" ]; then
	echo "ERROR: target root tidak ditemukan: $TARGET_ROOT"
	exit 1
fi

if [ ! -f "$TARGET_ROOT/index.php" ]; then
	echo "ERROR: target tidak terlihat seperti root mLite (index.php tidak ada)"
	exit 1
fi

if [ ! -f "$MANIFEST_FILE" ]; then
	echo "ERROR: install-manifest.json tidak ditemukan"
	exit 1
fi

BACKUP_DIR="$TARGET_ROOT/.ai-backup/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "[mlite-ai-native] Install ke: $TARGET_ROOT"

copy_managed_file() {
	SRC="$1"
	DEST="$2"

	DEST_DIR="$(dirname "$DEST")"
	mkdir -p "$DEST_DIR"

	if [ -f "$DEST" ]; then
		mkdir -p "$BACKUP_DIR/$(dirname "$2" | sed "s|$TARGET_ROOT/||")"
		cp "$DEST" "$BACKUP_DIR/$(echo "$2" | sed "s|$TARGET_ROOT/||")"
		echo "  backup: $(echo "$2" | sed "s|$TARGET_ROOT/||")"
	fi

	cp "$SRC" "$DEST"
	echo "  install: $(echo "$DEST" | sed "s|$TARGET_ROOT/||")"
}

copy_managed_file "$TEMPLATES_ROOT/.github/copilot-instructions.md" "$TARGET_ROOT/.github/copilot-instructions.md"
copy_managed_file "$TEMPLATES_ROOT/CLAUDE.md" "$TARGET_ROOT/CLAUDE.md"
copy_managed_file "$TEMPLATES_ROOT/.ai/PRIORITY.md" "$TARGET_ROOT/.ai/PRIORITY.md"

if [ ! -f "$TARGET_ROOT/.ai/CURRENT-TASK.md" ]; then
	mkdir -p "$TARGET_ROOT/.ai"
	cp "$TEMPLATES_ROOT/.ai/CURRENT-TASK.md.template" "$TARGET_ROOT/.ai/CURRENT-TASK.md"
	echo "  install: .ai/CURRENT-TASK.md"
fi

if [ ! -f "$TARGET_ROOT/.ai/context/_template.context.md" ]; then
	mkdir -p "$TARGET_ROOT/.ai/context"
	cp "$TEMPLATES_ROOT/.ai/context/_template.context.md" "$TARGET_ROOT/.ai/context/_template.context.md"
	echo "  install: .ai/context/_template.context.md"
fi

if [ ! -f "$TARGET_ROOT/.ai/workflows/vscode-daily-workflow.md" ]; then
	mkdir -p "$TARGET_ROOT/.ai/workflows"
	cp "$TEMPLATES_ROOT/.ai/workflows/vscode-daily-workflow.md" "$TARGET_ROOT/.ai/workflows/vscode-daily-workflow.md"
	echo "  install: .ai/workflows/vscode-daily-workflow.md"
fi

mkdir -p "$TARGET_ROOT/tools"
copy_managed_file "$REPO_ROOT/scripts/generate-ai-index.php" "$TARGET_ROOT/tools/generate-ai-index.php"
copy_managed_file "$REPO_ROOT/scripts/update-ai-index.php" "$TARGET_ROOT/tools/update-ai-index.php"

echo "[mlite-ai-native] Install selesai."
echo "Backup tersimpan di: $BACKUP_DIR"
echo "Langkah lanjut: php $TARGET_ROOT/tools/generate-ai-index.php"
