<?php
/**
 * update-ai-index.php
 * mLite AI Index Updater — Fase 4
 *
 * Tujuan: regenerate index JSON hanya jika ada perubahan sejak generasi terakhir.
 * Cocok untuk git post-commit hook — cepat, tidak regenerate jika tidak perlu.
 *
 * Jalankan dari root repo:
 *   php scripts/update-ai-index.php
 *
 * Behavior:
 *   - Cek mtime plugins/ vs .ai/index/modules.json
 *   - Cek mtime mlite_db.sql vs .ai/index/tables.json
 *   - Jika ada yang lebih baru → jalankan generate-ai-index.php
 *   - Jika tidak ada perubahan → skip (exit 0 tanpa output)
 *
 * Flag:
 *   --force    Paksa regenerasi meski tidak ada perubahan
 *   --verbose  Tampilkan detail pengecekan
 */

declare(strict_types=1);

define('REPO_ROOT', dirname(__DIR__));
define('PLUGINS_DIR', REPO_ROOT . '/plugins');
define('SQL_FILE',    REPO_ROOT . '/mlite_db.sql');
define('INDEX_DIR',   REPO_ROOT . '/.ai/index');
define('GENERATOR',   REPO_ROOT . '/scripts/generate-ai-index.php');

$force   = in_array('--force',   $argv ?? [], true);
$verbose = in_array('--verbose', $argv ?? [], true);

// ──────────────────────────────────────────────────────────────
// Helpers
// ──────────────────────────────────────────────────────────────

function log_msg(string $msg, bool $verbose): void
{
    if ($verbose) {
        echo $msg . PHP_EOL;
    }
}

/**
 * Cari file paling baru (mtime tertinggi) di folder secara rekursif.
 * Limit kedalaman untuk performa (plugin tidak nested lebih dari 3 level).
 */
function latestMtime(string $dir, int $depth = 0, int $maxDepth = 3): int
{
    $latest = 0;
    if ($depth > $maxDepth || !is_dir($dir)) {
        return $latest;
    }

    $items = scandir($dir);
    foreach ($items as $item) {
        if ($item === '.' || $item === '..') {
            continue;
        }
        $path = $dir . DIRECTORY_SEPARATOR . $item;
        $mtime = filemtime($path);
        if ($mtime > $latest) {
            $latest = $mtime;
        }
        if (is_dir($path)) {
            $sub = latestMtime($path, $depth + 1, $maxDepth);
            if ($sub > $latest) {
                $latest = $sub;
            }
        }
    }
    return $latest;
}

// ──────────────────────────────────────────────────────────────
// Cek apakah generator tersedia
// ──────────────────────────────────────────────────────────────

if (!file_exists(GENERATOR)) {
    fwrite(STDERR, "ERROR: Generator tidak ditemukan: " . GENERATOR . PHP_EOL);
    fwrite(STDERR, "Jalankan dulu: php scripts/generate-ai-index.php" . PHP_EOL);
    exit(1);
}

// ──────────────────────────────────────────────────────────────
// Baca generated_at dari modules.json (lebih akurat dari mtime file)
// ──────────────────────────────────────────────────────────────

$modulesJson = INDEX_DIR . '/modules.json';
$tablesJson  = INDEX_DIR . '/tables.json';

$lastGenerated = 0;
if (file_exists($modulesJson)) {
    $meta = json_decode(file_get_contents($modulesJson), true);
    $generatedAt = $meta['_meta']['generated_at'] ?? null;
    if ($generatedAt) {
        $ts = strtotime($generatedAt);
        if ($ts !== false) {
            $lastGenerated = $ts;
        }
    }
    // Fallback ke mtime file
    if ($lastGenerated === 0) {
        $lastGenerated = filemtime($modulesJson) ?: 0;
    }
}

log_msg("Last generated : " . ($lastGenerated ? date('Y-m-d H:i:s', $lastGenerated) : 'NEVER'), $verbose);

// ──────────────────────────────────────────────────────────────
// Cek perubahan plugins/
// ──────────────────────────────────────────────────────────────

$pluginsMtime = latestMtime(PLUGINS_DIR);
log_msg("Plugins mtime  : " . date('Y-m-d H:i:s', $pluginsMtime), $verbose);

$pluginsChanged = ($pluginsMtime > $lastGenerated);

// ──────────────────────────────────────────────────────────────
// Cek perubahan mlite_db.sql
// ──────────────────────────────────────────────────────────────

$sqlMtime = file_exists(SQL_FILE) ? (filemtime(SQL_FILE) ?: 0) : 0;
log_msg("SQL mtime      : " . ($sqlMtime ? date('Y-m-d H:i:s', $sqlMtime) : 'N/A'), $verbose);

$sqlChanged = ($sqlMtime > $lastGenerated);

// ──────────────────────────────────────────────────────────────
// Keputusan: regenerate atau skip
// ──────────────────────────────────────────────────────────────

$needsUpdate = $force || $pluginsChanged || $sqlChanged || ($lastGenerated === 0);

if (!$needsUpdate) {
    log_msg("No changes detected. AI index is up to date.", $verbose);
    exit(0);
}

if ($force) {
    echo "[update-ai-index] Force regeneration requested." . PHP_EOL;
} else {
    $reasons = [];
    if ($lastGenerated === 0)  $reasons[] = 'index belum ada';
    if ($pluginsChanged)       $reasons[] = 'plugins/ berubah sejak ' . date('Y-m-d H:i:s', $lastGenerated);
    if ($sqlChanged)           $reasons[] = 'mlite_db.sql berubah sejak ' . date('Y-m-d H:i:s', $lastGenerated);
    echo "[update-ai-index] Changes detected (" . implode('; ', $reasons) . "). Regenerating..." . PHP_EOL;
}

// ──────────────────────────────────────────────────────────────
// Jalankan generator
// ──────────────────────────────────────────────────────────────

$result = 0;
passthru(PHP_BINARY . ' ' . escapeshellarg(GENERATOR), $result);

if ($result !== 0) {
    fwrite(STDERR, "[update-ai-index] Generator exited with code {$result}." . PHP_EOL);
    exit($result);
}

echo "[update-ai-index] AI index updated successfully." . PHP_EOL;
exit(0);
