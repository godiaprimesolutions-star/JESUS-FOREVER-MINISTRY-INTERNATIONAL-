
PRAGMA foreign_keys = ON;

-- 1. MINISTRY DEPARTMENTS
CREATE TABLE IF NOT EXISTS departments (
    id TEXT PRIMARY KEY,
    branch_id TEXT,
    department_name TEXT NOT NULL,
    description TEXT,
    leader_user_id TEXT,
    status TEXT NOT NULL DEFAULT 'active'
      CHECK(status IN ('active','inactive')),
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(branch_id) REFERENCES branches(id),
    FOREIGN KEY(leader_user_id) REFERENCES users(id)
);

-- 2. DEPARTMENT MEMBERS
CREATE TABLE IF NOT EXISTS department_members (
    id TEXT PRIMARY KEY,
    department_id TEXT NOT NULL,
    member_id TEXT NOT NULL,
    assigned_at TEXT DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(department_id, member_id),
    FOREIGN KEY(department_id) REFERENCES departments(id),
    FOREIGN KEY(member_id) REFERENCES members(id)
);

-- 3. CHURCH ATTENDANCE
CREATE TABLE IF NOT EXISTS attendance (
    id TEXT PRIMARY KEY,
    member_id TEXT NOT NULL,
    branch_id TEXT,
    service_name TEXT NOT NULL,
    service_date TEXT NOT NULL,
    attendance_status TEXT NOT NULL DEFAULT 'present'
      CHECK(attendance_status IN ('present','absent','excused')),
    recorded_by TEXT,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(member_id) REFERENCES members(id),
    FOREIGN KEY(branch_id) REFERENCES branches(id),
    FOREIGN KEY(recorded_by) REFERENCES users(id)
);

-- 4. CHURCH SMALL GROUPS
CREATE TABLE IF NOT EXISTS small_groups (
    id TEXT PRIMARY KEY,
    branch_id TEXT,
    group_name TEXT NOT NULL,
    meeting_location TEXT,
    meeting_day TEXT,
    leader_user_id TEXT,
    status TEXT NOT NULL DEFAULT 'active',
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(branch_id) REFERENCES branches(id),
    FOREIGN KEY(leader_user_id) REFERENCES users(id)
);

-- 5. SMALL GROUP MEMBERS
CREATE TABLE IF NOT EXISTS small_group_members (
    id TEXT PRIMARY KEY,
    group_id TEXT NOT NULL,
    member_id TEXT NOT NULL,
    joined_at TEXT DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(group_id, member_id),
    FOREIGN KEY(group_id) REFERENCES small_groups(id),
    FOREIGN KEY(member_id) REFERENCES members(id)
);

-- 6. EVENT REGISTRATIONS
CREATE TABLE IF NOT EXISTS event_registrations (
    id TEXT PRIMARY KEY,
    event_id TEXT NOT NULL,
    member_id TEXT NOT NULL,
    registration_status TEXT NOT NULL DEFAULT 'registered'
      CHECK(registration_status IN (
        'registered','attended','cancelled'
      )),
    registered_at TEXT DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(event_id, member_id),
    FOREIGN KEY(event_id) REFERENCES events(id),
    FOREIGN KEY(member_id) REFERENCES members(id)
);

-- 7. MEMBER NOTIFICATIONS
CREATE TABLE IF NOT EXISTS notifications (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    notification_type TEXT DEFAULT 'general',
    is_read INTEGER NOT NULL DEFAULT 0
      CHECK(is_read IN (0,1)),
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(user_id) REFERENCES users(id)
);

-- 8. INDEXES
CREATE INDEX IF NOT EXISTS idx_attendance_member
ON attendance(member_id);

CREATE INDEX IF NOT EXISTS idx_attendance_date
ON attendance(service_date);

CREATE INDEX IF NOT EXISTS idx_departments_branch
ON departments(branch_id);

CREATE INDEX IF NOT EXISTS idx_small_groups_branch
ON small_groups(branch_id);

CREATE INDEX IF NOT EXISTS idx_event_registrations_event
ON event_registrations(event_id);

CREATE INDEX IF NOT EXISTS idx_notifications_user
ON notifications(user_id, is_read);
