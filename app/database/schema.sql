-- SummitMedia Asset Management Schema (SQLite)

CREATE TABLE IF NOT EXISTS projects (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    name        TEXT NOT NULL,
    client      TEXT DEFAULT '',
    status      TEXT DEFAULT 'active' CHECK(status IN ('active','completed','on_hold')),
    deadline    TEXT,
    created_at  TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS assets (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    title         TEXT NOT NULL,
    asset_type    TEXT NOT NULL CHECK(asset_type IN ('video','image','audio','document','graphic')),
    file_path     TEXT NOT NULL,
    description   TEXT DEFAULT '',
    project       TEXT DEFAULT '',
    file_size_mb  REAL DEFAULT 0,
    status        TEXT DEFAULT 'active' CHECK(status IN ('active','archived','review')),
    created_at    TEXT DEFAULT (datetime('now')),
    updated_at    TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_assets_type ON assets(asset_type);
CREATE INDEX IF NOT EXISTS idx_assets_project ON assets(project);
