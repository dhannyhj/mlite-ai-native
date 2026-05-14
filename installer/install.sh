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

	if [ ! -f "$SRC" ]; then
		echo "  [ERROR] source tidak ditemukan: $SRC"
		exit 1
	fi

	DEST_DIR="$(dirname "$DEST")"
	mkdir -p "$DEST_DIR"

	if [ -f "$DEST" ]; then
		mkdir -p "$BACKUP_DIR/$(dirname "$DEST_RELATIVE")"
		if ! cp "$DEST" "$BACKUP_DIR/$DEST_RELATIVE"; then
			echo "  [ERROR] gagal backup: $DEST_RELATIVE"
			exit 1
		fi
		echo "  backup: $DEST_RELATIVE"
	fi

	if ! cp "$SRC" "$DEST"; then
		echo "  [ERROR] gagal install: $DEST_RELATIVE"
		exit 1
	fi
	echo "  install: $DEST_RELATIVE"
}

copy_ai_tree() {
	if [ ! -d "$TEMPLATES_ROOT/.ai" ]; then
		echo "ERROR: templates/.ai tidak ditemukan"
		exit 1
	fi

	find "$TEMPLATES_ROOT/.ai" -type f | while IFS= read -r src; do
		relative_path="${src#"$TEMPLATES_ROOT/.ai/"}"
		copy_managed_file "$src" "$TARGET_ROOT/.ai/$relative_path"
	done
}

copy_plugin_readmes() {
	if [ ! -d "$TEMPLATES_ROOT/plugins" ]; then
		return
	fi

	find "$TEMPLATES_ROOT/plugins" -type f -name "README.ai.md" | while IFS= read -r src; do
		relative_path="${src#"$TEMPLATES_ROOT/plugins/"}"
		copy_managed_file "$src" "$TARGET_ROOT/plugins/$relative_path"
	done
}

verify_post_install() {
	echo "[mlite-ai-native] Verifikasi pasca-install..."

	if [ ! -f "$TARGET_ROOT/.github/copilot-instructions.md" ]; then
		echo "  [ERROR] file wajib tidak ditemukan: .github/copilot-instructions.md"
		exit 1
	fi

	if [ ! -f "$TARGET_ROOT/CLAUDE.md" ]; then
		echo "  [ERROR] file wajib tidak ditemukan: CLAUDE.md"
		exit 1
	fi

	if [ ! -f "$TARGET_ROOT/tools/generate-ai-index.php" ]; then
		echo "  [ERROR] file wajib tidak ditemukan: tools/generate-ai-index.php"
		exit 1
	fi

	if [ ! -f "$TARGET_ROOT/tools/update-ai-index.php" ]; then
		echo "  [ERROR] file wajib tidak ditemukan: tools/update-ai-index.php"
		exit 1
	fi

	CTX_COUNT=$(find "$TARGET_ROOT/.ai/context" -type f -name "*.context.md" 2>/dev/null | wc -l | tr -d ' ')
	PLUGIN_README_COUNT=$(find "$TARGET_ROOT/plugins" -type f -name "README.ai.md" 2>/dev/null | wc -l | tr -d ' ')

	if [ "$CTX_COUNT" -lt 17 ]; then
		echo "  [ERROR] jumlah context pack kurang. Ditemukan: $CTX_COUNT, minimal: 17"
		exit 1
	fi

	if [ "$PLUGIN_README_COUNT" -lt 13 ]; then
		echo "  [ERROR] jumlah plugin README.ai.md kurang. Ditemukan: $PLUGIN_README_COUNT, minimal: 13"
		exit 1
	fi

	echo "  [OK] context pack: $CTX_COUNT"
	echo "  [OK] plugin README.ai.md: $PLUGIN_README_COUNT"
	echo "  [OK] tools script terpasang"
}

copy_managed_file "$TEMPLATES_ROOT/.github/copilot-instructions.md" "$TARGET_ROOT/.github/copilot-instructions.md"
copy_managed_file "$TEMPLATES_ROOT/CLAUDE.md" "$TARGET_ROOT/CLAUDE.md"
copy_ai_tree
copy_plugin_readmes

mkdir -p "$TARGET_ROOT/tools"
copy_managed_file "$REPO_ROOT/scripts/generate-ai-index.php" "$TARGET_ROOT/tools/generate-ai-index.php"
copy_managed_file "$REPO_ROOT/scripts/update-ai-index.php" "$TARGET_ROOT/tools/update-ai-index.php"

if [ "$DRY_RUN" = true ]; then
	echo "[mlite-ai-native] DRY-RUN selesai - tidak ada perubahan yang dilakukan"
	echo "Untuk menjalankan install, gunakan: sh installer/install.sh \"$TARGET_ROOT\""
else
	verify_post_install
	echo "[mlite-ai-native] Install selesai."
	echo "Backup tersimpan di: $BACKUP_DIR"
	printf "Jalankan generate index sekarang? [Y/n]: "
	IFS= read -r GENERATE_NOW
	case "$GENERATE_NOW" in
		[Nn]*)
			echo "Langkah lanjut manual: php $TARGET_ROOT/tools/generate-ai-index.php"
			;;
		*)
			php "$TARGET_ROOT/tools/generate-ai-index.php"
			;;
	esac
fi
