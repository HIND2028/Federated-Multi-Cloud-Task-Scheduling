# HeidiSQL Dump 
#
# --------------------------------------------------------
# Host:                 127.0.0.1
# Database:             cloud_scheduler
# Server version:       5.5.8
# Server OS:            Win64
# Target-Compatibility: Standard ANSI SQL
# HeidiSQL version:     3.2 Revision: 1129
# --------------------------------------------------------

/*!40100 SET CHARACTER SET latin1;*/
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ANSI';*/
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;*/


#
# Database structure for database 'cloud_scheduler'
#

CREATE DATABASE /*!32312 IF NOT EXISTS*/ "cloud_scheduler" /*!40100 DEFAULT CHARACTER SET latin1 */;

USE "cloud_scheduler";


#
# Table structure for table 'cloud_nodes'
#

CREATE TABLE /*!32312 IF NOT EXISTS*/ "cloud_nodes" (
  "id" int(11) NOT NULL AUTO_INCREMENT,
  "node_name" varchar(100) NOT NULL,
  "provider" enum('Cloud_A','Cloud_B','Cloud_C') NOT NULL,
  "cpu_capacity" double DEFAULT '100',
  "memory_capacity" double DEFAULT '100',
  "bandwidth" double DEFAULT '1000',
  "cpu_used" double DEFAULT '0',
  "memory_used" double DEFAULT '0',
  "status" enum('online','offline','maintenance') DEFAULT 'online',
  "cost_per_unit" double DEFAULT '0.05',
  "location" varchar(100) DEFAULT NULL,
  "created_at" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY ("id")
) AUTO_INCREMENT=7 /*!40100 DEFAULT CHARSET=latin1*/;



#
# Dumping data for table 'cloud_nodes'
#

LOCK TABLES "cloud_nodes" WRITE;
/*!40000 ALTER TABLE "cloud_nodes" DISABLE KEYS;*/
REPLACE INTO "cloud_nodes" ("id", "node_name", "provider", "cpu_capacity", "memory_capacity", "bandwidth", "cpu_used", "memory_used", "status", "cost_per_unit", "location", "created_at") VALUES
	(1,'Cloud-A-Node-1','Cloud_A','100','256','10000','35.5','42','online','0.05','US-East','2026-04-13 11:36:12');
REPLACE INTO "cloud_nodes" ("id", "node_name", "provider", "cpu_capacity", "memory_capacity", "bandwidth", "cpu_used", "memory_used", "status", "cost_per_unit", "location", "created_at") VALUES
	(2,'Cloud-A-Node-2','Cloud_A','100','128','5000','60.2','55','online','0.04','US-West','2026-04-13 11:36:12');
REPLACE INTO "cloud_nodes" ("id", "node_name", "provider", "cpu_capacity", "memory_capacity", "bandwidth", "cpu_used", "memory_used", "status", "cost_per_unit", "location", "created_at") VALUES
	(3,'Cloud-B-Node-1','Cloud_B','100','512','20000','25.8','30','online','0.08','EU-Central','2026-04-13 11:36:12');
REPLACE INTO "cloud_nodes" ("id", "node_name", "provider", "cpu_capacity", "memory_capacity", "bandwidth", "cpu_used", "memory_used", "status", "cost_per_unit", "location", "created_at") VALUES
	(4,'Cloud-B-Node-2','Cloud_B','100','256','8000','70.1','80','online','0.06','EU-North','2026-04-13 11:36:12');
REPLACE INTO "cloud_nodes" ("id", "node_name", "provider", "cpu_capacity", "memory_capacity", "bandwidth", "cpu_used", "memory_used", "status", "cost_per_unit", "location", "created_at") VALUES
	(5,'Cloud-C-Node-1','Cloud_C','100','128','5000','45','50','online','0.03','Asia-Pacific','2026-04-13 11:36:12');
REPLACE INTO "cloud_nodes" ("id", "node_name", "provider", "cpu_capacity", "memory_capacity", "bandwidth", "cpu_used", "memory_used", "status", "cost_per_unit", "location", "created_at") VALUES
	(6,'Cloud-C-Node-2','Cloud_C','100','256','10000','37.5','35.2','online','0.035','Asia-East','2026-04-13 11:36:12');
/*!40000 ALTER TABLE "cloud_nodes" ENABLE KEYS;*/
UNLOCK TABLES;


#
# Table structure for table 'load_balancer_log'
#

CREATE TABLE /*!32312 IF NOT EXISTS*/ "load_balancer_log" (
  "id" int(11) NOT NULL AUTO_INCREMENT,
  "task_id" int(11) NOT NULL,
  "strategy" enum('round_robin','weighted','nsga_rl') DEFAULT 'nsga_rl',
  "assigned_node" int(11) NOT NULL,
  "node_load_before" double DEFAULT NULL,
  "node_load_after" double DEFAULT NULL,
  "balance_score" double DEFAULT NULL,
  "timestamp" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY ("id"),
  KEY "task_id" ("task_id"),
  KEY "assigned_node" ("assigned_node"),
  CONSTRAINT "load_balancer_log_ibfk_1" FOREIGN KEY ("task_id") REFERENCES "tasks" ("id") ON DELETE CASCADE,
  CONSTRAINT "load_balancer_log_ibfk_2" FOREIGN KEY ("assigned_node") REFERENCES "cloud_nodes" ("id")
) /*!40100 DEFAULT CHARSET=latin1*/;



#
# Dumping data for table 'load_balancer_log'
#

# (No data found.)



#
# Table structure for table 'nsga_generations'
#

CREATE TABLE /*!32312 IF NOT EXISTS*/ "nsga_generations" (
  "id" int(11) NOT NULL AUTO_INCREMENT,
  "task_id" int(11) NOT NULL,
  "generation" int(11) NOT NULL,
  "best_execution_time" double DEFAULT NULL,
  "best_cost" double DEFAULT NULL,
  "best_load_balance" double DEFAULT NULL,
  "population_size" int(11) DEFAULT NULL,
  "pareto_front_size" int(11) DEFAULT NULL,
  "computed_at" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY ("id"),
  KEY "task_id" ("task_id"),
  CONSTRAINT "nsga_generations_ibfk_1" FOREIGN KEY ("task_id") REFERENCES "tasks" ("id") ON DELETE CASCADE
) /*!40100 DEFAULT CHARSET=latin1*/;



#
# Dumping data for table 'nsga_generations'
#

# (No data found.)



#
# Table structure for table 'performance_metrics'
#

CREATE TABLE /*!32312 IF NOT EXISTS*/ "performance_metrics" (
  "id" int(11) NOT NULL AUTO_INCREMENT,
  "metric_date" date NOT NULL,
  "total_tasks" int(11) DEFAULT '0',
  "completed_tasks" int(11) DEFAULT '0',
  "failed_tasks" int(11) DEFAULT '0',
  "avg_execution_time" double DEFAULT '0',
  "avg_cost" double DEFAULT '0',
  "avg_cpu_usage" double DEFAULT '0',
  "avg_memory_usage" double DEFAULT '0',
  "throughput" double DEFAULT '0',
  "energy_consumption" double DEFAULT '0',
  "response_time" double DEFAULT '0',
  "cloud_a_load" double DEFAULT '0',
  "cloud_b_load" double DEFAULT '0',
  "cloud_c_load" double DEFAULT '0',
  PRIMARY KEY ("id")
) AUTO_INCREMENT=8 /*!40100 DEFAULT CHARSET=latin1*/;



#
# Dumping data for table 'performance_metrics'
#

LOCK TABLES "performance_metrics" WRITE;
/*!40000 ALTER TABLE "performance_metrics" DISABLE KEYS;*/
REPLACE INTO "performance_metrics" ("id", "metric_date", "total_tasks", "completed_tasks", "failed_tasks", "avg_execution_time", "avg_cost", "avg_cpu_usage", "avg_memory_usage", "throughput", "energy_consumption", "response_time", "cloud_a_load", "cloud_b_load", "cloud_c_load") VALUES
	(1,'2026-04-07',45,40,5,'12.5','2.35','58.2','62.1','3.75','180.5','1.2','47.8','62.3','33.2');
REPLACE INTO "performance_metrics" ("id", "metric_date", "total_tasks", "completed_tasks", "failed_tasks", "avg_execution_time", "avg_cost", "avg_cpu_usage", "avg_memory_usage", "throughput", "energy_consumption", "response_time", "cloud_a_load", "cloud_b_load", "cloud_c_load") VALUES
	(2,'2026-04-08',52,48,4,'11.8','2.15','62.4','64.5','4.33','195.2','1.1','55.2','58.7','38');
REPLACE INTO "performance_metrics" ("id", "metric_date", "total_tasks", "completed_tasks", "failed_tasks", "avg_execution_time", "avg_cost", "avg_cpu_usage", "avg_memory_usage", "throughput", "energy_consumption", "response_time", "cloud_a_load", "cloud_b_load", "cloud_c_load") VALUES
	(3,'2026-04-09',38,35,3,'13.2','2.45','55.3','60.8','2.88','165.8','1.3','42.5','70.1','28.5');
REPLACE INTO "performance_metrics" ("id", "metric_date", "total_tasks", "completed_tasks", "failed_tasks", "avg_execution_time", "avg_cost", "avg_cpu_usage", "avg_memory_usage", "throughput", "energy_consumption", "response_time", "cloud_a_load", "cloud_b_load", "cloud_c_load") VALUES
	(4,'2026-04-10',61,57,4,'10.9','1.98','67.8','69.2','5.22','210.3','0.9','60.3','65.2','45.1');
REPLACE INTO "performance_metrics" ("id", "metric_date", "total_tasks", "completed_tasks", "failed_tasks", "avg_execution_time", "avg_cost", "avg_cpu_usage", "avg_memory_usage", "throughput", "energy_consumption", "response_time", "cloud_a_load", "cloud_b_load", "cloud_c_load") VALUES
	(5,'2026-04-11',55,52,3,'11.5','2.08','63.5','65.9','4.58','198.7','1','52.6','60.8','40.3');
REPLACE INTO "performance_metrics" ("id", "metric_date", "total_tasks", "completed_tasks", "failed_tasks", "avg_execution_time", "avg_cost", "avg_cpu_usage", "avg_memory_usage", "throughput", "energy_consumption", "response_time", "cloud_a_load", "cloud_b_load", "cloud_c_load") VALUES
	(6,'2026-04-12',70,66,4,'10.2','1.89','71.2','72.4','6.47','225.1','0.8','68.5','70.2','52.3');
REPLACE INTO "performance_metrics" ("id", "metric_date", "total_tasks", "completed_tasks", "failed_tasks", "avg_execution_time", "avg_cost", "avg_cpu_usage", "avg_memory_usage", "throughput", "energy_consumption", "response_time", "cloud_a_load", "cloud_b_load", "cloud_c_load") VALUES
	(7,'2026-04-13',42,40,2,'11.1','2.02','65.1','67.3','3.64','189.4','1.05','47.2','63.5','38.7');
/*!40000 ALTER TABLE "performance_metrics" ENABLE KEYS;*/
UNLOCK TABLES;


#
# Table structure for table 'rl_states'
#

CREATE TABLE /*!32312 IF NOT EXISTS*/ "rl_states" (
  "id" int(11) NOT NULL AUTO_INCREMENT,
  "state_key" varchar(255) NOT NULL,
  "action" varchar(100) NOT NULL,
  "q_value" double DEFAULT '0',
  "visit_count" int(11) DEFAULT '0',
  "last_updated" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY ("id"),
  UNIQUE KEY "uniq_state_action" ("state_key","action")
) AUTO_INCREMENT=4 /*!40100 DEFAULT CHARSET=latin1*/;



#
# Dumping data for table 'rl_states'
#

LOCK TABLES "rl_states" WRITE;
/*!40000 ALTER TABLE "rl_states" DISABLE KEYS;*/
REPLACE INTO "rl_states" ("id", "state_key", "action", "q_value", "visit_count", "last_updated") VALUES
	(1,'medium_med','6','0.88729035639413',1,'2026-04-13 17:23:46');
REPLACE INTO "rl_states" ("id", "state_key", "action", "q_value", "visit_count", "last_updated") VALUES
	(2,'high_med','6','1.69807868780674',2,'2026-04-13 21:05:19');
/*!40000 ALTER TABLE "rl_states" ENABLE KEYS;*/
UNLOCK TABLES;


#
# Table structure for table 'scheduling_results'
#

CREATE TABLE /*!32312 IF NOT EXISTS*/ "scheduling_results" (
  "id" int(11) NOT NULL AUTO_INCREMENT,
  "task_id" int(11) NOT NULL,
  "node_id" int(11) NOT NULL,
  "algorithm_used" varchar(50) DEFAULT 'NSGA-II+RL',
  "execution_time" double DEFAULT NULL,
  "cost" double DEFAULT NULL,
  "cpu_utilized" double DEFAULT NULL,
  "memory_utilized" double DEFAULT NULL,
  "pareto_rank" int(11) DEFAULT NULL,
  "rl_reward" double DEFAULT NULL,
  "load_balance_score" double DEFAULT NULL,
  "scheduled_at" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY ("id"),
  KEY "task_id" ("task_id"),
  KEY "node_id" ("node_id"),
  CONSTRAINT "scheduling_results_ibfk_1" FOREIGN KEY ("task_id") REFERENCES "tasks" ("id") ON DELETE CASCADE,
  CONSTRAINT "scheduling_results_ibfk_2" FOREIGN KEY ("node_id") REFERENCES "cloud_nodes" ("id")
) AUTO_INCREMENT=4 /*!40100 DEFAULT CHARSET=latin1*/;



#
# Dumping data for table 'scheduling_results'
#

LOCK TABLES "scheduling_results" WRITE;
/*!40000 ALTER TABLE "scheduling_results" DISABLE KEYS;*/
REPLACE INTO "scheduling_results" ("id", "task_id", "node_id", "algorithm_used", "execution_time", "cost", "cpu_utilized", "memory_utilized", "pareto_rank", "rl_reward", "load_balance_score", "scheduled_at") VALUES
	(1,1,6,'NSGA-II+RL','0.0125786163522013','0.35','5','3',1,'8.8729035639413','82.6240025306011','2026-04-13 17:23:46');
REPLACE INTO "scheduling_results" ("id", "task_id", "node_id", "algorithm_used", "execution_time", "cost", "cpu_utilized", "memory_utilized", "pareto_rank", "rl_reward", "load_balance_score", "scheduled_at") VALUES
	(2,2,6,'NSGA-II+RL','0.0268456375838926','0.7','10','6',1,'8.37052572706935','83.6497640058392','2026-04-13 20:57:42');
REPLACE INTO "scheduling_results" ("id", "task_id", "node_id", "algorithm_used", "execution_time", "cost", "cpu_utilized", "memory_utilized", "pareto_rank", "rl_reward", "load_balance_score", "scheduled_at") VALUES
	(3,3,6,'NSGA-II+RL','0.0062015503875969','0.14','2','1.2',1,'8.69396640826873','84.3803408465966','2026-04-13 21:05:19');
/*!40000 ALTER TABLE "scheduling_results" ENABLE KEYS;*/
UNLOCK TABLES;


#
# Table structure for table 'system_logs'
#

CREATE TABLE /*!32312 IF NOT EXISTS*/ "system_logs" (
  "id" int(11) NOT NULL AUTO_INCREMENT,
  "log_type" enum('info','warning','error','success') DEFAULT 'info',
  "module" varchar(100) DEFAULT NULL,
  "message" text,
  "user_id" int(11) DEFAULT NULL,
  "created_at" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY ("id"),
  KEY "user_id" ("user_id"),
  CONSTRAINT "system_logs_ibfk_1" FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON DELETE SET NULL
) /*!40100 DEFAULT CHARSET=latin1*/;



#
# Dumping data for table 'system_logs'
#

# (No data found.)



#
# Table structure for table 'tasks'
#

CREATE TABLE /*!32312 IF NOT EXISTS*/ "tasks" (
  "id" int(11) NOT NULL AUTO_INCREMENT,
  "user_id" int(11) NOT NULL,
  "task_name" varchar(200) NOT NULL,
  "task_type" varchar(100) DEFAULT NULL,
  "task_size" double NOT NULL,
  "deadline" datetime NOT NULL,
  "budget" double NOT NULL,
  "priority" enum('low','medium','high','critical') DEFAULT 'medium',
  "status" enum('pending','scheduled','running','completed','failed') DEFAULT 'pending',
  "submitted_at" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "started_at" timestamp NULL DEFAULT NULL,
  "completed_at" timestamp NULL DEFAULT NULL,
  "description" text,
  PRIMARY KEY ("id"),
  KEY "user_id" ("user_id"),
  CONSTRAINT "tasks_ibfk_1" FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON DELETE CASCADE
) AUTO_INCREMENT=4 /*!40100 DEFAULT CHARSET=latin1*/;



#
# Dumping data for table 'tasks'
#

LOCK TABLES "tasks" WRITE;
/*!40000 ALTER TABLE "tasks" DISABLE KEYS;*/
REPLACE INTO "tasks" ("id", "user_id", "task_name", "task_type", "task_size", "deadline", "budget", "priority", "status", "submitted_at", "started_at", "completed_at", "description") VALUES
	(1,2,'Face Detection','Web Crawling','10','2026-04-13 12:52:00','5000','medium','completed','2026-04-13 17:23:46',NULL,'2026-04-13 17:23:46','Face Detection one week Completed');
REPLACE INTO "tasks" ("id", "user_id", "task_name", "task_type", "task_size", "deadline", "budget", "priority", "status", "submitted_at", "started_at", "completed_at", "description") VALUES
	(2,2,'College Management','Web Crawling','20','2026-04-13 16:26:00','7000','high','completed','2026-04-13 20:57:42',NULL,'2026-04-13 20:57:42','College Management System');
REPLACE INTO "tasks" ("id", "user_id", "task_name", "task_type", "task_size", "deadline", "budget", "priority", "status", "submitted_at", "started_at", "completed_at", "description") VALUES
	(3,3,'Cloud Task Management Tools','Web Crawling','4','2026-04-15 04:34:00','4000','high','completed','2026-04-13 21:05:18',NULL,'2026-04-13 21:05:19','Task System Control Management Software');
/*!40000 ALTER TABLE "tasks" ENABLE KEYS;*/
UNLOCK TABLES;


#
# Table structure for table 'users'
#

CREATE TABLE /*!32312 IF NOT EXISTS*/ "users" (
  "id" int(11) NOT NULL AUTO_INCREMENT,
  "username" varchar(100) NOT NULL,
  "email" varchar(150) NOT NULL,
  "password" varchar(255) NOT NULL,
  "full_name" varchar(200) DEFAULT NULL,
  "role" enum('admin','user') DEFAULT 'user',
  "status" enum('active','inactive') DEFAULT 'active',
  "created_at" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "last_login" timestamp NULL DEFAULT NULL,
  PRIMARY KEY ("id"),
  UNIQUE KEY "username" ("username"),
  UNIQUE KEY "email" ("email")
) AUTO_INCREMENT=4 /*!40100 DEFAULT CHARSET=latin1*/;



#
# Dumping data for table 'users'
#

LOCK TABLES "users" WRITE;
/*!40000 ALTER TABLE "users" DISABLE KEYS;*/
REPLACE INTO "users" ("id", "username", "email", "password", "full_name", "role", "status", "created_at", "last_login") VALUES
	(1,'admin','admin@cloudscheduler.com','admin123','System Administrator','admin','active','2026-04-13 11:36:12','2026-04-13 21:06:59');
REPLACE INTO "users" ("id", "username", "email", "password", "full_name", "role", "status", "created_at", "last_login") VALUES
	(2,'mani','mani@gmail.com','mani123','MANI','user','active','2026-04-13 17:11:48','2026-04-13 21:00:17');
REPLACE INTO "users" ("id", "username", "email", "password", "full_name", "role", "status", "created_at", "last_login") VALUES
	(3,'bala','bala@gmail.com','bala123','bala','user','active','2026-04-13 21:03:29','2026-04-13 21:03:42');
/*!40000 ALTER TABLE "users" ENABLE KEYS;*/
UNLOCK TABLES;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE;*/
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;*/
