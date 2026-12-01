
PRAGMA foreign_keys = ON;

-- 1. CHURCH BRANCHES
CREATE TABLE IF NOT EXISTS branches (
    id TEXT PRIMARY KEY,
    branch_name TEXT NOT NULL,
    branch_code TEXT UNIQUE,
    country TEXT NOT NULL DEFAULT 'Kenya',
    county TEXT,
    sub_county TEXT,
    town TEXT,
    address TEXT,
    phone TEXT,
    email TEXT,
    branch_type TEXT NOT NULL DEFAULT 'local',
    status TEXT NOT NULL DEFAULT 'active'
      CHECK(status IN ('active','inactive','pending')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. MEMBERS
CREATE TABLE IF NOT EXISTS members (
    id TEXT PRIMARY KEY,
    member_number TEXT UNIQUE,
    full_name TEXT NOT NULL,
    phone TEXT UNIQUE,
    email TEXT,
    gender TEXT,
    date_of_birth TEXT,
    branch_id TEXT,
    membership_status TEXT NOT NULL DEFAULT 'pending'
      CHECK(membership_status IN ('pending','active','inactive')),
    joined_at TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(branch_id) REFERENCES branches(id)
);

-- 3. USERS AND ACCESS ROLES
CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    member_id TEXT,
    full_name TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'member'
      CHECK(role IN (
        'super_admin',
        'apostle',
        'bishop',
        'pastor',
        'branch_admin',
        'finance_admin',
        'welfare_admin',
        'member'
      )),
    status TEXT NOT NULL DEFAULT 'pending'
      CHECK(status IN ('pending','active','suspended')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(member_id) REFERENCES members(id)
);

-- 4. MINISTRY LEADERSHIP
CREATE TABLE IF NOT EXISTS leadership (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    branch_id TEXT,
    position TEXT NOT NULL,
    appointed_at TEXT DEFAULT CURRENT_TIMESTAMP,
    status TEXT NOT NULL DEFAULT 'active',
    FOREIGN KEY(user_id) REFERENCES users(id),
    FOREIGN KEY(branch_id) REFERENCES branches(id)
);

-- 5. SERMONS
CREATE TABLE IF NOT EXISTS sermons (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    preacher TEXT NOT NULL,
    scripture_reference TEXT,
    description TEXT,
    audio_url TEXT,
    video_url TEXT,
    branch_id TEXT,
    published INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(branch_id) REFERENCES branches(id)
);

-- 6. BIBLE STUDIES
CREATE TABLE IF NOT EXISTS bible_studies (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    bible_book TEXT,
    scripture_reference TEXT,
    lesson_content TEXT,
    author_id TEXT,
    published INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(author_id) REFERENCES users(id)
);

-- 7. PRAYER REQUESTS
CREATE TABLE IF NOT EXISTS prayer_requests (
    id TEXT PRIMARY KEY,
    member_id TEXT,
    branch_id TEXT,
    request_title TEXT NOT NULL,
    request_details TEXT NOT NULL,
    visibility TEXT NOT NULL DEFAULT 'private'
      CHECK(visibility IN ('private','pastoral','public')),
    status TEXT NOT NULL DEFAULT 'pending'
      CHECK(status IN ('pending','praying','answered','closed')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(member_id) REFERENCES members(id),
    FOREIGN KEY(branch_id) REFERENCES branches(id)
);

-- 8. CHURCH EVENTS
CREATE TABLE IF NOT EXISTS events (
    id TEXT PRIMARY KEY,
    branch_id TEXT,
    title TEXT NOT NULL,
    description TEXT,
    venue TEXT,
    start_datetime TEXT NOT NULL,
    end_datetime TEXT,
    created_by TEXT,
    status TEXT NOT NULL DEFAULT 'published'
      CHECK(status IN ('draft','published','cancelled')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(branch_id) REFERENCES branches(id),
    FOREIGN KEY(created_by) REFERENCES users(id)
);

-- 9. GIVING AND CONTRIBUTIONS
CREATE TABLE IF NOT EXISTS contributions (
    id TEXT PRIMARY KEY,
    member_id TEXT,
    branch_id TEXT,
    contribution_type TEXT NOT NULL,
    amount_minor INTEGER NOT NULL CHECK(amount_minor > 0),
    currency TEXT NOT NULL DEFAULT 'KES',
    payment_method TEXT,
    transaction_reference TEXT UNIQUE,
    payment_status TEXT NOT NULL DEFAULT 'pending'
      CHECK(payment_status IN ('pending','confirmed','failed','reversed')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(member_id) REFERENCES members(id),
    FOREIGN KEY(branch_id) REFERENCES branches(id)
);

-- 10. WELFARE CASES
CREATE TABLE IF NOT EXISTS welfare_cases (
    id TEXT PRIMARY KEY,
    member_id TEXT,
    branch_id TEXT,
    case_type TEXT NOT NULL,
    description TEXT NOT NULL,
    assistance_required TEXT,
    status TEXT NOT NULL DEFAULT 'open'
      CHECK(status IN ('open','reviewing','approved','completed','rejected')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(member_id) REFERENCES members(id),
    FOREIGN KEY(branch_id) REFERENCES branches(id)
);

-- 11. ANNOUNCEMENTS
CREATE TABLE IF NOT EXISTS announcements (
    id TEXT PRIMARY KEY,
    branch_id TEXT,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    published INTEGER NOT NULL DEFAULT 0,
    created_by TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(branch_id) REFERENCES branches(id),
    FOREIGN KEY(created_by) REFERENCES users(id)
);

-- 12. AUDIT LOGS
CREATE TABLE IF NOT EXISTS audit_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT,
    action TEXT NOT NULL,
    entity_type TEXT,
    entity_id TEXT,
    details TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(user_id) REFERENCES users(id)
);

-- PERFORMANCE INDEXES
CREATE INDEX IF NOT EXISTS idx_members_branch
ON members(branch_id);

CREATE INDEX IF NOT EXISTS idx_users_role
ON users(role);

CREATE INDEX IF NOT EXISTS idx_leadership_branch
ON leadership(branch_id);

CREATE INDEX IF NOT EXISTS idx_sermons_published
ON sermons(published);

CREATE INDEX IF NOT EXISTS idx_prayers_status
ON prayer_requests(status);

CREATE INDEX IF NOT EXISTS idx_events_start
ON events(start_datetime);

CREATE INDEX IF NOT EXISTS idx_contributions_status
ON contributions(payment_status);

CREATE INDEX IF NOT EXISTS idx_welfare_status
ON welfare_cases(status);

CREATE INDEX IF NOT EXISTS idx_announcements_published
ON announcements(published);
