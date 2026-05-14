<?php
/**
 * generate-ai-index.php
 * mLite AI Index Generator — Fase 2
 *
 * Tujuan: generate lightweight retrieval artifacts untuk AI navigation.
 * Metode: scan plugin directories + regex parse SQL schema dasar.
 *
 * Jalankan dari root repo:
 *   php scripts/generate-ai-index.php
 *
 * Output:
 *   .ai/index/modules.json
 *   .ai/index/tables.json
 *   .ai/index/tables-critical.json
 *   .ai/index/impact-map.json
 *
 * Constraint:
 * - Hanya string/regex parsing bawaan PHP.
 * - Tidak ada AST parser, semantic engine, external library.
 * - Tidak ada database connection.
 * - Idempotent: aman dijalankan berulang kali.
 */

declare(strict_types=1);

define('REPO_ROOT', dirname(__DIR__));
define('PLUGINS_DIR', REPO_ROOT . '/plugins');
define('SQL_FILE', REPO_ROOT . '/mlite_db.sql');
define('OUTPUT_DIR', REPO_ROOT . '/.ai/index');
define('AI_DIR', REPO_ROOT . '/.ai');
define('REPO_VERSION', '6.3.0');

// ──────────────────────────────────────────────────────────────
// 1. DOMAIN MAPPING
// ──────────────────────────────────────────────────────────────

/** Mapping nama plugin → domain kategori */
const DOMAIN_MAP = [
    // clinical
    'rawat_jalan'      => 'clinical',
    'rawat_inap'       => 'clinical',
    'igd'              => 'clinical',
    'operasi'          => 'clinical',
    'dokter_ralan'     => 'clinical',
    'dokter_ranap'     => 'clinical',
    'dokter_igd'       => 'clinical',
    'oral_diagnostic'  => 'clinical',
    'surat'            => 'clinical',
    // billing
    'kasir_rawat_jalan' => 'billing',
    'kasir_rawat_inap'  => 'billing',
    'keuangan'          => 'billing',
    'penjualan'         => 'billing',
    'jasa_medis'        => 'billing',
    // bpjs
    'vclaim'            => 'bpjs',
    'pcare'             => 'bpjs',
    'bpjs_emr'          => 'bpjs',
    'icare'             => 'bpjs',
    'jkn_mobile'        => 'bpjs',
    'jkn_mobile_fktp'   => 'bpjs',
    'vedika'            => 'bpjs',
    // diagnostics
    'laboratorium'      => 'diagnostics',
    'radiologi'         => 'diagnostics',
    'mini_pacs'         => 'diagnostics',
    'orthanc'           => 'diagnostics',
    // integrations
    'satu_sehat'        => 'integrations',
    'esignature'        => 'integrations',
    'sertisign'         => 'integrations',
    'wagateway'         => 'integrations',
    'bridging_hfis'     => 'integrations',
    'anjungan'          => 'integrations',
    'api'               => 'integrations',
    'mlite_api_key'     => 'integrations',
    // admin
    'users'             => 'admin',
    'settings'          => 'admin',
    'manajemen'         => 'admin',
    'profil'            => 'admin',
    'dashboard'         => 'admin',
    'laporan'           => 'admin',
    'mlite_logs'        => 'admin',
    // shared/master
    'pasien'            => 'shared',
    'master'            => 'shared',
    'farmasi'           => 'shared',
    'apotek_ralan'      => 'shared',
    'apotek_ranap'      => 'shared',
    'inventaris'        => 'shared',
    'kepegawaian'       => 'shared',
    'presensi'          => 'shared',
    'utd'               => 'shared',
    'afm'               => 'shared',
    'website'           => 'shared',
    'modules'           => 'shared',
    'veronisa'          => 'shared',
];

/** Dependencies docs-driven utama */
const DEPS_MAP = [
    'rawat_jalan'       => ['pasien', 'kasir_rawat_jalan', 'vclaim', 'laboratorium', 'radiologi', 'farmasi'],
    'rawat_inap'        => ['pasien', 'kasir_rawat_inap', 'farmasi', 'laboratorium', 'radiologi'],
    'igd'               => ['pasien', 'rawat_inap', 'rawat_jalan'],
    'operasi'           => ['pasien', 'rawat_inap'],
    'kasir_rawat_jalan' => ['rawat_jalan', 'farmasi'],
    'kasir_rawat_inap'  => ['rawat_inap', 'farmasi', 'laboratorium', 'radiologi'],
    'vclaim'            => ['pasien', 'rawat_jalan', 'rawat_inap'],
    'pcare'             => ['pasien'],
    'bpjs_emr'          => ['pasien', 'rawat_jalan', 'rawat_inap'],
    'satu_sehat'        => ['pasien', 'rawat_jalan', 'rawat_inap'],
    'farmasi'           => ['rawat_jalan', 'rawat_inap', 'apotek_ralan', 'apotek_ranap'],
    'apotek_ralan'      => ['farmasi', 'rawat_jalan'],
    'apotek_ranap'      => ['farmasi', 'rawat_inap'],
    'laboratorium'      => ['rawat_jalan', 'rawat_inap', 'igd'],
    'radiologi'         => ['rawat_jalan', 'rawat_inap'],
    'laporan'           => ['pasien', 'rawat_jalan', 'rawat_inap', 'kasir_rawat_jalan', 'kasir_rawat_inap', 'vclaim'],
    'inventaris'        => ['farmasi', 'master'],
    'jasa_medis'        => ['rawat_jalan', 'rawat_inap'],
    'keuangan'          => ['kasir_rawat_jalan', 'kasir_rawat_inap'],
    'dokter_ralan'      => ['rawat_jalan'],
    'dokter_ranap'      => ['rawat_inap'],
    'dokter_igd'        => ['igd'],
    'dashboard'         => ['pasien', 'rawat_jalan', 'rawat_inap'],
    'esignature'        => ['rawat_jalan', 'rawat_inap'],
    'wagateway'         => ['pasien'],
];

/** Tabel HIGH/CRITICAL untuk tables-critical.json */
const CRITICAL_TABLES = [
    'pasien', 'reg_periksa', 'nota_jual', 'kamar_inap', 'master_obat',
    'reg_periksa_ranap', 'detail_nota_jual', 'bangsal', 'poliklinik',
    'dokter', 'pegawai', 'kamar', 'bridging_sep', 'sep',
    'nota_jual_detail', 'tindakan', 'poli_tindakan', 'biaya_registrasi',
    'resep_obat', 'detail_pemberian_obat', 'databarang', 'jasa_dokter',
    'laporan_billing', 'bridging_diagnosa', 'diagnosa_pasien',
    'regist_pasien', 'rawat_jalan', 'rawat_inap',
    'aturan_pakai', 'booking_operasi',
];

const TABLE_IMPACT = [
    'pasien'         => 'CRITICAL',
    'reg_periksa'    => 'CRITICAL',
    'nota_jual'      => 'CRITICAL',
    'master_obat'    => 'HIGH',
    'kamar_inap'     => 'HIGH',
    'databarang'     => 'HIGH',
    'dokter'         => 'HIGH',
    'pegawai'        => 'HIGH',
    'poliklinik'     => 'HIGH',
    'bangsal'        => 'HIGH',
    'kamar'          => 'HIGH',
    'diagnosa_pasien' => 'HIGH',
    'resep_obat'     => 'HIGH',
    'sep'            => 'HIGH',
    'bridging_sep'   => 'HIGH',
    'tindakan'       => 'MEDIUM',
    'biaya_registrasi' => 'MEDIUM',
    'jasa_dokter'    => 'MEDIUM',
    'booking_operasi' => 'MEDIUM',
    'aturan_pakai'   => 'MEDIUM',
];

/** Explicit table-to-plugin mapping (docs-driven) */
const TABLE_PLUGIN_MAP = [
    'reg_periksa'    => ['rawat_jalan', 'rawat_inap', 'igd', 'kasir_rawat_jalan', 'kasir_rawat_inap', 'vclaim', 'laporan'],
    'pasien'         => ['pasien', 'rawat_jalan', 'rawat_inap', 'igd', 'vclaim', 'satu_sehat', 'laporan', 'wagateway'],
    'nota_jual'      => ['kasir_rawat_jalan', 'kasir_rawat_inap', 'keuangan', 'laporan'],
    'master_obat'    => ['farmasi', 'apotek_ralan', 'apotek_ranap', 'inventaris'],
    'databarang'     => ['farmasi', 'apotek_ralan', 'apotek_ranap', 'inventaris'],
    'kamar_inap'     => ['rawat_inap', 'kasir_rawat_inap'],
    'dokter'         => ['rawat_jalan', 'rawat_inap', 'igd', 'dokter_ralan', 'dokter_ranap', 'dokter_igd'],
    'pegawai'        => ['kepegawaian', 'users', 'presensi'],
    'bangsal'        => ['rawat_inap', 'kasir_rawat_inap'],
    'poliklinik'     => ['rawat_jalan', 'kasir_rawat_jalan', 'master'],
    'sep'            => ['vclaim'],
    'bridging_sep'   => ['vclaim', 'bpjs_emr'],
    'diagnosa_pasien' => ['rawat_jalan', 'rawat_inap', 'satu_sehat'],
    'resep_obat'     => ['rawat_jalan', 'rawat_inap', 'farmasi'],
];

/** Rules per tabel */
const TABLE_RULES = [
    'pasien'      => ['no_rkm_medis_immutable', 'no_hard_delete'],
    'reg_periksa' => ['no_rawat_immutable', 'no_hard_delete'],
    'nota_jual'   => ['no_hard_delete', 'trace_to_laporan_before_modify'],
    'master_obat' => ['no_delete_if_active_relation'],
    'databarang'  => ['no_delete_if_active_relation'],
];

/** Explicit tables used by each plugin (docs-driven) */
const MODULE_TABLES_MAP = [
    'rawat_jalan'       => ['reg_periksa', 'pasien', 'dokter', 'poliklinik'],
    'rawat_inap'        => ['reg_periksa', 'pasien', 'dokter', 'kamar_inap', 'bangsal'],
    'igd'               => ['reg_periksa', 'pasien', 'dokter'],
    'operasi'           => ['reg_periksa', 'pasien', 'booking_operasi'],
    'kasir_rawat_jalan' => ['nota_jual', 'reg_periksa'],
    'kasir_rawat_inap'  => ['nota_jual', 'reg_periksa', 'kamar_inap'],
    'vclaim'            => ['reg_periksa', 'pasien', 'sep', 'bridging_sep'],
    'pcare'             => ['pasien', 'reg_periksa'],
    'bpjs_emr'          => ['reg_periksa', 'pasien', 'bridging_sep'],
    'satu_sehat'        => ['reg_periksa', 'pasien', 'diagnosa_pasien'],
    'farmasi'           => ['master_obat', 'databarang', 'resep_obat'],
    'apotek_ralan'      => ['master_obat', 'databarang', 'resep_obat'],
    'apotek_ranap'      => ['master_obat', 'databarang'],
    'inventaris'        => ['databarang', 'master_obat'],
    'laboratorium'      => ['reg_periksa', 'pasien'],
    'radiologi'         => ['reg_periksa', 'pasien'],
    'laporan'           => ['reg_periksa', 'pasien', 'nota_jual'],
    'pasien'            => ['pasien'],
    'dokter_ralan'      => ['reg_periksa', 'dokter'],
    'dokter_ranap'      => ['reg_periksa', 'dokter'],
    'dokter_igd'        => ['reg_periksa', 'dokter'],
    'kepegawaian'       => ['pegawai'],
    'users'             => ['pegawai'],
    'presensi'          => ['pegawai', 'barcode'],
    'keuangan'          => ['nota_jual'],
    'master'            => ['poliklinik', 'dokter', 'bangsal', 'kamar'],
    'dashboard'         => ['reg_periksa', 'pasien', 'nota_jual'],
];

// ──────────────────────────────────────────────────────────────
// 2. HELPER FUNCTIONS
// ──────────────────────────────────────────────────────────────

const STALENESS_WARNING = 'Jika generated_at > 7 hari, jalankan: php scripts/generate-ai-index.php';
const SCHEMA_VERSION = '1.0';

function meta(string $scope, array $extra = []): array
{
    return [
        '_meta' => array_merge([
            'generated_at'      => date('Y-m-d\TH:i:sP'),
            'generator'         => 'tools/generate-ai-index.php',
            'mlite_version'     => REPO_VERSION,
            'schema_version'    => SCHEMA_VERSION,
            'source_scope'      => $scope,
            'staleness_warning' => STALENESS_WARNING,
        ], $extra),
    ];
}

/**
 * Scan plugin directories.
 * Returns sorted list of plugin names.
 */
function scanPlugins(): array
{
    $dirs = [];
    foreach (new DirectoryIterator(PLUGINS_DIR) as $item) {
        if ($item->isDir() && !$item->isDot()) {
            $dirs[] = $item->getFilename();
        }
    }
    sort($dirs);
    return $dirs;
}

/**
 * Parse SQL file — extract table definitions.
 * Returns array of [ name, pk, fks ].
 * Uses simple regex only, no AST.
 */
function parseSqlTables(string $file): array
{
    $sql = file_get_contents($file);
    if ($sql === false) {
        fwrite(STDERR, "ERROR: cannot read $file\n");
        return [];
    }

    // Split on CREATE TABLE boundaries
    preg_match_all(
        '/CREATE\s+TABLE\s+`([^`]+)`\s*\((.*?)\)\s*ENGINE/si',
        $sql,
        $matches,
        PREG_SET_ORDER
    );

    $tables = [];
    foreach ($matches as $m) {
        $name = $m[1];
        $body = $m[2];

        // Primary key — look for PRIMARY KEY line
        $pk = null;
        if (preg_match('/PRIMARY\s+KEY\s+(?:`([^`]+)`|\(([^)]+)\))/i', $body, $pkm)) {
            // If inline column pk
            if (!empty($pkm[1])) {
                $pk = $pkm[1];
            } else {
                // Composite or backtick list
                $raw = $pkm[2];
                $pk = implode(', ', array_map(fn($c) => trim($c, ' `'), explode(',', $raw)));
            }
        }

        // Foreign keys — capture referenced table name
        $fks = [];
        preg_match_all('/FOREIGN\s+KEY\s+\([^)]+\)\s+REFERENCES\s+`([^`]+)`/i', $body, $fkm);
        foreach ($fkm[1] as $ref) {
            if (!in_array($ref, $fks, true)) {
                $fks[] = $ref;
            }
        }
        sort($fks);

        $tables[$name] = [
            'name' => $name,
            'pk'   => $pk,
            'fks'  => $fks,
        ];
    }

    ksort($tables);
    return $tables;
}

/**
 * Heuristic: which plugins might use this table?
 * Based on table name partial match with plugin names.
 */
function inferPluginUsage(string $table, array $plugins): array
{
    $usage = [];
    $tLower = strtolower($table);
    foreach ($plugins as $plugin) {
        $pLower = strtolower($plugin);
        // Direct name match or contains
        if (str_contains($tLower, $pLower) || str_contains($pLower, $tLower)) {
            $usage[] = $plugin;
        }
    }
    // Always add known explicit bindings
    $explicit = [
        'reg_periksa'       => ['rawat_jalan', 'rawat_inap', 'igd', 'kasir_rawat_jalan', 'kasir_rawat_inap', 'vclaim', 'laporan'],
        'pasien'            => ['pasien', 'rawat_jalan', 'rawat_inap', 'igd', 'vclaim', 'satu_sehat', 'laporan'],
        'nota_jual'         => ['kasir_rawat_jalan', 'kasir_rawat_inap', 'keuangan', 'laporan'],
        'master_obat'       => ['farmasi', 'apotek_ralan', 'apotek_ranap', 'inventaris'],
        'kamar_inap'        => ['rawat_inap', 'kasir_rawat_inap'],
        'databarang'        => ['farmasi', 'apotek_ralan', 'apotek_ranap', 'inventaris'],
        'dokter'            => ['rawat_jalan', 'rawat_inap', 'igd', 'dokter_ralan', 'dokter_ranap', 'dokter_igd'],
        'sep'               => ['vclaim'],
        'bridging_sep'      => ['vclaim', 'bpjs_emr'],
        'diagnosa_pasien'   => ['rawat_jalan', 'rawat_inap', 'satu_sehat'],
        'resep_obat'        => ['rawat_jalan', 'rawat_inap', 'farmasi'],
        'bangsal'           => ['rawat_inap', 'kasir_rawat_inap'],
        'poliklinik'        => ['rawat_jalan', 'kasir_rawat_jalan', 'master'],
        'pegawai'           => ['kepegawaian', 'users', 'presensi'],
    ];
    if (isset($explicit[$table])) {
        foreach ($explicit[$table] as $ep) {
            if (!in_array($ep, $usage, true)) {
                $usage[] = $ep;
            }
        }
    }
    sort($usage);
    return $usage;
}

function impactLevel(string $table): string
{
    return TABLE_IMPACT[$table] ?? 'LOW';
}

function pluginDomain(string $plugin): string
{
    return DOMAIN_MAP[$plugin] ?? 'shared';
}

function pluginDeps(string $plugin): array
{
    return DEPS_MAP[$plugin] ?? [];
}

/**
 * Write JSON with pretty-print. Always overwrites.
 */
function writeJson(string $path, array $data): void
{
    $json = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    if ($json === false) {
        fwrite(STDERR, "ERROR: json_encode failed for $path\n");
        return;
    }
    if (file_put_contents($path, $json . "\n") === false) {
        fwrite(STDERR, "ERROR: cannot write $path\n");
        return;
    }
    $kb = round(strlen($json) / 1024, 1);
    echo "  OK  $path ({$kb} KB)\n";
}

// ──────────────────────────────────────────────────────────────
// 3. GENERATE modules.json
// ──────────────────────────────────────────────────────────────

/** Build invert map: plugin → who uses it (used_by) */
function buildUsedByMap(): array
{
    $usedBy = [];
    foreach (DEPS_MAP as $plugin => $deps) {
        foreach ($deps as $dep) {
            $usedBy[$dep][] = $plugin;
        }
    }
    return $usedBy;
}

/** Detect main controller file for a plugin */
function detectController(string $plugin): ?string
{
    $base = PLUGINS_DIR . '/' . $plugin;
    // Common patterns in this codebase: Admin.php is the main controller
    if (file_exists($base . '/Admin.php')) {
        return 'plugins/' . $plugin . '/Admin.php';
    }
    // Fallback: PascalCase name
    $candidates = [
        str_replace('_', '', ucwords($plugin, '_')) . '.php',
        ucfirst($plugin) . '.php',
    ];
    foreach ($candidates as $c) {
        if (file_exists($base . '/' . $c)) {
            return 'plugins/' . $plugin . '/' . $c;
        }
    }
    return null;
}

function generateModules(array $plugins): array
{
    $count = count($plugins);
    $usedBy = buildUsedByMap();

    // _meta with total inside
    $data = meta('plugins directory scan', [
        'total_modules'      => $count,
        'expected_baseline'  => 53,
    ]);
    if ($count !== 53) {
        $data['_meta']['baseline_note'] = 'Actual count differs from expected 53 — verify plugins directory.';
    }

    $modules = [];
    foreach ($plugins as $plugin) {
        $path       = 'plugins/' . $plugin;
        $controller = detectController($plugin);
        $contextPack = '.ai/context/' . $plugin . '.context.md';
        $hasContext  = file_exists(AI_DIR . '/context/' . $plugin . '.context.md');

        $entry = [
            'path'         => $path,
            'domain'       => pluginDomain($plugin),
            'dependencies' => pluginDeps($plugin),
            'used_by'      => $usedBy[$plugin] ?? [],
            'tables'       => MODULE_TABLES_MAP[$plugin] ?? [],
            'has_readme_ai' => file_exists(PLUGINS_DIR . '/' . $plugin . '/README.ai.md'),
        ];
        if ($controller !== null) {
            $entry['controller'] = $controller;
        }
        if ($hasContext) {
            $entry['context_pack'] = $contextPack;
        }

        $modules[$plugin] = $entry;
    }

    $data['modules'] = $modules;
    return $data;
}

// ──────────────────────────────────────────────────────────────
// 4. GENERATE tables.json + tables-critical.json
// ──────────────────────────────────────────────────────────────

/** Convert raw FK array (table names) to object { col: "table.col" } when FK col is known.
 *  Since SQL parser extracts only referenced table names (not column names),
 *  we output { "ref_table": "ref_table.pk" } as best-effort. */
function buildFkObject(array $fkTables): array
{
    $obj = [];
    // Map referenced table → its likely PK column name (docs-driven)
    static $pkMap = [
        'pasien'      => 'no_rkm_medis',
        'reg_periksa' => 'no_rawat',
        'dokter'      => 'kd_dokter',
        'master_obat' => 'kode_brng',
        'databarang'  => 'kode_brng',
        'kamar'       => 'kd_kamar',
        'bangsal'     => 'kd_bangsal',
        'poliklinik'  => 'kd_poli',
        'pegawai'     => 'nik',
        'nota_jual'   => 'nota_jual',
    ];
    foreach ($fkTables as $ref) {
        $pk = $pkMap[$ref] ?? 'id';
        $obj[$ref] = $ref . '.' . $pk;
    }
    return $obj;
}

function generateTables(array $rawTables, array $plugins): array
{
    $count = count($rawTables);
    $data = meta('mlite_db.sql regex parse', [
        'sql_source'        => 'mlite_db.sql',
        'total_tables'      => $count,
        'expected_baseline' => 231,
    ]);
    if ($count !== 231) {
        $data['_meta']['baseline_note'] = 'Actual count differs from expected 231 — verify SQL file.';
    }

    $tables = [];
    foreach ($rawTables as $name => $t) {
        $entry = [
            'primary_key'   => $t['pk'],
            'foreign_keys'  => buildFkObject($t['fks']),
            'used_in_plugins' => TABLE_PLUGIN_MAP[$name] ?? inferPluginUsage($name, $plugins),
            'impact_level'  => impactLevel($name),
        ];
        if (isset(TABLE_RULES[$name])) {
            $entry['rules'] = TABLE_RULES[$name];
        }
        $tables[$name] = $entry;
    }

    $data['tables'] = $tables;
    return $data;
}

function generateCriticalTables(array $rawTables, array $plugins): array
{
    $critSet = array_flip(CRITICAL_TABLES);
    $filtered = [];
    foreach ($rawTables as $name => $t) {
        $impact = impactLevel($name);
        if (isset($critSet[$name]) || in_array($impact, ['CRITICAL', 'HIGH'], true)) {
            $entry = [
                'primary_key'    => $t['pk'],
                'impact_level'   => $impact,
                'foreign_keys'   => buildFkObject($t['fks']),
                'used_in_plugins' => TABLE_PLUGIN_MAP[$name] ?? inferPluginUsage($name, $plugins),
            ];
            if (isset(TABLE_RULES[$name])) {
                $entry['rules'] = TABLE_RULES[$name];
            }
            $filtered[$name] = $entry;
        }
    }

    $inFile = count($filtered);
    $data = meta('tables HIGH/CRITICAL subset', [
        'sql_source'        => 'mlite_db.sql',
        'total_tables_full' => count($rawTables),
        'tables_in_this_file' => $inFile,
        'filter'            => 'impact_level IN (CRITICAL, HIGH)',
        'note'              => 'Subset aman untuk #file rutin. Untuk tabel lengkap gunakan tables.json (hanya jika diperlukan).',
        'schema_version'    => SCHEMA_VERSION,
    ]);

    $data['tables'] = $filtered;
    return $data;
}

// ──────────────────────────────────────────────────────────────
// 5. GENERATE impact-map.json
// ──────────────────────────────────────────────────────────────

function generateImpactMap(): array
{
    // Flat keyed object per roadmap schema.
    // Fields: affects (array), risk (string), plus extra enrichment.
    $map = [
        'pasien' => [
            'risk'           => 'CRITICAL',
            'affects'        => ['pasien', 'rawat_jalan', 'rawat_inap', 'igd', 'kasir_rawat_jalan', 'kasir_rawat_inap', 'vclaim', 'pcare', 'bpjs_emr', 'satu_sehat', 'laporan', 'wagateway'],
            'key_relations'  => ['no_rkm_medis → reg_periksa', 'no_rkm_medis → nota_jual (via kunjungan)'],
            'business_impact' => 'Identitas pasien dipakai >20 tabel. Kerusakan key ini merusak seluruh rekam medis.',
            'change_rule'    => 'IMMUTABLE. Tidak boleh diubah tanpa ADR.',
        ],
        'reg_periksa' => [
            'risk'           => 'CRITICAL',
            'affects'        => ['rawat_jalan', 'rawat_inap', 'igd', 'operasi', 'kasir_rawat_jalan', 'kasir_rawat_inap', 'vclaim', 'bpjs_emr', 'satu_sehat', 'laporan', 'laboratorium', 'radiologi', 'farmasi'],
            'key_relations'  => ['no_rawat PK → FK di >30 tabel', 'no_rkm_medis → pasien'],
            'business_impact' => 'Rekam medis seluruh kunjungan. Hapus atau ubah key ini merusak laporan, billing, klaim BPJS.',
            'change_rule'    => 'IMMUTABLE. Soft delete only (status=0).',
        ],
        'nota_jual' => [
            'risk'           => 'CRITICAL',
            'affects'        => ['kasir_rawat_jalan', 'kasir_rawat_inap', 'keuangan', 'laporan', 'vclaim'],
            'key_relations'  => ['nota_jual → detail_nota_jual', 'relasi ke reg_periksa via kunjungan'],
            'business_impact' => 'Rekap seluruh tagihan. Perubahan tanpa trace akan merusak laporan kasir dan rekonsiliasi BPJS.',
            'change_rule'    => 'Trace ke laporan kasir dan rekon BPJS sebelum modifikasi. Wajib ADR.',
        ],
        'master_obat' => [
            'risk'           => 'HIGH',
            'affects'        => ['farmasi', 'apotek_ralan', 'apotek_ranap', 'inventaris', 'kasir_rawat_jalan', 'kasir_rawat_inap'],
            'key_relations'  => ['kode_brng PK → FK di tabel resep, transaksi farmasi, inventaris'],
            'business_impact' => 'Master referensi obat seluruh sistem farmasi. Kerusakan FK merusak transaksi obat.',
            'change_rule'    => 'Jangan hapus jika ada relasi aktif. Gunakan status nonaktif.',
        ],
        'kamar_inap' => [
            'risk'           => 'HIGH',
            'affects'        => ['rawat_inap', 'kasir_rawat_inap', 'laporan'],
            'key_relations'  => ['no_rawat → reg_periksa', 'kd_kamar → kamar'],
            'business_impact' => 'Data kamar selama rawat inap. Konsisten dengan billing ranap dan laporan BOR.',
            'change_rule'    => 'Sinkronkan perubahan dengan modul kasir_rawat_inap dan laporan.',
        ],
    ];

    $data = meta('manual map from Fase 1 docs + SQL');
    $data['description'] = 'Impact map per tabel kritis. Dipakai AI untuk menilai dampak perubahan sebelum coding.';
    // Merge flat: each table at root level (not nested under "tables")
    foreach ($map as $table => $entry) {
        $data[$table] = $entry;
    }
    return $data;
}

// ──────────────────────────────────────────────────────────────
// 6. MAIN
// ──────────────────────────────────────────────────────────────

echo "\nmLite AI Index Generator — Fase 2\n";
echo str_repeat('─', 50) . "\n";

// Validate inputs
if (!is_dir(PLUGINS_DIR)) {
    fwrite(STDERR, "ERROR: plugins/ not found. Run from repo root.\n");
    exit(1);
}
if (!file_exists(SQL_FILE)) {
    fwrite(STDERR, "ERROR: mlite_db.sql not found.\n");
    exit(1);
}
if (!is_dir(OUTPUT_DIR)) {
    mkdir(OUTPUT_DIR, 0755, true);
}

echo "\n[1] Scanning plugins...\n";
$plugins = scanPlugins();
echo "    Found: " . count($plugins) . " plugins (expected baseline: 53)\n";

echo "\n[2] Parsing SQL schema...\n";
$rawTables = parseSqlTables(SQL_FILE);
echo "    Found: " . count($rawTables) . " tables (expected baseline: 231)\n";

echo "\n[3] Generating index files...\n";

writeJson(OUTPUT_DIR . '/modules.json',        generateModules($plugins));
writeJson(OUTPUT_DIR . '/tables.json',         generateTables($rawTables, $plugins));
writeJson(OUTPUT_DIR . '/tables-critical.json', generateCriticalTables($rawTables, $plugins));
writeJson(OUTPUT_DIR . '/impact-map.json',     generateImpactMap());

echo "\n" . str_repeat('─', 50) . "\n";
echo "Done. Output: .ai/index/\n\n";
