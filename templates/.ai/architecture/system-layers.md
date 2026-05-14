# System Layers - mLite

## Entry Points
- `index.php` (site/front-end)
- `admin/index.php` (admin panel)

## Routing
`/admin/nama_plugin/method` -> `systems/lib/Router.php` -> `plugins/nama_plugin/Admin.php`

## Plugin Structure
- `plugins/nama_plugin/Admin.php`
- `plugins/nama_plugin/view/`
- `plugins/nama_plugin/README.ai.md`

## Database Access
Gunakan abstraction layer framework (`$this->db`), hindari raw PDO di controller plugin.
