#!/bin/sh
# install.sh
# mlite-ai-native installer (v1)
# dev separate, install merged into mLite root

set -eu

TARGET_ROOT=""
DRY_RUN=false
for arg in "$@"; do
	case "$arg" in
		--dry-run)
			DRY_RUN=true
			;;
		*)
			if [ -z "$TARGET_ROOT" ]; then
				TARGET_ROOT="$arg"
			fi
			;;
	esac
done

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATES_ROOT="$REPO_ROOT/templates"
MANIFEST_FILE="$REPO_ROOT/install-manifest.json"

if [ -z "$TARGET_ROOT" ]; then
	for candidate in \
		"$REPO_ROOT/../mLite-6.3.0" \
		"$REPO_ROOT/../mlite-6.3.0" \
		"$REPO_ROOT/../mLite" \
		"$REPO_ROOT/../mlite" \
		"$REPO_ROOT/.." \
		"$(pwd)"; do
		if [ -d "$candidate" ] && [ -f "$candidate/index.php" ]; then
			TARGET_ROOT="$candidate"
			break
		fi
	done

	if [ -z "$TARGET_ROOT" ]; then
		echo "mLite root tidak terdeteksi otomatis."
		printf "Masukkan path root mLite: "
		IFS= read -r TARGET_ROOT
	fi

	if [ -z "$TARGET_ROOT" ]; then
		echo "Usage: sh installer/install.sh <path-to-mlite-root> [--dry-run]"
		exit 1
	fi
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

if [ "$DRY_RUN" = true ]; then
	echo "[mlite-ai-native] DRY-RUN mode - preview only, no changes will be made"
	BACKUP_DIR=""
else
	BACKUP_DIR="$TARGET_ROOT/.ai-backup/$(date +%Y%m%d-%H%M%S)"
	mkdir -p "$BACKUP_DIR"
fi

echo "[mlite-ai-native] Install ke: $TARGET_ROOT"

copy_managed_file() {
	SRC="$1"
	DEST="$2"
	DEST_RELATIVE=$(echo "$DEST" | sed "s|$TARGET_ROOT/||")

	if [ "$DRY_RUN" = true ]; then
		if [ -f "$DEST" ]; then
			echo "  [DRY-RUN] backup: $DEST_RELATIVE"
		fi
		echo "  [DRY-RUN] install: $DEST_RELATIVE"
		return
	fi

	DEST_DIR="$(dirname "$DEST")"
	mkdir -p "$DEST_DIR"

	if [ -f "$DEST" ]; then
		mkdir -p "$BACKUP_DIR/$(dirname "$DEST_RELATIVE")"
		cp "$DEST" "$BACKUP_DIR/$DEST_RELATIVE"
		echo "  backup: $DEST_RELATIVE"
	fi

	cp "$SRC" "$DEST"
	echo "  install: $DEST_RELATIVE"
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

if [ "$DRY_RUN" = true ]; then
	echo "[mlite-ai-native] DRY-RUN selesai - tidak ada perubahan yang dilakukan"
	echo "Untuk menjalankan install, gunakan: sh installer/install.sh \"$TARGET_ROOT\""
else
	echo "[mlite-ai-native] Install selesai."
	echo "Backup tersimpan di: $BACKUP_DIR"
	echo "Langkah lanjut: php $TARGET_ROOT/tools/generate-ai-index.php"
fi
