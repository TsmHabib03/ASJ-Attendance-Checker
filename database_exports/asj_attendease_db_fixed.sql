-- ============================================================
-- AttendEase v3.0 - Academy of St. Joseph Claveria
-- Portable Database Export - Ready to import on any device
-- Generated: Mar 09, 2026
-- Compatible with: MySQL 5.7+ / MySQL 8.0 / MariaDB 10.3+
-- ============================================================
--
-- HOW TO IMPORT:
-- 1. Open phpMyAdmin on the target computer
-- 2. Create a new database (e.g. "asj_attendease_db")
-- 3. Select that database
-- 4. Go to Import tab
-- 5. Choose this file and click Go
-- 6. Update config/secrets.local.php with the database name you chose
--
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET FOREIGN_KEY_CHECKS = 0;
SET time_zone = "+00:00";

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- --------------------------------------------------------
-- Drop existing views first (they depend on tables)
-- --------------------------------------------------------
DROP VIEW IF EXISTS `v_daily_attendance_summary_v3`;
DROP VIEW IF EXISTS `v_student_roster_v3`;
DROP VIEW IF EXISTS `v_teacher_roster`;

-- --------------------------------------------------------
-- Drop existing tables (order matters for foreign keys)
-- --------------------------------------------------------
DROP TABLE IF EXISTS `user_badges`;
DROP TABLE IF EXISTS `behavior_alerts`;
DROP TABLE IF EXISTS `attendance`;
DROP TABLE IF EXISTS `teacher_attendance`;
DROP TABLE IF EXISTS `admin_activity_log`;
DROP TABLE IF EXISTS `sms_logs`;
DROP TABLE IF EXISTS `sms_templates`;
DROP TABLE IF EXISTS `system_settings`;
DROP TABLE IF EXISTS `attendance_schedules`;
DROP TABLE IF EXISTS `badges`;
DROP TABLE IF EXISTS `students`;
DROP TABLE IF EXISTS `teachers`;
DROP TABLE IF EXISTS `sections`;
DROP TABLE IF EXISTS `admin_users`;

-- --------------------------------------------------------
-- Drop existing procedures
-- --------------------------------------------------------
DROP PROCEDURE IF EXISTS `AddColumnIfNotExists`;
DROP PROCEDURE IF EXISTS `DropIndexIfExists`;
DROP PROCEDURE IF EXISTS `GetStudentAttendance`;
DROP PROCEDURE IF EXISTS `MarkAttendance_v3`;
DROP PROCEDURE IF EXISTS `RegisterStudent_v3`;
DROP PROCEDURE IF EXISTS `RegisterTeacher`;
DROP PROCEDURE IF EXISTS `RenameColumnIfExists`;

-- ============================================================
-- TABLE STRUCTURES AND DATA (created FIRST so views/procedures work)
-- ============================================================

-- --------------------------------------------------------
-- Table: admin_users
-- --------------------------------------------------------
CREATE TABLE `admin_users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Hashed password (MD5 or bcrypt)',
  `email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `full_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Admin full name',
  `role` enum('admin','teacher','staff','student') COLLATE utf8mb4_unicode_ci DEFAULT 'admin',
  `is_active` tinyint(1) DEFAULT '1',
  `last_login` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `reset_token` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `reset_token_expires` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_username` (`username`),
  KEY `idx_active_users` (`is_active`,`role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Admin and staff user accounts';

-- --------------------------------------------------------
-- Table: sections
-- --------------------------------------------------------
CREATE TABLE `sections` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `grade_level` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Grade level (e.g., Grade 12)',
  `section_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Section name',
  `adviser` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Class adviser name',
  `school_year` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'School year (e.g., 2024-2025)',
  `is_active` tinyint(1) DEFAULT '1' COMMENT 'Active/inactive status',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `am_start_time` time DEFAULT '07:30:00',
  `am_late_threshold` time DEFAULT '08:00:00',
  `am_end_time` time DEFAULT '12:00:00',
  `pm_start_time` time DEFAULT '13:00:00',
  `pm_late_threshold` time DEFAULT '13:30:00',
  `pm_end_time` time DEFAULT '17:00:00',
  `session` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `schedule_id` int(11) DEFAULT NULL,
  `uses_custom_schedule` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_section` (`grade_level`,`section_name`),
  KEY `idx_grade_section` (`grade_level`,`section_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_sections_schedule` (`am_start_time`,`pm_start_time`),
  KEY `idx_sections_am_start` (`am_start_time`),
  KEY `idx_sections_pm_start` (`pm_start_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Section management for ASJ';

-- --------------------------------------------------------
-- Table: students
-- --------------------------------------------------------
CREATE TABLE `students` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `lrn` varchar(13) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Learner Reference Number (11-13 digits)',
  `first_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `middle_name` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Middle name for DepEd forms',
  `last_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sex` enum('Male','Female','M','F') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Male' COMMENT 'Sex for SF2 reporting',
  `email` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '' COMMENT 'Parent email for alerts notifications',
  `class` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Grade level (e.g., Grade 12)',
  `section` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Section name',
  `qr_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'QR code data for scanning',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `mobile_number` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '' COMMENT 'Parent mobile number for SMS notifications',
  PRIMARY KEY (`id`),
  UNIQUE KEY `lrn` (`lrn`),
  KEY `idx_lrn` (`lrn`),
  KEY `idx_section` (`section`),
  KEY `idx_class` (`class`),
  KEY `idx_gender` (`sex`),
  KEY `idx_students_section` (`section`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Student records for The Josephites';

-- --------------------------------------------------------
-- Table: teachers
-- --------------------------------------------------------
CREATE TABLE `teachers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `first_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `middle_name` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sex` enum('Male','Female') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Male',
  `mobile_number` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Contact number',
  `email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Email address for notifications',
  `department` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Department or subject area',
  `position` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Job position/title',
  `qr_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Path to QR code image',
  `is_active` tinyint(1) DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `shift` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT 'morning' COMMENT 'Teacher shift: morning|afternoon|both',
  `Faculty_ID_Number` char(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ux_teachers_employee_number` (`Faculty_ID_Number`),
  KEY `idx_department` (`department`),
  KEY `idx_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Teacher records for AttendEase v3.0';

-- --------------------------------------------------------
-- Table: attendance
-- --------------------------------------------------------
CREATE TABLE `attendance` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `lrn` varchar(13) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Student LRN',
  `date` date NOT NULL COMMENT 'Attendance date',
  `morning_time_in` time DEFAULT NULL,
  `morning_time_out` time DEFAULT NULL,
  `section` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Student section at time of attendance',
  `status` enum('present','absent','late','half_day','morning_only','afternoon_only','time_in','time_out') COLLATE utf8mb4_unicode_ci DEFAULT 'present',
  `email_sent` tinyint(1) DEFAULT '0' COMMENT 'Email notification sent flag',
  `remarks` text COLLATE utf8mb4_unicode_ci COMMENT 'Optional remarks or notes',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `afternoon_time_in` time DEFAULT NULL,
  `afternoon_time_out` time DEFAULT NULL,
  `is_late_morning` tinyint(1) DEFAULT '0',
  `is_late_afternoon` tinyint(1) DEFAULT '0',
  `period_number` tinyint(3) UNSIGNED DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_daily_attendance` (`lrn`,`date`),
  KEY `idx_date_section` (`date`,`section`),
  KEY `idx_lrn_date` (`lrn`,`date`),
  KEY `idx_status` (`status`),
  KEY `idx_email_sent` (`email_sent`),
  KEY `idx_attendance_date_lrn` (`date`,`lrn`),
  CONSTRAINT `attendance_ibfk_1` FOREIGN KEY (`lrn`) REFERENCES `students` (`lrn`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Daily Time In/Out attendance records';

-- --------------------------------------------------------
-- Table: teacher_attendance
-- --------------------------------------------------------
CREATE TABLE `teacher_attendance` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `date` date NOT NULL COMMENT 'Attendance date',
  `morning_time_in` time DEFAULT NULL COMMENT 'Morning Time In',
  `morning_time_out` time DEFAULT NULL COMMENT 'Morning Time Out',
  `afternoon_time_in` time DEFAULT NULL COMMENT 'Afternoon Time In',
  `afternoon_time_out` time DEFAULT NULL COMMENT 'Afternoon Time Out',
  `is_late_morning` tinyint(1) DEFAULT '0',
  `is_late_afternoon` tinyint(1) DEFAULT '0',
  `status` enum('present','absent','late','half_day','on_leave') COLLATE utf8mb4_unicode_ci DEFAULT 'present',
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `department` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `shift` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT 'morning',
  `employee_number` char(7) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ux_teacher_attendance_employee_date` (`employee_number`,`date`),
  KEY `idx_date` (`date`),
  KEY `idx_status` (`status`),
  KEY `ix_teacher_attendance_employee_number` (`employee_number`),
  KEY `idx_employee_number` (`employee_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Teacher attendance records';

-- --------------------------------------------------------
-- Table: attendance_schedules
-- --------------------------------------------------------
CREATE TABLE `attendance_schedules` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `schedule_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Default Schedule',
  `grade_level` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Specific grade level or NULL for all',
  `section_id` int(11) DEFAULT NULL COMMENT 'Specific section or NULL for all',
  `morning_start` time NOT NULL DEFAULT '07:00:00',
  `morning_end` time NOT NULL DEFAULT '12:00:00',
  `morning_late_after` time NOT NULL DEFAULT '07:30:00' COMMENT 'Time after which student is marked late',
  `afternoon_start` time NOT NULL DEFAULT '13:00:00',
  `afternoon_end` time NOT NULL DEFAULT '17:00:00',
  `afternoon_late_after` time NOT NULL DEFAULT '13:30:00' COMMENT 'Time after which student is marked late',
  `is_default` tinyint(1) DEFAULT '0' COMMENT 'Default schedule if no specific match',
  `is_active` tinyint(1) DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_grade` (`grade_level`),
  KEY `idx_section` (`section_id`),
  KEY `idx_active` (`is_active`),
  KEY `idx_default` (`is_default`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Attendance schedule rules for late detection';

-- --------------------------------------------------------
-- Table: badges
-- --------------------------------------------------------
CREATE TABLE `badges` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `badge_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `badge_description` text COLLATE utf8mb4_unicode_ci,
  `badge_icon` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT 'fa-award' COMMENT 'FontAwesome icon class',
  `badge_color` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT '#4CAF50' COMMENT 'Badge color hex',
  `criteria_type` enum('perfect_attendance','on_time_streak','most_improved','monthly_perfect','early_bird','consistent') COLLATE utf8mb4_unicode_ci NOT NULL,
  `criteria_value` int(11) DEFAULT NULL COMMENT 'Numeric criteria (e.g., streak days)',
  `criteria_period` enum('daily','weekly','monthly','yearly') COLLATE utf8mb4_unicode_ci DEFAULT 'monthly',
  `applicable_roles` set('student','teacher') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'student,teacher',
  `points` int(11) DEFAULT '10' COMMENT 'Points awarded for this badge',
  `is_active` tinyint(1) DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_criteria` (`criteria_type`),
  KEY `idx_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Achievement badges for attendance';

-- --------------------------------------------------------
-- Table: behavior_alerts
-- --------------------------------------------------------
CREATE TABLE `behavior_alerts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_type` enum('student','teacher') COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'LRN for students, employee_id for teachers',
  `alert_type` enum('frequent_late','consecutive_absence','sudden_absence','attendance_drop','perfect_streak') COLLATE utf8mb4_unicode_ci NOT NULL,
  `alert_message` text COLLATE utf8mb4_unicode_ci,
  `occurrences` int(11) DEFAULT '1',
  `period_start` date DEFAULT NULL,
  `period_end` date DEFAULT NULL,
  `date_detected` date NOT NULL,
  `severity` enum('info','warning','critical') COLLATE utf8mb4_unicode_ci DEFAULT 'warning',
  `is_acknowledged` tinyint(1) DEFAULT '0',
  `acknowledged_by` int(11) DEFAULT NULL,
  `acknowledged_at` datetime DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci COMMENT 'Admin notes when acknowledging alert',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_type`,`user_id`),
  KEY `idx_type` (`alert_type`),
  KEY `idx_acknowledged` (`is_acknowledged`),
  KEY `idx_date` (`date_detected`),
  KEY `idx_severity` (`severity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Behavior monitoring alerts';

-- --------------------------------------------------------
-- Table: admin_activity_log
-- --------------------------------------------------------
CREATE TABLE `admin_activity_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `admin_id` int(11) DEFAULT NULL,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `action` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Action performed',
  `details` text COLLATE utf8mb4_unicode_ci COMMENT 'Action details',
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'IP address',
  `user_agent` text COLLATE utf8mb4_unicode_ci COMMENT 'Browser user agent',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_admin_id` (`admin_id`),
  KEY `idx_action` (`action`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `admin_activity_log_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `admin_users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Admin activity audit log';

-- --------------------------------------------------------
-- Table: sms_logs
-- --------------------------------------------------------
CREATE TABLE `sms_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `recipient_type` enum('student','teacher','parent') COLLATE utf8mb4_unicode_ci NOT NULL,
  `recipient_id` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mobile_number` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `message_type` enum('late','absent','time_in','time_out','alert','custom') COLLATE utf8mb4_unicode_ci NOT NULL,
  `message_content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('pending','sent','failed','queued') COLLATE utf8mb4_unicode_ci DEFAULT 'pending',
  `provider_response` text COLLATE utf8mb4_unicode_ci COMMENT 'SMS gateway response',
  `message_id` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Provider message ID',
  `cost` decimal(10,4) DEFAULT NULL COMMENT 'SMS cost if applicable',
  `sent_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_recipient` (`recipient_type`,`recipient_id`),
  KEY `idx_status` (`status`),
  KEY `idx_type` (`message_type`),
  KEY `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='SMS notification logs';

-- --------------------------------------------------------
-- Table: sms_templates
-- --------------------------------------------------------
CREATE TABLE `sms_templates` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `template_type` enum('late','absent','time_in','time_out','alert') COLLATE utf8mb4_unicode_ci NOT NULL,
  `message_template` text COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Use placeholders: {name}, {date}, {time}, {status}',
  `is_active` tinyint(1) DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_template` (`template_name`),
  KEY `idx_type` (`template_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='SMS message templates';

-- --------------------------------------------------------
-- Table: system_settings
-- --------------------------------------------------------
CREATE TABLE `system_settings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `setting_key` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `setting_value` text COLLATE utf8mb4_unicode_ci,
  `setting_type` enum('string','number','boolean','json') COLLATE utf8mb4_unicode_ci DEFAULT 'string',
  `setting_group` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'general',
  `description` text COLLATE utf8mb4_unicode_ci,
  `is_editable` tinyint(1) DEFAULT '1',
  `updated_by` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_setting` (`setting_key`),
  KEY `idx_group` (`setting_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='System configuration settings';

-- --------------------------------------------------------
-- Table: user_badges
-- --------------------------------------------------------
CREATE TABLE `user_badges` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_type` enum('student','teacher') COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'LRN for students, employee_id for teachers',
  `badge_id` int(11) NOT NULL,
  `date_earned` date NOT NULL,
  `period_start` date DEFAULT NULL,
  `period_end` date DEFAULT NULL,
  `is_displayed` tinyint(1) DEFAULT '1' COMMENT 'Show on profile',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_type`,`user_id`),
  KEY `idx_badge` (`badge_id`),
  KEY `idx_date` (`date_earned`),
  CONSTRAINT `fk_user_badge` FOREIGN KEY (`badge_id`) REFERENCES `badges` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Badges earned by users';

-- ============================================================
-- VIEWS (created AFTER tables so they can reference them)
-- ============================================================

-- --------------------------------------------------------
-- View: v_daily_attendance_summary_v3
-- --------------------------------------------------------
CREATE SQL SECURITY INVOKER VIEW `v_daily_attendance_summary_v3` AS
SELECT
  `a`.`date` AS `date`,
  `a`.`section` AS `section`,
  COUNT(0) AS `total_records`,
  SUM(CASE WHEN (`a`.`morning_time_in` IS NOT NULL) THEN 1 ELSE 0 END) AS `morning_present`,
  SUM(CASE WHEN (`a`.`afternoon_time_in` IS NOT NULL) THEN 1 ELSE 0 END) AS `afternoon_present`,
  SUM(CASE WHEN (`a`.`is_late_morning` = 1) THEN 1 ELSE 0 END) AS `morning_late`,
  SUM(CASE WHEN (`a`.`is_late_afternoon` = 1) THEN 1 ELSE 0 END) AS `afternoon_late`,
  SUM(CASE WHEN ((`a`.`morning_time_in` IS NOT NULL) AND (`a`.`morning_time_out` IS NULL)) THEN 1 ELSE 0 END) AS `needs_morning_out`,
  SUM(CASE WHEN ((`a`.`afternoon_time_in` IS NOT NULL) AND (`a`.`afternoon_time_out` IS NULL)) THEN 1 ELSE 0 END) AS `needs_afternoon_out`
FROM `attendance` AS `a`
GROUP BY `a`.`date`, `a`.`section`
ORDER BY `a`.`date` DESC;

-- --------------------------------------------------------
-- View: v_student_roster_v3
-- --------------------------------------------------------
CREATE SQL SECURITY INVOKER VIEW `v_student_roster_v3` AS
SELECT
  `s`.`id` AS `id`,
  `s`.`lrn` AS `lrn`,
  CONCAT(`s`.`first_name`, ' ', COALESCE(CONCAT(LEFT(`s`.`middle_name`, 1), '. '), ''), `s`.`last_name`) AS `full_name`,
  `s`.`class` AS `class`,
  `s`.`section` AS `section`,
  `s`.`mobile_number` AS `mobile_number`,
  `s`.`sex` AS `sex`,
  (SELECT MAX(`attendance`.`date`) FROM `attendance` WHERE (`attendance`.`lrn` = `s`.`lrn`)) AS `last_attendance_date`,
  (SELECT COUNT(0) FROM `user_badges` WHERE ((`user_badges`.`user_type` = 'student') AND (`user_badges`.`user_id` = `s`.`lrn`))) AS `badge_count`
FROM `students` AS `s`
ORDER BY `s`.`class` ASC, `s`.`section` ASC, `s`.`last_name` ASC;

-- --------------------------------------------------------
-- View: v_teacher_roster
-- --------------------------------------------------------
CREATE SQL SECURITY INVOKER VIEW `v_teacher_roster` AS
SELECT
  `t`.`id` AS `id`,
  `t`.`Faculty_ID_Number` AS `employee_id`,
  CONCAT(`t`.`first_name`, ' ', COALESCE(CONCAT(LEFT(`t`.`middle_name`, 1), '. '), ''), `t`.`last_name`) AS `full_name`,
  `t`.`department` AS `department`,
  `t`.`position` AS `position`,
  `t`.`mobile_number` AS `mobile_number`,
  `t`.`sex` AS `sex`,
  `t`.`is_active` AS `is_active`,
  (SELECT MAX(`teacher_attendance`.`date`) FROM `teacher_attendance` WHERE (`teacher_attendance`.`employee_number` = `t`.`Faculty_ID_Number`)) AS `last_attendance_date`,
  (SELECT COUNT(0) FROM `user_badges` WHERE ((`user_badges`.`user_type` = 'teacher') AND (`user_badges`.`user_id` = `t`.`Faculty_ID_Number`))) AS `badge_count`
FROM `teachers` AS `t`
ORDER BY `t`.`department` ASC, `t`.`last_name` ASC;

-- ============================================================
-- STORED PROCEDURES (created LAST - after all tables exist)
-- ============================================================

DELIMITER $$

CREATE PROCEDURE `AddColumnIfNotExists` (IN `tableName` VARCHAR(64), IN `columnName` VARCHAR(64), IN `columnDef` VARCHAR(255))
BEGIN
    IF NOT EXISTS (
        SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = tableName 
        AND COLUMN_NAME = columnName
    ) THEN
        SET @sql = CONCAT('ALTER TABLE `', tableName, '` ADD COLUMN `', columnName, '` ', columnDef);
        PREPARE stmt FROM @sql;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END$$

CREATE PROCEDURE `DropIndexIfExists` (IN `tableName` VARCHAR(64), IN `indexName` VARCHAR(64))
BEGIN
    IF EXISTS (
        SELECT * FROM INFORMATION_SCHEMA.STATISTICS 
        WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = tableName 
        AND INDEX_NAME = indexName
    ) THEN
        SET @sql = CONCAT('ALTER TABLE `', tableName, '` DROP INDEX `', indexName, '`');
        PREPARE stmt FROM @sql;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END$$

CREATE PROCEDURE `GetStudentAttendance` (IN `p_lrn` VARCHAR(13), IN `p_start_date` DATE, IN `p_end_date` DATE)
BEGIN
    SELECT 
        a.*,
        CONCAT(s.first_name, ' ', s.last_name) as student_name,
        s.class,
        s.section
    FROM attendance a
    INNER JOIN students s ON a.lrn = s.lrn
    WHERE a.lrn = p_lrn
      AND a.date BETWEEN p_start_date AND p_end_date
    ORDER BY a.date DESC;
END$$

CREATE PROCEDURE `MarkAttendance_v3` (IN `p_user_type` ENUM('student','teacher'), IN `p_user_id` VARCHAR(20), IN `p_date` DATE, IN `p_time` TIME, IN `p_action` ENUM('time_in','time_out'), IN `p_section_id` INT)
BEGIN
    DECLARE v_session VARCHAR(10);
    DECLARE v_is_late TINYINT DEFAULT 0;
    DECLARE v_late_after TIME;
    DECLARE v_morning_end TIME DEFAULT '12:00:00';
    
    IF p_time < v_morning_end THEN
        SET v_session = 'morning';
    ELSE
        SET v_session = 'afternoon';
    END IF;
    
    IF v_session = 'morning' THEN
        SELECT morning_late_after INTO v_late_after
        FROM attendance_schedules 
        WHERE (section_id = p_section_id OR (section_id IS NULL AND is_default = 1))
            AND is_active = 1
        ORDER BY section_id DESC
        LIMIT 1;
    ELSE
        SELECT afternoon_late_after INTO v_late_after
        FROM attendance_schedules 
        WHERE (section_id = p_section_id OR (section_id IS NULL AND is_default = 1))
            AND is_active = 1
        ORDER BY section_id DESC
        LIMIT 1;
    END IF;
    
    IF p_action = 'time_in' AND v_late_after IS NOT NULL THEN
        IF p_time > v_late_after THEN
            SET v_is_late = 1;
        END IF;
    END IF;
    
    IF p_user_type = 'student' THEN
        IF v_session = 'morning' THEN
            IF p_action = 'time_in' THEN
            ELSE
                UPDATE attendance 
                SET morning_time_out = p_time, updated_at = CURRENT_TIMESTAMP
                WHERE lrn = p_user_id AND date = p_date;
            END IF;
        ELSE
            IF p_action = 'time_in' THEN
            ELSE
                UPDATE attendance 
                SET afternoon_time_out = p_time, updated_at = CURRENT_TIMESTAMP
                WHERE lrn = p_user_id AND date = p_date;
            END IF;
        END IF;
    ELSE
        IF v_session = 'morning' THEN
            IF p_action = 'time_in' THEN
            ELSE
                UPDATE teacher_attendance 
                SET morning_time_out = p_time, updated_at = CURRENT_TIMESTAMP
                WHERE employee_number = p_user_id AND date = p_date;
            END IF;
        ELSE
            IF p_action = 'time_in' THEN
            ELSE
                UPDATE teacher_attendance 
                SET afternoon_time_out = p_time, updated_at = CURRENT_TIMESTAMP
                WHERE employee_number = p_user_id AND date = p_date;
            END IF;
        END IF;
    END IF;
    
    SELECT v_is_late AS is_late, v_session AS session;
END$$

CREATE PROCEDURE `RegisterStudent_v3` (IN `p_lrn` VARCHAR(13), IN `p_first_name` VARCHAR(50), IN `p_middle_name` VARCHAR(50), IN `p_last_name` VARCHAR(50), IN `p_sex` VARCHAR(10), IN `p_mobile_number` VARCHAR(15), IN `p_class` VARCHAR(50), IN `p_section` VARCHAR(50))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    IF p_lrn NOT REGEXP '^[0-9]{11,13}$' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Invalid LRN format. Must be 11-13 digits.';
    END IF;
    
    IF p_mobile_number NOT REGEXP '^(09|\\+639)[0-9]{9}$' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Invalid mobile number format. Use 09XX-XXX-XXXX or +639XX-XXX-XXXX.';
    END IF;
    
    
    COMMIT;
END$$

CREATE PROCEDURE `RegisterTeacher` (IN `p_employee_id` VARCHAR(20), IN `p_first_name` VARCHAR(50), IN `p_middle_name` VARCHAR(50), IN `p_last_name` VARCHAR(50), IN `p_sex` VARCHAR(10), IN `p_mobile_number` VARCHAR(15), IN `p_department` VARCHAR(100), IN `p_position` VARCHAR(100))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    
    COMMIT;
END$$

CREATE PROCEDURE `RenameColumnIfExists` (IN `tableName` VARCHAR(64), IN `oldColumnName` VARCHAR(64), IN `newColumnName` VARCHAR(64), IN `columnDef` VARCHAR(255))
BEGIN
    IF EXISTS (
        SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = tableName 
        AND COLUMN_NAME = oldColumnName
    ) AND NOT EXISTS (
        SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = tableName 
        AND COLUMN_NAME = newColumnName
    ) THEN
        SET @sql = CONCAT('ALTER TABLE `', tableName, '` CHANGE COLUMN `', oldColumnName, '` `', newColumnName, '` ', columnDef);
        PREPARE stmt FROM @sql;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END$$

DELIMITER ;

-- ============================================================
-- RE-ENABLE FOREIGN KEY CHECKS
-- ============================================================
SET FOREIGN_KEY_CHECKS = 1;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
