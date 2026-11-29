
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `genepath` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `genepath`;
DROP TABLE IF EXISTS `auth_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `auth_group` WRITE;
/*!40000 ALTER TABLE `auth_group` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `auth_group_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `group_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `auth_group_permissions` WRITE;
/*!40000 ALTER TABLE `auth_group_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group_permissions` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `auth_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_permission` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `content_type_id` int NOT NULL,
  `codename` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`),
  CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=73 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `auth_permission` WRITE;
/*!40000 ALTER TABLE `auth_permission` DISABLE KEYS */;
INSERT INTO `auth_permission` VALUES (1,'Can add log entry',1,'add_logentry'),(2,'Can change log entry',1,'change_logentry'),(3,'Can delete log entry',1,'delete_logentry'),(4,'Can view log entry',1,'view_logentry'),(5,'Can add permission',2,'add_permission'),(6,'Can change permission',2,'change_permission'),(7,'Can delete permission',2,'delete_permission'),(8,'Can view permission',2,'view_permission'),(9,'Can add group',3,'add_group'),(10,'Can change group',3,'change_group'),(11,'Can delete group',3,'delete_group'),(12,'Can view group',3,'view_group'),(13,'Can add user',4,'add_user'),(14,'Can change user',4,'change_user'),(15,'Can delete user',4,'delete_user'),(16,'Can view user',4,'view_user'),(17,'Can add content type',5,'add_contenttype'),(18,'Can change content type',5,'change_contenttype'),(19,'Can delete content type',5,'delete_contenttype'),(20,'Can view content type',5,'view_contenttype'),(21,'Can add session',6,'add_session'),(22,'Can change session',6,'change_session'),(23,'Can delete session',6,'delete_session'),(24,'Can view session',6,'view_session'),(25,'Can add gene',7,'add_gene'),(26,'Can change gene',7,'change_gene'),(27,'Can delete gene',7,'delete_gene'),(28,'Can view gene',7,'view_gene'),(29,'Can add organism',8,'add_organism'),(30,'Can change organism',8,'change_organism'),(31,'Can delete organism',8,'delete_organism'),(32,'Can view organism',8,'view_organism'),(33,'Can add platform',9,'add_platform'),(34,'Can change platform',9,'change_platform'),(35,'Can delete platform',9,'delete_platform'),(36,'Can view platform',9,'view_platform'),(37,'Can add dataset',10,'add_dataset'),(38,'Can change dataset',10,'change_dataset'),(39,'Can delete dataset',10,'delete_dataset'),(40,'Can view dataset',10,'view_dataset'),(41,'Can add condition',11,'add_condition'),(42,'Can change condition',11,'change_condition'),(43,'Can delete condition',11,'delete_condition'),(44,'Can view condition',11,'view_condition'),(45,'Can add biospecimen',12,'add_biospecimen'),(46,'Can change biospecimen',12,'change_biospecimen'),(47,'Can delete biospecimen',12,'delete_biospecimen'),(48,'Can view biospecimen',12,'view_biospecimen'),(49,'Can add expression result',13,'add_expressionresult'),(50,'Can change expression result',13,'change_expressionresult'),(51,'Can delete expression result',13,'delete_expressionresult'),(52,'Can view expression result',13,'view_expressionresult'),(53,'Can add gene pathway',14,'add_genepathway'),(54,'Can change gene pathway',14,'change_genepathway'),(55,'Can delete gene pathway',14,'delete_genepathway'),(56,'Can view gene pathway',14,'view_genepathway'),(57,'Can add pathway',15,'add_pathway'),(58,'Can change pathway',15,'change_pathway'),(59,'Can delete pathway',15,'delete_pathway'),(60,'Can view pathway',15,'view_pathway'),(61,'Can add saved gene list',16,'add_savedgenelist'),(62,'Can change saved gene list',16,'change_savedgenelist'),(63,'Can delete saved gene list',16,'delete_savedgenelist'),(64,'Can view saved gene list',16,'view_savedgenelist'),(65,'Can add saved gene list item',17,'add_savedgenelistitem'),(66,'Can change saved gene list item',17,'change_savedgenelistitem'),(67,'Can delete saved gene list item',17,'delete_savedgenelistitem'),(68,'Can view saved gene list item',17,'view_savedgenelistitem'),(69,'Can add user profile',18,'add_userprofile'),(70,'Can change user profile',18,'change_userprofile'),(71,'Can delete user profile',18,'delete_userprofile'),(72,'Can view user profile',18,'view_userprofile');
/*!40000 ALTER TABLE `auth_permission` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `auth_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_user` (
  `id` int NOT NULL AUTO_INCREMENT,
  `password` varchar(128) NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `username` varchar(150) NOT NULL,
  `first_name` varchar(150) NOT NULL,
  `last_name` varchar(150) NOT NULL,
  `email` varchar(254) NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `auth_user` WRITE;
/*!40000 ALTER TABLE `auth_user` DISABLE KEYS */;
INSERT INTO `auth_user` VALUES (1,'pbkdf2_sha256$1000000$CbIPSRUjEu0mJ21EGJSi4y$hOCLMv1QGM0pudI2+Vi3XvpiRxoJGlwzS2ybuybJg4g=','2026-11-28 17:34:23.762782',0,'curator1','','','curator1@example.org',0,1,'2026-11-28 17:21:00.900588'),(2,'pbkdf2_sha256$1000000$jM5kyfKGPEe5Mywxv9Q0MT$tWolCK6oN1/FlxjgGNLTQjHmpGJ076hoonzrQ+rfGBY=',NULL,0,'researcher1','','','researcher1@example.org',0,1,'2026-11-28 17:21:01.057130');
/*!40000 ALTER TABLE `auth_user` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `auth_user_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_user_groups` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `group_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_user_groups_user_id_group_id_94350c0c_uniq` (`user_id`,`group_id`),
  KEY `auth_user_groups_group_id_97559544_fk_auth_group_id` (`group_id`),
  CONSTRAINT `auth_user_groups_group_id_97559544_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`),
  CONSTRAINT `auth_user_groups_user_id_6a12ed8b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `auth_user_groups` WRITE;
/*!40000 ALTER TABLE `auth_user_groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_user_groups` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `auth_user_user_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_user_user_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_user_user_permissions_user_id_permission_id_14a6b632_uniq` (`user_id`,`permission_id`),
  KEY `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_user_user_permissions_user_id_a95ead1b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `auth_user_user_permissions` WRITE;
/*!40000 ALTER TABLE `auth_user_user_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_user_user_permissions` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `biospecimen`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biospecimen` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `sample_code` varchar(60) NOT NULL,
  `tissue` varchar(20) NOT NULL DEFAULT 'other',
  `replicate_no` smallint unsigned NOT NULL DEFAULT '1',
  `collection_date` date DEFAULT NULL,
  `condition_id` bigint NOT NULL,
  `dataset_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_specimen_dataset_code` (`dataset_id`,`sample_code`),
  KEY `biospecimen_condition_id_72719d16_fk_experimental_condition_id` (`condition_id`),
  CONSTRAINT `biospecimen_condition_id_72719d16_fk_experimental_condition_id` FOREIGN KEY (`condition_id`) REFERENCES `experimental_condition` (`id`),
  CONSTRAINT `biospecimen_dataset_id_8d1ea214_fk_dataset_id` FOREIGN KEY (`dataset_id`) REFERENCES `dataset` (`id`),
  CONSTRAINT `biospecimen_chk_1` CHECK ((`replicate_no` >= 0)),
  CONSTRAINT `chk_specimen_replicate_pos` CHECK ((`replicate_no` >= 1))
) ENGINE=InnoDB AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `biospecimen` WRITE;
/*!40000 ALTER TABLE `biospecimen` DISABLE KEYS */;
INSERT INTO `biospecimen` VALUES (1,'DEMO0001-C1-R1','lung',1,'2025-01-14',1,1),(2,'DEMO0001-C1-R2','lung',2,'2025-01-15',1,1),(3,'DEMO0001-C1-R3','lung',3,'2025-01-16',1,1),(4,'DEMO0001-C2-R1','lung',1,'2025-01-21',2,1),(5,'DEMO0001-C2-R2','lung',2,'2025-01-22',2,1),(6,'DEMO0001-C2-R3','lung',3,'2025-01-23',2,1),(7,'DEMO0001-C3-R1','lung',1,'2025-01-28',3,1),(8,'DEMO0001-C3-R2','lung',2,'2025-01-29',3,1),(9,'DEMO0001-C3-R3','lung',3,'2025-01-30',3,1),(10,'DEMO0002-C1-R1','breast',1,'2025-01-14',4,2),(11,'DEMO0002-C1-R2','breast',2,'2025-01-15',4,2),(12,'DEMO0002-C1-R3','breast',3,'2025-01-16',4,2),(13,'DEMO0002-C2-R1','breast',1,'2025-01-21',5,2),(14,'DEMO0002-C2-R2','breast',2,'2025-01-22',5,2),(15,'DEMO0002-C2-R3','breast',3,'2025-01-23',5,2),(16,'DEMO0002-C3-R1','breast',1,'2025-01-28',6,2),(17,'DEMO0002-C3-R2','breast',2,'2025-01-29',6,2),(18,'DEMO0002-C3-R3','breast',3,'2025-01-30',6,2),(19,'DEMO0003-C1-R1','liver',1,'2025-01-14',7,3),(20,'DEMO0003-C1-R2','liver',2,'2025-01-15',7,3),(21,'DEMO0003-C1-R3','liver',3,'2025-01-16',7,3),(22,'DEMO0003-C2-R1','liver',1,'2025-01-21',8,3),(23,'DEMO0003-C2-R2','liver',2,'2025-01-22',8,3),(24,'DEMO0003-C2-R3','liver',3,'2025-01-23',8,3),(25,'DEMO0003-C3-R1','liver',1,'2025-01-28',9,3),(26,'DEMO0003-C3-R2','liver',2,'2025-01-29',9,3),(27,'DEMO0003-C3-R3','liver',3,'2025-01-30',9,3),(28,'DEMO0004-C1-R1','brain',1,'2025-01-14',10,4),(29,'DEMO0004-C1-R2','brain',2,'2025-01-15',10,4),(30,'DEMO0004-C1-R3','brain',3,'2025-01-16',10,4),(31,'DEMO0004-C2-R1','brain',1,'2025-01-21',11,4),(32,'DEMO0004-C2-R2','brain',2,'2025-01-22',11,4),(33,'DEMO0004-C2-R3','brain',3,'2025-01-23',11,4),(34,'DEMO0005-C1-R1','lung',1,'2025-01-14',12,5),(35,'DEMO0005-C1-R2','lung',2,'2025-01-15',12,5),(36,'DEMO0005-C1-R3','lung',3,'2025-01-16',12,5),(37,'DEMO0005-C2-R1','lung',1,'2025-01-21',13,5),(38,'DEMO0005-C2-R2','lung',2,'2025-01-22',13,5),(39,'DEMO0005-C2-R3','lung',3,'2025-01-23',13,5),(40,'DEMO0006-C1-R1','liver',1,'2025-01-14',14,6),(41,'DEMO0006-C1-R2','liver',2,'2025-01-15',14,6),(42,'DEMO0006-C1-R3','liver',3,'2025-01-16',14,6),(43,'DEMO0006-C2-R1','liver',1,'2025-01-21',15,6),(44,'DEMO0006-C2-R2','liver',2,'2025-01-22',15,6),(45,'DEMO0006-C2-R3','liver',3,'2025-01-23',15,6),(46,'DEMO0006-C3-R1','liver',1,'2025-01-28',16,6),(47,'DEMO0006-C3-R2','liver',2,'2025-01-29',16,6),(48,'DEMO0006-C3-R3','liver',3,'2025-01-30',16,6),(49,'DEMO0007-C1-R1','kidney',1,'2025-01-14',17,7),(50,'DEMO0007-C1-R2','kidney',2,'2025-01-15',17,7),(51,'DEMO0007-C1-R3','kidney',3,'2025-01-16',17,7),(52,'DEMO0007-C2-R1','kidney',1,'2025-01-21',18,7),(53,'DEMO0007-C2-R2','kidney',2,'2025-01-22',18,7),(54,'DEMO0007-C2-R3','kidney',3,'2025-01-23',18,7),(55,'DEMO0008-C1-R1','heart',1,'2025-01-14',19,8),(56,'DEMO0008-C1-R2','heart',2,'2025-01-15',19,8),(57,'DEMO0008-C1-R3','heart',3,'2025-01-16',19,8),(58,'DEMO0008-C2-R1','heart',1,'2025-01-21',20,8),(59,'DEMO0008-C2-R2','heart',2,'2025-01-22',20,8),(60,'DEMO0008-C2-R3','heart',3,'2025-01-23',20,8),(61,'DEMO0008-C3-R1','heart',1,'2025-01-28',21,8),(62,'DEMO0008-C3-R2','heart',2,'2025-01-29',21,8),(63,'DEMO0008-C3-R3','heart',3,'2025-01-30',21,8);
/*!40000 ALTER TABLE `biospecimen` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `dataset`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dataset` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `accession` varchar(30) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` longtext NOT NULL,
  `status` varchar(10) NOT NULL DEFAULT 'published',
  `created_at` datetime(6) NOT NULL,
  `submitted_by_id` int DEFAULT NULL,
  `organism_id` bigint NOT NULL,
  `platform_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `accession` (`accession`),
  KEY `dataset_submitted_by_id_f15cf509_fk_auth_user_id` (`submitted_by_id`),
  KEY `dataset_organism_id_6144a316_fk_organism_id` (`organism_id`),
  KEY `dataset_platform_id_7774158d_fk_platform_id` (`platform_id`),
  CONSTRAINT `dataset_organism_id_6144a316_fk_organism_id` FOREIGN KEY (`organism_id`) REFERENCES `organism` (`id`),
  CONSTRAINT `dataset_platform_id_7774158d_fk_platform_id` FOREIGN KEY (`platform_id`) REFERENCES `platform` (`id`),
  CONSTRAINT `dataset_submitted_by_id_f15cf509_fk_auth_user_id` FOREIGN KEY (`submitted_by_id`) REFERENCES `auth_user` (`id`),
  CONSTRAINT `chk_dataset_status` CHECK ((`status` in (_utf8mb4'draft',_utf8mb4'published')))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `dataset` WRITE;
/*!40000 ALTER TABLE `dataset` DISABLE KEYS */;
INSERT INTO `dataset` VALUES (1,'DEMO0001','Hypoxia response in lung epithelial cells','Synthetic demonstration dataset. 3 conditions, three replicates each.','published','2026-11-28 17:21:01.218842',1,1,1),(2,'DEMO0002','Doxorubicin treatment of breast cancer cells','Synthetic demonstration dataset. 3 conditions, three replicates each.','published','2026-11-28 17:21:01.238773',1,1,2),(3,'DEMO0003','Cytokine stimulation of hepatocytes','Synthetic demonstration dataset. 3 conditions, three replicates each.','published','2026-11-28 17:21:01.254711',1,1,1),(4,'DEMO0004','Glioma versus normal brain tissue','Synthetic demonstration dataset. 2 conditions, three replicates each.','published','2026-11-28 17:21:01.268091',1,1,3),(5,'DEMO0005','EGFR inhibitor response in lung adenocarcinoma (unreviewed)','Synthetic demonstration dataset. 2 conditions, three replicates each.','draft','2026-11-28 17:21:01.276473',1,1,1),(6,'DEMO0006','Mouse liver on a high-fat diet','Synthetic demonstration dataset. 3 conditions, three replicates each.','published','2026-11-28 17:21:01.285667',1,2,1),(7,'DEMO0007','Mouse kidney ischemia-reperfusion injury','Synthetic demonstration dataset. 2 conditions, three replicates each.','published','2026-11-28 17:21:01.298640',1,2,2),(8,'DEMO0008','Mouse heart pressure overload','Synthetic demonstration dataset. 3 conditions, three replicates each.','published','2026-11-28 17:21:01.305274',1,2,1);
/*!40000 ALTER TABLE `dataset` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `django_admin_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_admin_log` (
  `id` int NOT NULL AUTO_INCREMENT,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext,
  `object_repr` varchar(200) NOT NULL,
  `action_flag` smallint unsigned NOT NULL,
  `change_message` longtext NOT NULL,
  `content_type_id` int DEFAULT NULL,
  `user_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  KEY `django_admin_log_user_id_c564eba6_fk_auth_user_id` (`user_id`),
  CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  CONSTRAINT `django_admin_log_user_id_c564eba6_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`),
  CONSTRAINT `django_admin_log_chk_1` CHECK ((`action_flag` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `django_admin_log` WRITE;
/*!40000 ALTER TABLE `django_admin_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `django_admin_log` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `django_content_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_content_type` (
  `id` int NOT NULL AUTO_INCREMENT,
  `app_label` varchar(100) NOT NULL,
  `model` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `django_content_type` WRITE;
/*!40000 ALTER TABLE `django_content_type` DISABLE KEYS */;
INSERT INTO `django_content_type` VALUES (1,'admin','logentry'),(3,'auth','group'),(2,'auth','permission'),(4,'auth','user'),(5,'contenttypes','contenttype'),(12,'explorer','biospecimen'),(11,'explorer','condition'),(10,'explorer','dataset'),(13,'explorer','expressionresult'),(7,'explorer','gene'),(14,'explorer','genepathway'),(8,'explorer','organism'),(15,'explorer','pathway'),(9,'explorer','platform'),(16,'explorer','savedgenelist'),(17,'explorer','savedgenelistitem'),(18,'explorer','userprofile'),(6,'sessions','session');
/*!40000 ALTER TABLE `django_content_type` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `django_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_migrations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `app` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `applied` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `django_migrations` WRITE;
/*!40000 ALTER TABLE `django_migrations` DISABLE KEYS */;
INSERT INTO `django_migrations` VALUES (1,'contenttypes','0001_initial','2026-11-28 17:20:58.950979'),(2,'auth','0001_initial','2026-11-28 17:20:59.220102'),(3,'admin','0001_initial','2026-11-28 17:20:59.287995'),(4,'admin','0002_logentry_remove_auto_add','2026-11-28 17:20:59.295734'),(5,'admin','0003_logentry_add_action_flag_choices','2026-11-28 17:20:59.301738'),(6,'contenttypes','0002_remove_content_type_name','2026-11-28 17:20:59.348153'),(7,'auth','0002_alter_permission_name_max_length','2026-11-28 17:20:59.373833'),(8,'auth','0003_alter_user_email_max_length','2026-11-28 17:20:59.388802'),(9,'auth','0004_alter_user_username_opts','2026-11-28 17:20:59.393288'),(10,'auth','0005_alter_user_last_login_null','2026-11-28 17:20:59.420801'),(11,'auth','0006_require_contenttypes_0002','2026-11-28 17:20:59.423110'),(12,'auth','0007_alter_validators_add_error_messages','2026-11-28 17:20:59.427898'),(13,'auth','0008_alter_user_username_max_length','2026-11-28 17:20:59.457451'),(14,'auth','0009_alter_user_last_name_max_length','2026-11-28 17:20:59.486122'),(15,'auth','0010_alter_group_name_max_length','2026-11-28 17:20:59.502982'),(16,'auth','0011_update_proxy_permissions','2026-11-28 17:20:59.508740'),(17,'auth','0012_alter_user_first_name_max_length','2026-11-28 17:20:59.537096'),(18,'explorer','0001_initial','2026-11-28 17:21:00.370773'),(19,'sessions','0001_initial','2026-11-28 17:21:00.390677'),(20,'explorer','0002_add_db_defaults','2026-11-29 10:39:08.961810');
/*!40000 ALTER TABLE `django_migrations` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `django_session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_session` (
  `session_key` varchar(40) NOT NULL,
  `session_data` longtext NOT NULL,
  `expire_date` datetime(6) NOT NULL,
  PRIMARY KEY (`session_key`),
  KEY `django_session_expire_date_a5c62663` (`expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `django_session` WRITE;
/*!40000 ALTER TABLE `django_session` DISABLE KEYS */;
/*!40000 ALTER TABLE `django_session` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `experimental_condition`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `experimental_condition` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `description` varchar(255) NOT NULL DEFAULT '',
  `is_control` tinyint(1) NOT NULL DEFAULT '0',
  `dataset_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_condition_dataset_name` (`dataset_id`,`name`),
  CONSTRAINT `experimental_condition_dataset_id_17af043d_fk_dataset_id` FOREIGN KEY (`dataset_id`) REFERENCES `dataset` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `experimental_condition` WRITE;
/*!40000 ALTER TABLE `experimental_condition` DISABLE KEYS */;
INSERT INTO `experimental_condition` VALUES (1,'Normoxia','21% O2, 24 h',1,1),(2,'Hypoxia 6h','1% O2, 6 h',0,1),(3,'Hypoxia 24h','1% O2, 24 h',0,1),(4,'Vehicle','DMSO control',1,2),(5,'Dox 1uM','1 uM doxorubicin, 24 h',0,2),(6,'Dox 5uM','5 uM doxorubicin, 24 h',0,2),(7,'Untreated','Serum-free baseline',1,3),(8,'TNF 4h','10 ng/ml TNF, 4 h',0,3),(9,'IL6 4h','20 ng/ml IL-6, 4 h',0,3),(10,'Normal brain','Non-tumour tissue',1,4),(11,'Glioma','Grade IV tumour tissue',0,4),(12,'Vehicle','DMSO',1,5),(13,'EGFRi 48h','Inhibitor, 48 h',0,5),(14,'Chow','Standard chow',1,6),(15,'HFD 8wk','High-fat diet 8 weeks',0,6),(16,'HFD 16wk','High-fat diet 16 weeks',0,6),(17,'Sham','Sham surgery',1,7),(18,'IRI 24h','Ischemia-reperfusion, 24 h',0,7),(19,'Sham','Sham surgery',1,8),(20,'TAC 2wk','Aortic banding, 2 weeks',0,8),(21,'TAC 4wk','Aortic banding, 4 weeks',0,8);
/*!40000 ALTER TABLE `experimental_condition` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `expression_result`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expression_result` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `expression_value` decimal(10,3) NOT NULL,
  `log2_fold_change` decimal(8,3) NOT NULL DEFAULT '0.000',
  `p_value` decimal(10,9) NOT NULL DEFAULT '1.000000000',
  `adj_p_value` decimal(10,9) NOT NULL DEFAULT '1.000000000',
  `condition_id` bigint NOT NULL,
  `gene_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_expression_condition_gene` (`condition_id`,`gene_id`),
  KEY `idx_expr_gene_cond` (`gene_id`,`condition_id`),
  CONSTRAINT `expression_result_condition_id_3d77eb65_fk_experimen` FOREIGN KEY (`condition_id`) REFERENCES `experimental_condition` (`id`),
  CONSTRAINT `expression_result_gene_id_5994aeeb_fk_gene_id` FOREIGN KEY (`gene_id`) REFERENCES `gene` (`id`),
  CONSTRAINT `chk_adjp_range` CHECK (((`adj_p_value` >= 0) and (`adj_p_value` <= 1))),
  CONSTRAINT `chk_expression_nonneg` CHECK ((`expression_value` >= 0)),
  CONSTRAINT `chk_pvalue_range` CHECK (((`p_value` >= 0) and (`p_value` <= 1)))
) ENGINE=InnoDB AUTO_INCREMENT=654 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `expression_result` WRITE;
/*!40000 ALTER TABLE `expression_result` DISABLE KEYS */;
INSERT INTO `expression_result` VALUES (1,31.354,-0.006,1.000000000,1.000000000,1,1),(2,86.038,0.035,1.000000000,1.000000000,1,2),(3,21.369,0.012,1.000000000,1.000000000,1,3),(4,43.166,0.058,1.000000000,1.000000000,1,4),(5,7.632,0.002,1.000000000,1.000000000,1,5),(6,139.495,-0.005,1.000000000,1.000000000,1,6),(7,17.734,0.044,1.000000000,1.000000000,1,7),(8,110.427,-0.012,1.000000000,1.000000000,1,8),(9,172.345,-0.131,1.000000000,1.000000000,1,9),(10,15.407,-0.030,1.000000000,1.000000000,1,10),(11,107.915,0.042,1.000000000,1.000000000,1,11),(12,35.439,-0.050,1.000000000,1.000000000,1,12),(13,12.719,0.032,1.000000000,1.000000000,1,13),(14,9.507,0.017,1.000000000,1.000000000,1,14),(15,35.391,-0.023,1.000000000,1.000000000,1,15),(16,46.980,0.025,1.000000000,1.000000000,1,16),(17,3.056,0.025,1.000000000,1.000000000,1,17),(18,33.441,0.042,1.000000000,1.000000000,1,18),(19,15.921,0.029,1.000000000,1.000000000,1,19),(20,62.937,0.116,1.000000000,1.000000000,1,20),(21,38.138,0.048,1.000000000,1.000000000,1,21),(22,14.362,-0.028,1.000000000,1.000000000,1,22),(23,28.298,-0.092,1.000000000,1.000000000,1,23),(24,19.667,-0.054,1.000000000,1.000000000,1,24),(25,4.065,0.014,1.000000000,1.000000000,1,25),(26,7.309,-0.051,1.000000000,1.000000000,1,26),(27,48.098,-0.008,1.000000000,1.000000000,1,27),(28,7.546,0.071,1.000000000,1.000000000,1,28),(29,4.398,0.028,1.000000000,1.000000000,1,29),(30,24.563,-0.027,1.000000000,1.000000000,1,30),(31,9.415,-0.022,1.000000000,1.000000000,1,31),(32,65.215,-0.018,1.000000000,1.000000000,1,32),(33,67.882,0.044,1.000000000,1.000000000,1,33),(34,17.279,0.000,1.000000000,1.000000000,1,34),(35,6.154,0.077,1.000000000,1.000000000,1,35),(36,41.398,0.036,1.000000000,1.000000000,1,36),(37,22.327,-0.010,1.000000000,1.000000000,1,37),(38,20.753,0.101,1.000000000,1.000000000,1,38),(39,31.488,0.013,1.000000000,1.000000000,1,39),(40,19.685,0.041,1.000000000,1.000000000,1,40),(41,5.643,-0.910,0.024764472,0.074293416,2,1),(42,40.635,1.473,0.203804173,0.611412518,2,2),(43,7.023,0.154,0.919611229,1.000000000,2,3),(44,49.359,0.675,0.597196107,1.000000000,2,4),(45,103.184,1.132,0.083719487,0.251158460,2,5),(46,34.421,0.790,0.400091719,1.000000000,2,6),(47,29.576,0.635,0.032884553,0.098653660,2,7),(48,12.517,-0.751,0.056269944,0.168809831,2,8),(49,9.211,-0.398,0.998806648,1.000000000,2,9),(50,7.365,-0.130,0.152906386,0.458719157,2,10),(51,3.074,-2.737,0.000623134,0.001869402,2,11),(52,364.529,2.603,0.010120264,0.030360791,2,12),(53,52.747,0.614,0.937690332,1.000000000,2,13),(54,61.650,0.901,0.483544488,1.000000000,2,14),(55,0.677,-2.544,0.000062051,0.000186154,2,15),(56,6.281,-0.046,0.655371237,1.000000000,2,16),(57,24.696,0.754,0.309227050,0.927681150,2,17),(58,22.686,-0.622,0.334112343,1.000000000,2,18),(59,66.952,0.585,0.059070693,0.177212078,2,19),(60,56.088,1.979,0.005659901,0.016979704,2,20),(61,16.861,1.292,0.995133191,1.000000000,2,21),(62,19.482,0.634,0.867608888,1.000000000,2,22),(63,38.091,1.018,0.265627908,0.796883724,2,23),(64,2.618,-1.753,0.781047522,1.000000000,2,24),(65,4.569,-0.248,0.625663774,1.000000000,2,25),(66,20.606,1.754,0.005377961,0.016133884,2,26),(67,24.962,0.325,0.266038572,0.798115717,2,27),(68,63.769,-0.471,0.091535217,0.274605650,2,28),(69,55.159,-0.163,0.037286136,0.111858409,2,29),(70,41.595,0.080,0.542239645,1.000000000,2,30),(71,6.157,-0.996,0.545194436,1.000000000,2,31),(72,76.621,2.599,0.000005393,0.000016178,2,32),(73,51.889,1.692,0.573707946,1.000000000,2,33),(74,250.289,2.474,0.692585948,1.000000000,2,34),(75,56.114,0.145,0.843870303,1.000000000,2,35),(76,35.587,-0.605,0.665744236,1.000000000,2,36),(77,26.683,0.263,0.004597126,0.013791379,2,37),(78,6.018,-0.897,0.695160651,1.000000000,2,38),(79,41.988,-0.828,0.955728173,1.000000000,2,39),(80,33.640,-1.020,0.002936820,0.008810461,2,40),(81,152.597,1.078,0.412316011,1.000000000,3,1),(82,19.969,0.874,0.192540488,0.577621464,3,2),(83,14.774,-0.061,0.000887858,0.002663573,3,3),(84,491.089,2.041,0.234682091,0.704046273,3,4),(85,69.026,-0.326,0.531976178,1.000000000,3,5),(86,20.780,0.373,0.765404527,1.000000000,3,6),(87,30.048,-0.485,0.192860600,0.578581801,3,7),(88,38.794,1.241,0.070087423,0.210262270,3,8),(89,103.539,-0.516,0.000000495,0.000001485,3,9),(90,37.962,1.555,0.141353139,0.424059417,3,10),(91,22.467,-0.843,0.165456007,0.496368020,3,11),(92,32.928,0.320,0.186964684,0.560894052,3,12),(93,163.257,-0.432,0.062235319,0.186705957,3,13),(94,10.459,-0.820,0.002026559,0.006079676,3,14),(95,26.561,0.687,0.220782213,0.662346638,3,15),(96,25.288,1.886,0.000000001,0.000000003,3,16),(97,335.513,1.072,0.007872461,0.023617383,3,17),(98,225.527,0.849,0.000728150,0.002184449,3,18),(99,4.475,-1.912,0.114111414,0.342334243,3,19),(100,4.769,-3.356,0.016542585,0.049627754,3,20),(101,281.918,1.713,0.056563219,0.169689657,3,21),(102,5.791,-1.291,0.242170499,0.726511498,3,22),(103,38.386,-0.728,0.003472490,0.010417471,3,23),(104,8.839,-0.745,0.077650023,0.232950069,3,24),(105,31.275,0.235,0.616521380,1.000000000,3,25),(106,27.525,1.987,0.071674559,0.215023677,3,26),(107,3.685,-2.472,0.063723553,0.191170660,3,27),(108,652.786,1.356,0.418609026,1.000000000,3,28),(109,33.749,1.948,0.024860124,0.074580373,3,29),(110,10.580,-2.563,0.069634960,0.208904879,3,30),(111,10.855,-0.290,0.198367885,0.595103654,3,31),(112,44.778,0.124,0.113810808,0.341432423,3,32),(113,19.773,-0.219,0.280636632,0.841909897,3,33),(114,23.740,-0.211,0.550137795,1.000000000,3,34),(115,17.729,1.206,0.009327080,0.027981241,3,35),(116,9.293,0.394,0.200414808,0.601244424,3,36),(117,319.551,-0.008,0.018430374,0.055291123,3,37),(118,17.060,0.537,0.626254161,1.000000000,3,38),(119,125.251,0.824,0.000097204,0.000291613,3,39),(120,10.282,-0.270,0.558893349,1.000000000,3,40),(121,28.228,-0.027,1.000000000,1.000000000,4,1),(122,5.748,-0.081,1.000000000,1.000000000,4,2),(123,39.660,0.055,1.000000000,1.000000000,4,3),(124,9.027,-0.117,1.000000000,1.000000000,4,4),(125,90.265,-0.004,1.000000000,1.000000000,4,5),(126,58.983,-0.019,1.000000000,1.000000000,4,6),(127,110.376,0.104,1.000000000,1.000000000,4,7),(128,51.561,0.099,1.000000000,1.000000000,4,8),(129,20.182,-0.046,1.000000000,1.000000000,4,9),(130,95.384,-0.002,1.000000000,1.000000000,4,10),(131,46.063,-0.013,1.000000000,1.000000000,4,11),(132,3.138,-0.129,1.000000000,1.000000000,4,12),(133,27.849,-0.074,1.000000000,1.000000000,4,13),(134,1.683,0.032,1.000000000,1.000000000,4,14),(135,58.314,-0.067,1.000000000,1.000000000,4,15),(136,19.812,0.015,1.000000000,1.000000000,4,16),(137,51.207,0.021,1.000000000,1.000000000,4,17),(138,2.488,0.087,1.000000000,1.000000000,4,18),(139,39.523,0.121,1.000000000,1.000000000,4,19),(140,22.623,0.008,1.000000000,1.000000000,4,20),(141,61.773,-0.089,1.000000000,1.000000000,4,21),(142,10.005,0.005,1.000000000,1.000000000,4,22),(143,39.418,-0.049,1.000000000,1.000000000,4,23),(144,26.906,-0.028,1.000000000,1.000000000,4,24),(145,46.084,-0.012,1.000000000,1.000000000,4,25),(146,15.105,-0.038,1.000000000,1.000000000,4,26),(147,13.477,-0.083,1.000000000,1.000000000,4,27),(148,12.314,-0.019,1.000000000,1.000000000,4,28),(149,22.233,0.060,1.000000000,1.000000000,4,29),(150,16.218,-0.009,1.000000000,1.000000000,4,30),(151,12.438,0.004,1.000000000,1.000000000,4,31),(152,26.594,0.008,1.000000000,1.000000000,4,32),(153,36.148,0.039,1.000000000,1.000000000,4,33),(154,110.078,-0.043,1.000000000,1.000000000,4,34),(155,22.335,0.007,1.000000000,1.000000000,4,35),(156,104.458,0.015,1.000000000,1.000000000,4,36),(157,61.688,0.063,1.000000000,1.000000000,4,37),(158,28.641,0.032,1.000000000,1.000000000,4,38),(159,77.661,0.009,1.000000000,1.000000000,4,39),(160,26.324,-0.035,1.000000000,1.000000000,4,40),(161,26.181,1.108,0.257743244,0.773229731,5,1),(162,48.205,-0.069,0.941702517,1.000000000,5,2),(163,9.812,-0.405,0.053278659,0.159835978,5,3),(164,12.749,-0.643,0.077698662,0.233095986,5,4),(165,3.817,-0.416,0.529942720,1.000000000,5,5),(166,17.900,-1.368,0.798395120,1.000000000,5,6),(167,5.677,-1.705,0.481251856,1.000000000,5,7),(168,1.362,-2.275,0.067224311,0.201672933,5,8),(169,9.588,-0.758,0.874941098,1.000000000,5,9),(170,6.728,-1.869,0.000031377,0.000094130,5,10),(171,4.526,-0.433,0.016224139,0.048672416,5,11),(172,623.912,0.887,0.998940803,1.000000000,5,12),(173,159.266,2.115,0.032988145,0.098964436,5,13),(174,792.846,0.546,0.038372425,0.115117274,5,14),(175,24.709,-0.568,0.128111037,0.384333110,5,15),(176,10.523,0.030,0.851274553,1.000000000,5,16),(177,5.643,-0.745,0.629673092,1.000000000,5,17),(178,236.731,3.043,0.000967979,0.002903938,5,18),(179,65.173,1.898,0.078425046,0.235275139,5,19),(180,18.512,-0.142,0.284427245,0.853281736,5,20),(181,82.482,0.055,0.519852700,1.000000000,5,21),(182,49.353,-0.875,0.413458471,1.000000000,5,22),(183,58.334,0.895,0.227673193,0.683019580,5,23),(184,237.860,1.380,0.000853535,0.002560606,5,24),(185,61.073,-0.323,0.136063261,0.408189783,5,25),(186,3.220,-1.516,0.034059341,0.102178024,5,26),(187,394.915,1.886,0.004847683,0.014543048,5,27),(188,16.653,-1.786,0.763048385,1.000000000,5,28),(189,22.612,-0.224,0.480934435,1.000000000,5,29),(190,13.961,1.072,0.051619383,0.154858150,5,30),(191,13.902,-1.101,0.008846039,0.026538116,5,31),(192,67.433,0.317,0.108260391,0.324781174,5,32),(193,142.470,0.483,0.477048437,1.000000000,5,33),(194,10.665,-1.190,0.128225895,0.384677686,5,34),(195,159.219,0.985,0.183098904,0.549296712,5,35),(196,9.429,-0.995,0.093398544,0.280195631,5,36),(197,3.255,-3.367,0.001505994,0.004517983,5,37),(198,99.191,0.653,0.715205895,1.000000000,5,38),(199,13.487,-0.429,0.791331251,1.000000000,5,39),(200,95.007,-2.152,0.988247464,1.000000000,5,40),(201,146.707,1.501,0.620441824,1.000000000,6,1),(202,37.517,1.068,0.753963241,1.000000000,6,2),(203,27.375,0.976,0.224134024,0.672402072,6,3),(204,108.137,1.268,0.000369566,0.001108697,6,4),(205,146.573,0.165,0.083750190,0.251250570,6,5),(206,163.676,2.867,0.000375011,0.001125033,6,6),(207,4.355,-0.978,0.307954074,0.923862221,6,7),(208,55.498,1.428,0.566704811,1.000000000,6,8),(209,5.485,-0.951,0.235820026,0.707460079,6,9),(210,38.244,0.101,0.514337202,1.000000000,6,10),(211,276.145,1.692,0.069078521,0.207235562,6,11),(212,94.118,0.538,0.653051295,1.000000000,6,12),(213,14.343,-1.184,0.314684806,0.944054418,6,13),(214,28.854,-1.370,0.560432373,1.000000000,6,14),(215,149.612,-0.678,0.174813822,0.524441465,6,15),(216,22.065,-0.889,0.002551123,0.007653369,6,16),(217,7.570,0.312,0.391401154,1.000000000,6,17),(218,211.125,0.618,0.832197342,1.000000000,6,18),(219,83.958,0.674,0.633354682,1.000000000,6,19),(220,18.505,-1.330,0.000957862,0.002873586,6,20),(221,24.859,1.606,0.055179878,0.165539633,6,21),(222,66.853,0.141,0.515350474,1.000000000,6,22),(223,64.794,2.666,0.043162441,0.129487323,6,23),(224,82.099,0.423,0.009035869,0.027107606,6,24),(225,55.576,2.007,0.005691268,0.017073804,6,25),(226,129.404,2.419,0.547745856,1.000000000,6,26),(227,3.835,-1.027,0.860198307,1.000000000,6,27),(228,3.887,-1.881,0.000442498,0.001327494,6,28),(229,8.307,-1.328,0.852387001,1.000000000,6,29),(230,7.302,0.089,0.392966245,1.000000000,6,30),(231,432.590,-0.827,0.019234667,0.057704002,6,31),(232,39.413,1.016,0.302685628,0.908056885,6,32),(233,33.939,0.223,0.058384536,0.175153608,6,33),(234,14.347,-0.945,0.501835491,1.000000000,6,34),(235,22.392,0.793,0.011776856,0.035330568,6,35),(236,27.981,-0.847,0.007286729,0.021860186,6,36),(237,13.100,-0.158,0.004921334,0.014764002,6,37),(238,39.574,-0.252,0.201653308,0.604959925,6,38),(239,57.231,-0.040,0.765021941,1.000000000,6,39),(240,9.035,-1.478,0.093102425,0.279307274,6,40),(241,26.256,0.017,1.000000000,1.000000000,7,1),(242,23.098,-0.004,1.000000000,1.000000000,7,2),(243,45.893,0.016,1.000000000,1.000000000,7,3),(244,3.912,-0.010,1.000000000,1.000000000,7,4),(245,8.778,-0.042,1.000000000,1.000000000,7,5),(246,27.003,-0.047,1.000000000,1.000000000,7,6),(247,29.987,-0.029,1.000000000,1.000000000,7,7),(248,75.234,-0.093,1.000000000,1.000000000,7,8),(249,39.751,-0.034,1.000000000,1.000000000,7,9),(250,14.796,0.011,1.000000000,1.000000000,7,10),(251,20.921,-0.066,1.000000000,1.000000000,7,11),(252,19.020,0.033,1.000000000,1.000000000,7,12),(253,81.910,-0.055,1.000000000,1.000000000,7,13),(254,17.585,-0.033,1.000000000,1.000000000,7,14),(255,11.583,0.000,1.000000000,1.000000000,7,15),(256,31.998,-0.101,1.000000000,1.000000000,7,16),(257,29.073,-0.020,1.000000000,1.000000000,7,17),(258,9.421,-0.030,1.000000000,1.000000000,7,18),(259,47.437,0.076,1.000000000,1.000000000,7,19),(260,100.851,-0.112,1.000000000,1.000000000,7,20),(261,31.545,0.085,1.000000000,1.000000000,7,21),(262,15.078,-0.041,1.000000000,1.000000000,7,22),(263,40.578,-0.003,1.000000000,1.000000000,7,23),(264,105.963,0.005,1.000000000,1.000000000,7,24),(265,20.119,-0.008,1.000000000,1.000000000,7,25),(266,42.011,-0.009,1.000000000,1.000000000,7,26),(267,19.912,-0.055,1.000000000,1.000000000,7,27),(268,73.576,0.058,1.000000000,1.000000000,7,28),(269,5.270,-0.018,1.000000000,1.000000000,7,29),(270,42.104,-0.035,1.000000000,1.000000000,7,30),(271,21.396,0.001,1.000000000,1.000000000,7,31),(272,20.744,-0.025,1.000000000,1.000000000,7,32),(273,44.543,-0.008,1.000000000,1.000000000,7,33),(274,15.667,-0.013,1.000000000,1.000000000,7,34),(275,13.816,-0.002,1.000000000,1.000000000,7,35),(276,9.998,0.045,1.000000000,1.000000000,7,36),(277,49.362,0.045,1.000000000,1.000000000,7,37),(278,33.270,-0.078,1.000000000,1.000000000,7,38),(279,45.477,0.008,1.000000000,1.000000000,7,39),(280,5.403,0.007,1.000000000,1.000000000,7,40),(281,115.047,0.489,0.735815872,1.000000000,8,1),(282,6.972,-0.270,0.391843564,1.000000000,8,2),(283,12.284,-0.624,0.026326940,0.078980819,8,3),(284,49.720,0.990,0.167888626,0.503665879,8,4),(285,56.505,-0.340,0.725734810,1.000000000,8,5),(286,2.775,-2.379,0.000316085,0.000948254,8,6),(287,37.256,-0.454,0.635902718,1.000000000,8,7),(288,14.768,-0.673,0.558471348,1.000000000,8,8),(289,2.382,-1.697,0.164937545,0.494812634,8,9),(290,79.179,-0.728,0.015229215,0.045687644,8,10),(291,5.139,-0.339,0.011016755,0.033050264,8,11),(292,49.452,0.985,0.122681367,0.368044102,8,12),(293,43.807,-1.448,0.133513266,0.400539798,8,13),(294,14.909,-0.064,0.622604712,1.000000000,8,14),(295,16.511,0.271,0.037147068,0.111441205,8,15),(296,90.418,0.377,0.578089320,1.000000000,8,16),(297,25.107,0.020,0.427671556,1.000000000,8,17),(298,67.579,1.395,0.037617746,0.112853237,8,18),(299,6.882,-0.925,0.547923916,1.000000000,8,19),(300,90.391,1.491,0.000268642,0.000805926,8,20),(301,30.297,-0.312,0.861125904,1.000000000,8,21),(302,17.480,-1.875,0.107809925,0.323429776,8,22),(303,37.359,1.972,0.018052716,0.054158147,8,23),(304,256.877,-0.406,0.140081998,0.420245995,8,24),(305,14.931,0.749,0.655977895,1.000000000,8,25),(306,26.167,-1.786,0.077977456,0.233932369,8,26),(307,21.798,-0.797,0.018498010,0.055494030,8,27),(308,45.704,0.942,0.006118208,0.018354625,8,28),(309,7.793,0.070,0.335904457,1.000000000,8,29),(310,174.235,-0.685,0.021212108,0.063636323,8,30),(311,15.215,-0.427,0.249214954,0.747644862,8,31),(312,3.123,-0.857,0.143059022,0.429177067,8,32),(313,38.458,0.527,0.712938418,1.000000000,8,33),(314,44.609,-1.365,0.015803538,0.047410615,8,34),(315,80.995,2.342,0.337436929,1.000000000,8,35),(316,7.566,-0.504,0.441440587,1.000000000,8,36),(317,417.289,2.010,0.496135153,1.000000000,8,37),(318,14.740,1.511,0.010360121,0.031080364,8,38),(319,3.938,0.249,0.226053802,0.678161407,8,39),(320,65.126,1.402,0.981849226,1.000000000,8,40),(321,93.851,2.254,0.128792994,0.386378981,9,1),(322,21.205,-1.047,0.032495828,0.097487485,9,2),(323,390.613,1.308,0.078187855,0.234563564,9,3),(324,5.707,1.556,0.115730155,0.347190466,9,4),(325,98.923,0.821,0.058328861,0.174986582,9,5),(326,10.386,0.689,0.608997449,1.000000000,9,6),(327,61.701,1.450,0.000000802,0.000002405,9,7),(328,12.847,-0.983,0.005963131,0.017889393,9,8),(329,18.921,0.080,0.629134458,1.000000000,9,9),(330,13.052,1.347,0.110556124,0.331668371,9,10),(331,3.239,-2.409,0.001027464,0.003082393,9,11),(332,1.340,-2.756,0.074267328,0.222801985,9,12),(333,124.509,-0.194,0.448978883,1.000000000,9,13),(334,59.602,0.340,0.676379273,1.000000000,9,14),(335,6.600,-1.607,0.000038606,0.000115818,9,15),(336,17.487,-1.749,0.008231881,0.024695643,9,16),(337,142.954,-0.958,0.479298084,1.000000000,9,17),(338,8.953,-0.265,0.699908987,1.000000000,9,18),(339,115.786,0.884,0.748588781,1.000000000,9,19),(340,44.498,0.878,0.823783586,1.000000000,9,20),(341,27.491,-0.076,0.565165596,1.000000000,9,21),(342,57.686,-0.522,0.119659894,0.358979681,9,22),(343,3.101,-1.778,0.015856840,0.047570519,9,23),(344,65.877,0.891,0.576410550,1.000000000,9,24),(345,5.394,0.068,0.049593826,0.148781479,9,25),(346,41.216,-0.339,0.222444526,0.667333579,9,26),(347,12.743,-1.366,0.039131620,0.117394861,9,27),(348,9.746,-2.860,0.025552118,0.076656354,9,28),(349,14.908,0.002,0.735089189,1.000000000,9,29),(350,38.074,0.638,0.304168044,0.912504131,9,30),(351,0.817,-4.111,0.000542423,0.001627270,9,31),(352,271.662,1.443,0.000788037,0.002364111,9,32),(353,162.558,1.135,0.000882230,0.002646690,9,33),(354,103.438,-0.839,0.064866900,0.194600699,9,34),(355,2.968,-2.643,0.419012979,1.000000000,9,35),(356,46.893,-0.717,0.226805667,0.680417002,9,36),(357,30.296,1.477,0.000003379,0.000010136,9,37),(358,96.254,1.760,0.423229109,1.000000000,9,38),(359,59.891,0.958,0.998948641,1.000000000,9,39),(360,80.747,0.577,0.597694170,1.000000000,9,40),(361,18.760,-0.057,1.000000000,1.000000000,10,1),(362,93.204,0.085,1.000000000,1.000000000,10,2),(363,6.722,0.024,1.000000000,1.000000000,10,3),(364,12.030,0.009,1.000000000,1.000000000,10,4),(365,8.614,-0.067,1.000000000,1.000000000,10,5),(366,7.596,0.098,1.000000000,1.000000000,10,6),(367,27.104,-0.020,1.000000000,1.000000000,10,7),(368,24.663,0.058,1.000000000,1.000000000,10,8),(369,65.023,-0.076,1.000000000,1.000000000,10,9),(370,45.810,-0.059,1.000000000,1.000000000,10,10),(371,43.527,-0.050,1.000000000,1.000000000,10,11),(372,16.504,-0.069,1.000000000,1.000000000,10,12),(373,24.312,-0.031,1.000000000,1.000000000,10,13),(374,21.119,0.121,1.000000000,1.000000000,10,14),(375,38.541,0.016,1.000000000,1.000000000,10,15),(376,20.068,0.008,1.000000000,1.000000000,10,16),(377,6.747,-0.030,1.000000000,1.000000000,10,17),(378,14.781,0.074,1.000000000,1.000000000,10,18),(379,13.713,-0.004,1.000000000,1.000000000,10,19),(380,9.258,0.038,1.000000000,1.000000000,10,20),(381,14.633,0.001,1.000000000,1.000000000,10,21),(382,10.298,0.100,1.000000000,1.000000000,10,22),(383,29.782,0.005,1.000000000,1.000000000,10,23),(384,25.801,-0.059,1.000000000,1.000000000,10,24),(385,114.943,0.034,1.000000000,1.000000000,10,25),(386,18.807,-0.007,1.000000000,1.000000000,10,26),(387,22.773,-0.032,1.000000000,1.000000000,10,27),(388,37.035,-0.046,1.000000000,1.000000000,10,28),(389,8.952,-0.012,1.000000000,1.000000000,10,29),(390,16.715,-0.084,1.000000000,1.000000000,10,30),(391,28.495,-0.018,1.000000000,1.000000000,10,31),(392,25.305,-0.006,1.000000000,1.000000000,10,32),(393,34.855,0.049,1.000000000,1.000000000,10,33),(394,52.745,-0.008,1.000000000,1.000000000,10,34),(395,8.570,-0.015,1.000000000,1.000000000,10,35),(396,9.645,0.000,1.000000000,1.000000000,10,36),(397,22.580,-0.047,1.000000000,1.000000000,10,37),(398,11.442,-0.037,1.000000000,1.000000000,10,38),(399,44.074,-0.048,1.000000000,1.000000000,10,39),(400,29.680,0.080,1.000000000,1.000000000,10,40),(401,1.526,-1.317,0.937168802,1.000000000,11,1),(402,134.183,1.432,0.337001033,1.000000000,11,2),(403,8.991,0.462,0.378650533,1.000000000,11,3),(404,13.278,-2.201,0.000258868,0.000776605,11,4),(405,57.875,0.398,0.527288391,1.000000000,11,5),(406,10.969,-0.618,0.471574381,1.000000000,11,6),(407,61.759,2.318,0.225003325,0.675009976,11,7),(408,4.854,-1.264,0.277870068,0.833610203,11,8),(409,65.762,1.331,0.031763811,0.095291433,11,9),(410,47.651,2.539,0.180474469,0.541423408,11,10),(411,34.747,-0.654,0.053536678,0.160610033,11,11),(412,19.163,-0.542,0.949078925,1.000000000,11,12),(413,21.870,0.539,0.113023903,0.339071708,11,13),(414,191.535,1.959,0.000126508,0.000379524,11,14),(415,208.498,2.383,0.793805233,1.000000000,11,15),(416,41.661,-0.299,0.154726339,0.464179016,11,16),(417,22.496,-0.936,0.152021277,0.456063830,11,17),(418,10.361,0.354,0.895582789,1.000000000,11,18),(419,14.802,-1.292,0.011478895,0.034436684,11,19),(420,20.597,-1.149,0.269827847,0.809483540,11,20),(421,6.092,-0.122,0.731058149,1.000000000,11,21),(422,56.545,-0.586,0.875663674,1.000000000,11,22),(423,175.484,1.046,0.044311930,0.132935789,11,23),(424,3378.397,3.183,0.000000513,0.000001538,11,24),(425,22.595,-0.513,0.844988104,1.000000000,11,25),(426,12.525,-3.011,0.014779213,0.044337640,11,26),(427,144.874,2.350,0.023914038,0.071742114,11,27),(428,6.987,-0.955,0.009004684,0.027014051,11,28),(429,39.626,0.829,0.571801677,1.000000000,11,29),(430,153.594,1.955,0.000604770,0.001814309,11,30),(431,245.557,1.654,0.001759851,0.005279553,11,31),(432,19.755,1.003,0.024148530,0.072445590,11,32),(433,15.119,0.076,0.259372608,0.778117823,11,33),(434,6.186,-3.226,0.000000057,0.000000172,11,34),(435,3.947,-1.273,0.707622041,1.000000000,11,35),(436,73.923,0.860,0.005446393,0.016339180,11,36),(437,41.941,-0.687,0.013311527,0.039934582,11,37),(438,22.033,-0.603,0.300740780,0.902222341,11,38),(439,15.906,-0.469,0.083063028,0.249189084,11,39),(440,3.899,-0.783,0.444988250,1.000000000,11,40),(441,4.661,0.058,1.000000000,1.000000000,12,1),(442,25.079,0.024,1.000000000,1.000000000,12,2),(443,10.034,-0.025,1.000000000,1.000000000,12,3),(444,7.298,-0.003,1.000000000,1.000000000,12,4),(445,5.852,0.020,1.000000000,1.000000000,12,5),(446,25.581,-0.051,1.000000000,1.000000000,12,6),(447,5.982,0.028,1.000000000,1.000000000,12,7),(448,9.276,-0.075,1.000000000,1.000000000,12,8),(449,66.686,0.044,1.000000000,1.000000000,12,9),(450,12.469,0.013,1.000000000,1.000000000,12,10),(451,37.779,0.049,1.000000000,1.000000000,12,11),(452,12.523,-0.002,1.000000000,1.000000000,12,12),(453,44.812,-0.026,1.000000000,1.000000000,12,13),(454,7.448,-0.038,1.000000000,1.000000000,12,14),(455,29.424,0.001,1.000000000,1.000000000,12,15),(456,7.638,0.004,1.000000000,1.000000000,12,16),(457,47.151,-0.091,1.000000000,1.000000000,12,17),(458,12.648,-0.019,1.000000000,1.000000000,12,18),(459,37.907,0.019,1.000000000,1.000000000,12,19),(460,43.180,-0.049,1.000000000,1.000000000,12,20),(461,19.708,0.020,1.000000000,1.000000000,12,21),(462,5.292,0.098,1.000000000,1.000000000,12,22),(463,3.447,-0.005,1.000000000,1.000000000,12,23),(464,40.975,-0.044,1.000000000,1.000000000,12,24),(465,15.790,0.046,1.000000000,1.000000000,12,25),(466,12.377,0.058,1.000000000,1.000000000,12,26),(467,35.779,-0.134,1.000000000,1.000000000,12,27),(468,50.385,0.004,1.000000000,1.000000000,12,28),(469,20.724,-0.060,1.000000000,1.000000000,12,29),(470,18.146,0.059,1.000000000,1.000000000,12,30),(471,7.622,0.038,1.000000000,1.000000000,12,31),(472,680.160,-0.104,1.000000000,1.000000000,12,32),(473,27.481,0.002,1.000000000,1.000000000,12,33),(474,39.486,0.034,1.000000000,1.000000000,12,34),(475,7.263,-0.081,1.000000000,1.000000000,12,35),(476,2.599,-0.061,1.000000000,1.000000000,12,36),(477,58.690,-0.100,1.000000000,1.000000000,12,37),(478,8.035,0.013,1.000000000,1.000000000,12,38),(479,36.525,-0.045,1.000000000,1.000000000,12,39),(480,17.691,0.042,1.000000000,1.000000000,12,40),(481,203.068,2.986,0.010898607,0.032695820,13,1),(482,73.542,2.130,0.072978491,0.218935473,13,2),(483,12.155,-0.205,0.480344671,1.000000000,13,3),(484,169.656,3.031,0.001288308,0.003864924,13,4),(485,1.914,-1.896,0.207104909,0.621314726,13,5),(486,2.392,0.008,0.966051850,1.000000000,13,6),(487,86.969,1.137,0.005837620,0.017512861,13,7),(488,207.622,2.016,0.685095229,1.000000000,13,8),(489,37.423,0.318,0.775202853,1.000000000,13,9),(490,57.801,0.123,0.813463424,1.000000000,13,10),(491,14.800,1.541,0.029697049,0.089091146,13,11),(492,47.847,0.089,0.574024581,1.000000000,13,12),(493,72.537,1.645,0.000000062,0.000000186,13,13),(494,27.577,0.068,0.974944731,1.000000000,13,14),(495,164.342,0.522,0.012586254,0.037758761,13,15),(496,9.248,-0.332,0.369067389,1.000000000,13,16),(497,25.629,-1.002,0.090163331,0.270489994,13,17),(498,9.365,0.758,0.688294232,1.000000000,13,18),(499,161.453,0.035,0.358599594,1.000000000,13,19),(500,18.124,-0.575,0.000108474,0.000325421,13,20),(501,1.875,-2.084,0.078326524,0.234979571,13,21),(502,48.776,0.919,0.019581012,0.058743036,13,22),(503,146.921,2.646,0.563202043,1.000000000,13,23),(504,69.247,1.335,0.787996591,1.000000000,13,24),(505,36.300,-0.304,0.020960778,0.062882335,13,25),(506,4.731,-1.275,0.568540743,1.000000000,13,26),(507,1.857,-1.072,0.004169163,0.012507488,13,27),(508,96.594,1.901,0.000005086,0.000015258,13,28),(509,5.472,-1.199,0.870631258,1.000000000,13,29),(510,41.133,1.875,0.000000497,0.000001492,13,30),(511,58.462,1.289,0.296546519,0.889639557,13,31),(512,23.456,-0.500,0.414696311,1.000000000,13,32),(513,229.535,0.655,0.491031781,1.000000000,13,33),(514,76.663,0.371,0.155568113,0.466704338,13,34),(515,13.827,-0.086,0.147459994,0.442379981,13,35),(516,32.449,0.688,0.146029093,0.438087278,13,36),(517,19.232,1.464,0.020827015,0.062481045,13,37),(518,36.362,0.969,0.084010686,0.252032057,13,38),(519,19.845,-0.520,0.106336605,0.319009816,13,39),(520,33.887,0.484,0.221909768,0.665729305,13,40),(521,18.870,0.034,1.000000000,1.000000000,14,41),(522,7.695,0.018,1.000000000,1.000000000,14,42),(523,29.965,0.033,1.000000000,1.000000000,14,43),(524,77.713,0.027,1.000000000,1.000000000,14,44),(525,70.275,-0.022,1.000000000,1.000000000,14,45),(526,11.608,0.040,1.000000000,1.000000000,14,46),(527,7.592,-0.065,1.000000000,1.000000000,14,47),(528,12.083,0.004,1.000000000,1.000000000,14,48),(529,60.003,0.049,1.000000000,1.000000000,14,49),(530,34.751,0.042,1.000000000,1.000000000,14,50),(531,49.053,0.053,1.000000000,1.000000000,14,51),(532,46.366,-0.016,1.000000000,1.000000000,14,52),(533,7.649,0.037,1.000000000,1.000000000,14,53),(534,17.970,-0.081,1.000000000,1.000000000,14,54),(535,33.174,-0.043,1.000000000,1.000000000,14,55),(536,41.910,-0.067,1.000000000,1.000000000,14,56),(537,58.446,1.750,0.091901590,0.275704769,15,41),(538,27.543,-0.956,0.751026765,1.000000000,15,42),(539,110.251,1.916,0.172498654,0.517495961,15,43),(540,26.587,1.133,0.000123374,0.000370123,15,44),(541,31.115,1.347,0.000000383,0.000001150,15,45),(542,8.583,-0.295,0.375794670,1.000000000,15,46),(543,14.573,-1.221,0.456650190,1.000000000,15,47),(544,44.888,0.433,0.160118035,0.480354105,15,48),(545,5.569,-0.850,0.172110609,0.516331826,15,49),(546,27.035,0.245,0.601134840,1.000000000,15,50),(547,18.551,0.237,0.796001226,1.000000000,15,51),(548,35.593,-0.597,0.027222239,0.081666718,15,52),(549,1.523,-3.050,0.000155348,0.000466043,15,53),(550,8.720,-1.204,0.261912111,0.785736334,15,54),(551,13.870,-0.650,0.335799275,1.000000000,15,55),(552,8.684,-0.566,0.046270475,0.138811425,15,56),(553,346.800,0.556,0.767969780,1.000000000,16,41),(554,12.977,0.231,0.338751476,1.000000000,16,42),(555,10.134,-1.466,0.159777509,0.479332528,16,43),(556,2.231,-1.023,0.271326812,0.813980437,16,44),(557,106.188,-0.527,0.009691265,0.029073794,16,45),(558,53.548,1.716,0.243417402,0.730252207,16,46),(559,44.977,0.828,0.018177052,0.054531156,16,47),(560,102.900,0.975,0.316738850,0.950216549,16,48),(561,16.278,-0.562,0.003460025,0.010380074,16,49),(562,303.569,1.308,0.106837714,0.320513141,16,50),(563,73.763,0.806,0.002904469,0.008713408,16,51),(564,6.212,-1.272,0.144244771,0.432734314,16,52),(565,7.996,-0.104,0.495517481,1.000000000,16,53),(566,1.460,-2.213,0.000000336,0.000001008,16,54),(567,85.296,0.603,0.688359815,1.000000000,16,55),(568,44.128,-0.039,0.999268243,1.000000000,16,56),(569,21.491,0.022,1.000000000,1.000000000,17,41),(570,2.262,-0.049,1.000000000,1.000000000,17,42),(571,30.947,-0.017,1.000000000,1.000000000,17,43),(572,12.608,-0.069,1.000000000,1.000000000,17,44),(573,13.005,0.043,1.000000000,1.000000000,17,45),(574,10.867,0.017,1.000000000,1.000000000,17,46),(575,8.827,-0.010,1.000000000,1.000000000,17,47),(576,34.466,0.038,1.000000000,1.000000000,17,48),(577,50.461,0.025,1.000000000,1.000000000,17,49),(578,203.237,-0.028,1.000000000,1.000000000,17,50),(579,98.049,-0.065,1.000000000,1.000000000,17,51),(580,12.462,0.004,1.000000000,1.000000000,17,52),(581,19.594,0.016,1.000000000,1.000000000,17,53),(582,25.460,-0.015,1.000000000,1.000000000,17,54),(583,80.352,0.042,1.000000000,1.000000000,17,55),(584,108.181,-0.014,1.000000000,1.000000000,17,56),(585,16.164,-0.296,0.392451997,1.000000000,18,41),(586,13.528,0.366,0.082279766,0.246839299,18,42),(587,1.306,-0.895,0.242425542,0.727276625,18,43),(588,64.704,1.454,0.270436969,0.811310907,18,44),(589,213.865,1.824,0.036710930,0.110132789,18,45),(590,16.646,1.806,0.000296337,0.000889012,18,46),(591,64.305,0.949,0.334926405,1.000000000,18,47),(592,9.230,-0.427,0.841058851,1.000000000,18,48),(593,5.882,-0.689,0.044215931,0.132647794,18,49),(594,224.370,1.894,0.000000001,0.000000003,18,50),(595,28.699,0.292,0.000949033,0.002847098,18,51),(596,589.791,1.941,0.950798043,1.000000000,18,52),(597,46.796,1.153,0.399891842,1.000000000,18,53),(598,13.303,0.550,0.784375282,1.000000000,18,54),(599,66.742,0.721,0.247637786,0.742913358,18,55),(600,16.570,-0.032,0.612688605,1.000000000,18,56),(601,8.876,-0.038,1.000000000,1.000000000,19,41),(602,70.470,-0.091,1.000000000,1.000000000,19,42),(603,16.946,-0.004,1.000000000,1.000000000,19,43),(604,30.846,0.021,1.000000000,1.000000000,19,44),(605,56.548,-0.035,1.000000000,1.000000000,19,45),(606,36.203,-0.090,1.000000000,1.000000000,19,46),(607,26.104,-0.001,1.000000000,1.000000000,19,47),(608,114.917,-0.042,1.000000000,1.000000000,19,48),(609,6.504,-0.051,1.000000000,1.000000000,19,49),(610,102.935,-0.034,1.000000000,1.000000000,19,50),(611,11.843,0.010,1.000000000,1.000000000,19,51),(612,8.975,-0.124,1.000000000,1.000000000,19,52),(613,67.079,-0.041,1.000000000,1.000000000,19,53),(614,15.081,-0.043,1.000000000,1.000000000,19,54),(615,5.229,-0.030,1.000000000,1.000000000,19,55),(616,12.587,-0.027,1.000000000,1.000000000,19,56),(617,8.727,-1.639,0.238520352,0.715561056,20,41),(618,89.339,-1.842,0.000009192,0.000027577,20,42),(619,2.144,-1.705,0.011013656,0.033040968,20,43),(620,173.355,0.514,0.019318826,0.057956477,20,44),(621,255.504,1.657,0.087339503,0.262018510,20,45),(622,942.292,2.755,0.000044972,0.000134916,20,46),(623,187.370,1.889,0.101896840,0.305690521,20,47),(624,11.290,0.802,0.092013527,0.276040582,20,48),(625,15.370,-0.672,0.008049343,0.024148030,20,49),(626,64.609,0.737,0.037221631,0.111664894,20,50),(627,38.687,0.634,0.213207131,0.639621392,20,51),(628,11.609,-0.739,0.852887831,1.000000000,20,52),(629,344.067,1.831,0.029565132,0.088695397,20,53),(630,6.782,-1.099,0.394838760,1.000000000,20,54),(631,7.633,-1.070,0.750259666,1.000000000,20,55),(632,13.200,1.100,0.027757814,0.083273442,20,56),(633,53.076,-0.155,0.132387389,0.397162168,21,41),(634,27.658,-0.054,0.596801800,1.000000000,21,42),(635,4.477,-2.235,0.000445937,0.001337811,21,43),(636,21.401,0.093,0.293770923,0.881312768,21,44),(637,137.963,-0.087,0.483245417,1.000000000,21,45),(638,6.672,-0.603,0.003539738,0.010619214,21,46),(639,77.850,-0.381,0.958715057,1.000000000,21,47),(640,1.981,-1.196,0.082802290,0.248406870,21,48),(641,20.921,0.634,0.531446916,1.000000000,21,49),(642,4.231,-1.917,0.000018741,0.000056224,21,50),(643,1.539,-0.651,0.023170558,0.069511675,21,51),(644,17.049,-0.383,0.359740107,1.000000000,21,52),(645,23.046,0.555,0.484064450,1.000000000,21,53),(646,223.244,0.521,0.002483390,0.007450171,21,54),(647,102.435,0.825,0.085875401,0.257626203,21,55),(648,38.116,0.532,0.078758218,0.236274653,21,56);
/*!40000 ALTER TABLE `expression_result` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `gene`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gene` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `symbol` varchar(30) NOT NULL,
  `ensembl_id` varchar(30) NOT NULL,
  `full_name` varchar(255) NOT NULL DEFAULT '',
  `chromosome` varchar(5) NOT NULL DEFAULT '',
  `gene_type` varchar(40) NOT NULL DEFAULT 'protein_coding',
  `organism_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ensembl_id` (`ensembl_id`),
  UNIQUE KEY `uq_gene_organism_symbol` (`organism_id`,`symbol`),
  KEY `idx_gene_symbol` (`symbol`),
  CONSTRAINT `gene_organism_id_9669dd05_fk_organism_id` FOREIGN KEY (`organism_id`) REFERENCES `organism` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=57 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `gene` WRITE;
/*!40000 ALTER TABLE `gene` DISABLE KEYS */;
INSERT INTO `gene` VALUES (1,'TP53','ENSG90000000001','tumor protein p53','17','protein_coding',1),(2,'BRCA1','ENSG90000000002','BRCA1 DNA repair associated','17','protein_coding',1),(3,'BRCA2','ENSG90000000003','BRCA2 DNA repair associated','13','protein_coding',1),(4,'EGFR','ENSG90000000004','epidermal growth factor receptor','7','protein_coding',1),(5,'KRAS','ENSG90000000005','KRAS proto-oncogene, GTPase','12','protein_coding',1),(6,'MYC','ENSG90000000006','MYC proto-oncogene','8','protein_coding',1),(7,'AKT1','ENSG90000000007','AKT serine/threonine kinase 1','14','protein_coding',1),(8,'PTEN','ENSG90000000008','phosphatase and tensin homolog','10','protein_coding',1),(9,'CDKN1A','ENSG90000000009','cyclin dependent kinase inhibitor 1A','6','protein_coding',1),(10,'MDM2','ENSG90000000010','MDM2 proto-oncogene','12','protein_coding',1),(11,'BAX','ENSG90000000011','BCL2 associated X, apoptosis regulator','19','protein_coding',1),(12,'BCL2','ENSG90000000012','BCL2 apoptosis regulator','18','protein_coding',1),(13,'CASP3','ENSG90000000013','caspase 3','4','protein_coding',1),(14,'CASP9','ENSG90000000014','caspase 9','1','protein_coding',1),(15,'VEGFA','ENSG90000000015','vascular endothelial growth factor A','6','protein_coding',1),(16,'HIF1A','ENSG90000000016','hypoxia inducible factor 1 subunit alpha','14','protein_coding',1),(17,'TNF','ENSG90000000017','tumor necrosis factor','6','protein_coding',1),(18,'IL6','ENSG90000000018','interleukin 6','7','protein_coding',1),(19,'IL1B','ENSG90000000019','interleukin 1 beta','2','protein_coding',1),(20,'NFKB1','ENSG90000000020','nuclear factor kappa B subunit 1','4','protein_coding',1),(21,'RELA','ENSG90000000021','RELA proto-oncogene, NF-kB subunit','11','protein_coding',1),(22,'STAT3','ENSG90000000022','signal transducer and activator of transcription 3','17','protein_coding',1),(23,'JUN','ENSG90000000023','Jun proto-oncogene, AP-1 transcription factor subunit','1','protein_coding',1),(24,'FOS','ENSG90000000024','Fos proto-oncogene, AP-1 subunit','14','protein_coding',1),(25,'MAPK1','ENSG90000000025','mitogen-activated protein kinase 1','22','protein_coding',1),(26,'MAPK3','ENSG90000000026','mitogen-activated protein kinase 3','16','protein_coding',1),(27,'RAF1','ENSG90000000027','Raf-1 proto-oncogene, serine/threonine kinase','3','protein_coding',1),(28,'BRAF','ENSG90000000028','B-Raf proto-oncogene, serine/threonine kinase','7','protein_coding',1),(29,'MTOR','ENSG90000000029','mechanistic target of rapamycin kinase','1','protein_coding',1),(30,'PIK3CA','ENSG90000000030','phosphatidylinositol-4,5-bisphosphate 3-kinase catalytic subunit alpha','3','protein_coding',1),(31,'CCND1','ENSG90000000031','cyclin D1','11','protein_coding',1),(32,'CDK4','ENSG90000000032','cyclin dependent kinase 4','12','protein_coding',1),(33,'CDK2','ENSG90000000033','cyclin dependent kinase 2','12','protein_coding',1),(34,'RB1','ENSG90000000034','RB transcriptional corepressor 1','13','protein_coding',1),(35,'E2F1','ENSG90000000035','E2F transcription factor 1','20','protein_coding',1),(36,'SOD2','ENSG90000000036','superoxide dismutase 2','6','protein_coding',1),(37,'CAT','ENSG90000000037','catalase','11','protein_coding',1),(38,'GAPDH','ENSG90000000038','glyceraldehyde-3-phosphate dehydrogenase','12','protein_coding',1),(39,'ACTB','ENSG90000000039','actin beta','7','protein_coding',1),(40,'SOCS3','ENSG90000000040','suppressor of cytokine signaling 3','17','protein_coding',1),(41,'Trp53','ENSMUSG90000000001','transformation related protein 53','11','protein_coding',2),(42,'Brca1','ENSMUSG90000000002','breast cancer 1, early onset','11','protein_coding',2),(43,'Egfr','ENSMUSG90000000003','epidermal growth factor receptor','11','protein_coding',2),(44,'Kras','ENSMUSG90000000004','Kirsten rat sarcoma viral oncogene homolog','6','protein_coding',2),(45,'Myc','ENSMUSG90000000005','myelocytomatosis oncogene','15','protein_coding',2),(46,'Akt1','ENSMUSG90000000006','thymoma viral proto-oncogene 1','12','protein_coding',2),(47,'Pten','ENSMUSG90000000007','phosphatase and tensin homolog','19','protein_coding',2),(48,'Tnf','ENSMUSG90000000008','tumor necrosis factor','17','protein_coding',2),(49,'Il6','ENSMUSG90000000009','interleukin 6','5','protein_coding',2),(50,'Stat3','ENSMUSG90000000010','signal transducer and activator of transcription 3','11','protein_coding',2),(51,'Vegfa','ENSMUSG90000000011','vascular endothelial growth factor A','17','protein_coding',2),(52,'Hif1a','ENSMUSG90000000012','hypoxia inducible factor 1, alpha subunit','12','protein_coding',2),(53,'Casp3','ENSMUSG90000000013','caspase 3','8','protein_coding',2),(54,'Sod2','ENSMUSG90000000014','superoxide dismutase 2, mitochondrial','17','protein_coding',2),(55,'Actb','ENSMUSG90000000015','actin, beta','5','protein_coding',2),(56,'Gapdh','ENSMUSG90000000016','glyceraldehyde-3-phosphate dehydrogenase','6','protein_coding',2);
/*!40000 ALTER TABLE `gene` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `gene_pathway`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gene_pathway` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `role` varchar(60) NOT NULL DEFAULT 'member',
  `gene_id` bigint NOT NULL,
  `pathway_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_gene_pathway` (`gene_id`,`pathway_id`),
  KEY `gene_pathway_pathway_id_7a5243ea_fk_pathway_id` (`pathway_id`),
  CONSTRAINT `gene_pathway_gene_id_1e3e90cf_fk_gene_id` FOREIGN KEY (`gene_id`) REFERENCES `gene` (`id`),
  CONSTRAINT `gene_pathway_pathway_id_7a5243ea_fk_pathway_id` FOREIGN KEY (`pathway_id`) REFERENCES `pathway` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=83 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `gene_pathway` WRITE;
/*!40000 ALTER TABLE `gene_pathway` DISABLE KEYS */;
INSERT INTO `gene_pathway` VALUES (1,'regulator',1,1),(2,'member',10,1),(3,'member',9,1),(4,'member',11,1),(5,'member',13,1),(6,'member',14,1),(7,'member',31,1),(8,'member',32,1),(9,'member',33,1),(10,'regulator',34,1),(11,'regulator',8,1),(12,'member',11,2),(13,'member',12,2),(14,'member',13,2),(15,'member',14,2),(16,'regulator',1,2),(17,'member',17,2),(18,'member',20,2),(19,'member',21,2),(20,'member',7,2),(21,'member',4,3),(22,'member',5,3),(23,'member',27,3),(24,'member',28,3),(25,'member',25,3),(26,'member',26,3),(27,'member',23,3),(28,'member',24,3),(29,'member',6,3),(30,'regulator',1,3),(31,'member',17,3),(32,'member',19,3),(33,'member',4,4),(34,'member',5,4),(35,'member',30,4),(36,'member',7,4),(37,'regulator',8,4),(38,'member',29,4),(39,'regulator',1,4),(40,'member',10,4),(41,'member',12,4),(42,'member',15,4),(43,'member',6,4),(44,'member',31,4),(45,'member',31,5),(46,'member',32,5),(47,'member',33,5),(48,'regulator',34,5),(49,'member',35,5),(50,'regulator',1,5),(51,'member',6,5),(52,'member',9,5),(53,'member',10,5),(54,'member',17,6),(55,'member',18,6),(56,'member',19,6),(57,'member',20,6),(58,'member',21,6),(59,'member',23,6),(60,'member',24,6),(61,'member',13,6),(62,'member',25,6),(63,'member',26,6),(64,'member',40,6),(65,'member',16,7),(66,'member',15,7),(67,'member',7,7),(68,'member',29,7),(69,'member',4,7),(70,'member',18,7),(71,'member',22,7),(72,'member',30,7),(73,'member',25,7),(74,'member',26,7),(75,'member',18,8),(76,'member',22,8),(77,'member',40,8),(78,'member',7,8),(79,'member',6,8),(80,'member',31,8),(81,'member',12,8),(82,'member',30,8);
/*!40000 ALTER TABLE `gene_pathway` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `organism`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organism` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `common_name` varchar(100) NOT NULL DEFAULT '',
  `taxonomy_id` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `taxonomy_id` (`taxonomy_id`),
  CONSTRAINT `organism_chk_1` CHECK ((`taxonomy_id` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `organism` WRITE;
/*!40000 ALTER TABLE `organism` DISABLE KEYS */;
INSERT INTO `organism` VALUES (1,'Homo sapiens','Human',9606),(2,'Mus musculus','Mouse',10090);
/*!40000 ALTER TABLE `organism` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `pathway`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pathway` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `code` varchar(30) NOT NULL,
  `name` varchar(200) NOT NULL,
  `description` longtext NOT NULL,
  `source` varchar(40) NOT NULL DEFAULT 'KEGG',
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `pathway` WRITE;
/*!40000 ALTER TABLE `pathway` DISABLE KEYS */;
INSERT INTO `pathway` VALUES (1,'hsa04115','p53 signaling pathway','Cell-cycle arrest and apoptosis driven by p53 in response to DNA damage.','KEGG-style (demo)'),(2,'hsa04210','Apoptosis','Programmed cell death through intrinsic and extrinsic caspase cascades.','KEGG-style (demo)'),(3,'hsa04010','MAPK signaling pathway','Kinase cascade relaying growth-factor signals to the nucleus.','KEGG-style (demo)'),(4,'hsa04151','PI3K-Akt signaling pathway','Survival and growth signalling through PI3K, AKT and mTOR.','KEGG-style (demo)'),(5,'hsa04110','Cell cycle','Control of progression through G1, S, G2 and M phases.','KEGG-style (demo)'),(6,'hsa04668','TNF signaling pathway','Inflammatory and survival signalling downstream of TNF.','KEGG-style (demo)'),(7,'hsa04066','HIF-1 signaling pathway','Transcriptional response to low oxygen.','KEGG-style (demo)'),(8,'hsa04630','JAK-STAT signaling pathway','Cytokine receptor signalling through JAK kinases and STAT factors.','KEGG-style (demo)');
/*!40000 ALTER TABLE `pathway` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `platform`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platform` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `technology` varchar(20) NOT NULL DEFAULT 'RNA-seq',
  `vendor` varchar(100) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `platform` WRITE;
/*!40000 ALTER TABLE `platform` DISABLE KEYS */;
INSERT INTO `platform` VALUES (1,'Illumina NovaSeq 6000','RNA-seq','Illumina'),(2,'Affymetrix Human Genome U133 Plus 2.0','Microarray','Affymetrix'),(3,'10x Genomics Chromium','scRNA-seq','10x Genomics'),(4,'TaqMan qPCR Array','qPCR','Thermo Fisher');
/*!40000 ALTER TABLE `platform` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `saved_gene_list`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `saved_gene_list` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `notes` varchar(255) NOT NULL DEFAULT '',
  `is_public` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(6) NOT NULL,
  `owner_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_list_owner_name` (`owner_id`,`name`),
  CONSTRAINT `saved_gene_list_owner_id_0f50605d_fk_auth_user_id` FOREIGN KEY (`owner_id`) REFERENCES `auth_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `saved_gene_list` WRITE;
/*!40000 ALTER TABLE `saved_gene_list` DISABLE KEYS */;
INSERT INTO `saved_gene_list` VALUES (1,'Apoptosis candidates','From p53 / apoptosis pathways',0,'2026-11-28 17:21:01.315185',2),(2,'Hypoxia hits','Follow-up for DEMO0001',0,'2026-11-28 17:21:01.319119',2);
/*!40000 ALTER TABLE `saved_gene_list` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `saved_gene_list_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `saved_gene_list_item` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `added_at` datetime(6) NOT NULL,
  `note` varchar(200) NOT NULL DEFAULT '',
  `gene_id` bigint NOT NULL,
  `gene_list_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_listitem_list_gene` (`gene_list_id`,`gene_id`),
  KEY `saved_gene_list_item_gene_id_5794e8c2_fk_gene_id` (`gene_id`),
  CONSTRAINT `saved_gene_list_item_gene_id_5794e8c2_fk_gene_id` FOREIGN KEY (`gene_id`) REFERENCES `gene` (`id`),
  CONSTRAINT `saved_gene_list_item_gene_list_id_c2c95294_fk_saved_gene_list_id` FOREIGN KEY (`gene_list_id`) REFERENCES `saved_gene_list` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `saved_gene_list_item` WRITE;
/*!40000 ALTER TABLE `saved_gene_list_item` DISABLE KEYS */;
INSERT INTO `saved_gene_list_item` VALUES (1,'2026-11-28 17:21:01.316795','',1,1),(2,'2026-11-28 17:21:01.317425','',11,1),(3,'2026-11-28 17:21:01.317959','',12,1),(4,'2026-11-28 17:21:01.318345','',13,1),(5,'2026-11-28 17:21:01.318723','',14,1),(6,'2026-11-28 17:21:01.319443','',16,2),(7,'2026-11-28 17:21:01.319868','',15,2);
/*!40000 ALTER TABLE `saved_gene_list_item` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `user_profile`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_profile` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `role` varchar(12) NOT NULL DEFAULT 'researcher',
  `institution` varchar(150) NOT NULL DEFAULT '',
  `user_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `user_profile_user_id_8fdce8e2_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`),
  CONSTRAINT `chk_profile_role` CHECK ((`role` in (_utf8mb4'researcher',_utf8mb4'curator')))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `user_profile` WRITE;
/*!40000 ALTER TABLE `user_profile` DISABLE KEYS */;
INSERT INTO `user_profile` VALUES (1,'curator','Demo Genomics Core',1),(2,'researcher','Demo University',2);
/*!40000 ALTER TABLE `user_profile` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

