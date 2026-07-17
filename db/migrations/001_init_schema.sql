CREATE DATABASE IF NOT EXISTS campus_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campus_system;

CREATE TABLE IF NOT EXISTS students (
  id BIGINT NOT NULL PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  campus VARCHAR(64) NOT NULL,
  college VARCHAR(128) NOT NULL,
  class_name VARCHAR(128) NOT NULL,
  phone VARCHAR(32) NOT NULL,
  id_card VARCHAR(64) NOT NULL DEFAULT '',
  status VARCHAR(32) NOT NULL DEFAULT 'pending',
  reason TEXT NULL,
  created_at BIGINT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE UNIQUE INDEX ux_students_phone ON students(phone);
CREATE UNIQUE INDEX ux_students_student_id ON students(student_id);
CREATE INDEX ix_students_status_created ON students(status, created_at);

CREATE TABLE IF NOT EXISTS orgs (
  id BIGINT NOT NULL PRIMARY KEY,
  org_name VARCHAR(200) NOT NULL,
  department VARCHAR(200) NOT NULL DEFAULT '',
  contact_name VARCHAR(120) NOT NULL,
  contact_phone VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'pending',
  reason TEXT NULL,
  created_at BIGINT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE UNIQUE INDEX ux_orgs_contact_phone ON orgs(contact_phone);
CREATE INDEX ix_orgs_status_created ON orgs(status, created_at);

CREATE TABLE IF NOT EXISTS activities (
  id BIGINT NOT NULL PRIMARY KEY,
  org_id BIGINT NOT NULL,
  org_name VARCHAR(200) NOT NULL,
  title VARCHAR(255) NOT NULL,
  category VARCHAR(64) NOT NULL DEFAULT '',
  campus VARCHAR(64) NOT NULL DEFAULT '',
  description TEXT NULL,
  notice TEXT NULL,
  address VARCHAR(255) NOT NULL DEFAULT '',
  status VARCHAR(32) NOT NULL DEFAULT 'draft',
  sign_count INT NOT NULL DEFAULT 0,
  max_count INT NOT NULL DEFAULT 0,
  volunteer_hours DECIMAL(8,2) NOT NULL DEFAULT 0,
  is_promotion TINYINT(1) NOT NULL DEFAULT 0,
  transfer_enabled TINYINT(1) NOT NULL DEFAULT 0,
  transfer_cutoff_hours_before_start INT NOT NULL DEFAULT 0,
  start_time VARCHAR(40) NOT NULL DEFAULT '',
  end_time VARCHAR(40) NOT NULL DEFAULT '',
  sign_start_time VARCHAR(40) NOT NULL DEFAULT '',
  sign_end_time VARCHAR(40) NOT NULL DEFAULT '',
  checkin_start_time VARCHAR(40) NOT NULL DEFAULT '',
  checkin_end_time VARCHAR(40) NOT NULL DEFAULT '',
  cover_image VARCHAR(500) NOT NULL DEFAULT '',
  gallery_images JSON NULL,
  checkin_allow_manual TINYINT(1) NOT NULL DEFAULT 1,
  checkin_allow_qr TINYINT(1) NOT NULL DEFAULT 1,
  checkin_qr_payload VARCHAR(512) NOT NULL DEFAULT '',
  checkin_geofence_enabled TINYINT(1) NOT NULL DEFAULT 0,
  checkin_geofence_lat DOUBLE NULL,
  checkin_geofence_lng DOUBLE NULL,
  checkin_geofence_radius_m INT NULL,
  checkin_geofence_address VARCHAR(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX ix_activities_status_sign_time ON activities(status, sign_start_time, sign_end_time);
CREATE INDEX ix_activities_start_end ON activities(start_time, end_time);
CREATE INDEX ix_activities_category_campus_org ON activities(category, campus, org_id);

CREATE TABLE IF NOT EXISTS sessions (
  token VARCHAR(255) NOT NULL PRIMARY KEY,
  role VARCHAR(32) NOT NULL,
  user_id BIGINT NOT NULL,
  created_at BIGINT NOT NULL,
  expires_at BIGINT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX ix_sessions_expires ON sessions(expires_at);
CREATE INDEX ix_sessions_role_user ON sessions(role, user_id);

CREATE TABLE IF NOT EXISTS signups (
  id BIGINT NOT NULL PRIMARY KEY,
  role VARCHAR(32) NOT NULL,
  user_id BIGINT NOT NULL,
  activity_id BIGINT NOT NULL,
  created_at BIGINT NOT NULL,
  checked_in TINYINT(1) NOT NULL DEFAULT 0,
  status VARCHAR(32) NOT NULL DEFAULT 'signed',
  checkin_at BIGINT NULL,
  checkin_method VARCHAR(32) NULL,
  hour_recognition VARCHAR(32) NULL,
  checkin_lat DOUBLE NULL,
  checkin_lng DOUBLE NULL,
  checkin_location_accuracy_m DOUBLE NULL,
  checkin_geofence_ok TINYINT(1) NULL,
  transferred_from_user_id BIGINT NULL,
  transferred_at BIGINT NULL,
  CONSTRAINT fk_signups_activity FOREIGN KEY (activity_id) REFERENCES activities(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE UNIQUE INDEX ux_signups_owner_activity ON signups(role, user_id, activity_id);
CREATE INDEX ix_signups_activity_status ON signups(activity_id, status);
CREATE INDEX ix_signups_user_created ON signups(role, user_id, created_at);

CREATE TABLE IF NOT EXISTS favorites (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  role VARCHAR(32) NOT NULL,
  user_id BIGINT NOT NULL,
  activity_id BIGINT NOT NULL,
  created_at BIGINT NOT NULL,
  CONSTRAINT fk_favorites_activity FOREIGN KEY (activity_id) REFERENCES activities(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE UNIQUE INDEX ux_favorites_owner_activity ON favorites(role, user_id, activity_id);

CREATE TABLE IF NOT EXISTS messages (
  id BIGINT NOT NULL PRIMARY KEY,
  role VARCHAR(32) NOT NULL,
  user_id BIGINT NOT NULL,
  title VARCHAR(255) NOT NULL,
  content TEXT NOT NULL,
  read_flag TINYINT(1) NOT NULL DEFAULT 0,
  created_at BIGINT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX ix_messages_owner_read_time ON messages(role, user_id, read_flag, created_at);

CREATE TABLE IF NOT EXISTS org_admins (
  id BIGINT NOT NULL PRIMARY KEY,
  org_id BIGINT NOT NULL,
  user_id BIGINT NOT NULL,
  name VARCHAR(120) NOT NULL,
  phone VARCHAR(32) NOT NULL DEFAULT '',
  role VARCHAR(32) NOT NULL,
  created_at BIGINT NOT NULL,
  CONSTRAINT fk_org_admins_org FOREIGN KEY (org_id) REFERENCES orgs(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE UNIQUE INDEX ux_org_admins_org_user ON org_admins(org_id, user_id);
CREATE INDEX ix_org_admins_org_role ON org_admins(org_id, role);

CREATE TABLE IF NOT EXISTS org_join_applications (
  id BIGINT NOT NULL PRIMARY KEY,
  org_id BIGINT NOT NULL,
  student_id BIGINT NOT NULL,
  reason TEXT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'pending',
  remark TEXT NULL,
  created_at BIGINT NOT NULL,
  reviewed_at BIGINT NULL,
  CONSTRAINT fk_org_join_org FOREIGN KEY (org_id) REFERENCES orgs(id) ON DELETE CASCADE,
  CONSTRAINT fk_org_join_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE UNIQUE INDEX ux_org_join_unique ON org_join_applications(org_id, student_id);
CREATE INDEX ix_org_join_org_status_created ON org_join_applications(org_id, status, created_at);

CREATE TABLE IF NOT EXISTS hour_disputes (
  id BIGINT NOT NULL PRIMARY KEY,
  student_id BIGINT NOT NULL,
  record_id BIGINT NOT NULL,
  reason TEXT NOT NULL,
  evidence JSON NULL,
  evidence_list JSON NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'pending',
  reply TEXT NULL,
  reviewer_role VARCHAR(32) NULL,
  reviewed_at BIGINT NULL,
  created_at BIGINT NOT NULL,
  CONSTRAINT fk_hour_disputes_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
  CONSTRAINT fk_hour_disputes_signup FOREIGN KEY (record_id) REFERENCES signups(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX ix_hour_disputes_student_status ON hour_disputes(student_id, status, created_at);
CREATE INDEX ix_hour_disputes_status_created ON hour_disputes(status, created_at);

CREATE TABLE IF NOT EXISTS platform_pages (
  id TINYINT NOT NULL PRIMARY KEY,
  apply_progress_html MEDIUMTEXT NULL,
  rights_html MEDIUMTEXT NULL,
  service_points_html MEDIUMTEXT NULL,
  faq_html MEDIUMTEXT NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS activity_discussions (
  id BIGINT NOT NULL PRIMARY KEY,
  activity_id BIGINT NOT NULL,
  user_id BIGINT NOT NULL,
  org_id BIGINT NOT NULL DEFAULT 0,
  is_org_reply TINYINT(1) NOT NULL DEFAULT 0,
  content TEXT NOT NULL,
  rating INT NULL,
  created_at BIGINT NOT NULL,
  CONSTRAINT fk_discussion_activity FOREIGN KEY (activity_id) REFERENCES activities(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX ix_discussion_activity_time ON activity_discussions(activity_id, created_at);

CREATE TABLE IF NOT EXISTS signup_transfer_requests (
  id BIGINT NOT NULL PRIMARY KEY,
  activity_id BIGINT NOT NULL,
  signup_id BIGINT NOT NULL,
  from_user_id BIGINT NOT NULL,
  to_user_id BIGINT NULL,
  to_phone VARCHAR(32) NULL,
  to_student_id VARCHAR(64) NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'pending',
  reject_reason TEXT NULL,
  created_at BIGINT NOT NULL,
  reviewed_at BIGINT NULL,
  CONSTRAINT fk_transfer_activity FOREIGN KEY (activity_id) REFERENCES activities(id) ON DELETE CASCADE,
  CONSTRAINT fk_transfer_signup FOREIGN KEY (signup_id) REFERENCES signups(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX ix_transfer_activity_status ON signup_transfer_requests(activity_id, status, created_at);
CREATE INDEX ix_transfer_from_user_status ON signup_transfer_requests(from_user_id, status, created_at);

CREATE TABLE IF NOT EXISTS highlights (
  id BIGINT NOT NULL PRIMARY KEY,
  activity_id BIGINT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT NULL,
  cover_text VARCHAR(255) NULL,
  image_url VARCHAR(500) NULL,
  cover_image VARCHAR(500) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS colleges (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  classes JSON NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE UNIQUE INDEX ux_colleges_name ON colleges(name);

CREATE TABLE IF NOT EXISTS audit_logs (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  at BIGINT NOT NULL,
  action VARCHAR(100) NOT NULL,
  role VARCHAR(32) NULL,
  user_id BIGINT NULL,
  payload JSON NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX ix_audit_logs_at ON audit_logs(at);

-- Runtime snapshot store (API reads/writes this in STORAGE_DRIVER=mysql); must exist before migrate truncates it.
CREATE TABLE IF NOT EXISTS app_datasets (
  dataset_key VARCHAR(128) NOT NULL PRIMARY KEY,
  payload JSON NOT NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX ix_app_datasets_updated ON app_datasets(updated_at);
