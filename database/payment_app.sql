/*
 Navicat Premium Dump SQL

 Source Server         : Fhmi
 Source Server Type    : MySQL
 Source Server Version : 80030 (8.0.30)
 Source Host           : localhost:3306
 Source Schema         : payment_app

 Target Server Type    : MySQL
 Target Server Version : 80030 (8.0.30)
 File Encoding         : 65001

 Date: 01/05/2026 13:15:27
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for activity_logs
-- ----------------------------
DROP TABLE IF EXISTS `activity_logs`;
CREATE TABLE `activity_logs`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint UNSIGNED NULL DEFAULT NULL,
  `user_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `action` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `model_id` bigint UNSIGNED NULL DEFAULT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `old_values` json NULL,
  `new_values` json NULL,
  `ip_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `activity_logs_user_id_foreign`(`user_id` ASC) USING BTREE,
  INDEX `activity_logs_model_type_model_id_index`(`model_type` ASC, `model_id` ASC) USING BTREE,
  INDEX `activity_logs_action_index`(`action` ASC) USING BTREE,
  INDEX `activity_logs_created_at_index`(`created_at` ASC) USING BTREE,
  CONSTRAINT `activity_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of activity_logs
-- ----------------------------

-- ----------------------------
-- Table structure for cache
-- ----------------------------
DROP TABLE IF EXISTS `cache`;
CREATE TABLE `cache`  (
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` int NOT NULL,
  PRIMARY KEY (`key`) USING BTREE,
  INDEX `cache_expiration_index`(`expiration` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of cache
-- ----------------------------

-- ----------------------------
-- Table structure for cache_locks
-- ----------------------------
DROP TABLE IF EXISTS `cache_locks`;
CREATE TABLE `cache_locks`  (
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` int NOT NULL,
  PRIMARY KEY (`key`) USING BTREE,
  INDEX `cache_locks_expiration_index`(`expiration` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of cache_locks
-- ----------------------------

-- ----------------------------
-- Table structure for failed_jobs
-- ----------------------------
DROP TABLE IF EXISTS `failed_jobs`;
CREATE TABLE `failed_jobs`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `failed_jobs_uuid_unique`(`uuid` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of failed_jobs
-- ----------------------------

-- ----------------------------
-- Table structure for job_batches
-- ----------------------------
DROP TABLE IF EXISTS `job_batches`;
CREATE TABLE `job_batches`  (
  `id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `cancelled_at` int NULL DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of job_batches
-- ----------------------------

-- ----------------------------
-- Table structure for jobs
-- ----------------------------
DROP TABLE IF EXISTS `jobs`;
CREATE TABLE `jobs`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` tinyint UNSIGNED NOT NULL,
  `reserved_at` int UNSIGNED NULL DEFAULT NULL,
  `available_at` int UNSIGNED NOT NULL,
  `created_at` int UNSIGNED NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `jobs_queue_index`(`queue` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of jobs
-- ----------------------------

-- ----------------------------
-- Table structure for lembagas
-- ----------------------------
DROP TABLE IF EXISTS `lembagas`;
CREATE TABLE `lembagas`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `lembagas_nama_unique`(`nama` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of lembagas
-- ----------------------------
INSERT INTO `lembagas` VALUES (1, 'MTS', '2026-04-22 07:33:10', '2026-04-22 07:33:10');
INSERT INTO `lembagas` VALUES (2, 'MA', '2026-04-22 07:33:10', '2026-04-22 07:52:25');
INSERT INTO `lembagas` VALUES (3, 'SALAF', '2026-04-22 07:33:10', '2026-04-22 07:52:17');

-- ----------------------------
-- Table structure for migrations
-- ----------------------------
DROP TABLE IF EXISTS `migrations`;
CREATE TABLE `migrations`  (
  `id` int UNSIGNED NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of migrations
-- ----------------------------
INSERT INTO `migrations` VALUES (1, '0001_01_01_000000_create_users_table', 1);
INSERT INTO `migrations` VALUES (2, '0001_01_01_000001_create_cache_table', 1);
INSERT INTO `migrations` VALUES (3, '0001_01_01_000002_create_jobs_table', 1);
INSERT INTO `migrations` VALUES (4, '2025_01_01_000001_create_santris_table', 1);
INSERT INTO `migrations` VALUES (5, '2025_01_01_000002_create_transaksis_table', 1);
INSERT INTO `migrations` VALUES (6, '2026_02_20_184143_create_personal_access_tokens_table', 1);
INSERT INTO `migrations` VALUES (7, '2026_02_22_000001_create_tahun_ajarans_table', 1);
INSERT INTO `migrations` VALUES (8, '2026_02_22_000002_create_activity_logs_table', 1);
INSERT INTO `migrations` VALUES (9, '2026_02_22_155600_update_santris_lembaga_and_columns', 1);
INSERT INTO `migrations` VALUES (10, '2026_02_22_163400_add_yayasan_to_santris', 1);
INSERT INTO `migrations` VALUES (11, '2026_04_18_000001_create_tagihan_settings_table', 1);
INSERT INTO `migrations` VALUES (12, '2026_04_22_072406_create_lembagas_table', 1);
INSERT INTO `migrations` VALUES (13, '2026_04_22_072422_add_lembaga_id_to_santris_table', 1);

-- ----------------------------
-- Table structure for password_reset_tokens
-- ----------------------------
DROP TABLE IF EXISTS `password_reset_tokens`;
CREATE TABLE `password_reset_tokens`  (
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of password_reset_tokens
-- ----------------------------

-- ----------------------------
-- Table structure for personal_access_tokens
-- ----------------------------
DROP TABLE IF EXISTS `personal_access_tokens`;
CREATE TABLE `personal_access_tokens`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint UNSIGNED NOT NULL,
  `name` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `personal_access_tokens_token_unique`(`token` ASC) USING BTREE,
  INDEX `personal_access_tokens_tokenable_type_tokenable_id_index`(`tokenable_type` ASC, `tokenable_id` ASC) USING BTREE,
  INDEX `personal_access_tokens_expires_at_index`(`expires_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of personal_access_tokens
-- ----------------------------
INSERT INTO `personal_access_tokens` VALUES (1, 'App\\Models\\User', 1, 'auth-token', '94ea2960626ba14bdfddf06179acdefeca75542c81b979be40df9ffebe66d474', '[\"*\"]', '2026-04-22 08:04:11', NULL, '2026-04-22 07:33:51', '2026-04-22 08:04:11');
INSERT INTO `personal_access_tokens` VALUES (2, 'App\\Models\\User', 1, 'auth-token', '6960b937602f24340d28028a0008a41988405c5330546263c00104519644abe6', '[\"*\"]', '2026-04-22 09:11:23', NULL, '2026-04-22 08:04:18', '2026-04-22 09:11:23');
INSERT INTO `personal_access_tokens` VALUES (3, 'App\\Models\\User', 1, 'auth-token', 'b17d33619bbfa663ed26b06d9520c404e24812b6f3f252e035554ffad7396407', '[\"*\"]', '2026-04-22 08:41:54', NULL, '2026-04-22 08:19:36', '2026-04-22 08:41:54');
INSERT INTO `personal_access_tokens` VALUES (4, 'App\\Models\\User', 1, 'auth-token', 'db23dae388e14c09a44f0508897263bd3026665d9897cb2ea055a49b23b441b7', '[\"*\"]', '2026-05-01 05:57:25', NULL, '2026-05-01 05:50:57', '2026-05-01 05:57:25');

-- ----------------------------
-- Table structure for santris
-- ----------------------------
DROP TABLE IF EXISTS `santris`;
CREATE TABLE `santris`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `lembaga_id` bigint UNSIGNED NULL DEFAULT NULL,
  `tahun_ajaran_id` bigint UNSIGNED NULL DEFAULT NULL,
  `nama` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `kelas` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `alamat` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `daftar_ulang` int NOT NULL DEFAULT 0,
  `syahriyah` int NOT NULL DEFAULT 0,
  `haflah` int NOT NULL DEFAULT 0,
  `seragam` int NOT NULL DEFAULT 0,
  `study_tour` int NOT NULL DEFAULT 0,
  `sekolah` int NOT NULL DEFAULT 0,
  `kartu_santri` int NOT NULL DEFAULT 0,
  `nis` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ttl` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `jenis_kelamin` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `agama` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `no_hp` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `tahun_masuk` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ayah` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ibu` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `kerja_ayah` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `kerja_ibu` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `yayasan` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `status` enum('AKTIF','TIDAK AKTIF') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'AKTIF',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `santris_tahun_ajaran_id_foreign`(`tahun_ajaran_id` ASC) USING BTREE,
  INDEX `santris_lembaga_id_foreign`(`lembaga_id` ASC) USING BTREE,
  CONSTRAINT `santris_lembaga_id_foreign` FOREIGN KEY (`lembaga_id`) REFERENCES `lembagas` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `santris_tahun_ajaran_id_foreign` FOREIGN KEY (`tahun_ajaran_id`) REFERENCES `tahun_ajarans` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 396 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of santris
-- ----------------------------
INSERT INTO `santris` VALUES (1, 1, 1, 'ABBAD NAILUN NABHAN', '1', 'DS. CANDI, KEC. BANDAR, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205285', NULL, 'Laki-laki', 'Islam', NULL, NULL, 'MUHAMMAD SUBHI', NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (2, 1, 1, 'ABDUL KARIM SHOVIA EL MINAN', '1', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205286', NULL, 'Laki-laki', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (3, 1, 1, 'AHMAD MIQDAD JAUHARI', '1', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205287', NULL, 'Laki-laki', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (4, 1, 1, 'AHMAD WASHILUDDIN', '1', 'DS. KRAPYAK, KEC. PEKALONGAN UTARA, KAB PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205288', 'PEKALONGAN, 24 MARET 2013', 'Laki-laki', 'Islam', NULL, NULL, 'FAUZAN', 'NAILIL KHUSNA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (5, 1, 1, 'ARFA PRATAMA', '1', 'DS. PESUCEN, KEC. PETARUKAN, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205289', 'PEMALANG, 03 SEPTEMBER 2013', 'Laki-laki', 'Islam', NULL, NULL, 'ALI SARJONO', 'LULU DIAPALUPI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (6, 1, 1, 'AZMY FA\'IZ MAFAZA', '1', 'DS. DOROREJO, KEC. DORO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205290', 'PEKALONGAN, 11 AGUSTUS 2013', 'Laki-laki', 'Islam', NULL, NULL, 'AGUS SARIYANTO', 'ROHAYATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (7, 1, 1, 'BOY RAFLY AMAR MA\'RUF', '1', 'DS. BONDAN SARI, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205291', 'PEKALONGAN, 29 JUNI 2012', 'Laki-laki', 'Islam', NULL, NULL, 'JUNEDI', 'TITI SOFIAN', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (8, 1, 1, 'FAZA AQIL WAFA', '1', 'DS. PAMUTIH, KEC. ULUJAMI, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205292', 'PEMALANG, 15 MEI 2013', 'Laki-laki', 'Islam', NULL, NULL, 'FAIZIN', 'USWATUN KHASANAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (9, 1, 1, 'KHANIF FATHUR ROHMAH', '1', 'DS. AMBOWETAN, KEC. ULUJAMI, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205293', 'PEMALANG, 19 OKTOBER 2012', 'Laki-laki', 'Islam', NULL, NULL, 'ROCMAN', 'NURLAELA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (10, 1, 1, 'LUTHFI HANIF', '1', 'DS. PUNGANGAN, KEC. DORO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205294', 'PEKALONGAN, 25 JANUARI 2012', 'Laki-laki', 'Islam', NULL, NULL, 'DARNO', 'SRIKUAT', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (11, 1, 1, 'MUHAMMAD AIRLANGGA ERLAND FAWAZ', '1', 'DS. KALIMOJOSARI, KEC. DORO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205295', 'PEKALONGAN, 04 MARET 2013', 'Laki-laki', 'Islam', NULL, NULL, 'MOHAMMAD FRIDI', 'FAKHRIYANI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (12, 1, 1, 'MUHAMMAD FAIRUZ ARDA BILY', '1', 'DS. NGALIAN, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205296', 'PEKALONGAN, 18 JULI 2013', 'Laki-laki', 'Islam', NULL, NULL, 'MUHAMMAD FAIZUN', 'DWI ANIFAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (13, 1, 1, 'MUHAMMAD ARJUN YUSUF FEBRIAN WICAKSONO', '1', 'DS. BABALAN LOR, KEC. BOJONG, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205297', 'PEKALONGAN, 16 FEBRUARI 2012', 'Laki-laki', 'Islam', NULL, NULL, '?', 'SITI MUNDAIPA', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (14, 1, 1, 'MUHAMMAD ARKA BAHTIAR', '1', 'DS. CANDI, KEC. BANDAR, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205298', 'BATANG, 23 MEI 2013', 'Laki-laki', 'Islam', NULL, NULL, 'KHOIRUDIN', 'MUSTAVINA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (15, 1, 1, 'MUHAMMAD BALYA BADRUZ ZAMAN', '1', 'DS. MBERAN WATESALIT, KEC. BATANG, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205299', 'BATANG, 31 MARET 2013', 'Laki-laki', 'Islam', NULL, NULL, 'TA\'DIMUL IHSAN', 'SUCI UTAMI ALI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (16, 1, 1, 'MUHAMMAD FADHIL ZAIDUN NI\'AM', '1', 'DS. BONDAN SARI, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205300', 'PEKALONGAN, 14 NOVEMBER 2012', 'Laki-laki', 'Islam', NULL, NULL, 'SOCHARI', 'KIKI MEILINDA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (17, 1, 1, 'MUHAMMAD FAQIH HADANA', '1', 'DS. KURIPAN LOR, KEC. PEKALONGAN SELATAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205301', 'PEKALONGAN,', 'Laki-laki', 'Islam', NULL, NULL, 'FARUK', 'YANTI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (18, 1, 1, 'MUHAMMAD FARID AN NASYITH', '1', 'DS. KRAPYAK LOR, KEC. PEKALONGAN UTARA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205302', 'PEKALONGAN, 25 AGUSTUS 2013', 'Laki-laki', 'Islam', NULL, NULL, 'SUWITO', 'ATIQOH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (19, 1, 1, 'MUHAMMAD FATTIH AL-GHOZALI', '1', 'DS. JETAK KIDUL, KEC. WONOPRINGGO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205303', 'PEKALONGAN, 01 JUNI 2012', 'Laki-laki', 'Islam', NULL, NULL, 'AJI NURUDIN', 'VITA NURVIANTI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (20, 1, 1, 'MUHAMMAD KENZIE BAASIL LATIF HUSAAM', '1', 'DS. KRAPYAK, KEC. PEKALONGAN UTARA, KAB PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205304', 'PEKALONGAN, 21 MARET 2013', 'Laki-laki', 'Islam', NULL, NULL, 'DARMINTO', 'EKA MURNIAWATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (21, 1, 1, 'MUHAMMAD LUTHFI MUBAROK', '1', 'DS JATIBOGOR, KEC. SURADADI, KAB. TEGAL', 0, 0, 0, 0, 0, 0, 0, '24250205305', 'TEGAL, 01 FEBRUARI 2013', 'Laki-laki', 'Islam', NULL, NULL, 'MIFTAKHUDIN', 'EKA FITRIYANI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (22, 1, 1, 'MUHAMMAD NAUFAL AS SAKHO', '1', 'DS. SUKOREJO, KEC. ULUJAMI, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205306', 'PEMALANG, 18 FEBRUARI 2013', 'Laki-laki', 'Islam', NULL, NULL, 'TUHRI', 'MARYAM', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (23, 1, 1, 'MUHAMMAD RIZQI HIDAYATULLAH', '1', 'DS. JETAK KIDUL, KEC. WONOPRINGGO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205307', 'PEKALONGAN, 16 NOVEMBER 2012', 'Laki-laki', 'Islam', NULL, NULL, 'ABDUL AZIZ', 'RISTA FEBRIANI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (24, 1, 1, 'MUHAMMAD SALMAN AROFI', '1', 'DS. SAMONG, KEC. ULUJAMI, KAB. PEKMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205308', NULL, 'Laki-laki', 'Islam', NULL, NULL, 'CASMADI', NULL, NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (25, 1, 1, 'MUHAMMAD SYAFI\'IL AKROM AL-AZIZI', '1', 'DS. DORO, KEC. DORO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205309', 'PEKALONGAN, 31 AGUSTUS 2012', 'Laki-laki', 'Islam', NULL, NULL, 'ABDUL AZIZ', 'NURUL LAILATUL MUNAWAROH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (26, 1, 1, 'MUHAMMAD UMAR AS\'AD', '1', 'DS. COKRAH, KEC. PEKALONGAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205310', 'PEKALONGAN, 19 SEPTEMBER 2012', 'Laki-laki', 'Islam', NULL, NULL, 'SYAFAK', 'SUCI FITRIANI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (27, 1, 1, 'MUHAMMAD WILDAN AL-AKROM', '1', 'DS. ROGOSELO, KEC. DORO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205311', 'DEPOK, 21 DESEMBER 2012', 'Laki-laki', 'Islam', NULL, NULL, 'DARSONO', 'NUUR ALIQ', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (28, 1, 1, 'MUHAMMAD YUSRIL HILMI', '1', 'DS. KETANDAN, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205312', 'PEKALONGAN,  07 FEBRUARI 2013', 'Laki-laki', 'Islam', NULL, NULL, 'MUSTOFA', 'ENI ESTUTIK', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (29, 1, 1, 'MUHAMMAD ZAHWAN ATS-TSAQIF', '1', 'DS. PAMUTIH, KEC. ULUJAMI, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205313', 'PEMALANG, SEPTEMBER 2013', 'Laki-laki', 'Islam', NULL, NULL, 'MUHAMMAD HIMAWAN', 'UMI MASRUROH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (30, 1, 1, 'MUHAMMAD FIKRI FAHREZI', '1', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205314', NULL, 'Laki-laki', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (31, 1, 1, 'NURUL HUDA', '1', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205315', NULL, 'Laki-laki', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (32, 1, 1, 'WAHBAH AZ-ZUHAILY', '1', 'DS. WARU LOR, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205316', NULL, 'Laki-laki', 'Islam', NULL, NULL, 'H. KAMAL MUSTOFA', NULL, NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (33, 1, 1, 'Ahmad Fadlurrohman', '2', 'DS. DUKUH JATI KIDUL RT 003/ RW 001, KEC. PANGKAH, KAB. TEGAL', 0, 0, 0, 0, 0, 0, 0, '24250205001', 'TEGAL, 11 MEI 2012', 'Laki-laki', 'ISLAM', '0895 1429 3160', '2024/2025', 'M. TAUFIQ', 'ZULFA HIDAYAH', 'Guru', 'Guru', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (34, 1, 1, 'Ahmad Rafa', '2', 'Desa Pantirejo,dukuh jlubang,RT 002/RW 001, provinsi Jawa Tengah, kabupaten Pekalongan, kecamatan Kesesi,51162', 0, 0, 0, 0, 0, 0, 0, '24250205002', 'PEKALONGAN,19 Desember 2011', 'Laki-laki', 'ISLAM', '081584850882', '2024/2025', 'Casmito', 'Casriyah', 'Pedagang', 'Pedagang', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (35, 1, 1, 'Ali Muhammad Fadhil', '2', 'DESA API-API RT 002 RW 001 KEC.WONOKERTO KAB.PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205003', 'PEKALONGAN 04 januari 2012', 'Laki-laki', 'ISLAM', '085600703785', '2024/2025', 'KHAMID MANSYUR', 'MARINI', 'PNS', 'PNS', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (36, 1, 1, 'Alvino Nadhif Pranaja', '2', 'Jln Raya Tulis Bandar Desa Candi RT 04 RW 01 Jawa Tengah kab Batang kecamatan Bandar 51254', 0, 0, 0, 0, 0, 0, 0, '24250205004', 'BATANG,19 APRIL 2012', 'Laki-laki', 'ISLAM', '085200070015', '2024/2025', 'ADI AJI', 'GANI LISTIANA ', 'Wiraswasta', 'Pedagang', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (37, 1, 1, 'Arifin Ilham', '2', 'JL.RANDUDONGKAL-BELIK,DESA SIKASUR RT 002/RW 001, JAWA TENGAH,KAB.PEMALANG,KEC.BELIK,52356', 0, 0, 0, 0, 0, 0, 0, '24250205005', 'PEMALANG,23 JUNI 2012', 'Laki-laki', 'ISLAM', '085227475748', '2024/2025', 'SAMSUL MUNIR', 'JANATUN', 'Pegawai Swasta', 'Pedagang', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (38, 1, 1, 'Azka Fairuz', '2', 'DOROWETAN,DOROREJO,KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205007', 'PEKALONGAN 13 OKTOBER 2011', 'Laki-laki', 'ISLAM', '0856 4060 2526', '2024/2025', 'TULANI', 'MINI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (39, 1, 1, 'Azka Zain Musthofa', '2', 'DS. AMBOKULON RT 006/ RW 003, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205008', 'PEMALANG, 2 MEI 2012', 'Laki-laki', 'ISLAM', '0895401126544', '2024/2025', 'ZAENAL MUTTAKIN', 'USWATUN CHASANAH', 'Wiraswasta', 'Guru', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (40, 1, 1, 'Dafa Maula M. Rabbani', '2', 'KEMAMANG RT 001/ RW 002, DS. CANDI, KEC. BANDAR, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205009', 'BATANG, 23 AGUSTUS 2012', 'Laki-laki', 'ISLAM', '0822 2776 7410', '2024/2025', 'M. AMINUDDIN', 'AMALIYAH YULIANTI', 'Wiraswasta', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (41, 1, 1, 'Fadhil Muhammad', '2', 'Pegandon RT 02 RW 01 karangdadap Pekalongan Jawa tengah 51174', 0, 0, 0, 0, 0, 0, 0, '24250205011', 'PEKALONGAN, 29 Januari 2012', 'Laki-laki', 'ISLAM', '085743272018', '2024/2025', 'Failin', 'Sopriyah jamilah', 'Buruh jahit', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (42, 1, 1, 'Ibna Izza R.', '2', 'DS. CANDI RT 005/ RW 002, KEC. BANDAR, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205013', 'BATANG, 15 JANUARI 2013', 'Laki-laki', 'ISLAM', '0852 1159 6782', '2024/2025', 'AKHMAD YASIN', 'FARIDAH', 'Wiraswasta', 'Mengurus Rumah Tangga', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (43, 1, 1, 'Iman Syawaludin', '2', 'GOMBONG,BELIK,KABUPATEN PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205014', 'PEMALANG 16 SEPTEMBER 2011', 'Laki-laki', 'ISLAM', '0831 1638 4620', '2024/2025', 'MUBAROK', 'RIYATUN', 'Guru', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (44, 1, 1, 'Irginuril Fahrezi', '2', 'DS. GEDEG RT 002/ RW 001, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205015', 'PEMALANG, 14 AGUSTUS 2011', 'Laki-laki', 'ISLAM', '0823 1422 2268', '2024/2025', 'ZAMRONI', 'SUHARTI', 'Wiraswasta', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (45, 1, 1, 'Jazwa Ni’am', '2', 'Api api kec. Wonokerto rt08/rw03', 0, 0, 0, 0, 0, 0, 0, '24250205016', 'PEKALONGAN, 13 april 2012', 'Laki-laki', 'ISLAM', '085770291533', '2024/2025', 'Zaenal abidin', 'Santini arsih', 'Pedagang', 'Mengurus Rumah Tangga', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (46, 1, 1, 'M. Abdullah Dzul Afkar', '2', 'Dukuh Kayunan Timur Desa Kayugeritan RT 02 RW 02 Kecamatan Karanganyar Kabupaten Pekalongan Provinsi Jawa Tengah Kode Pos 51182', 0, 0, 0, 0, 0, 0, 0, '24250205017', 'PEKALONGAN, 21 November 2011', 'Laki-laki', 'ISLAM', '085741169500', '2024/2025', 'Muhtarom', 'Abidah Nafiati', 'Pedagang', 'Guru', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (47, 1, 1, 'M. Adib / Bily', '2', 'Jl dr.soetomo GG palem Rt01 Rw01 Watesalit Batang Jawa tengah', 0, 0, 0, 0, 0, 0, 0, '24250205018', 'PEKALONGAN,31 januari 2011', 'Laki-laki', 'ISLAM', '085642744416', '2024/2025', 'ADAM DAMIRI', 'NUR CHASANAH', 'Wiraswasta', 'Wiraswasta', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (48, 1, 1, 'M. Ali Mashar', '2', 'DS SIKAYU, RT 002 RW 003, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205019', 'PEMALANG, 17 JANUARI 2012', 'Laki-laki', 'ISLAM', '0878 0305 4676', '2024/2025', 'UBAIDILLAH', 'SULASTRI', 'Wiraswasta', 'Karyawan Swasta', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (49, 1, 1, 'M. Ali Rahmatullah', '2', 'DK. KASO TENGAH RT 002/ RW 004, DS. DORO, KEC. DORO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205020', 'PEKALONGAN, 9 NOVEMBER 2011', 'Laki-laki', 'ISLAM', '085741102127', '2024/2025', 'MUSLIH', 'CHOMSATUN CHASANAH', 'Wiraswasta', 'Mengurus Rumah Tangga', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (50, 1, 1, 'M. Altaf Adaby', '2', 'JL. VETERAN GG 1, NO. 4 RT 002/ RW 016, DS. PASIRKRATONKRAMAT, KEC. PEKALONGAN BARAT, KOTA PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205021', 'PEKALONGAN, 7 JANUARI 2012', 'Laki-laki', 'ISLAM', '0815 6474 9920', '2024/2025', 'EKO SLAMET SETIAWAN', 'RIYANAH', 'Guru', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (51, 1, 1, 'M. Aqil  Zamzami', '2', 'DS. NGALIAN RT 002/ RW 002, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205022', 'PEKALONGAN, 21 MARET 2012', 'Laki-laki', 'ISLAM', '085640010488', '2024/2025', 'MAMAN FIRMANSYAH', 'ISTIANAH', 'Buruh', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (52, 1, 1, 'M. Arfan Hashif', '2', 'GG PEMUDA GOREK WARU LOR, RT 011/ RW 007 DS. WARU LOR, KEC. WIRADESA, KAB. PEKAONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205023', 'PEKALONGAN, 11 OKTOBER 2012', 'Laki-laki', 'ISLAM', '088238345826', '2024/2025', 'M. ISLAKHUDDIN', 'SRIYATI', 'Wiraswasta', 'Mengurus Rumah Tangga', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (53, 1, 1, 'M. Faizar Rosyadi', '2', 'DUSUN 03 RT 007/ RW 003 DS. AMBOKULON, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205025', 'PEMALANG, 25 MARET 2012', 'Laki-laki', 'ISLAM', '0857 4105 6602', '2024/2025', 'TOHIRIN', 'SUTARMI', 'Perangkat Desa', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (54, 1, 1, 'M. Iqbal Najibuddin', '2', 'KALIPUCANG WETAN RT 003/ RW 002, KEC. BATANG, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205026', 'BATANG, 2 MEI 2012', 'Laki-laki', 'ISLAM', '0858 6909 9419', '2024/2025', 'H. SHOBARI', 'HJ. MURWATI', 'Wiraswasta', 'Mengurus Rumah Tangga', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (55, 1, 1, 'M. Lutfhi Romadhon', '2', 'Jalan Hasanudin Sampangan Gang 6 No,21 Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205028', 'PEKALONGAN, 23 JULI 2012', 'Laki-laki', 'ISLAM', '085842391026', '2024/2025', 'M. SAMSUL RIZAL', 'NUR ROISYIDAH', 'Wiraswasta', 'Guru', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (56, 1, 1, 'M. Mafaza Akbar', '2', 'DK. PROTO RT 017/ RW 008, DS. KALIBELUK, KEC.  WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205029', 'PEKALONGAN, 22 AGUSTUS 2012', 'Laki-laki', 'ISLAM', NULL, '2024/2025', 'IBNU HAJAR', 'RIFA KURNIASIH', 'Wiraswasta', 'Mengurus Rumah Tangga', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (57, 1, 1, 'M. Rafi Ardiansyah', '2', 'JL. KUSUMA BANGSA GG PAHLAWAN 3 RT 003/ RW 001 DS. PANJANG BARU, KEC. PEKALONGAN UTARA, KOTA PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205031', 'JAKARTA, 12 APRIL 2012', 'Laki-laki', 'ISLAM', NULL, '2024/2025', 'CAKRA', 'ZULFI ERLINA', 'Karyawan Swasta', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (58, 1, 1, 'M. Ragil Amalan', '2', 'Sidorejo Comal pemalang ', 0, 0, 0, 0, 0, 0, 0, '24250205032', 'PEMALANG, 20 November 2011', 'Laki-laki', 'ISLAM', '088226403873', '2024/2025', 'Mundhofir', 'Khikmah tul ilmi ', 'Wiraswasta', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (59, 1, 1, 'M. Salman Al farisi', '2', 'Jl madrasah, API-API, RT04 RW02 WONOKERTO KABUPATEN PEKALONGAN ', 0, 0, 0, 0, 0, 0, 0, '24250205034', 'PEKALONGAN 9 JUNI 2012', 'Laki-laki', 'ISLAM', '0813 9216 1396', '2024/2025', 'SLAMET MUSTAKIM', 'MIFTAPIYAH', 'Pedagang', 'Pedagang', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (60, 1, 1, 'M. Sholeh Ma’mun', '2', 'DS. NGALIAN RT 001/ RW 001 KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205035', 'PEKALONGAN 19 AGUSTS 2011', 'Laki-laki', 'ISLAM', '0858 0050 8371', '2024/2025', 'WASNOTO', 'IDAWATI', 'Karyawan Swasta', 'Mengurus Rumah Tangga', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (61, 1, 1, 'M. Sultan Mabruk A.', '2', 'DS. SEMUT RT 008/ RW 004 KEC. WONOKERTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205036', 'PEKALONGAN 27 OKTOBER 2011', 'Laki-laki', 'ISLAM', '0858 7828 3801', '2024/2025', 'SLAMET KHUMAEDIN', 'SABIQOH', 'Buruh', 'Guru', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (62, 1, 1, 'M. Zaidani Alfarisi', '2', 'DS. TALUN RT 001/ RW 002 KEC. TALUN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205037', 'PEKALONGAN 13 MEI 2012', 'Laki-laki', 'ISLAM', '0856 4064 3272', '2024/2025', 'AGUS IRAWAN', 'KHOIRUL MILAH', 'Sopir', 'Karyawan Swasta', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (63, 1, 1, 'M.Zidan Amandio', '2', 'KAIBAHAN,KESESI,KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205038', 'PEKALONGAN 17 MEI 2012', 'Laki-laki', 'ISLAM', '0856 4250  0267', '2024/2025', 'SURATNO', 'CARTI', 'Wiraswasta', 'Mengurus Rumah Tangga', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (64, 1, 1, 'Mayzaki Arya H.', '2', 'DESA MENGORI RT.005 / RW.OO4 KEC. PEMALANG KAB.PEMALANG KODE POS (52351)', 0, 0, 0, 0, 0, 0, 0, '24250205039', 'PEMALANG, 13 MEI 2012', 'Laki-laki', 'ISLAM', '083149376335', '2024/2025', 'TRI NOVI ANDI', 'ANTIN TRISWANTI', 'Pegawai Swasta', 'Guru', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (65, 1, 1, 'Mohammad Faizin Kafabihi', '2', 'DS. KALIPUCANG RT 002/ RW 002, KEC. BATANG, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205040', 'BATANG, 17 APRIL 2012', 'Laki-laki', 'ISLAM', '085210487948', '2024/2025', 'MOCH. WALUYO', 'KIYAT RINO WINDALU', 'Buruh', 'Mengurus Rumah Tangga', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (66, 1, 1, 'Muh. Irzam Baihaqi', '2', 'DS. GUNTUR RT 003/ RW 004 KEC. KARANGDADAP, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205041', 'PEKALONGAN, 5 JANUARI 2012', 'Laki-laki', 'ISLAM', '085643522360', '2024/2025', 'MUZAEKHAN', 'ZUHRIYAH', 'Buruh', 'Mengurus Rumah Tangga', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (67, 1, 1, 'Rama Praditya', '2', 'gg.4 jln slamet Desa Ambokulon Rt.05 Rw.03 / Kec.Comal /Kab.Pemalang Jawa Tengah/ Kode post (52353)', 0, 0, 0, 0, 0, 0, 0, '24250205042', 'BEKASI , 14 NOVEMBER 2011', 'Laki-laki', 'ISLAM', '081930544440', '2024/2025', 'SULAIMAN', 'SITI MARYAM', 'Buruh', 'Buruh', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (68, 1, 1, 'Uais Abdussami', '2', 'PANJANG WETAN GG 7 RT 001/ RW 004 KEC. PEKALONGAN UTARA,  KOTA PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205043', 'PEKALONGAN 19 AGUSTUS 2011', 'Laki-laki', 'ISLAM', '0823 2996 2162', '2024/2025', 'MUHAMMAD MUSADDAD', 'NURUL MUTMAINAH', 'Karyawan Swasta', 'Guru', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (69, 1, 1, 'M. Hildan Fa\'iz', '2', NULL, 0, 0, 0, 0, 0, 0, 0, NULL, NULL, 'Laki-laki', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (70, 1, 1, 'Ahmad Muflih Zimamul Muttaqin', '3', 'API API,WONOKERTO,KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205044', 'PEKALONGAN 2 OKTOBER 2010', 'Laki-laki', 'ISLAM', '0852 93370700', '2023/2024', 'MASTAQWA', 'MAHMUDAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (71, 1, 1, 'Ahmad Zidan Karomi', '3', 'GAPURO, RT.004/ RW.001, WARUNGASEM, BATANG, JAWA TENGAH, 51252', 0, 0, 0, 0, 0, 0, 0, '24250205045', 'PEKALONGAN, 10 MARET 2011', 'Laki-laki', 'ISLAM', '085878187061', '2023/2024', 'SLAMET JUNAIDI', 'NUR KHASANAH', 'WIRASWASTA', 'LAINNYA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (72, 1, 1, 'Aqila Ghilman Muhammad', '3', 'JL KAUMAN NO. 3, DESA CANDI, RT 005/ RW 001 KEC. BANDAR, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205046', 'BATANG 15 AGUSTUS 2011', 'Laki-laki', 'ISLAM', NULL, '2023/2024', 'KUMAIDI', 'UMI ISMIYATI', 'PETANI', 'PENJAHIT', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (73, 1, 1, 'Arfan Panggih Pratama', '3', 'BULAKAN, KEC. BELIK, KAB. PEMALANG, PROV. JAWA TENGAH', 0, 0, 0, 0, 0, 0, 0, '24250205047', 'PEMALANG, 2 OKTOER 2010', 'Laki-laki', 'ISLAM', '085225303050', '2023/2024', 'SUTRISNO', 'NUROTUL BARIYAH', 'BURUH HARIAN LEPAS', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (74, 1, 1, 'Arif Budi Prassetyo', '3', 'GANDU,COMAL,KABUPATEN PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205048', 'PEMALANG 10 DESEMBER 2010', 'Laki-laki', 'ISLAM', '081398076855', '2023/2024', 'SUKIRNO', 'WINARNI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (75, 1, 1, 'Budi Duwi Utomo', '3', 'SODONG TIMUR, RT 011/ RW 003, SODONG BASARI, BELIK, PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205049', 'PEMALANG, 115 SEPTEMBER 2010', 'Laki-laki', 'ISLAM', '0812 5006 5333', '2023/2024', 'SUHARDI', 'MUSLIKHAH', 'BURUH HARIAN LEPAS', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (76, 1, 1, 'Fajri Gegas Pratama', '3', 'BOTEKAN, RT 002/ RW 003, ULUJAMI, KABB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205051', 'PEMALANG, 17, MARET 2011', 'Laki-laki', 'ISLAM', '0858 1089 3808', '2023/2024', 'CARMADI', 'WIJAYANTI', 'KARYAWAN SWASTA', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (77, 1, 1, 'Haidar Hibban Al-Azzam', '3', 'DK. KRAJAN, DS CANDI, RT 004 RA 001 KEC. BANDAR, KAB. BATANG 51254', 0, 0, 0, 0, 0, 0, 0, '24250205052', 'BATANG, 6 SEPTEMBER 2023', 'Laki-laki', 'ISLAM', '0859 6554 7441', '2023/2024', 'MUZAMIL', 'TIM AZMIATI, S.Pd.i', 'GURU', 'GURU', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (78, 1, 1, 'Istian Mufidz Purwadinata', '3', 'PENGKOLAN,CIKARANG,KABUPATEN BEKASI', 0, 0, 0, 0, 0, 0, 0, '24250205053', 'BEKASI 29 SEPTEMBER 2010', 'Laki-laki', 'ISLAM', '0813 15340125', '2023/2024', 'IMAM ESTIANTORO', 'PURWANI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (79, 1, 1, 'Kafa Bi Ahmada Muqtada', '3', 'GUMAWANG, RT 017/ RW 006, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205054', 'PEKALONGAN, 3 JANUARI 2011', 'Laki-laki', 'ISLAM', '08586656 1311 ', '2023/2024', 'ULIL ALBAB', 'ISLAMIYAH', NULL, 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (80, 1, 1, 'M. Abi Mahasin', '3', 'PROTO,KEDUNGWUNI,KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205055', 'PEKALONGAN 29 JANUARI 2011', 'Laki-laki', 'ISLAM', '0857 4288 2696', '2023/2024', 'RUSTAM BAIHAQI', 'SRI FATINA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (81, 1, 1, 'M. Fahad Shirazy', '3', 'DK. KALIKETING, DS. KALIMOJOSARI RT 005/ RW 002, KEC.DORO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205056', 'PEKALONGAN, 8 APRIL 2011', 'Laki-laki', 'ISLAM', '081568270558', '2023/2024', 'MOH. FRIDI', 'FAKHRIYANI', 'WIRASWASTA', 'GURU', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (82, 1, 1, 'M. Fajruni’am', '3', 'ASEMDOYONG,TAMAN PEMALANG,KABUPATEN PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205057', 'PEMALANG 24 AGUSTUS 2010', 'Laki-laki', 'ISLAM', '0823 2926 8458', '2023/2024', 'ABDUL MUNIR', 'RHOHAINI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (83, 1, 1, 'M. Galank Fahmi Akyas', '3', 'PUCUNG, TIRTO, KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205058', 'PEKALONGAN 11 AGUSTUS 2011', 'Laki-laki', 'ISLAM', '0858 43314111', '2023/2024', 'M.SACHIR', 'ANNA SUZANA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (84, 1, 1, 'M. Hasbiyallah', '3', 'BLOK MUSHOLLA AL- IKHLAS, DS SILIREJO, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205059', 'PEKALONGAN, 29 AGUSTUS 2011', 'Laki-laki', 'ISLAM', '085643893277', '2023/2024', 'FALAHUDIN', 'ERNA DIANA', 'GURU', 'GURU', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (85, 1, 1, 'M. Jazilus Shofa', '3', 'DS. BADAK RT 001/ RW 006, BELIK, PEMALANG, JAWA TENGAH, 52356', 0, 0, 0, 0, 0, 0, 0, '24250205060', 'PEMALANG, 16 SEPTEMBER 2011', 'Laki-laki', 'ISLAM', '081328558256', '2023/2024', 'SUMARNO', 'UMIYATI', 'PEDAGANG', 'PEDAGANG', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (86, 1, 1, 'M. Khoirul Amir', '3', 'DS. NGALIAN RT 002/ RW 001, TIRTO, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205061', 'PEKLONGAN, 2 MARET 2011', 'Laki-laki', 'ISLAM', '0858 7956 5873', '2023/2024', 'M. SLAMET MUHLISIN', 'EVA DEWI ARIYANI', 'BURUH HARIAN LEPAS', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (87, 1, 1, 'M. Lanang Habiburrohman', '3', 'MEJAGONG, RANDUDONGKAL, PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205062', 'PEMALANG, 26 JULI 2011', 'Laki-laki', 'ISLAM', '0812 9174 0539', '2023/2024', 'MUSTAIN', 'IRYANTI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (88, 1, 1, 'M. Ma’arif Farisqi', '3', 'DS. BABALAN KIDUL, RT 007/ RW 003, KEC. BOJONG, KAB. PEKALONGAN 51156', 0, 0, 0, 0, 0, 0, 0, '24250205063', 'PEKALONGAN 16 MARET 2011', 'Laki-laki', 'ISLAM', '085691172546', '2023/2024', 'CASLARI', 'ISKOMAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (89, 1, 1, 'M. Nur Alfi Barikul Ilma', '3', 'DS. SIDOREJO, RT 008/ RW 003, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205064', 'PEKALONGAN 24 MEI 2011', 'Laki-laki', 'ISLAM', '0882 0030 00777', '2023/2024', 'NOOR TO\'AT', 'ZUKHAERIYAH', 'PENJAHIT', 'PEDAGANG', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (90, 1, 1, 'M. Rafi Alifi', '3', 'DS. KALIKETING RT 011/ RW 003, KEC. DORO, KAB. PEKLONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205065', 'PEKALONGAN 18 JANUARI 2011', 'Laki-laki', 'ISLAM', '082229240204', '2023/2024', 'MUCH. SUALIFI', 'SITI BAROKAH', 'BURUH', 'GURU', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (91, 1, 1, 'M. Rasya Kautsar', '3', 'NGALIAN,TIRTO,KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205066', 'PEKALONGAN 23 MEI 2011', 'Laki-laki', 'ISLAM', '0858 78866389', '2023/2024', 'SLAMET ABDULLAH', 'NOK ALIMAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (92, 1, 1, 'M. Rizki Mubarok', '3', 'DS. BLIGO RT 014/ RW 005, KEC. BUARAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205068', 'PEKALONGAN 16 JANUARI 2011', 'Laki-laki', 'ISLAM', NULL, '2023/2024', 'ASMI AL-HUDA', 'KHUSNUL KHOTIMAH', 'PEDAGANG', 'PEDAGANG', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (93, 1, 1, 'M. Sa\'id Agil', '3', 'CANDI,BANDAR,BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205070', 'BATANG 16 SEPTEMBER 2011', 'Laki-laki', 'ISLAM', '0856 01002829', '2023/2024', 'AHMAD LUTHFI', 'KHUMAIROH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (94, 1, 1, 'M. Syauqy', '3', 'JL. RAYA SIDOREJO GG 18, RT 007, RW 003 KECAMATAN TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205069', 'PEKALONGAN 21 NOVEMBER 2010', 'Laki-laki', 'ISLAM', '0856 4262 6565', '2023/2024', 'ROHIBUL KHOIROT', 'NURUTI', 'PERANGKAT DESA', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (95, 1, 1, 'M.Zidan Mubarok Al-Fauzi', '3', 'JL. RA KARTINI GG. 7 A NO. 8A', 0, 0, 0, 0, 0, 0, 0, '24250205071', 'PEKALONGAN 12 MARET 2011', 'Laki-laki', 'ISLAM', '082229349797', '2023/2024', 'FAUZI, S.Ag', 'HIKMAHWATI REZEKIYAH', 'WIRASWASTA', 'GURU', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (96, 1, 1, 'Rifqi Hanif Pradana', '3', 'GANDU, RT.003, RW.002, COMAL, PEMALANG, JAWA TENGAH, 52363', 0, 0, 0, 0, 0, 0, 0, '24250205073', 'PEMALANG, 01 MARET 2011', 'Laki-laki', 'ISLAM', '081325147500', '2023/2024', 'KASWANTO', 'RUSTIANI', 'LAINNYA', 'GURU', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (97, 1, 1, 'Subhan Aditya Pratama', '3', 'SUKOREJO, RT.012/ RW.006, KESESI, PEKALONGAN, JAWA TENGAH 51162', 0, 0, 0, 0, 0, 0, 0, '24250205074', 'PEKALONGAN, 08 JULI 2010', 'Laki-laki', 'ISLAM', '085212848525', '2023/2024', 'CARIM', 'SITI  KHOTIJAH', 'BURUH TANI ', 'WIRASWASTA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (98, 1, 1, 'Tzabitul Naufal', '3', 'DS. API-API RT 016/ RW 006, WONOKERTO, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205075', 'PEKALONGAN 30 JUNI 2011', 'Laki-laki', 'ISLAM', '085740869085', '2023/2024', 'TARYONO', 'NUR HAYATI', 'NELAYAN', 'BURUH', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (99, 1, 1, 'Zidni Fahmi As-Sidiqy', '3', 'DS. CANDI, BANDAR, BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205076', 'BATANG 8 APRIL 2011', 'Laki-laki', 'ISLAM', '0856 01002187', '2023/2024', 'M.HUDALLOH', 'PUJI YAROH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (100, 1, 1, 'M. Rizqy Alfin T.', '3', NULL, 0, 0, 0, 0, 0, 0, 0, NULL, NULL, 'Laki-laki', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (101, 2, 1, 'AGHIL AMARUL FATIH', '1', 'DS. MEJAGONG, KEC. RANDUDONGKAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205317', 'PEMALANG, 27 FEBRUARI 2010', 'Laki-laki', 'Islam', NULL, NULL, 'IWAN KURNIAEDII', 'NITA RAHAYU', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (102, 2, 1, 'ARKAN NAFIS HIKAM FARDANI', '1', 'DS. SODONG, KEC. BELIK, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205318', 'PEMALANG, 19 OKTOBER 2009', 'Laki-laki', 'Islam', NULL, NULL, 'DARTO', 'EEN', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (103, 2, 1, 'GHULAM KAIS NAAFI', '1', 'DS. SILIREJO, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205319', 'PEKALONGAN, 08 DESEMBER 2009', 'Laki-laki', 'Islam', NULL, NULL, 'KARNOTO', 'HARNATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (104, 2, 1, 'KAEFIN MANARUL HIDAYAT', '1', 'DS. MEJAGONG, KEC. RANDUDONGKAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205320', 'PEMALANG, 28 JUNI 2010', 'Laki-laki', 'Islam', NULL, NULL, 'JUNAEDI', 'SITI NASIKHAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (105, 2, 1, 'MUHAMMAD ANJAB ISBATUL HAQQI', '1', 'DS. CANDI, KEC. BANDAR, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205321', 'BATANG, 27 JULI 2009', 'Laki-laki', 'Islam', NULL, NULL, 'MUSYRIFIN', 'KHADIROH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (106, 2, 1, 'MUHAMMAD ASHHABIL YAMIN', '1', 'DS. TEGALDOWO, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205322', 'PEKALONGAN, 04 NOVEMBER 2010', 'Laki-laki', 'Islam', NULL, NULL, 'TRIYETNO', 'ELI MAWATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (107, 2, 1, 'MUHAMMAD HAMZAH', '1', 'DS. BLUMBANG, KEC. WONOPRINGGO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205323', 'PEKALONGAN, 06 MARET 2010', 'Laki-laki', 'Islam', NULL, NULL, 'KAFI', 'SRI YAKUTI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (108, 2, 1, 'MUHAMMAD KELVIN', '1', 'DS. KRANDON, KEC. KESESI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205325', 'JAKARTA, 04 DESEMBER 2009', 'Laki-laki', 'Islam', NULL, NULL, 'ABDUL KHAMID', 'SURYATI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (109, 2, 1, 'MUHAMMAD MUAZILUL ULUM', '1', 'DS. MESOYI, KEC. YALUN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205326', 'PEKALONGAN, 08 MEI 2010', 'Laki-laki', 'Islam', NULL, NULL, 'KASMARI', 'SRI HANDAYANI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (110, 2, 1, 'MUHAMMAD ULIL ALBAB', '1', 'DS. API-API, KEC WONOKERTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205327', 'PEKALONGAN, 23 MARET 2010', 'Laki-laki', 'Islam', NULL, NULL, 'NURIDIN', 'MAFLAKHA', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (111, 2, 1, 'MUHAMMAD SUFYAN ADZAKIRI', '1', 'DS. SILIREJO, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205328', 'PEKALONGAN, 07 OKTOBER', 'Laki-laki', 'Islam', NULL, NULL, 'SHOLEH', 'USANAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (112, 2, 1, 'MUHAMMAD IQBAL NUZULA', '1', 'DS. SENGON, KEC. SUBAH, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205329', NULL, 'Laki-laki', 'Islam', NULL, NULL, 'HERMANTO', 'YULI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (113, 2, 1, 'MUHAMMAD ZAKKY EL-SYARIF', '1', 'DS.     , KEC. BUARAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205330', 'PEKALONGAN, 14 DESEMBER 2009', 'Laki-laki', 'Islam', NULL, NULL, 'MUHAMMAD SYARIFUDIN', 'ANIQ FATHAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (114, 2, 1, 'SAIFULLAH YUSUF', '1', 'DS. GANDO, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205331', 'PEMALANG, 18 OKTOBER 2009', 'Laki-laki', 'Islam', NULL, NULL, 'SUDONO', 'UMAENI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (115, 2, 1, 'Aditya Saputra', '2', 'KARANGANYAR, GOMBONG, BELIK, PEMALANG, JAWA TENGAH, 52356', 0, 0, 0, 0, 0, 0, 0, '24250205077', 'PEMALANG, 3 DESEMBER 2008', 'Laki-laki', 'Islam', '083807212488', '2024', 'ROHIM ', 'ROHATI ', 'PETANI', 'IBU RUMAH TANGGA ', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (116, 2, 1, 'Ahmad Dahlan Danish', '2', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205333', NULL, 'Laki-laki', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (117, 2, 1, 'Amirrul Mu’minnin', '2', 'Ds. Kebojongan, RT 03 RW 02, KEC. Comal, Kab. Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205078', 'Pemalang, 2 Januari 2009', 'Laki-laki', 'Islam', '0859162534816', '2024', 'Widodo', 'Ning Purwati ', 'BURUH (TANI/PABRIK/BANGUNAN)', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (118, 2, 1, 'Ibrahim Mufidz', '2', 'WONOKERTO WETAN, RT 002 RW 001, KEC. WONOKERTO, KAB. PEKALONGAN 51153', 0, 0, 0, 0, 0, 0, 0, '24250205079', 'PEKALONGAN, 15 MARET 2009', 'Laki-laki', 'Islam', '081548166799', '2024', 'MASROKHAN', 'ISNAWATI', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (119, 2, 1, 'M. Alfian Nizar', '2', 'sembung jambu, bojong, rt11, rw03, jawa tengah, pekalongan,bojong', 0, 0, 0, 0, 0, 0, 0, '24250205080', 'pekalongan,13 Septemer 2008', 'Laki-laki', 'Islam', '0882 2884 5154', '2024', 'Muhammad Imron', 'siti khotijah ', 'PEDAGANG', 'PEDAGANG', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (120, 2, 1, 'M. Hadik Al Yamani', '2', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205332', NULL, 'Laki-laki', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (121, 2, 1, 'M. Nafadz Amruhu', '2', 'Jl flamboyan kadipaten 07/02 wiradesa pekalongan jawa tengah', 0, 0, 0, 0, 0, 0, 0, '24250205081', 'Pekalongan 26 MEI 2009', 'Laki-laki', 'Islam', NULL, '2024', NULL, NULL, NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (122, 2, 1, 'M. Syafaat Maulidin', '2', 'Sili Rejo RT,rw 009 .002 kec.tirto kabupaten pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205083', 'Pekalongan 21 MARET 2009', 'Laki-laki', 'Islam', '085713616253', '2024', 'Cholidin', 'Lismia hastuti', 'BURUH (TANI/PABRIK/BANGUNAN)', 'BURUH (TANI/PABRIK/BANGUNAN)', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (123, 2, 1, 'M. Thoriqun Naja', '2', 'KERTOHARJO,PEKALONGAN SELATAN,KOTA PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205084', 'PEKALONGAN 20 JUNI 2009', 'Laki-laki', 'Islam', '0823 26669107', '2024', 'HALIMI', 'ISRIYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (124, 2, 1, 'M. Zidni Ilma Syafi\'', '2', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205086', 'Pekalongan 13 JULI 2009', 'Laki-laki', 'Islam', '0857 4183 8126', '2024', 'Khaerul anwar', 'MUTMAINAH ', 'BURUH (TANI/PABRIK/BANGUNAN)', 'GURU/DOSEN', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (125, 2, 1, 'Nafi’ Maulana', '2', 'PABEAN,PEKALONGAN UTARA,KOTA PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205087', 'PEKALONGAN 19 JANUARI 2009', 'Laki-laki', 'Islam', '085741758813', '2024', 'RIFAIN', 'SITI KHOTIMAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (126, 2, 1, 'Rifki Marselo Bahtiar', '2', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205334', NULL, 'Laki-laki', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (127, 2, 1, 'Ahmad Alfa Khamdani', '3', 'SIDOREJO, KEDAWUNG, KECAMATAN COMAL, KABUPATEN PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205090', 'PEMALANG 28 APRIL 2008', 'Laki-laki', 'ISLAM', '0888 02794751', '2023', 'ABDUL KHOLIK', 'SIAMATUN', 'WIRASWASTA', 'WIRASWASTA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (128, 2, 1, 'Annafick Zacky Kistiandika', '3', 'NGALIAN,TIRTO,KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205091', 'KLATEN 23 NOVEMBER 2007', 'Laki-laki', 'ISLAM', '0858 70127156', '2023', 'KISNOTO', 'NURTIKA SARI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (129, 2, 1, 'M. Agil El Kamali', '3', 'WARU LOR,WIRADESA,KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205092', 'PEKALONGAN 24 APRIL 2008', 'Laki-laki', 'ISLAM', '0856 41382066', '2023', 'KHUDLORI', 'INTISA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (130, 2, 1, 'M. Fajar Ikhsan', '3', 'PROTO RT 002/ RW 003, KEDUNGWUNI, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205093', 'PEKALONGAN, 16 OKTOBER 2008', 'Laki-laki', 'ISLAM', '085803651159', '2023', NULL, 'NOK IMAROH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (131, 2, 1, 'M. Gemphur Panji Angkoro', '3', 'NGALIAN,TIRTO,KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205094', 'PEKALONGAN 20 FEBRUARI 2007', 'Laki-laki', 'ISLAM', '0857 47144531', '2023', 'M.ION MARDIYONO', 'ZILATIN', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (132, 2, 1, 'M. Krisna', '3', 'RANDU DONGKAL,KEC.RANDU DONGKAL,KABUPATEN PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205095', 'PEMALANG 2 APRIL 2008', 'Laki-laki', 'ISLAM', '0831 66775163', '2023', 'SHODIKIN', 'TITI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (133, 2, 1, 'M. Nadhim', '3', 'KAYUGERITAN,KARANGANYAR,KABUPATEN PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205096', 'PEKALONGAN 11 NOVEMBER 2007', 'Laki-laki', 'ISLAM', '0858 69272008', '2023', 'TAMRIN', 'AHILAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (134, 2, 1, 'Tubagus Fahmi', '3', 'PESUCEN,PETARUKAN,KABUPATEN PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205097', 'PEMALANG 16 SEPTEMBER 2008', 'Laki-laki', 'ISLAM', '0859 34993152', '2023', 'TIMBUL', 'CICI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (135, 1, 1, 'ADHWA NAFISATUN NABILA', '1', 'DS. KALIBELUK, KEC. WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205353', 'BATANG, 21 NOVEMBER 2013', 'Perempuan', 'Islam', NULL, NULL, 'ASKHOROHIM', 'SRI HARTATIK', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (136, 1, 1, 'ADIBATU QORII AINAA', '1', 'DS. DEMANGHARJO, KEC. WARUREJA, KAB. TEGAL', 0, 0, 0, 0, 0, 0, 0, '24250205351', 'TEGAL, 17 JUNI 2013', 'Perempuan', 'Islam', NULL, NULL, 'M. DALHAR MUNAWIR', 'SRI SAMPROTUL AUFA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (137, 1, 1, 'AILEEN ANGELA MAULANA', '1', 'KARANGDADAP, PEALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205374', 'PEKALONGAN, 10 DESEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'LUKMI MAULANA', 'IMUSHODAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (138, 1, 1, 'ALAYYA DESTIARA RISTRI', '1', 'DS. KAUMAN, KEC. PANINGGARAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205360', 'PEKALONGAN, 06 DESEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'TRI HUSODO', 'RISALATUL MUFIDAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (139, 1, 1, 'ALFI AIDA ZAMZAMI', '1', 'DS. MEJAGONG, KEC. RANDUDONGKAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205344', 'PEKALONGAN, 03 DESEMBER 2013', 'Perempuan', 'Islam', NULL, NULL, 'MAFTUKHIN', 'ISTIHANAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (140, 1, 1, 'ALYA PUTRI ISTIQOMAH', '1', 'DS. KALIPUCANG, KEC. BATANG, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205350', 'BATANG, 05 MARET 2013', 'Perempuan', 'Islam', NULL, NULL, 'MUH. SHOLEH', 'EKA ANDRAYANI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (141, 1, 1, 'ANISA AZ-ZAHRAH', '1', 'DS. SIDOREJO, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205337', 'PEMALANG, 22 DESEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'AHMAD SHOLIKHIN', 'MANISA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (142, 1, 1, 'ASHIILAH ZUHROH', '1', 'SIDOREJO, COMAL, PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205372', 'PEMALANG, 05 NOVEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'CARIMAN', 'ERLINA', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (143, 1, 1, 'ASSYIFA YASMIN QOLBIYAH', '1', 'WATESALIT, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205370', 'BATANG, 03 SEPTEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'MURTADHO', 'MUKTI ASIH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (144, 1, 1, 'AZKYA TRIDA SAFIRA', '1', 'KURIPAN LOR, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205343', 'PEKALONGAN, 21 DESEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'SYAHRUL HUDA', 'TRI PAHLAWANI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (145, 1, 1, 'BILQOS NAJMA SURAYA', '1', 'DS. REMBUN, KEC. SIWALAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205347', 'PEKALONGAN, 21 NOVEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'ABDUL HARIS', 'NUNING MASITOH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (146, 1, 1, 'DINA ZAHROTUN NISA\'', '1', 'DS.MENGUNENG, KEC. WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205364', 'BATANG, 28 SEPTEMBER 2013', 'Perempuan', 'Islam', NULL, NULL, 'KASMUDI', 'NUR ALFIYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (147, 1, 1, 'DINAR KURNIA RAMADHANI', '1', 'DS. DADIREJO BARAT, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205342', 'BEKASI, 26 JULI 2012', 'Perempuan', 'Islam', NULL, NULL, 'ROCHANI', 'MUSTIKAWATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (148, 1, 1, 'ELZA ADELIA ZULFA', '1', 'GUMAWANG, WIRADESA, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205376', 'PEKALONGAN, 01 NOVEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'SLAMET SURIP', 'NUR FADLILAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (149, 1, 1, 'FAIQOH HIMMATUL HUSNA', '1', 'TENGENGKULON, SIWALAN, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205373', 'PEKALONGAN, 24 FEBRUARI 2013', 'Perempuan', 'Islam', NULL, NULL, 'WIJAYANTO', 'NUR KHASANAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (150, 1, 1, 'FATIKHATURRIZQI AULIYA', '1', 'DS. KALIBELUK, KEC. WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205349', 'PEKALONGAN, 30 SEPTEMBER 2013', 'Perempuan', 'Islam', NULL, NULL, 'SHOBIRIN', 'TRIYANI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (151, 1, 1, 'FITRI MAULIDA FADILAH', '1', 'DS. SIDOREJO, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205346', 'PEMALANG, 14 FEBRUARI 2013', 'Perempuan', 'Islam', NULL, NULL, 'ABDUL FADZIL', 'TRI JUNIATI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (152, 1, 1, 'GIZZA ALENA AZ-ZAHRA', '1', 'DS. SEMUT, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205345', 'PEKALONGAN 14 OKTOBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'RIYANTO', 'KUMAEROH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (153, 1, 1, 'HALIMA TUSSA DIYAH', '1', 'DS. DEPOK, KEC. KANDEMAN, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205336', 'BATANG, 10 MEI 2013', 'Perempuan', 'Islam', NULL, NULL, 'SUKIRNO', 'PAROKHA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (154, 1, 1, 'HANINDA AULIA ZULFA', '1', 'DS. PESUCEN, KEC. PETARUKAN, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205335', 'PEMALANG, 04 APRIL 2013', 'Perempuan', 'Islam', NULL, NULL, 'MULYONO', 'SULASTRI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (155, 1, 1, 'HILDA ZAHROTUN NAJWA', '1', 'DS. GOMBONG, KEC. BELIK, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205358', 'PEMALANG, 25 DESEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'TAFSIRUDIN', 'YULIANI SAFITRI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (156, 1, 1, 'ICHDA ADIBATUL ULYA', '1', 'DS. KALIPUCANG, KEC. BATANG, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205354', 'BATANG, 24 APRIL 2013', 'Perempuan', 'Islam', NULL, NULL, 'NUR HUDA', 'SITI UMI SOLICHA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (157, 1, 1, 'IFFANA ZAHIRATUL MAULIDA', '1', 'DS. KEMPLONG, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205367', 'PEKALONGAN, 04 FEBRUARI 2013', 'Perempuan', 'Islam', NULL, NULL, 'M. TOHIRIN', 'ISTIKHAROH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (158, 1, 1, 'IQLIMA AIRA NISWA', '1', 'MEDONO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205355', 'PEKALONGAN, 08 JUNI 2013', 'Perempuan', 'Islam', NULL, NULL, 'HEDI UTOMO', 'INDAH KARTIKA SARI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (159, 1, 1, 'IZZATUL ULFA', '1', 'DS. KARANGDADAP, KEC. KARANGDADAP, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205361', 'PEKALONGAN, 29 SEPTEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'MALIKHIN', 'NUR TADZIFAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (160, 1, 1, 'KANZA NAIFATUL ISLAH', '1', 'PENDOWO, BODEH, PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205377', 'PEMALANG, 15 DESEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'AHMAD DAROJI', 'MURNI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (161, 1, 1, 'KHALUNA ZAHROTUS SYITA', '1', 'WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205341', 'BATANG, 10 MARET 2013', 'Perempuan', 'Islam', NULL, NULL, 'SLAMET RIYADI', 'EVA SALMAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (162, 1, 1, 'MEILY NORMA NABILA', '1', 'DS.SIDOREJO, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205348', 'PEKALONGAN, 29 MEI 2013', 'Perempuan', 'Islam', NULL, NULL, 'BILAL AWALUDIN', 'MUKHITUN', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (163, 1, 1, 'MIRNA', '1', 'DS. KALIPUCANG WETAN, KEC. BATANG, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205363', 'BANTEN, 13 MEI 2013', 'Perempuan', 'Islam', NULL, NULL, 'MUNIR', 'SUKIYAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (164, 1, 1, 'NALA NI\'MAL MAULA', '1', 'DS. JAJARWAYANG, KEC. BOJONG, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205368', 'BATANG, 13 OKTOBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'KHAMIM SALAM', 'UZLIFATUL JANAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (165, 1, 1, 'NAQIYA KHILYATUN NAJAH', '1', 'DS. MEJAGONG, KEC. RANDUDONGKAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205359', 'PEMALANG, 10 MARET 2013', 'Perempuan', 'Islam', NULL, NULL, 'MAULANA IRHAM', 'MA\'RIFAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (166, 1, 1, 'NAURA HASNA ALZAENA', '1', 'WATESALIT, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205362', 'BATANG, 11 OKTOBER 2013', 'Perempuan', 'Islam', NULL, NULL, 'M. AL-AMIN', 'MURSALINAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (167, 1, 1, 'NAZILA KAMILATUL JINAN', '1', 'DS. SASTRODIRJAN, KEC. WONOPRINGGO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205352', 'PEKALONGAN, 313 NOVEMBER 2013', 'Perempuan', 'Islam', NULL, NULL, 'CASLARI', 'MUNASIAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (168, 1, 1, 'OLIFFIA HASANAH', '1', 'DS. GOMBONG, KEC. BELIK, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205357', 'PEMALANG, 13 AGUSTUS 2013', 'Perempuan', 'Islam', NULL, NULL, 'SARNO', 'ISAH YULIATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (169, 1, 1, 'PUTRI ADELIZIA PRIBADI', '1', 'DS. PROTO, KEC. KEDUNGWUNI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205356', 'PEKALONGAN, 17 JUNI 2013', 'Perempuan', 'Islam', NULL, NULL, 'IZZAH PRIBADI', 'USRIYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (170, 1, 1, 'QISYA KALILA', '1', 'DS. SUMUR JOMBLANG BOGO, KEC. BOJONG, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205365', 'PEKALONGAN, 16 OKTOBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'SUSILO', 'SISKA HARUMIATI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (171, 1, 1, 'SAFIRA AZ-ZAHRAH', '1', 'KRAPYAK, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205339', 'PEKALONGAN, 13 DESEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'EKO YULIANTO', 'SRI ANNISA', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (172, 1, 1, 'SALWA SALSABILA', '1', 'DS. SUSUKAN, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205338', 'PEMALANG, 12 SEPTEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'DODI HARIANTO', 'SUNAH MARSINTA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (173, 1, 1, 'SEPTI AENUN MUNASIFAH', '1', 'DS. SIDOREJO, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205366', 'PEMALANG, 15 SEPTEMBER 2012', 'Perempuan', 'Islam', NULL, NULL, 'SUBANDRIYO', 'ANA LAILATUL KH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (174, 1, 1, 'TSANIA QOTRUNNADA', '1', 'DS. SIDOREJO, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205369', 'PEMALANG, 02 APRIL 2013', 'Perempuan', 'Islam', NULL, NULL, 'NUR HADI', 'KHUZAIYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (175, 1, 1, 'YASMIN IZ ZAYANI', '1', 'BOJONG, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205371', 'PEKALONGAN, 19 APRIL', 'Perempuan', 'Islam', NULL, NULL, 'M. IQBAL NOTOATMOJO', 'SULISTYANA', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (176, 1, 1, 'Aisha Mughny Salikha', '2', 'Pakes Putih, Kedungwuni, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205098', 'Pekalongan, 01 Januari 2012', 'Perempuan', 'Islam', '6285700135263', '2024', 'Bpk Risanto', 'Nur Atikah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (177, 1, 1, 'Aisyah Qotrunnada', '2', 'Bodeh,Bodeh, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205099', 'Pekalongan, 15 Maret 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Ahmad Subkhi', 'Arini', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (178, 1, 1, 'Aleesya Diah Oktaviani', '2', 'Sarwodadi, Comal, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205100', 'Pemalang, 02 Oktober 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Udi Haryanto', 'Nur Aini', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (179, 1, 1, 'Amal Afia Ahla', '2', 'Kalilembu, Karangdadap, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205101', 'Pekalongan, 22 Oktober 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Wahyudin', 'Samiah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (180, 1, 1, 'Arifatul Khoiriyah', '2', 'Gumelar, Karangdadap, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205102', ' Pekalongan, 23 Desember 2011', 'Perempuan', 'Islam', '628895461935', '2024', 'Bpk Fathur Rohman', 'Rofiah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (181, 1, 1, 'Arumey Laila Aisyah', '2', 'Rembun, Siwalan, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205103', 'Pekalongan, 16 Februari 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk M Ishaq', 'Zaidatul Rizkiyah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (182, 1, 1, 'Azizatul Fitroh', '2', 'Ketandan, Wiradesa, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205104', 'Pekalongan, 30 Aguatus 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Parnoto', 'Siti Khusnul Atiqoh', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (183, 1, 1, 'Azkia Nawafilla F', '2', 'Dororejo, Doro, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205105', 'Pekalongan, 11 November 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Fauzi', 'Any Sugesti', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (184, 1, 1, 'Azqia Dewi Nafisah', '2', 'Gombong, Belik, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205106', 'Pemalang, 07 Desember 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Edi Ahid Sarwono', 'Minal Iswatun', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (185, 1, 1, 'Azzahra Kayla P', '2', 'Ketandan, Wiradesa, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205107', 'Pekalongan, 11 Juni 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Widiono', 'Tarmi', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (186, 1, 1, 'Bahjatus Saniyyah', '2', 'Watesalit, Batang, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205108', 'Batang, 15 Desember 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Arwan', 'Musdalifah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (187, 1, 1, 'Della Nurul Aini', '2', 'Mejasem, Siwalan, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205109', 'Pekalongan, 25 April 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Suprito', 'Umi Kulsum', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (188, 1, 1, 'Diah Ayu Musyarifah', '2', 'Sidorejo, Warungasem, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205110', 'Batang, 29 Januari 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Kusnan ', 'Khairiyah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (189, 1, 1, 'Fahira Aulia Ramadani', '2', 'Kedungwuni, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205111', 'Pekalongan, 10 Agustus 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Faizin', 'Wasturah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (190, 1, 1, 'Fairus Mudhiah Jinan', '2', 'Wonoyoso, Buaran, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205112', 'Pekalongan, 02 Agustus 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Aminudin', 'Nur Liana', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (191, 1, 1, 'Fiqta Luqiana Maula', '2', 'Guntur, Karangdadap, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205113', 'Pekalongan, 16 Desember 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Turmuslim', 'Pariyem', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (192, 1, 1, 'Gendhis Shiibaa Aqilah', '2', 'Karang Sembung, Taman, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205114', 'Tegal, 26 Mei 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Slamet Abidin', 'Wahyuni', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (193, 1, 1, 'Imroatul Aqila R', '2', 'Wonokroma, Comal, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205115', 'Pekalongan, 17 Aguatus 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Yusuf Supratomo', 'Gini', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (194, 1, 1, 'Indah Aliyatun N', '2', 'Sidorejo, Doro, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205116', 'Pekalongan, 20 Juni 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Solokhin ', 'Murniyah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (195, 1, 1, 'Janati Alia Az zahra', '2', 'Sukorejo, Kesesi, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205117', 'Pekalongan, 06 Februari 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Nurul Alim', 'Siti Fatechah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (196, 1, 1, 'Jawana Najwa P', '2', 'Ponolawen, Kesesi, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205118', 'Pekalongan, 17 April 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Moh Jaohar', 'Winda Yati', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (197, 1, 1, 'Khafifah Nariswari', '2', 'Kebojongan, comal, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205119', 'Pemalang, 16 juni 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Saeful', 'Duriah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (198, 1, 1, 'Meliana syafitri', '2', 'Kalibeluk, Warungasem, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205120', 'Pekalongan, 09 Juli 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk M Fuad', 'Tatik Khusifah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (199, 1, 1, 'Nabila Rihdatul A', '2', 'Kedong Kebo, Karangdadap, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205121', 'Pekalongan, 17 Oktober 2012', 'Perempuan', 'Islam', '6285777816601', '2024', 'Bpk Khafidzin', 'Komilah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (200, 1, 1, 'Nabilatuz Zahro', '2', 'Silirejo, Tirto, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205122', 'Pekalongan, 08 April 2012', 'Perempuan', 'Islam', '6285640206393', '2024', 'Bpk Nurudin [ALM]', 'Dalekha', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (201, 1, 1, 'Nadia Syarifa', '2', 'Sidomulyo, Kesesi, pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205123', 'pekalongan, 29 Agustus 2011', 'Perempuan', 'Islam', '6285803465170', '2024', 'Bpk Multazam', 'Siti Khaeriyah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (202, 1, 1, 'Nadin Aqila Salma', '2', 'Karangsari, Bojong, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205124', 'Pekalongan, 20 November 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Subkhi', 'Siti Ulfa', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (203, 1, 1, 'Nafisatul Karimah', '2', 'Sapugarut, Buaran, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205125', 'Pekalongan, 15 Juli 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Mafruhin', 'Nok Laili', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (204, 1, 1, 'Nailull Shofa Nura', '2', 'Sapugarut, Buaran, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205126', 'Pekalongan, 17 Oktober 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Saeful Bahri', 'Milatuzulfa', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (205, 1, 1, 'Naura Adzkia Syafa', '2', 'Cangkring, Siwalan, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205127', 'Pekalongan, 16 Oktober 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Warjuki', 'Siti Farida', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (206, 1, 1, 'Nayla Aleefa Rahma', '2', 'Perumahan BKI, Sukatani, Bekasi ', 0, 0, 0, 0, 0, 0, 0, '24250205128', 'Batang, 16 November 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk M Naf\'an ', 'Widyawati', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (207, 1, 1, 'Nayla Tazkiatul J', '2', 'Gombong, Belik, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205129', 'Pemalang, 18 September 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Tohir', 'Liswatun', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (208, 1, 1, 'Nayla Arzaqina', '2', 'Sidorejo, Comal, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205130', 'Pemalang, 07 Desember 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Muh Arifin', 'Nur Yati', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (209, 1, 1, 'Nasyita Vella A', '2', 'Puwosari, Comal, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205131', 'Pemalang, 17 Juni 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Wagiyo', 'Rustiatun', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (210, 1, 1, 'Nazilatul Maghfiroh', '2', 'Mesoyi, Talun, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205132', 'Pekalongan, 11  Mei 2012', 'Perempuan', 'Islam', '62895363132300', '2024', 'Bpk Mujtaid ', 'Siti Kunipah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (211, 1, 1, 'Nikeisha Husna K', '2', 'Sikayu, Comal, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205133', 'Pemalang, 20 Agustus 2011', 'Perempuan', 'Islam', '6285865832783', '2024', 'Bpk Slamet Riyadi', 'Turjanah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (212, 1, 1, 'Ni\'matul Afiyah', '2', 'Sawangan, Doro, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205134', 'Pekalongan, 06 Desember 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Saronto', 'Izmimatul Khasanah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (213, 1, 1, 'Nuril Maulida K', '2', 'Karanggondang, Karanganyar, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205135', 'Pekalongan, 22 Februari 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Aguspurwanto', 'Khasanah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (214, 1, 1, 'Nurin Najwa A', '2', 'Silumbung, Doro, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205136', 'Pekalongan, 17 April  2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Caslani', 'Imarotul K', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (215, 1, 1, 'Qurrotul Aini', '2', 'Jrebeng Kembang, Karangdadap, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205137', 'Pekalongan, 07 Juli 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Barori', 'Nisfu Laila Ikromah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (216, 1, 1, 'Najwa Naema Putri', '2', 'Kali Salak, Warungasem, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205138', 'Batang, 26 Juni 2012', 'Perempuan', 'Islam', NULL, '2024', 'Imatung Dipo', 'Rustianah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (217, 1, 1, 'Refa Syifaur Rahma', '2', 'Tegalsari Timur, Ampelgading, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205139', 'Pemalang 13 Desember 2011', 'Perempuan', 'Islam', '6285643239585', '2024', 'Bpk Fathusani', 'Sri Retno Madyaningsih', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (218, 1, 1, 'Safina Annajah', '2', 'Sidorejo, Warungasem, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205140', 'Batang, 27 Desember 2011', 'Perempuan', 'Islam', '6282328298170', '2024', 'Bpk Nasta\'in', 'Mufidayani', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (219, 1, 1, 'Sayra Iszam Junita', '2', 'Galang Pengampon, Kedungwuni, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205141', 'Pekalongan, 14 Juni 2012', 'Perempuan', 'Islam', NULL, '2024', 'Yalzam Muhta', 'Istiqomah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (220, 1, 1, 'Sabrina Anindya N', '2', 'Bojong, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205142', 'Pekalongan, 05 Desember 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk M. Untung', 'Krutiyowati', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (221, 1, 1, 'Syakila Putri A', '2', 'Sumur Gesing, Taman, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205143', 'Pemalang, 29 Maret 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Durino', 'Ucu', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (222, 1, 1, 'Shofi Salsabila', '2', 'Wadukaran, Wonopringgo, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205144', 'Pekalongan, 17 Mei 2012', 'Perempuan', 'Islam', '62882006173613', '2024', 'Bpk M. Abdullah', 'Mahmudah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (223, 1, 1, 'Zalva Zakiyatul Khilda', '2', 'Gombong, Belik, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205146', 'Pemalang, 19 Juli 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Edi Susanto', 'Sri Rohyatun', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (224, 1, 1, 'Zayyin Miladia Putri', '2', 'Karangjati, Wiradesa, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205147', 'Pekalongan, 03 Juli 2011', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Taruno', 'Mabruroh', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (225, 1, 1, 'Zukhruf Libya Mayana Putri', '2', 'Pasirsari, Tirto, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205148', 'Pekalongan, 22 Februari 2012', 'Perempuan', 'Islam', NULL, '2024', 'Bpk Priyanto ', 'Rina Saroh', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (226, 1, 1, 'Nindya Nila Salma', '2', 'Tanjung Tirto, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205149', 'Pekalongan, 28 April 2012', 'Perempuan', 'Islam', NULL, '2024', 'M. Slamet Kistomo', 'Salamah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (227, 1, 1, 'Afika Fina Nadia T.', '3', 'Sumur Jomblang Bogo, Bojong, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205150', 'Pekalongan, 17 Oktober 2010', 'Perempuan', 'Islam', '6285642600097', '2023', 'Bpk Mahmud Sulaiman', 'Sri Hastuti', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (228, 1, 1, 'Amanda Karina S', '3', 'Bligorejo, Doro, Pekalongan ', 0, 0, 0, 0, 0, 0, 0, '24250205151', 'Pekalongan, 11 Mei 2011', 'Perempuan', 'Islam', '628818587720', '2023', 'Bpk Aminudin', 'Faizatir Rohmah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (229, 1, 1, 'Anggita Oktavia fahnur', '3', 'Kalibeluk, Warungasem, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205152', 'Batang, 18 Oktober 2011', 'Perempuan', 'Islam', '6281212749315', '2023', 'Bpk Mustofa', 'Nurmawati', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (230, 1, 1, 'Anisa Ainnur Amalia', '3', 'Jrebeng Wetan, Karangdadap, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205153', 'Pekalongan, 12 Februari 2011', 'Perempuan', 'Islam', '6285866488561', '2023', 'Bpk Nur Cahyo', 'Atik Purwati', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (231, 1, 1, 'Aqilla Zakiya Al- Firdausa', '3', 'Silirejo, Tirto, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205154', 'Pekalongan, 28 Desember 2011', 'Perempuan', 'Islam', '6285640722160', '2023', 'Bpk Tarmono', 'Tina', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (232, 1, 1, 'Ardita Zunurufi A', '3', 'Kalibeluk, Warungasem, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205155', 'Batang, 13 Juni 2011', 'Perempuan', 'Islam', '6285643136913', '2023', 'Bpk Ahmad Su\'ud', 'Umi Yusro', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (233, 1, 1, 'Ataniyaa Arwa M', '3', 'Masin, Warungasem, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205156', 'Batang, 16 Juni 2011', 'Perempuan', 'Islam', '6285647221464', '2023', 'Bpk Aminunudin', 'Ena', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (234, 1, 1, 'Citra Ayu Cahyani', '3', 'Asemdoyong, Taman, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205157', 'Pemalang, 14 Desember 2010', 'Perempuan', 'Islam', NULL, '2023', 'Hermawan', 'Watimah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (235, 1, 1, 'Devi Dini yanti', '3', 'Jrebeg Kembang, Karangdadap, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205158', 'Pekalongan, 19 Desember 2010 ', 'Perempuan', 'Islam', NULL, '2023', 'Bpk Slamet Waluyo', 'Dewi Murni', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (236, 1, 1, 'Dinda Vinka Azalea', '3', 'Kebonagung, Kajen, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205159', 'Pekalongan, 13 Agustus 2011 ', 'Perempuan', 'Islam', '6285842556208', '2023', 'Bpk Sunardi', 'Titis Wioli Astuti', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (237, 1, 1, 'Fadia Fatma Asih', '3', 'Pantirejo, Kesesi, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205160', 'Pekalongan, 12 Mei 2011', 'Perempuan', 'Islam', '6285712147662', '2023', 'Bpk Rois', NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (238, 1, 1, 'Farah Salsabila', '3', 'Silirejo, Tirto, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205161', 'Depok, 05 Maret 2011', 'Perempuan', 'Islam', '6285606823120', '2023', 'Bpk Kistari', 'Winarsih', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (239, 1, 1, 'Fatimatuzzahrah', '3', 'Pedawang, Karanganyar, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205162', 'Pekalongan, 01 November 2010', 'Perempuan', 'Islam', '6285691248700', '2023', 'Bpk Tomori Ahmad Hadi', 'Muhayati', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (240, 1, 1, 'Ghoitsal Matsaniya', '3', 'Tirto, Pekalongan Barat, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205163', 'Pekalongan, 17 September 2011', 'Perempuan', 'Islam', '6287830991589', '2023', 'Bpk Muchlisin', 'Ma\'muroh', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (241, 1, 1, 'Hafizha Atha Nazhifa', '3', 'Delegtukang, Wiradesa, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205164', 'Pekalongan, 04 Mei 2011', 'Perempuan', 'Islam', '628995208302', '2023', 'Bpk Slamet Tutur ', 'Tatik Eka Maryati', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (242, 1, 1, 'Hanna Kayyis', '3', 'Paesan Selatan, Kedungwuni, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205165', 'Pekalongan, 18  Mei 2011', 'Perempuan', 'Islam', '6282133700261', '2023', 'Bpk Khoirul Anam', 'Sri Damayanti', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (243, 1, 1, 'Iktafa Althaf Syauqila', '3', 'Siwalan, Wiradesa, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205166', 'Pekalongan, 07 Mei 2011', 'Perempuan', 'Islam', '6287780131358', '2023', 'Bpk Bagus  Permana P', 'Nurul Istiqomah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (244, 1, 1, 'Inas Tabriz Huwaida', '3', 'Krapyak, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205167', 'Pekalongan, 25 Mei 2011 ', 'Perempuan', 'Islam', '6285877044020', '2023', 'Bpk Abu Bakar ', 'Aini Zulfa', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (245, 1, 1, 'Indy Aulia Rahma', '3', 'Krompeng, Talun, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205168', 'Batang, 14 April 2011', 'Perempuan', 'Islam', '6285867905251', '2023', 'Bpk Yudi Eryanto', 'Rismaya', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (246, 1, 1, 'Intan Musyarofatul Maulida', '3', 'Galang Pengampon, Wonopringgo, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205169', 'Pekalongan, 28 Desember 2010', 'Perempuan', 'Islam', '6285883667256', '2023', 'Bpk Abdul Rokhim', 'Masruroh', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (247, 1, 1, 'Intan Nur Aini', '3', 'Capgawen Utara, Kedungwuni, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205170', 'Pekalongan, 14 April 2011', 'Perempuan', 'Islam', '6285867955251', '2023', 'Bpk Yudi Eryanto', 'Masruroh', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (248, 1, 1, 'Itsna Sawwa Annahya', '3', 'Timbang Reja, Labaksiu, Tegal', 0, 0, 0, 0, 0, 0, 0, '24250205171', 'Tegal, 04 Mei 2011', 'Perempuan', 'Islam', '6285642528292', '2023', 'Bpk Challmi', 'Fia Fauziyana', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (249, 1, 1, 'Jessica Vanela', '3', 'Noyontaan, Pekalongan ', 0, 0, 0, 0, 0, 0, 0, '24250205172', 'Pekalongan, 22 Mei 2011', 'Perempuan', 'Islam', '6282325557447', '2023', 'Bpk Rahono ', 'Tinggal Ningsih', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (250, 1, 1, 'Khoiru Syifa', '3', 'Sukorejo, Kesesi, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205173', 'Pemalang, 27 Oktober 2010', 'Perempuan', 'Islam', '6287889893936', '2023', 'Bpk Sutiyono', 'Casripah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (251, 1, 1, 'Kuny Malihah Rosyidah', '3', 'Sukorejo, Kesesi, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205174', 'Pekalongan, 30 Oktober 2010', 'Perempuan', 'Islam', '6282223314129', '2023', 'Bpk M Solikhin', 'Dikronah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (252, 1, 1, 'Lidya Alifa', '3', 'Sarwodadi, Comal, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205175', 'Pemalang, 16 Januari 2012', 'Perempuan', 'Islam', '6281227206491', '2023', 'Bpk Amir', 'Nur Salamah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (253, 1, 1, 'Luckiana Chalwa', '3', 'Candi, Bandar, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205176', 'Batang, 29 April 2012', 'Perempuan', 'Islam', '6287848874179', '2023', 'Bpk Muflikhun', 'Yulianti', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (254, 1, 1, 'Luluk Arbaniah', '3', 'Kalibeluk, Warungasem, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205177', 'Batang, 17 Juli 2011', 'Perempuan', 'Islam', '6285221186392', '2023', 'Bpk Nasikhin', 'Casmuti', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (255, 1, 1, 'Luluk Fatimatuz Zahra', '3', 'Lolong, Karanganyar, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205178', 'Pekalongan, 06 April 2011', 'Perempuan', 'Islam', '6281228290169', '2023', 'Bpk Triyono', 'Ernaeni', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (256, 1, 1, 'Mia Aqila Rachaman', '3', 'Kemplong, Wiradesa, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205179', 'Pekalongan, 24 Oktober 2011', 'Perempuan', 'Islam', '6285600467679', '2023', 'Bpk M Arif Rachman', 'Santi Mawarsih', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (257, 1, 1, 'Moza Zulyana Putri', '3', 'Rembul, Randudongkal, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205180', 'Pemalang, 31 Juli 2010', 'Perempuan', 'Islam', '6283873106235', '2023', 'Bpk Dahori', 'Ummu Istikharoh', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (258, 1, 1, 'Nabila Nur Azzahra', '3', 'Sengon, Subah, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205181', 'Batang, 26 Januari 2011', 'Perempuan', 'Islam', '6282328749315', '2023', 'Bpk Winarsih', 'Winarsih', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (259, 1, 1, 'Nadhifa Khanza Ghina', '3', 'Kalijoyo, Kajen, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205182', 'Pekalongan, 08 Februari 2011', 'Perempuan', 'Islam', '6285716064200', '2023', 'Bpk Cahyadi', 'Wialimah', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (260, 1, 1, 'Nadhifa Nur Akmalia', '3', 'Podosugih, Pekalongan Barat, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205183', 'Pekalongan, 14 Januari 2011', 'Perempuan', 'Islam', '6287831956248', '2023', 'Bpk Momod', 'Eliserti Umma', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (261, 1, 1, 'Naila Alifatun Nasywa', '3', 'Simbang, Kesesi, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205185', 'Pekalongan, 18 Maret 2011', 'Perempuan', 'Islam', NULL, '2023', 'Bpk. Atang Sutriono', 'Siti Zumrotun', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (262, 1, 1, 'Naila Ni’matul Aula', '3', 'Plumbungan, Kramat, Tegal', 0, 0, 0, 0, 0, 0, 0, '24250205186', 'Tegal, 01 Juni 2011', 'Perempuan', 'Islam', '6285842529377', '2023', 'Bpk Akhmad Fudholi', 'Listiyawati', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (263, 1, 1, 'Najwa Amalia', '3', 'Paesan selatan, Kedungwuni, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205188', 'Pekalongan, 05 Maret 2011', 'Perempuan', 'Islam', '6285655040635', '2023', 'Bpk Muhammad Syafi\'i ', 'Nok Fitriyah Elyana', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (264, 1, 1, 'Naqiyyah Qotrunada', '3', 'Kalibeluk, Warungasem, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205189', 'Batang, 07 Februari 2011', 'Perempuan', 'Islam', '6285747242673', '2023', 'Bpk Dian Afianto', 'Niswati', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (265, 1, 1, 'Nasywa Ainnur Ramadhani', '3', 'Jebed Utara, Taman, Pemalang', 0, 0, 0, 0, 0, 0, 0, '24250205190', 'Pemalang, 19 Agustus 2011', 'Perempuan', 'Islam', '6282248752395', '2023', 'Bpk Mohamad Thosim', 'Dewi Artikasari', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (266, 1, 1, 'Nur Hanifah', '3', 'Bligorejo, Doro, Pekalongan ', 0, 0, 0, 0, 0, 0, 0, '24250205191', 'Pekalongan, 15 Januari 2011', 'Perempuan', 'Islam', '6288228727635', '2023', 'Bpk Musa ', 'Suci Priyanti', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (267, 1, 1, 'Rahmi Amalia Azzahra', '3', 'Tegal, Warureja, Tegal', 0, 0, 0, 0, 0, 0, 0, '24250205196', 'Tegal, 16 Oktober 2010', 'Perempuan', 'Islam', '6285603071984', '2023', 'Bpk Sugianto', 'Triani', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (268, 1, 1, 'Rihana Nala Nurus Shofa', '3', 'Pucung, Tirto, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205192', 'Pekalongan, 30 Maret 2011', 'Perempuan', 'Islam', NULL, '2023', 'Bpk Abdurrohim Hidayat', 'Maghfuroh Hidayati', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (269, 1, 1, 'Robiatul Adawiyah', '3', 'Kedungwuni, Tangkil Kulon, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205193', 'Pekalongan, 18 Maret 2011', 'Perempuan', 'Islam', '6285867629071', '2023', 'Bpk Ismail ', 'Fitriyah', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (270, 1, 1, 'Salsabila Mega Latifah', '3', 'Srinahan, Kesesi, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205194', 'Sukoharjo,29 September 2011', 'Perempuan', 'Islam', NULL, '2023', 'Bpk Heru K', 'Hartati', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (271, 1, 1, 'Sayli Rizqina', '3', 'Langkap, Kedungwuni, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205195', 'Pekalongan, 25 April 2011', 'Perempuan', 'Islam', '6285727123957', '2023', 'Bpk M Fauzi', 'Dina Elliyana', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (272, 1, 1, 'Yasmine Nafil Nihayah', '3', 'Silirejo, Tirto, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205197', 'Pekalongan, 04 November 2010', 'Perempuan', 'Islam', '6282322121332', '2023', 'Bpk Abid Yasin', 'Sri Hayati', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (273, 1, 1, 'Zahrotun Nisa', '3', 'Kalibeluk, Warungasem, Batang', 0, 0, 0, 0, 0, 0, 0, '24250205198', 'Batang, 05 Desember 2011', 'Perempuan', 'Islam', NULL, '2023', 'Bpk M Imron', 'Haryanti', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (274, 1, 1, 'Zharifah Naafiah Ilmi S', '3', 'Srinahan, Kesesi, Pekalongan', 0, 0, 0, 0, 0, 0, 0, '24250205285', 'Jakarta, 09 Januari 2011', 'Perempuan', 'Islam', NULL, '2023', 'Bpk Agus Andika', 'Munadiroh', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (275, 2, 1, 'AKIFAH ELANSARI', '1', 'DS. TEGALDOWO, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205399', 'PEKALONGAN, 26 NOVEMBER 2009', 'Perempuan', 'Islam', NULL, NULL, 'HADI MUSUM', 'NUR ASYIYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (276, 2, 1, 'ALMIRA CANTIKA  PATRIDINA', '1', 'PALEMBANG, SUMATRA SELATAN', 0, 0, 0, 0, 0, 0, 0, '24250205402', 'PEKALONGAN, 02 JUNI 2009', 'Perempuan', 'Islam', NULL, NULL, 'M. LUKMAN HAKIM', 'LILIS SETIOWATI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (277, 2, 1, 'AMANDA FITROTUL AMALIA', '1', 'KAUMAN, COMAL, PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205401', 'PEMALANG, 04 SEPTEMBER 2010', 'Perempuan', 'Islam', NULL, NULL, 'DARIYANTO', 'ZUBAEDAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (278, 2, 1, 'ATANIA IDZNADA RIZQI', '1', 'DS. PAWEDEN, KEC. BUARAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205378', 'PEKALONGAN, 27 APRIL 2010', 'Perempuan', 'Islam', NULL, NULL, 'RISGIYANTO', 'SUNDAWIYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (279, 2, 1, 'AVENADA DE MEKKA AZZAHRA', '1', 'DS. KARANGANYAR, KEC. BATANG, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205390', 'BATANG, 02 SEPTEMBER 2010', 'Perempuan', 'Islam', NULL, NULL, 'MUHAMMAD NASRULLAH', 'TUFHIMAH SAIRIL ULUM', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (280, 2, 1, 'BARIROH NURI FAIZAH', '1', 'DS. LAMBANGGELUN, KEC. PANINGGARAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205380', 'PEKALONGAN, 16 SEPTEMBER 2010', 'Perempuan', 'Islam', NULL, NULL, 'ARI SETIAWAN', 'FAEDAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (281, 2, 1, 'BILQIS AUFA AZZUHROH', '1', 'NGAWEN, KLATEN, JAWA TENGAH', 0, 0, 0, 0, 0, 0, 0, '24250205406', 'PEMALANG,13 JUNI 2010', 'Perempuan', 'Islam', NULL, NULL, 'SURIP WIDODO', 'NUR ASIYAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (282, 2, 1, 'DESTIARA IZZATUN NISA', '1', 'DS. SASTRODIRJAN, KEC. WONOPRINGGO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205392', 'PEKALONGAN, 09 MARET 2010', 'Perempuan', 'Islam', NULL, NULL, 'MOCH. DJAERI', 'SITI SUDARMI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (283, 2, 1, 'DINDA AISYAH ALFIAH', '1', 'DS. MUNCANG, KEC. BODEH, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205384', 'PEMALANG, 12 JANUARI 2008', 'Perempuan', 'Islam', NULL, NULL, 'ARFANI MUDAKIR', 'TASUMI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (284, 2, 1, 'FARAH KHILYATUZZULFA', '1', NULL, 0, 0, 0, 0, 0, 0, 0, NULL, NULL, 'Perempuan', 'Islam', NULL, NULL, NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (285, 2, 1, 'FELASIFATUZ ZAHROH', '1', 'DS. KEBOJONGAN, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205394', 'PEMALANG, 29 OKTOBER 2010', 'Perempuan', 'Islam', NULL, NULL, 'ASRORI', 'SA\'DATUL M', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (286, 2, 1, 'FELISYA DISTYNAYA SAFA', '1', 'KESESI, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205411', 'PEKALOGAN, 26 FEBRUARI 2010', 'Perempuan', 'Islam', NULL, NULL, 'SUNARDI', 'NOVI DIYANTI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (287, 2, 1, 'FIDYA NAJATI', '1', 'DS. KARANGBRAI, KEC. BODEH, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205393', 'PEMALANG, 19 JANUARI 2011', 'Perempuan', 'Islam', NULL, NULL, 'TARBUN', 'SITI KHOLISOH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (288, 2, 1, 'HAFIDZA ASKIA NABILA', '1', 'WONOPRINGGO, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205404', 'PEKALONGAN, 10 JANUARI 2010', 'Perempuan', 'Islam', NULL, NULL, 'NUR ANAFI', 'ATI PUJI L.', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (289, 2, 1, 'HASNA AZIZAH PUTRI', '1', 'PODOSUGIH, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205410', 'PEKALONGAN, 12 MEI 2010', 'Perempuan', 'Islam', NULL, NULL, 'EDY WIJONO', 'DIAH YULIATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (290, 2, 1, 'IFFA KHOLILAH', '1', 'DS. SIDOREJO, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205387', 'PEMALANG, 03 MARET 2010', 'Perempuan', 'Islam', NULL, NULL, 'BILAL AWALUDIN', 'MUKHITUN', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (291, 2, 1, 'IRZA RAHMADINA', '1', 'DORO, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205412', 'PEKALONGAN, 08 AGUSTUS 2010', 'Perempuan', 'Islam', NULL, NULL, 'NASIRIN', 'ZUBAEDAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (292, 2, 1, 'ITSNA RACHMADINA', '1', 'DS. KALIBELUK, KEC. WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205382', 'PEKALONGAN, 18 AGUSTUS 2010', 'Perempuan', 'Islam', NULL, NULL, 'AHMAD ROMADLON', 'SANTI WULANDARI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (293, 2, 1, 'LAZIMAH AINNUR MADINNAH', '1', 'DS. DANTIREJO, KEC. KESESI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205396', 'PEKALONGAN, 26 AGUSTUS 2009', 'Perempuan', 'Islam', NULL, NULL, 'SASWITO', 'KUSNI RUSIWATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (294, 2, 1, 'NADJUWA FIZILIA ZIFANA', '1', 'WARUNGASEM, BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205405', 'BATANG, 18 MARET 2011', 'Perempuan', 'Islam', NULL, NULL, 'CASERYO (ALM)', 'SRIYATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (295, 2, 1, 'NADYA ZAHWA SALSABILA', '1', 'SUMUR JOMBLANGBOGO, BOJONG, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205400', 'PEKALONGAN, 07 MEI 2010', 'Perempuan', 'Islam', NULL, NULL, 'ABDUL SYAKUR', 'SRI HENI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (296, 2, 1, 'NAFIDZA ULYA', '1', 'JL. HAYAM WURUK, KEC. KAUMAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205385', 'PEKALONGAN, 17 AGUSTUS 2010', 'Perempuan', 'Islam', NULL, NULL, 'AGHUS SANTOSO', 'ZAIMAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (297, 2, 1, 'NAJWA AQILLA NAFISA', '1', 'DS. KEBOJONGAN, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205381', 'PEMALANG, 07 APRIL 2010', 'Perempuan', 'Islam', NULL, NULL, 'MUGIMAN', 'SUSWANTI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (298, 2, 1, 'NI\'MAH ZULFA KARIMAH', '1', 'DS. PADURAKSA, KEC. PEMALANG, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205389', 'PEMALANG, 07 APRIL 2009', 'Perempuan', 'Islam', NULL, NULL, 'ROHMAT FAUZI', 'NUR HIDAYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (299, 2, 1, 'NURA NAJMI SURAYA', '1', 'SIDOREJO, WARUNGASEM, BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205409', 'BATANG, 17 MEI 2010', 'Perempuan', 'Islam', NULL, NULL, 'MUHAMMAD MAHFUD', 'YANTI LATIFAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (300, 2, 1, 'OKY ANTASIHA BITUKA', '1', 'JL. BANJARSARI, KEC. TALUN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205386', 'PEKALONGAN, 03 OKTOBER 2010', 'Perempuan', 'Islam', NULL, NULL, 'WINARSO', 'SELLANTI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (301, 2, 1, 'RATNAWATI AZARINE', '1', 'KANDANGSERANG, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205413', 'PEKALONGAN, 31 OKTOBER 2009', 'Perempuan', 'Islam', NULL, NULL, 'RIHATIN', 'SANTI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (302, 2, 1, 'RISKI NUR NABILA', '1', 'DS. KRASAKAGENG, KEC. SRAGI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205383', 'PEKALONGAN, 21 JUNI 2010', 'Perempuan', 'Islam', NULL, NULL, 'SUWATMO', 'CASMIAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (303, 2, 1, 'RIZKIA ZULFA MULYAWATI', '1', 'DS. PERUMNAS DOROREJO, KEC. DORO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205391', 'PEKALONGAN, 08 JULI 2010', 'Perempuan', 'Islam', NULL, NULL, 'MULYOTO', 'KISRUH WATI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (304, 2, 1, 'RIZQI FATICHATUN NI\'MAH', '1', 'KARANG ASEM, TALUN, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205415', 'PEKALONGAN, 28 JANUARI 2010', 'Perempuan', 'Islam', NULL, NULL, 'SACHUDIN', 'UMRIYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (305, 2, 1, 'RIZQOH ALYA ROHMAH', '1', 'DS. DS. JAJARWAYANG, KEC. BOJONG, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205388', 'PEKALONGAN, 31 MEI 2010', 'Perempuan', 'Islam', NULL, NULL, 'MUKHAMMAD IKHWAN', 'NURUL KHIKMAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (306, 2, 1, 'SELA RISQIANA FITRI', '1', 'DS. SIJONO, KEC. WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205379', 'BATANG, 07 OKTOBER 2009', 'Perempuan', 'Islam', NULL, NULL, 'IKHWANUDIN', 'BAROTUTTAQIYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (307, 2, 1, 'SEPTIANE ARSILA PUTRI', '1', 'DS. BLIGO, KEC. BUARAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205398', 'BATANG, 01 SEPTEMBER 2010', 'Perempuan', 'Islam', NULL, NULL, 'SALAS SISWANTO', 'SUWARTI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (308, 2, 1, 'SHOFIANA DURROTUN NAJWA', '1', 'PUCUNG, TIRTO, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205416', 'PEKALONGAN, 27 NOVEMBER 2009', 'Perempuan', 'Islam', NULL, NULL, 'ABDURRAHIM', 'MAGHFUROH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (309, 2, 1, 'TALITHA KHASENA SHOFA', '1', 'BANDAR, BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205403', 'BATANG, 16 OKTOBER 2010', 'Perempuan', 'Islam', NULL, NULL, 'SOFIYAN ZUHRI', 'ENI MUZARO\'AH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (310, 2, 1, 'TARISA PUTRI', '1', 'SIDOKIDUL, LEBAKBARANG, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205408', 'PEKALONGAN, 04 AGUSTUS 2010', 'Perempuan', 'Islam', NULL, NULL, 'SUBARDI', 'RINDIANTI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (311, 2, 1, 'TASYA SALSABILA', '1', 'GINTUNG, COMAL, PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205407', 'PEMALANG, 23 JUNI 2010', 'Perempuan', 'Islam', NULL, NULL, 'TAFSIR', 'SOKHATI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (312, 2, 1, 'TIARA KAMILAH RIZQI', '1', 'SIMBANG KULON, BUARAN, PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205414', 'PEKALONGAN, 23 MEI 2010', 'Perempuan', 'Islam', NULL, NULL, 'KHAFIDZIN', 'NANIK NASHIROH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (313, 2, 1, 'TSAKIFA ZULFA', '1', 'KEC. RANDUDONGKAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205397', 'PEMALANG, 17 JULI 2010', 'Perempuan', 'Islam', NULL, NULL, 'ABDUL WAHID', 'ASRI AZIZAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (314, 2, 1, 'ZIDNA MAR\'A NUR IRLAINA', '1', 'DS. KETANDAN, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205395', 'PEKALONGAN, 29 MEI 2010', 'Perempuan', 'Islam', NULL, NULL, 'KHAERUL ANWAR', 'MUTMAINAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (315, 2, 1, 'AINAYA SYARIFA ANINDITA', '2', 'DS. BANYUMUDAL, RT 008/RW 003, KEC. MOGA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205199', ' PEMALANG, 18 OKTOBER 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'AMAR SUHARI', 'SRI SUKMAWATI', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (316, 2, 1, 'ANIFATUL KHAIRIYAH', '2', 'DS. KARANGGONDANG, KEC. KARANGANYAR, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205201', 'PEKALONGAN, 17 JANUARI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'SLAMET PRIHATMONO', 'SLAMET JAYANAH', 'BURUH', 'PEDAGANG', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (317, 2, 1, 'AQILATUN NABILAH', '2', 'DS. BOJONGMINGGIR, RT 014/RW 007, KEC.BOJONG, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205202', 'PEKALONGAN, 12 NOVEMBER 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'ABDUL HARIS', 'AL-KHASANAH', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (318, 2, 1, 'ARLA SALSABILA PRATAMI', '2', 'DS. GANDU, RT 001/RW 002, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205203', 'DEMAK, 16 JULI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'SUKISNO', 'SUTIRAH', 'WIRASWASTA', 'WIRASWASTTA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (319, 2, 1, 'ATIYA YUMNA ANJALI', '2', 'DS. SIDOREJO, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205204', 'PEMALANG, 15 JUNI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'MAHFUDIN', 'ALFIYAH', 'PEDAGANG', 'PEDAGANG', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (320, 2, 1, 'AZKA NURUL KARIMA', '2', 'DS. SAWANGAN, RT 004/RW 001, KEC. PANINGGARAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205205', 'PEKALONGAN,2 DESEMBER 2008', 'Perempuan', 'ISLAM', NULL, '2024', 'AHMAD NAFIS', 'MARIA ULFA', 'PERANGKAT DESA', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (321, 2, 1, 'BALQIS AQILAH', '2', 'DS. GAMER, RT 002/RW 004, KEC. PEKALONGAN TIMUR, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205206', 'PEKALONGAN, 29 MARET 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'SLAMET SHOLEH', 'NUR AYANAH', 'BURUH', 'PEDAGANG', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (322, 2, 1, 'BUNGA CITRA LESTARI', '2', 'DS.SIKAYU, RT 003/RW 003, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205207', 'PEMALANG, 8 JANUARI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'TRISNANTO', 'CASRINI', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (323, 2, 1, 'CAHYA NADA NAZHIFAH', '2', 'DS. SUKOREJO, KEC. ULUJAMI, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205208', 'PEMALANG, 18 MEI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'ARISWANDI', 'ROCHMIATI', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (324, 2, 1, 'DIAN ZAHRA SALSABILA', '2', 'DS. SAMBOREJO, RT 006/RW 002, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205209', 'PEKALONGAN, 24 FEBRUARI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'ROMADHON', 'MINHATUL MUHIMAH', 'BURUH', 'GURU', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (325, 2, 1, 'FIKI HIMMATUL ULYA', '2', 'DS. KARANGJOMPO, RT 004/RW 001, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205210', 'PEKALONGAN, 25 MARET 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'ZAINUDIN FAQIH', 'RIF\'ATIK', 'WIRASWASTA', 'GURU', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (326, 2, 1, 'HASNA MAZIDA RAHMA', '2', 'DS. PEGIRINGAN, RT 006/RW 005, KEC. BANTAR BOLANG, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205211', 'PEMALANG 10 OKTOBER 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'M. NIZAR', 'UMI KHOLIFAH', 'PEDAGANG', 'PEDAGANG', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (327, 2, 1, 'HIMMATUL AZKA', '2', 'DS. BUARAN KRADENAN, RT 001/RW 007, KEC. PEKALONGAN SELATAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205212', 'PEKALONGAN, 1 FEBRUARI 2010', 'Perempuan', 'ISLAM', NULL, '2024', 'MURTADLO M', 'FATIKHAH', 'BURUH HARIAN LEPAS', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (328, 2, 1, 'IKA ISMATUL HAWA', '2', 'DS. KEBAGUSAN, RT 011/RW 002, KEC. AMPELGADING, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205213', 'PEMALANG, 16 JULI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'DAENIHYAM', 'MUAWANAH', 'BURUH TANI/PERKEBUNAN', 'BURUH TANI/PERKEBUNAN', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (329, 2, 1, 'JIHAN AZKA MAKAILA', '2', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205214', NULL, 'Perempuan', 'ISLAM', NULL, '2024', NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (330, 2, 1, 'JIHAN DZAKKIYATUL HUSNA', '2', 'DS.SUCINO, RT 007/RW 002, KEC. WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205215', 'BATANG, 3 FEBRUARI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'MUSHONEF', 'EMI RAHMAWATI NINGSIH', 'WIRASWASTA', 'WIRASWASTA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (331, 2, 1, 'KHOIRUL MAWADAH', '2', 'DS. KARANGGONDANG, KEC. KARANGANYAR, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205216', 'PEKALONGAN, 17 JANUARI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'SLAMET PRIHATMONO', 'SLAMET JAYANAH', 'BURUH', 'PEDAGANG', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (332, 2, 1, 'KHOIRUR RISQIYYAH', '2', 'DS. KEBOJONGAN, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205217', 'PEMALANG, 23 MEI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'RESMONO', 'FATIKHUL JANNAH', 'WIRAUSAHA', 'GURU', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (333, 2, 1, 'MUNFIATUL LAILATUL KHASANAH', '2', 'DS. PUCUNG, RT 009/RW 002, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205220', 'PEKALONGAN, 22 FEBRUARI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'MUHTAS', 'MARDLIYAH', 'BURUH HARIAN LEPAS', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (334, 2, 1, 'NAEHA IZHATUL VAZIAH', '2', 'DS. PANTIREJO, RT 001/RW 002, KE. KESESI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205221', 'PEKALONGAN 26 OKTOBER 2008', 'Perempuan', 'ISLAM', NULL, '2024', 'RAHARJO', 'SAYLA YANI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (335, 2, 1, 'NAILA NASYIFA', '2', 'DS. KEDUNGWUNI TIMUR, RT 001/RW 003, KEC. KEDUNGWUNI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205223', 'PEKALONGAN, 14 JANUARI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'MUKHAYAT', 'HESTI ENDRIYANI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (336, 2, 1, 'NAILIL KARIMA', '2', 'DS. PEDAWANG, RT/RW, KEC. KARANGANYAR, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205224', 'PEKALONGAN, 27 SEPTEMBER 2010', 'Perempuan', 'ISLAM', NULL, '2024', 'DARSANTO', 'SUPRIHATIN', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (337, 2, 1, 'NAJWA DEA AFRIDA', '2', 'DS. PESAREN, RT 001/RW 003, KEC. WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205225', ' BATANG, 9 AGUSTUS 2009', 'Perempuan', 'ISLAM', NULL, '2024', NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (338, 2, 1, 'NASYA MUHIBAH LADAINA', '2', 'DS. KRAPYAK, RT 003/RW 017, KEC. PEKALONGAN UTARA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205226', 'PEKALONGAN, 25 JUNI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'M. SYAIFUL ANAM', 'ETA MILLATINA', 'PEDAGANG', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (339, 2, 1, 'NAYLA MINKHATUL MAULA', '2', 'DS. KARANGANYAR, KEC. KANDANGHAUR, KAB. INDRAMAYU', 0, 0, 0, 0, 0, 0, 0, '24250205227', 'PEKALONGAN, 29 JULI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'AMAT NURI', 'ASNAFIYAH', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (340, 2, 1, 'NIRINA  ASYIFA', '2', NULL, 0, 0, 0, 0, 0, 0, 0, '24250205228', NULL, 'Perempuan', 'ISLAM', NULL, '2024', NULL, NULL, NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (341, 2, 1, 'NISA AZA MUFLIH HANA', '2', 'DS. GANDARUM, KEC. KAJEN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205229', 'PEKALONGAN, 9 MARET 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'IMAM SUWANDI', 'KHUZAENAH', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (342, 2, 1, 'NISA SAFIRAH', '2', 'DS. PANTIREJO, RT 002/RW 001, KEC. KESESI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205230', 'PEKALONGAN, 14 AGUSTUS 2008', 'Perempuan', 'ISLAM', NULL, '2024', 'CASMITO', 'CASRIYAH', 'PERDAGANGAN', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (343, 2, 1, 'NOVIA ANGGRIANA', '2', 'DS. WIRADESA, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205231', 'PEKALONGAN, 12 NOVEMBER2008', 'Perempuan', 'ISLAM', NULL, '2024', 'SUWONO', 'DAROYAH', 'PEDAGANG', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (344, 2, 1, 'RATNA JULIETA MAHARANI', '2', 'DS. WONOMERTO, RT 001/RW 001, KEC. BANDAR, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205232', 'BATANG, 26 JULI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'TASIRIN SETIYAWAN', 'AINIYATI SOLIKHAH', 'BURUH TANI/PERKEBUNAN', 'PEDAGANG', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (345, 2, 1, 'ROHDATUL JANNAH', '2', 'DS. KARANGDEMPEL, KEC. LOSARI, KAB. BREBES', 0, 0, 0, 0, 0, 0, 0, '24250205233', 'BREBES, 26 MEI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'ROFIQ', 'SURI\'AH', 'WIRAUSAHA', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (346, 2, 1, 'SHELA NAFISATU HANIFAH', '2', 'DS. ARJOSARI, KEC. ULUJAMI, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205234', 'PEMALANG 15 MEI 2008', 'Perempuan', 'ISLAM', NULL, '2024', 'HIDAYAT SUDIATRO', 'TUNIRAH', 'GURU', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (347, 2, 1, 'SHOUNA ASILA AL KAESI', '2', 'DS. CIKADU, RT 008/RW 002, KEC. WATUKUMPUL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205235', 'PEMALANG, 2 MARET 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'IMAMUDIN', 'MUSLIKHAH', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (348, 2, 1, 'SITI HAJAR', '2', 'DS. REMBUN, KEC. SIWALAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205237', 'PEKALONGAN, 8 MEI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'AMINUDIN AZIZ', 'KHORIDATUL BAIYAH', 'GURU', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (349, 2, 1, 'SYAFA\'ATUL MILATINA', '2', 'DS. CIKADU, RT 005/RW 002, KEC. WATUKUMPUL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205238', 'PEMALANG, 12 MEI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'WARYANI', 'HETMIYATI', 'BURUH', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (350, 2, 1, 'TIYAS NUR ISTIGHONI', '2', 'DS. PROTO, KEC. KEDUNGWUNI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205239', 'PEKALONGAN, 6 JUNI 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'M. DASTO', 'MUSDALIPAH', 'BURUH', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (351, 2, 1, 'UFIYATUN MASBAKHAH', '2', 'DS. KARANGDADAP, RT 001/RW 003, KEC. KARANGDADAP, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205240', 'PEKALONGAN, 13 SEPTEMBER 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'NUR KHALIM', 'KISROWIYAH', 'BURUH', 'PEDAGANG', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (352, 2, 1, 'WULAN APRILIA ARYANI', '2', 'DS. TALUN, RT 006/RW 003, KEC. TALUN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205241', 'PEKALONGAN, 28 APRIL 2009', 'Perempuan', 'ISLAM', NULL, '2024', 'RIYANTO C', 'RETNO WIDIATI', 'KARYAWAN SWASTA', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (353, 2, 1, 'ABIDATUR ROFI\'AH', '3', 'DS. BANYURIP, RT 002/RW 005, KEC. PEKALONGAN SELATAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205242', 'PEKALONGAN, 22 AGUSTUS 2008', 'Perempuan', 'ISLAM', '085700304492', '2023', 'MUDZAKIR', 'ROKHANESAH', 'BURUH HARIAN LEPAS', 'GURU', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (354, 2, 1, 'AINIS SYIFA', '3', 'DS. KARANGBRAI, RT 012/RW 003, KEC. BODEH, KAB, PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205243', 'PEMALANG, 24 FEBRUARI 2008', 'Perempuan', 'ISLAM', NULL, '2023', 'AHMAD SURURI', 'ROSIYATUN', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (355, 2, 1, 'ALIYAH ROSYADA', '3', 'DS. KARANGBRAI, RT 012/RW 003, KEC. BODEH, KAB, PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205244', 'PEMALANG, 7 MARET 2008', 'Perempuan', 'ISLAM', NULL, '2023', 'ROHMAT', 'RAHAYU', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (356, 2, 1, 'ALLIK FATASYA KAYISI', '3', 'DS. REMBUN, RT 002/RW 004, KEC. SIWALAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205245', 'ALOR, 12 JULI 2008', 'Perempuan', 'ISLAM', '082313397278', '2023', 'MAFTUKHIN', 'IBU ISTIANAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (357, 2, 1, 'ALMA NUGRIAH', '3', 'DS. JRAKAH, KEC. TAMAN, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205246', 'PEMALANG, 19 FEBRUARI 2008', 'Perempuan', 'ISLAM', '082313985883', '2023', 'RISTIONO', 'SRIYATI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (358, 2, 1, 'ANISAH ZAHROTUL FIRDAUS', '3', 'DS. API-API, RT 002/RW 001, KEC. WONOKERTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205247', 'PEKALONGAN, 26 JANUARI 2008', 'Perempuan', 'ISLAM', '085600703185', '2023', 'KHAMID MANSYUR', 'MARINI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (359, 2, 1, 'ARINI SAQI BILBINA', '3', 'DS. SALAKBROJO, RT 003/ RW 003, KEC KEDUNGWUNI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205248', 'PEKALONGAN, 5 NOVEMBER 2007', 'Perempuan', 'ISLAM', '085866235279', '2023', 'AHMAD THOHIRON', 'KHOFIDAH', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (360, 2, 1, 'DINA ISMATUL HAWA', '3', 'DS. CIKADU, RT 010/RW 002, KEC. WATUKUMPUL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205249', 'PEMALANG, 8 DESEMBER 2007', 'Perempuan', 'ISLAM', '083862051393', '2023', ' SUTARNO', 'KUSRIYAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (361, 2, 1, 'DWI NUR FADHILLA', '3', 'DS. GANDU, RT 002/RW 001, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205250', 'PEMALANG, 29 MARET 2008', 'Perempuan', 'ISLAM', '085876128092', '2023', 'SUKIRNO', 'WINARNI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (362, 2, 1, 'DZURIYATIL KAMILAH', '3', 'DS. KUTOSARI, RT 002/RW 004, KEC. KARANGANYAR, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205251', 'PEKALONGAN, 25 AGUSTUS 2008', 'Perempuan', 'ISLAM', '085726078128', '2023', 'ISWANTO', 'SITI MURNI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (363, 2, 1, 'ERIKA KHAITSUN NAJA', '3', 'DS. KALILEMBU, RT 001/RW 003, KEC. KARANGDADAP, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205252', 'PEKALONGAN, 6 DESEMBER 2008', 'Perempuan', 'ISLAM', NULL, '2023', 'SYAIFUL HARIS', 'TUSRIPAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (364, 2, 1, 'FITRI FADHILA FATMA', '3', 'DS. WONOYOSO, RT 022/RW 008, KEC. BUARAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205253', 'PEKALONGAN, 28 SEPTEMBER 2008', 'Perempuan', 'ISLAM', '085848939171', '2023', 'NI\'MAL FATA', 'MUTAMIMAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (365, 2, 1, 'HABIBAH HILMIYAH', '3', 'VILLA DE BLANDONG, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205254', 'PEMALANG, 7 MARET 2008', 'Perempuan', 'ISLAM', NULL, '2023', 'NASORI SUCHIN', 'TINA PUJIATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (366, 2, 1, 'IKA RAMADANI USWATUN KHASANAH', '3', 'DS. KALIBELUK, RT 010/RW 005, KEC. WARUNGASEM, KAB. BATANG', 0, 0, 0, 0, 0, 0, 0, '24250205255', 'BATANG, 24 SEPTEMBER 2008', 'Perempuan', 'ISLAM', '085712013052', '2023', 'AHMAD ROMADLON', 'SANTI WULANDARI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (367, 2, 1, 'ILFA TAZKIYATUL MUMTAZA', '3', 'DS. MEJAGONG, RT 003/RW 004, KEC.RANDU DONGKAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205256', 'PEMALANG, 8 NOVEMBER 2008', 'Perempuan', 'ISLAM', NULL, '2023', 'IRHAM', 'MAFRIKHATUN', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (368, 2, 1, 'IRADATI KHUSNIA', '3', 'DS. BULAKAN, RT 003/RW 005, KEC. BELIK, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205257', 'PEMALANG, 5 AGUSTUS 2008', 'Perempuan', 'ISLAM', '085800503026', '2023', 'AHMAD KHALIM', 'HIDAYAH', 'GURU', 'GURU', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (369, 2, 1, 'LIDYA EKA NOVIANTI', '3', 'DS. KEMUNING, RT 008/002, KEC. AMPELGADING, KEC. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205258', 'PEMALANG, 18 NOVEMBER 2008', 'Perempuan', 'ISLAM', NULL, '2023', 'ASEP BUDIMAN', 'KULSUMIYATI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (370, 2, 1, 'LUTFIFATUN FATIMAH', '3', 'DS. WINDUREJO, RT 008/RW 004, KEC. KESESI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205259', 'PEKALONGAN, 3 JULI 2008', 'Perempuan', 'ISLAM', '082322350299', '2023', 'TARONO', 'NOVI WILIANTI', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (371, 2, 1, 'NAILA MUNA KARIMAH', '3', 'DS. BANJARSARI, RT 006/RW 001, KEC. BANTARBOLANG, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205260', 'PEMALANG, 21 MEI 2008', 'Perempuan', 'ISLAM', '085876060679', '2023', 'FAHRUDIN', 'NURROHMAH AZIZAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (372, 2, 1, 'NAJMA ADILA', '3', 'DS. KANDANGSREANG, KEC. KANDANGSERANG, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205261', 'PEKALONGAN, 1 FEBRUARI 2008', 'Perempuan', 'ISLAM', '081225689409', '2023', 'SLAMET RIYANTO', 'SOSIOWATI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (373, 2, 1, 'NAJWA KAYLA AGISTA', '3', 'DS. PAWEDEN, RT 014/RW 005, KEC. BUARAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205262', 'PEKALONGAN, 21 AGUSTUS 2008', 'Perempuan', 'ISLAM', '085866770879', '2023', 'SALAFUDIN', 'SANIF', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (374, 2, 1, 'NASYIATUZ ZAHRO FASYA', '3', 'DS.PODO , RT 018/RW OO2,KEC.KEDUNGWUNI,KAB.PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205263', 'PEKALONGAN,19 JULI 2007', 'Perempuan', 'ISLAM', '08156588497', '2023', 'FADHOLI', 'NUR KHASANAH', 'BURUH HARIAN LEPAS', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (375, 2, 1, 'NAURA HASNA SYAFIRA', '3', 'DS. COPRAYAN, KEC. BUARAN, KAB. PEKALONGAN ', 0, 0, 0, 0, 0, 0, 0, '24250205264', 'PEKALONGAN, 30 DESEMBER 2007', 'Perempuan', 'ISLAM', '085641455929', '2023', 'ASKAR', 'JUMIATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (376, 2, 1, 'NILA ANJANI', '3', 'DS. TENGENGWETAN, RT 001/RW 009, KEC. SIWALAN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205265', 'PEKALONGAN, 4 FEBRUARI 2008', 'Perempuan', 'ISLAM', '085712498833', '2023', 'KAMAL HADI', 'RO\'AITUN', 'PEDAGANG', 'MENGURUS RUMAH TANGGA', 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (377, 2, 1, 'NI\'MATUL HIDAYAH', '3', 'DS. LONGKEYANG, RT 12/RW 003, KEC. BODEH, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205266', 'PEMALANG, 16 DESEMBER 2007', 'Perempuan', 'ISLAM', '081227464246', '2023', 'ZAINURI', 'LUTFIYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (378, 2, 1, 'NOVIA RISTI AFANIN', '3', 'DS. SARWODADI, RT 011/RW 002, KEC. COMAL, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205267', 'PEMALANG, 16 NOVEMBER 2008', 'Perempuan', 'ISLAM', '085879440125', '2023', 'SUGENG RIYADIYANSYAH', 'ISTIKOMAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (379, 2, 1, 'OKTI RAHMAYANI', '3', 'DS. TALUN, RT 003/RW 001, KEC. TALUN, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205268', 'PEKALONGAN, 13 OKTOBER 2008', 'Perempuan', 'ISLAM', '085878048186', '2023', 'MOH ALWI', 'MAESAROH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (380, 2, 1, 'PUJI NOVITA SARI', '3', 'SD. KLESEM, RT 002/RW 001, KEC. KANDANGSERANG, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205269', 'PEKALONGAN, 22 NOVEMBER 2009', 'Perempuan', 'ISLAM', '083805850818', '2023', 'RIZWAN', 'DUMYATI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (381, 2, 1, 'QOMARIYYATUN NI\'MAH', '3', 'DS. ROWOYOSO, RT 005/RW 002, KEC. WONOKERTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205270', 'PEKALONGAN, 15 AGUSTUS 2007', 'Perempuan', 'ISLAM', '085601135739', '2023', 'TARDI', 'MUSLIKHAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (382, 2, 1, 'QONITA SALIMA', '3', 'DS. KARANGJATI, RT 001/RW 001, KEC. WIRADESA, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205271', 'PEKALONGAN, 9 NOVEMBER 2007', 'Perempuan', 'ISLAM', '085729651043', '2023', 'MASROKHIM', 'USWATUN KHASANAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (383, 2, 1, 'SAPUTRI RAMADANI', '3', 'DS. SIDOREJO, RT 010/RW 004, KEC. DORO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205272', 'PEKALONGAN, 2 SEPTEMBER 2008', 'Perempuan', 'ISLAM', '088221440205', '2023', 'SAHRONI', 'MINARTI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (384, 2, 1, 'SHEVA AULIYA', '3', 'DS. KALIJAMBE, RT 001/RW 003, KEC. SRAGI, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205273', 'PEKALONGAN, 26 OKTOBER 2007', 'Perempuan', 'ISLAM', '082324148989', '2023', 'ZAENAL ARIFIN', 'RUMANAH', 'WIRASWASTA', 'MENGURUS RUMAH TANGGA', 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (385, 2, 1, 'SHILVIYYA RAHMA', '3', 'DS. KARANGBRAI, RT 012/RW 003, KEC. BODEH, KAB, PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205274', 'PEMALANG 19 JUNI 2008', 'Perempuan', 'ISLAM', '085600662646', '2023', 'SYAKURUN', 'SITI ISTIANAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (386, 2, 1, 'SINTA', '3', 'DS. KEBONSARI, RT 001/RW001, KEC. ROWOSARI, KAB. KENDAL', 0, 0, 0, 0, 0, 0, 0, '24250205275', 'KENDAL, 11 NOVEMBER 2008', 'Perempuan', 'ISLAM', '083853507973', '2023', 'KHAERONI', 'SITI A\'ISAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (387, 2, 1, 'SITI \'AISAH', '3', 'DS. KARANGGONDANG, RT 001/RW 003, KEC. KARANGANYAR, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205276', 'PEKALONGAN, 25 MEI 2008', 'Perempuan', 'ISLAM', '082328223765', '2023', 'SUIDI', 'DARYUNI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (388, 2, 1, 'SOKHIFATUL HUSNA', '3', 'DS. TANJUNG, RT/RW, KEC. TIRTO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205277', 'PEKALONGAN, 23 DESEMBER 2007', 'Perempuan', 'ISLAM', '088983941936', '2023', 'UMAR', 'UNGZILAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (389, 2, 1, 'SUCI FAUZIYAH', '3', 'DS. SIDOMULYO, RT 001/RW 005, KEC. LEBAKBARANG, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205278', 'PEKALONGAN, 7 FEBRUARI 2008', 'Perempuan', 'ISLAM', '081325489697', '2023', 'WARDAKI', 'CARUNI', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (390, 2, 1, 'SULIS RISKIANTI', '3', 'DS. WERDI, RT 001/RW 002, KEC. PANINGGARAN, KAB PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205279', 'PEKALONGAN, 18 JANUARI 2008', 'Perempuan', 'ISLAM', '085290642791', '2023', 'SAPRAN', 'UMAYAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (391, 2, 1, 'SYIFA RUMAYSA SOLIKHA', '3', 'DS. KARANGBRAI, RT 005/RW 007, KEC. BODEH, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205280', 'PEMALANG, 23 APRIL 2008', 'Perempuan', 'ISLAM', '081568386983', '2023', 'FAISHAL ABDUL HARIST', 'SITI ISTIQOMAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (392, 2, 1, 'ULFA AULIA SAFIRA', '3', 'DS. PODODADI, RT 001/RW 003, KEC. KARANGANYAR, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205281', 'PEKALONGAN 25 APRIL 2008', 'Perempuan', 'ISLAM', '085742869165', '2023', 'ABDUL ROHIM', 'ZUBAEDAH', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (393, 2, 1, 'VI AMRINA ROSYADA', '3', 'DS. TEMBOK KIDUL, RT 014/RW  002. KEC. ADIWERNA, KAB. TEGAL', 0, 0, 0, 0, 0, 0, 0, '24250205282', 'TEGAL, 18 JUNI 2008', 'Perempuan', 'ISLAM', '085216979184', '2023', 'ALI AGUS', 'UMI SALAMAH', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (394, 2, 1, 'ZAHRA LAILA PUTRI', '3', 'DS. SAMPIH, RT 005/RW 002, KEC. WONOPRINGGO, KAB. PEKALONGAN', 0, 0, 0, 0, 0, 0, 0, '24250205283', 'PEKALONGAN 30 MARET 2008', 'Perempuan', 'ISLAM', NULL, '2023', 'WASITO', 'SUGINI', NULL, NULL, 'Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');
INSERT INTO `santris` VALUES (395, 2, 1, 'ZIDNA FAIRUS HILWA', '3', 'DS. BOTEKAN, RT 001/RW 004, KEC. ULUJAMI, KAB. PEMALANG', 0, 0, 0, 0, 0, 0, 0, '24250205284', 'PEMALANG 13 DESEMBER 2007', 'Perempuan', 'ISLAM', '085690695172', '2023', 'AMAR MA\'RUF', 'MINATUN', NULL, NULL, 'Non Simbangkulon', 'AKTIF', '2026-04-22 15:00:23', '2026-04-22 15:00:23');

-- ----------------------------
-- Table structure for sessions
-- ----------------------------
DROP TABLE IF EXISTS `sessions`;
CREATE TABLE `sessions`  (
  `id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED NULL DEFAULT NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `user_agent` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `sessions_user_id_index`(`user_id` ASC) USING BTREE,
  INDEX `sessions_last_activity_index`(`last_activity` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sessions
-- ----------------------------
INSERT INTO `sessions` VALUES ('4PuhIT11fJcjYtGVj7Tkd95WxY3nTiTKv2yCrYxV', NULL, '64.233.173.192', 'GoogleAssociationService', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiWHhBblZCUGFlM1hHYnJhVEtEYkFJcUFFRWRRZFNjNVVCR1FVV1VXUiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6NzY6Imh0dHBzOi8vc3ViZHVhYmxlLWNhcmluZ2x5LXZlcnRpZS5uZ3Jvay1mcmVlLmRldi8ud2VsbC1rbm93bi9hc3NldGxpbmtzLmpzb24iO3M6NToicm91dGUiO047fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fX0=', 1776846200);
INSERT INTO `sessions` VALUES ('56O0zP9iI0A0ffQa0ouk2VPvjn8TLnpGfyms2Zei', NULL, '64.233.173.203', 'GoogleAssociationService', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiS0paamI0NkdRWDc0RGxtWElVOE9sYlVIVVRhb29NTENvVWJzb2k4cCI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6NzY6Imh0dHBzOi8vc3ViZHVhYmxlLWNhcmluZ2x5LXZlcnRpZS5uZ3Jvay1mcmVlLmRldi8ud2VsbC1rbm93bi9hc3NldGxpbmtzLmpzb24iO3M6NToicm91dGUiO047fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fX0=', 1776846200);
INSERT INTO `sessions` VALUES ('6WM35qGXo27s0AViihImrdVvNx5u0NKv5tPVYbmB', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiT1VsbWF5SUd6cWk5MkkxV1NxdUJKVVptYVdMZkhKUHNpSHNoRXpRViI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6NzA6Imh0dHA6Ly9sb2NhbGhvc3Q6ODAwMS8ud2VsbC1rbm93bi9hcHBzcGVjaWZpYy9jb20uY2hyb21lLmRldnRvb2xzLmpzb24iO3M6NToicm91dGUiO047fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fX0=', 1776845025);
INSERT INTO `sessions` VALUES ('Ibv0ZUoIgmVQB8uLoURBVNco555FMxjXmY3nvfjm', NULL, '114.10.121.153', 'Mozilla/5.0 (Windows; U; Windows NT 5.2; en-US) AppleWebKit/537.36 (KHTML, like Gecko)  VivoBrowser/15.8.0.1 Chrome/131.0.6778.200 Safari/537.36', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiRVJxWEZmaldXZVd1aFVxZ3ZpNkpHZkFCVnFkSjJRUEI5dlp5V0g2RiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6NTY6Imh0dHBzOi8vc3ViZHVhYmxlLWNhcmluZ2x5LXZlcnRpZS5uZ3Jvay1mcmVlLmRldi9sYXBvcmFuIjtzOjU6InJvdXRlIjtOO31zOjY6Il9mbGFzaCI7YToyOntzOjM6Im9sZCI7YTowOnt9czozOiJuZXciO2E6MDp7fX19', 1776842802);
INSERT INTO `sessions` VALUES ('lxzscuxX4hRy1C5Z9qOdydm38izBRjszfKRRN8i3', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiUFpjdWhHZG5qMEhVSGEyeWMyTU9NaUszQkVPMm1pOWFQQ3p3bDRMYiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjM6Imh0dHA6Ly9wYXltZW50LWFwcC50ZXN0IjtzOjU6InJvdXRlIjtOO31zOjY6Il9mbGFzaCI7YToyOntzOjM6Im9sZCI7YTowOnt9czozOiJuZXciO2E6MDp7fX19', 1777614650);
INSERT INTO `sessions` VALUES ('mqxI5vuKFfcl8S5oKkuMOh5FIobUPmtIJe2mzV7g', NULL, '103.175.49.134', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiTVpUMjlLaklCVTY3eTFYYXNHN0ZjaG00OUhBUmRHbmRwSHRHRW1jRiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6NTQ6Imh0dHBzOi8vc3ViZHVhYmxlLWNhcmluZ2x5LXZlcnRpZS5uZ3Jvay1mcmVlLmRldi9sb2dpbiI7czo1OiJyb3V0ZSI7Tjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==', 1776845055);
INSERT INTO `sessions` VALUES ('TrxXN35M3Npf87ljdny0UxPzjyTWHgxJ1t3lsQhL', NULL, '182.2.74.189', 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Mobile Safari/537.36', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiQUZNc05Gc2QwUnlQaUlzY3dGVUtQUVJMWlRuSVdpc0FVZ0lQSEFTOCI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6NDg6Imh0dHBzOi8vc3ViZHVhYmxlLWNhcmluZ2x5LXZlcnRpZS5uZ3Jvay1mcmVlLmRldiI7czo1OiJyb3V0ZSI7Tjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==', 1776846995);

-- ----------------------------
-- Table structure for tagihan_settings
-- ----------------------------
DROP TABLE IF EXISTS `tagihan_settings`;
CREATE TABLE `tagihan_settings`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nominal` int NOT NULL DEFAULT 0,
  `nominal_wisudawan` int NULL DEFAULT NULL,
  `nominal_non_wisudawan` int NULL DEFAULT NULL,
  `aktif` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `tagihan_settings_key_unique`(`key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of tagihan_settings
-- ----------------------------

-- ----------------------------
-- Table structure for tahun_ajarans
-- ----------------------------
DROP TABLE IF EXISTS `tahun_ajarans`;
CREATE TABLE `tahun_ajarans`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of tahun_ajarans
-- ----------------------------
INSERT INTO `tahun_ajarans` VALUES (1, '2024/2025', 1, '2026-04-22 07:59:57', '2026-04-22 07:59:57');

-- ----------------------------
-- Table structure for transaksi_items
-- ----------------------------
DROP TABLE IF EXISTS `transaksi_items`;
CREATE TABLE `transaksi_items`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `transaksi_id` bigint UNSIGNED NOT NULL,
  `nama` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nominal` int NOT NULL,
  `bulan` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `transaksi_items_transaksi_id_foreign`(`transaksi_id` ASC) USING BTREE,
  CONSTRAINT `transaksi_items_transaksi_id_foreign` FOREIGN KEY (`transaksi_id`) REFERENCES `transaksis` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of transaksi_items
-- ----------------------------

-- ----------------------------
-- Table structure for transaksis
-- ----------------------------
DROP TABLE IF EXISTS `transaksis`;
CREATE TABLE `transaksis`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `tahun_ajaran_id` bigint UNSIGNED NULL DEFAULT NULL,
  `santri_id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `tanggal` datetime NOT NULL,
  `total` int NOT NULL,
  `metode` enum('Cash','Transfer') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Cash',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `transaksis_santri_id_foreign`(`santri_id` ASC) USING BTREE,
  INDEX `transaksis_user_id_foreign`(`user_id` ASC) USING BTREE,
  INDEX `transaksis_tahun_ajaran_id_foreign`(`tahun_ajaran_id` ASC) USING BTREE,
  CONSTRAINT `transaksis_santri_id_foreign` FOREIGN KEY (`santri_id`) REFERENCES `santris` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `transaksis_tahun_ajaran_id_foreign` FOREIGN KEY (`tahun_ajaran_id`) REFERENCES `tahun_ajarans` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `transaksis_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of transaksis
-- ----------------------------

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('admin','tu') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'tu',
  `remember_token` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `users_username_unique`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, 'Administrator', 'admin', '$2y$12$vy.7jR/pN2eIuJjcwurJ6O1PLGEMetvfSh2LGO3bTRNsdYbd6sPCq', 'admin', NULL, '2026-04-22 07:33:10', '2026-04-22 07:33:10');
INSERT INTO `users` VALUES (2, 'Tata Usaha', 'tu', '$2y$12$qAISKnPpKu5fSr9BKu/n/OtfmYe.SlFg8jfOPt/SOQ8szWxnTzZ1e', 'tu', NULL, '2026-04-22 07:33:10', '2026-04-22 07:33:10');

SET FOREIGN_KEY_CHECKS = 1;
