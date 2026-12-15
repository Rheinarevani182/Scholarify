-- Scholarify UAS 14 December 2026. Fresh database only.
CREATE DATABASE IF NOT EXISTS `scholarify_db2` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `scholarify_db2`;

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `entity_type` varchar(50) NOT NULL,
  `entity_id` bigint(20) unsigned NOT NULL,
  `detail` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`detail`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `audit_logs_user_id_foreign` (`user_id`),
  CONSTRAINT `audit_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `bookmarks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `item_type` varchar(20) NOT NULL,
  `item_id` bigint(20) unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `bookmarks_user_id_item_type_item_id_unique` (`user_id`,`item_type`,`item_id`),
  CONSTRAINT `bookmarks_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `bookmarks` WRITE;
/*!40000 ALTER TABLE `bookmarks` DISABLE KEYS */;
/*!40000 ALTER TABLE `bookmarks` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `cache` WRITE;
/*!40000 ALTER TABLE `cache` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `cache_locks` WRITE;
/*!40000 ALTER TABLE `cache_locks` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache_locks` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `competitions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `organizer_profile_id` bigint(20) unsigned DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `category` varchar(80) NOT NULL DEFAULT 'Akademik & Ilmiah',
  `geographic_level` varchar(30) NOT NULL DEFAULT 'national',
  `audience` varchar(35) NOT NULL DEFAULT 'umum',
  `mode` varchar(20) NOT NULL DEFAULT 'online',
  `participation_fee` varchar(20) NOT NULL DEFAULT 'free',
  `participant_fee_amount` int(10) unsigned DEFAULT NULL,
  `description` text NOT NULL,
  `registration_url` varchar(2048) NOT NULL,
  `poster_path` varchar(255) DEFAULT NULL,
  `poster_external_url` varchar(2048) DEFAULT NULL,
  `source_url` varchar(2048) DEFAULT NULL,
  `source_verified_at` timestamp NULL DEFAULT NULL,
  `deadline` date NOT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'awaiting_payment',
  `payment_status` varchar(20) NOT NULL DEFAULT 'unpaid',
  `publication_fee` int(10) unsigned NOT NULL DEFAULT 0,
  `review_note` text DEFAULT NULL,
  `featured` tinyint(1) NOT NULL DEFAULT 0,
  `is_demo` tinyint(1) NOT NULL DEFAULT 0,
  `organizer_name` varchar(255) NOT NULL,
  `starts_at` date DEFAULT NULL,
  `prize` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `registration_mode` varchar(20) NOT NULL DEFAULT 'external',
  PRIMARY KEY (`id`),
  KEY `competitions_user_id_foreign` (`user_id`),
  KEY `competitions_organizer_profile_id_foreign` (`organizer_profile_id`),
  KEY `competitions_status_deadline_index` (`status`,`deadline`),
  KEY `competitions_status_index` (`status`),
  CONSTRAINT `competitions_organizer_profile_id_foreign` FOREIGN KEY (`organizer_profile_id`) REFERENCES `organizer_profiles` (`id`) ON DELETE SET NULL,
  CONSTRAINT `competitions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `competitions` WRITE;
/*!40000 ALTER TABLE `competitions` DISABLE KEYS */;
INSERT INTO `competitions` VALUES (1,2,1,'Inovasi Muda — Kompetisi Ide Digital 2027','IT & Teknologi','national','mahasiswa','online','free',NULL,'Tuangkan ide digital yang menjawab masalah di sekitarmu. Inovasi Muda terbuka untuk mahasiswa aktif dari berbagai program studi.\n\nPersyaratan:\n• Tim terdiri dari 2–3 mahasiswa.\n• Proposal berisi masalah, solusi, target pengguna, dan rancangan awal produk.\n• Karya orisinal dan belum memenangkan kompetisi lain.\n\nTahapan: pendaftaran, pengumpulan proposal, seleksi, dan presentasi final secara daring. Pendaftaran gratis.','https://example.invalid/registration','posters/poster-inovasi.png',NULL,NULL,NULL,'2027-01-20','approved','paid',10000,NULL,0,1,'Ruang Karya Nusantara','2027-01-27','Total hadiah Rp15.000.000 dan sertifikat','2026-12-14 01:04:00','2026-12-14 01:04:00','internal');
INSERT INTO `competitions` VALUES (2,2,1,'Ruang Visual — Lomba Desain Poster 2027','Seni & Kreatif','province','umum','online','free',NULL,'Sampaikan gagasan melalui poster bertema kota yang lebih ramah dan berkelanjutan. Ruang Visual terbuka untuk pelajar dan masyarakat umum.\n\nKetentuan karya:\n• Poster digital berukuran A3, format JPG atau PNG.\n• Karya orisinal, tidak mengandung ujaran kebencian, dan tidak melanggar hak cipta.\n• Setiap peserta dapat mengirim satu karya beserta narasi singkat.\n\nPenilaian meliputi konsep, komposisi, tipografi, dan kekuatan pesan. Pendaftaran gratis.','https://example.invalid/registration','posters/poster-desain.png',NULL,NULL,NULL,'2027-01-28','approved','paid',5000,NULL,0,1,'Studio Kreasi Bersama','2027-02-04','Total hadiah Rp7.500.000 dan sertifikat','2026-12-14 01:04:00','2026-12-14 01:04:00','internal');
INSERT INTO `competitions` VALUES (3,2,1,'Inovasi Muda — Pengajuan Publikasi','IT & Teknologi','national','mahasiswa','online','free',NULL,'Tuangkan ide digital yang menjawab masalah di sekitarmu. Inovasi Muda terbuka untuk mahasiswa aktif dari berbagai program studi.\n\nPersyaratan:\n• Tim terdiri dari 2–3 mahasiswa.\n• Proposal berisi masalah, solusi, target pengguna, dan rancangan awal produk.\n• Karya orisinal dan belum memenangkan kompetisi lain.\n\nTahapan: pendaftaran, pengumpulan proposal, seleksi, dan presentasi final secara daring. Pendaftaran gratis.','https://example.invalid/registration','posters/poster-inovasi.png',NULL,NULL,NULL,'2027-01-20','awaiting_payment','unpaid',10000,NULL,0,1,'Ruang Karya Nusantara','2027-01-27','Total hadiah Rp15.000.000 dan sertifikat','2026-12-14 01:04:00','2026-12-14 01:04:00','internal');
INSERT INTO `competitions` VALUES (4,2,1,'Ruang Visual — Pengajuan Perbaikan','Seni & Kreatif','province','umum','online','free',NULL,'Sampaikan gagasan melalui poster bertema kota yang lebih ramah dan berkelanjutan. Ruang Visual terbuka untuk pelajar dan masyarakat umum.\n\nKetentuan karya:\n• Poster digital berukuran A3, format JPG atau PNG.\n• Karya orisinal, tidak mengandung ujaran kebencian, dan tidak melanggar hak cipta.\n• Setiap peserta dapat mengirim satu karya beserta narasi singkat.\n\nPenilaian meliputi konsep, komposisi, tipografi, dan kekuatan pesan. Pendaftaran gratis.','https://example.invalid/registration','posters/poster-desain.png',NULL,NULL,NULL,'2027-01-28','rejected','paid',5000,'Lengkapi ketentuan ukuran karya, kriteria penilaian, dan jadwal pengumuman pemenang.',0,1,'Studio Kreasi Bersama','2027-02-04','Total hadiah Rp7.500.000 dan sertifikat','2026-12-14 01:04:00','2026-12-14 01:04:00','internal');
/*!40000 ALTER TABLE `competitions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `failed_jobs` WRITE;
/*!40000 ALTER TABLE `failed_jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `failed_jobs` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `job_batches` WRITE;
/*!40000 ALTER TABLE `job_batches` DISABLE KEYS */;
/*!40000 ALTER TABLE `job_batches` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) unsigned NOT NULL,
  `reserved_at` int(10) unsigned DEFAULT NULL,
  `available_at` int(10) unsigned NOT NULL,
  `created_at` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `jobs` WRITE;
/*!40000 ALTER TABLE `jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `jobs` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES (1,'0001_01_01_000000_create_users_table',1);
INSERT INTO `migrations` VALUES (2,'0001_01_01_000001_create_cache_table',1);
INSERT INTO `migrations` VALUES (3,'0001_01_01_000002_create_jobs_table',1);
INSERT INTO `migrations` VALUES (4,'2026_12_14_000001_complete_scholarify_schema',1);
INSERT INTO `migrations` VALUES (5,'2026_12_14_000002_normalize_payment_status',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizer_profiles` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `organization_name` varchar(255) NOT NULL,
  `contact_phone` varchar(35) NOT NULL,
  `website` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'pending',
  `review_note` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `organizer_profiles_user_id_unique` (`user_id`),
  KEY `organizer_profiles_status_index` (`status`),
  CONSTRAINT `organizer_profiles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `organizer_profiles` WRITE;
/*!40000 ALTER TABLE `organizer_profiles` DISABLE KEYS */;
INSERT INTO `organizer_profiles` VALUES (1,2,'Ruang Karya Nusantara','080000000000',NULL,'Komunitas pembelajaran, pengembangan ide digital, dan kreativitas generasi muda.','approved','Identitas dan kontak penyelenggara telah ditinjau oleh admin.','2026-12-14 01:04:00','2026-12-14 01:04:00');
/*!40000 ALTER TABLE `organizer_profiles` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `competition_id` bigint(20) unsigned DEFAULT NULL,
  `scholarship_id` bigint(20) unsigned DEFAULT NULL,
  `order_id` varchar(255) NOT NULL,
  `amount` int(10) unsigned NOT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'pending',
  `provider` varchar(30) NOT NULL DEFAULT 'internal_simulator',
  `checkout_url` text DEFAULT NULL,
  `provider_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`provider_payload`)),
  `paid_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `payments_order_id_unique` (`order_id`),
  UNIQUE KEY `payments_competition_id_unique` (`competition_id`),
  UNIQUE KEY `payments_scholarship_id_unique` (`scholarship_id`),
  KEY `payments_user_id_foreign` (`user_id`),
  CONSTRAINT `payments_competition_id_foreign` FOREIGN KEY (`competition_id`) REFERENCES `competitions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `payments_scholarship_id_foreign` FOREIGN KEY (`scholarship_id`) REFERENCES `scholarships` (`id`) ON DELETE CASCADE,
  CONSTRAINT `payments_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
INSERT INTO `payments` VALUES (1,2,1,NULL,'SCH-SEED-COMPETITION-1',10000,'paid','internal_simulator',NULL,'{\"mode\":\"demo\",\"no_real_money\":true}','2026-12-14 01:04:00','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `payments` VALUES (2,2,2,NULL,'SCH-SEED-COMPETITION-2',5000,'paid','internal_simulator',NULL,'{\"mode\":\"demo\",\"no_real_money\":true}','2026-12-14 01:04:00','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `payments` VALUES (3,2,NULL,1,'SCH-SEED-SCHOLARSHIP-1',10000,'paid','internal_simulator',NULL,'{\"mode\":\"demo\",\"no_real_money\":true}','2026-12-14 01:04:00','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `payments` VALUES (4,2,NULL,2,'SCH-SEED-SCHOLARSHIP-2',15000,'paid','internal_simulator',NULL,'{\"mode\":\"demo\",\"no_real_money\":true}','2026-12-14 01:04:00','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `payments` VALUES (5,2,4,NULL,'SCH-SEED-COMPETITION-4',5000,'paid','internal_simulator',NULL,'{\"mode\":\"demo\",\"no_real_money\":true}','2026-12-14 01:04:00','2026-12-14 01:04:00','2026-12-14 01:04:00');
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) unsigned NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `personal_access_tokens` WRITE;
/*!40000 ALTER TABLE `personal_access_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `personal_access_tokens` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reports` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `competition_id` bigint(20) unsigned DEFAULT NULL,
  `reason` varchar(100) NOT NULL,
  `details` text DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'open',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `scholarship_id` bigint(20) unsigned DEFAULT NULL,
  `admin_note` text DEFAULT NULL,
  `reviewed_by` bigint(20) unsigned DEFAULT NULL,
  `resolved_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `reports_user_id_foreign` (`user_id`),
  KEY `reports_competition_id_foreign` (`competition_id`),
  KEY `reports_status_index` (`status`),
  KEY `reports_scholarship_id_foreign` (`scholarship_id`),
  KEY `reports_reviewed_by_foreign` (`reviewed_by`),
  CONSTRAINT `reports_competition_id_foreign` FOREIGN KEY (`competition_id`) REFERENCES `competitions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `reports_reviewed_by_foreign` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `reports_scholarship_id_foreign` FOREIGN KEY (`scholarship_id`) REFERENCES `scholarships` (`id`) ON DELETE CASCADE,
  CONSTRAINT `reports_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `reports` WRITE;
/*!40000 ALTER TABLE `reports` DISABLE KEYS */;
/*!40000 ALTER TABLE `reports` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `scholarships` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `organizer_profile_id` bigint(20) unsigned DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `category` varchar(80) NOT NULL DEFAULT 'Beasiswa',
  `geographic_level` varchar(30) NOT NULL DEFAULT 'national',
  `audience` varchar(35) NOT NULL DEFAULT 'umum',
  `mode` varchar(20) NOT NULL DEFAULT 'online',
  `participation_fee` varchar(20) NOT NULL DEFAULT 'free',
  `participant_fee_amount` int(10) unsigned DEFAULT NULL,
  `description` text NOT NULL,
  `registration_url` varchar(2048) NOT NULL,
  `poster_path` varchar(255) DEFAULT NULL,
  `poster_external_url` varchar(2048) DEFAULT NULL,
  `source_url` varchar(2048) DEFAULT NULL,
  `source_verified_at` timestamp NULL DEFAULT NULL,
  `deadline` date NOT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'awaiting_payment',
  `payment_status` varchar(20) NOT NULL DEFAULT 'unpaid',
  `publication_fee` int(10) unsigned NOT NULL DEFAULT 0,
  `review_note` text DEFAULT NULL,
  `featured` tinyint(1) NOT NULL DEFAULT 0,
  `is_demo` tinyint(1) NOT NULL DEFAULT 0,
  `provider` varchar(255) NOT NULL,
  `level` varchar(40) NOT NULL DEFAULT 'S1',
  `location_type` varchar(30) NOT NULL DEFAULT 'domestic',
  `benefit` varchar(255) DEFAULT NULL,
  `published` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `registration_mode` varchar(20) NOT NULL DEFAULT 'external',
  PRIMARY KEY (`id`),
  KEY `scholarships_user_id_foreign` (`user_id`),
  KEY `scholarships_organizer_profile_id_foreign` (`organizer_profile_id`),
  KEY `scholarships_status_deadline_index` (`status`,`deadline`),
  KEY `scholarships_status_index` (`status`),
  CONSTRAINT `scholarships_organizer_profile_id_foreign` FOREIGN KEY (`organizer_profile_id`) REFERENCES `organizer_profiles` (`id`) ON DELETE SET NULL,
  CONSTRAINT `scholarships_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `scholarships` WRITE;
/*!40000 ALTER TABLE `scholarships` DISABLE KEYS */;
INSERT INTO `scholarships` VALUES (1,2,1,'Beasiswa Cakrawala 2027','Beasiswa','national','mahasiswa','online','free',NULL,'Program dukungan pendidikan untuk mahasiswa S1 yang memiliki semangat belajar dan kontribusi sosial.\n\nPersyaratan:\n• Mahasiswa aktif semester 2–6.\n• IPK minimal 3,00.\n• Menyiapkan transkrip, esai motivasi, dan rencana pengembangan diri.\n\nPenerima memperoleh bantuan UKT serta pendampingan akademik dan karier. Seleksi melalui administrasi, penilaian esai, dan wawancara daring.','https://example.invalid/registration','posters/poster-cakrawala.png',NULL,NULL,NULL,'2027-02-15','approved','paid',10000,NULL,0,1,'Yayasan Cakrawala Asa','S1','domestic','Bantuan UKT hingga Rp8.000.000 per semester dan mentoring',1,'2026-12-14 01:04:00','2026-12-14 01:04:00','internal');
INSERT INTO `scholarships` VALUES (2,2,1,'Global Horizon Scholarship 2027','Beasiswa','international','mahasiswa','online','free',NULL,'Global Horizon mempertemukan mahasiswa dengan pengalaman pembelajaran lintas negara dan pendampingan mentor internasional.\n\nPersyaratan:\n• Mahasiswa aktif S1 atau S2.\n• Mampu berkomunikasi dalam bahasa Inggris.\n• Mengirim CV, esai motivasi, dan proposal proyek berdampak.\n\nDukungan mencakup learning grant dan sesi mentoring. Tahapan seleksi terdiri dari penilaian dokumen dan wawancara secara daring.','https://example.invalid/registration','posters/poster-global.png',NULL,NULL,NULL,'2027-02-28','approved','paid',15000,NULL,0,1,'Meridian Learning Collective','S1 / S2','international','Learning grant, pertukaran pembelajaran, dan global mentorship',1,'2026-12-14 01:04:00','2026-12-14 01:04:00','internal');
/*!40000 ALTER TABLE `scholarships` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_settings` (
  `key` varchar(255) NOT NULL,
  `value` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `site_settings` WRITE;
/*!40000 ALTER TABLE `site_settings` DISABLE KEYS */;
/*!40000 ALTER TABLE `site_settings` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `submission_histories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `item_type` varchar(20) NOT NULL,
  `item_id` bigint(20) unsigned NOT NULL,
  `actor_id` bigint(20) unsigned DEFAULT NULL,
  `status` varchar(30) NOT NULL,
  `note` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `submission_histories_actor_id_foreign` (`actor_id`),
  KEY `submission_histories_item_type_item_id_index` (`item_type`,`item_id`),
  CONSTRAINT `submission_histories_actor_id_foreign` FOREIGN KEY (`actor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `submission_histories` WRITE;
/*!40000 ALTER TABLE `submission_histories` DISABLE KEYS */;
INSERT INTO `submission_histories` VALUES (1,'competition',1,2,'pending_review','Pembayaran diterima. Pengajuan ditinjau admin.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (2,'competition',1,1,'approved','Informasi disetujui dan diterbitkan.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (3,'competition',2,2,'pending_review','Pembayaran diterima. Pengajuan ditinjau admin.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (4,'competition',2,1,'approved','Informasi disetujui dan diterbitkan.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (5,'scholarship',1,2,'pending_review','Pembayaran diterima. Pengajuan ditinjau admin.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (6,'scholarship',1,1,'approved','Informasi disetujui dan diterbitkan.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (7,'scholarship',2,2,'pending_review','Pembayaran diterima. Pengajuan ditinjau admin.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (8,'scholarship',2,1,'approved','Informasi disetujui dan diterbitkan.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (9,'competition',3,2,'awaiting_payment','Pengajuan disimpan. Lanjutkan pembayaran biaya publikasi.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (10,'competition',4,2,'pending_review','Pembayaran diterima. Pengajuan masuk antrean admin.','2026-12-14 01:04:00','2026-12-14 01:04:00');
INSERT INTO `submission_histories` VALUES (11,'competition',4,1,'rejected','Lengkapi ketentuan ukuran karya, kriteria penilaian, dan jadwal pengumuman pemenang.','2026-12-14 01:04:00','2026-12-14 01:04:00');
/*!40000 ALTER TABLE `submission_histories` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `role` varchar(20) NOT NULL DEFAULT 'user',
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  KEY `users_role_index` (`role`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'Rheina','admin@scholarify.test',NULL,'$2y$12$bb0Ou3EvGoImixTm6UCR9e7K4ud.e/yU4P4FZWcX60PaD6lDLiOJ.',NULL,'2026-12-14 01:04:00','2026-12-14 01:04:00','admin');
INSERT INTO `users` VALUES (2,'Nara Putri','penyelenggara@scholarify.test',NULL,'$2y$12$Y8UQaw8W63Oe9HFQYlOzZeQJ7kKhpkBu1RQt1VKRdRH8bZ3MUlsIe',NULL,'2026-12-14 01:04:00','2026-12-14 01:04:00','organizer');
INSERT INTO `users` VALUES (3,'Arga Pratama','pengguna@scholarify.test',NULL,'$2y$12$MeaaD393GksVMX8CdlJvaehBaGefKsPulpq30Jg2WETreeRQOjXfm',NULL,'2026-12-14 01:04:00','2026-12-14 01:04:00','user');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

