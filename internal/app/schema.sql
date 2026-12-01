PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    name TEXT NOT NULL,
    handle TEXT UNIQUE NOT NULL,
    city TEXT NOT NULL,
    avatar TEXT NOT NULL,
    bio TEXT NOT NULL DEFAULT '',
    age INTEGER NOT NULL CHECK (age BETWEEN 13 AND 120),
    visibility TEXT NOT NULL DEFAULT 'friends' CHECK (visibility IN ('private', 'friends', 'public')),
    language TEXT NOT NULL DEFAULT 'ru',
    interests TEXT NOT NULL DEFAULT '[]',
    notifications_enabled INTEGER NOT NULL DEFAULT 1,
    demo INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS sessions (
    token TEXT PRIMARY KEY,
    user_id TEXT REFERENCES users(id) ON DELETE CASCADE,
    csrf TEXT NOT NULL,
    expires INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS places (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    city TEXT NOT NULL,
    lat REAL NOT NULL,
    lng REAL NOT NULL,
    address TEXT NOT NULL,
    description TEXT NOT NULL,
    price INTEGER NOT NULL,
    tags TEXT NOT NULL,
    photo TEXT NOT NULL,
    hours TEXT NOT NULL DEFAULT '',
    website TEXT NOT NULL DEFAULT '',
    demo INTEGER NOT NULL DEFAULT 1
);

CREATE INDEX IF NOT EXISTS places_geo ON places (city, lat, lng);

CREATE TABLE IF NOT EXISTS follows (
    user_id TEXT REFERENCES users(id) ON DELETE CASCADE,
    target_id TEXT REFERENCES users(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, target_id),
    CHECK (user_id <> target_id)
);

CREATE TABLE IF NOT EXISTS saves (
    user_id TEXT REFERENCES users(id) ON DELETE CASCADE,
    place_id TEXT REFERENCES places(id),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, place_id)
);

CREATE TABLE IF NOT EXISTS visits (
    user_id TEXT REFERENCES users(id) ON DELETE CASCADE,
    place_id TEXT REFERENCES places(id),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, place_id)
);

CREATE TABLE IF NOT EXISTS collections (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    cover TEXT NOT NULL DEFAULT '',
    visibility TEXT NOT NULL DEFAULT 'private' CHECK (visibility IN ('private', 'friends', 'public')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS collection_places (
    collection_id TEXT REFERENCES collections(id) ON DELETE CASCADE,
    place_id TEXT REFERENCES places(id),
    PRIMARY KEY (collection_id, place_id)
);

CREATE TABLE IF NOT EXISTS top_spots (
    user_id TEXT REFERENCES users(id) ON DELETE CASCADE,
    position INTEGER NOT NULL CHECK (position BETWEEN 0 AND 2),
    place_id TEXT REFERENCES places(id),
    PRIMARY KEY (user_id, position),
    UNIQUE (user_id, place_id)
);

CREATE TABLE IF NOT EXISTS recommendations (
    id TEXT PRIMARY KEY,
    sender_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    place_id TEXT NOT NULL REFERENCES places(id),
    note TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS notifications (
    id TEXT PRIMARY KEY,
    recommendation_id TEXT NOT NULL REFERENCES recommendations(id) ON DELETE CASCADE,
    recipient_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    is_read INTEGER NOT NULL DEFAULT 0,
    dismissed INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (recommendation_id, recipient_id)
);

CREATE INDEX IF NOT EXISTS notifications_recipient ON notifications (recipient_id, created_at);

CREATE TABLE IF NOT EXISTS posts (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    place_id TEXT NOT NULL REFERENCES places(id),
    text TEXT NOT NULL,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    photos TEXT NOT NULL DEFAULT '[]',
    visibility TEXT NOT NULL DEFAULT 'friends' CHECK (visibility IN ('private', 'friends', 'public')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS likes (
    post_id TEXT REFERENCES posts(id) ON DELETE CASCADE,
    user_id TEXT REFERENCES users(id) ON DELETE CASCADE,
    PRIMARY KEY (post_id, user_id)
);

CREATE TABLE IF NOT EXISTS comments (
    id TEXT PRIMARY KEY,
    post_id TEXT NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    text TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS import_jobs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    source TEXT NOT NULL,
    candidates TEXT NOT NULL DEFAULT '[]',
    status TEXT NOT NULL,
    error TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS media (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    mime TEXT NOT NULL,
    bytes BLOB NOT NULL,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS schema_migrations (
    version INTEGER PRIMARY KEY,
    applied_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT OR IGNORE INTO schema_migrations (version) VALUES (1);

CREATE TABLE IF NOT EXISTS app_meta (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS recommendation_outbox (
    place_id TEXT PRIMARY KEY REFERENCES places(id) ON DELETE CASCADE,
    payload TEXT NOT NULL,
    revision TEXT NOT NULL
);
INSERT OR IGNORE INTO schema_migrations (version) VALUES (4);

CREATE TABLE IF NOT EXISTS community_places (
    place_id TEXT PRIMARY KEY REFERENCES places(id) ON DELETE CASCADE,
    owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    visibility TEXT NOT NULL CHECK (visibility IN ('public', 'friends', 'private')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS community_places_owner ON community_places (owner_id);
INSERT OR IGNORE INTO schema_migrations (version) VALUES (5);

CREATE TABLE IF NOT EXISTS community_publications (
    post_id TEXT PRIMARY KEY REFERENCES posts(id) ON DELETE CASCADE,
    kind TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS saves_place ON saves (place_id, user_id);
CREATE INDEX IF NOT EXISTS visits_place ON visits (place_id, user_id);
CREATE INDEX IF NOT EXISTS top_spots_place ON top_spots (place_id, user_id);
CREATE INDEX IF NOT EXISTS posts_place_created ON posts (place_id, created_at DESC, id DESC);
CREATE INDEX IF NOT EXISTS collection_places_place ON collection_places (place_id, collection_id);
INSERT OR IGNORE INTO schema_migrations (version) VALUES (6);

CREATE TABLE IF NOT EXISTS semantic_embedding_cache (
    cache_key TEXT PRIMARY KEY,
    model TEXT NOT NULL,
    vector_json TEXT NOT NULL,
    created_at INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS semantic_embedding_cache_created ON semantic_embedding_cache (created_at);
INSERT OR IGNORE INTO schema_migrations (version) VALUES (7);

CREATE TABLE IF NOT EXISTS semantic_rerank_cache (
    cache_key TEXT PRIMARY KEY,
    model TEXT NOT NULL,
    score REAL NOT NULL,
    created_at INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS semantic_rerank_cache_created ON semantic_rerank_cache (created_at);
INSERT OR IGNORE INTO schema_migrations (version) VALUES (8);

CREATE TABLE IF NOT EXISTS curated_places (
    place_id TEXT PRIMARY KEY REFERENCES places(id) ON DELETE CASCADE
);
INSERT OR IGNORE INTO schema_migrations (version) VALUES (9);
