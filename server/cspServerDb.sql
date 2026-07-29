/*
Navicat MySQL Data Transfer

Source Server         : 37.48.71.210
Source Server Version : 50536
Source Host           : 37.48.71.210:3306
Source Database       : doru

Target Server Type    : MYSQL
Target Server Version : 50536
File Encoding         : 65001

Date: 2014-10-30 16:04:20
*/

SET FOREIGN_KEY_CHECKS=0;

-- ----------------------------
-- Table structure for `allowonce`
-- ----------------------------
DROP TABLE IF EXISTS `allowonce`;
CREATE TABLE `allowonce` (
  `ip` varchar(20) NOT NULL DEFAULT '',
  `dt` date NOT NULL DEFAULT '0000-00-00',
  PRIMARY KEY (`ip`,`dt`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of allowonce
-- ----------------------------

-- ----------------------------
-- Table structure for `awards`
-- ----------------------------
DROP TABLE IF EXISTS `awards`;
CREATE TABLE `awards` (
  `count` int(11) NOT NULL DEFAULT '1',
  `award` varchar(100) NOT NULL,
  PRIMARY KEY (`award`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of awards
-- ----------------------------

-- ----------------------------
-- Table structure for `clantable`
-- ----------------------------
DROP TABLE IF EXISTS `clantable`;
CREATE TABLE `clantable` (
  `clan` varchar(10) NOT NULL,
  `kills` bigint(11) NOT NULL DEFAULT '1',
  `date` date NOT NULL,
  PRIMARY KEY (`clan`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of clantable
-- ----------------------------

-- ----------------------------
-- Table structure for `compare`
-- ----------------------------
DROP TABLE IF EXISTS `compare`;
CREATE TABLE `compare` (
  `request` varchar(30) NOT NULL,
  `count` int(11) NOT NULL DEFAULT '0',
  `qwe` int(11) DEFAULT NULL,
  `rtr` int(11) DEFAULT NULL,
  PRIMARY KEY (`request`)
) ENGINE=MEMORY DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of compare
-- ----------------------------

-- ----------------------------
-- Table structure for `csmh`
-- ----------------------------
DROP TABLE IF EXISTS `csmh`;
CREATE TABLE `csmh` (
  `id` varchar(50) NOT NULL,
  `name` varchar(12) NOT NULL,
  `ip` varchar(16) NOT NULL,
  `banned` tinyint(4) NOT NULL DEFAULT '1',
  `msg` text,
  `version` varchar(10) DEFAULT '0',
  `createTime` date DEFAULT NULL,
  `updateTime` datetime DEFAULT NULL,
  `source` varchar(12) DEFAULT NULL,
  `cnt` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`,`name`,`ip`),
  KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of csmh
-- ----------------------------

-- ----------------------------
-- Table structure for `csmh_copy`
-- ----------------------------
DROP TABLE IF EXISTS `csmh_copy`;
CREATE TABLE `csmh_copy` (
  `id` varchar(50) NOT NULL,
  `name` varchar(12) NOT NULL,
  `ip` varchar(16) NOT NULL,
  `banned` tinyint(4) NOT NULL DEFAULT '1',
  `msg` text,
  `version` varchar(10) DEFAULT '0',
  `createTime` date DEFAULT NULL,
  `updateTime` date DEFAULT NULL,
  `source` varchar(12) DEFAULT NULL,
  `cnt` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`,`name`,`ip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of csmh_copy
-- ----------------------------

-- ----------------------------
-- Table structure for `dbmessages`
-- ----------------------------
DROP TABLE IF EXISTS `dbmessages`;
CREATE TABLE `dbmessages` (
  `MessageID` int(11) NOT NULL AUTO_INCREMENT,
  `PlayerName` varchar(30) NOT NULL,
  `message` text NOT NULL,
  PRIMARY KEY (`MessageID`),
  KEY `FK_Messages_Rooms` (`PlayerName`) USING BTREE,
  CONSTRAINT `dbmessages_ibfk_1` FOREIGN KEY (`PlayerName`) REFERENCES `dbroom` (`RoomName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of dbmessages
-- ----------------------------

-- ----------------------------
-- Table structure for `dbroom`
-- ----------------------------
DROP TABLE IF EXISTS `dbroom`;
CREATE TABLE `dbroom` (
  `RoomName` varchar(30) NOT NULL,
  PRIMARY KEY (`RoomName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of dbroom
-- ----------------------------

-- ----------------------------
-- Table structure for `dict`
-- ----------------------------
DROP TABLE IF EXISTS `dict`;
CREATE TABLE `dict` (
  `user2` varchar(20) NOT NULL,
  `key2` varchar(30) NOT NULL,
  `value2` text NOT NULL,
  PRIMARY KEY (`user2`,`key2`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of dict
-- ----------------------------

-- ----------------------------
-- Table structure for `errors`
-- ----------------------------
DROP TABLE IF EXISTS `errors`;
CREATE TABLE `errors` (
  `error` varchar(500) NOT NULL,
  `vardump` text,
  `count` int(11) NOT NULL DEFAULT '1',
  `agent` text,
  `datetime` datetime NOT NULL,
  `ips` varchar(300) NOT NULL DEFAULT '',
  PRIMARY KEY (`error`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of errors
-- ----------------------------

-- ----------------------------
-- Table structure for `errors2`
-- ----------------------------
DROP TABLE IF EXISTS `errors2`;
CREATE TABLE `errors2` (
  `error` varchar(300) NOT NULL,
  `device` text NOT NULL,
  `date` date NOT NULL,
  `count` int(11) NOT NULL,
  `version` varchar(50) NOT NULL,
  `errorlog` text,
  `submited` int(11) NOT NULL DEFAULT '1',
  PRIMARY KEY (`error`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of errors2
-- ----------------------------

-- ----------------------------
-- Table structure for `featurereq`
-- ----------------------------
DROP TABLE IF EXISTS `featurereq`;
CREATE TABLE `featurereq` (
  `feature` varchar(200) NOT NULL,
  `descr` text NOT NULL,
  `votes` int(11) NOT NULL DEFAULT '0',
  `votesToday` int(11) NOT NULL DEFAULT '0',
  `date` datetime NOT NULL,
  `user` varchar(30) DEFAULT '',
  `aproved` int(11) NOT NULL DEFAULT '0',
  `aprovedBy` varchar(30) DEFAULT NULL,
  `id` int(11) DEFAULT NULL,
  PRIMARY KEY (`feature`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of featurereq
-- ----------------------------

-- ----------------------------
-- Table structure for `iplastlogin`
-- ----------------------------
DROP TABLE IF EXISTS `iplastlogin`;
CREATE TABLE `iplastlogin` (
  `ip` varchar(40) NOT NULL,
  `date` date NOT NULL,
  `device` varchar(20) DEFAULT NULL,
  `country` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`ip`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of iplastlogin
-- ----------------------------

-- ----------------------------
-- Table structure for `kicks`
-- ----------------------------
DROP TABLE IF EXISTS `kicks`;
CREATE TABLE `kicks` (
  `ip` varchar(40) NOT NULL,
  `names` text NOT NULL,
  `kicks` int(11) NOT NULL DEFAULT '1',
  `Kills` int(11) NOT NULL DEFAULT '0',
  `Deaths` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`ip`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of kicks
-- ----------------------------

-- ----------------------------
-- Table structure for `maps`
-- ----------------------------
DROP TABLE IF EXISTS `maps`;
CREATE TABLE `maps` (
  `map` varchar(200) NOT NULL,
  `tdmPlays` int(11) NOT NULL,
  `classicPlays` int(11) NOT NULL DEFAULT '0',
  `survivalPlays` int(11) NOT NULL DEFAULT '0',
  `singlePlays` int(11) NOT NULL DEFAULT '0',
  `plays` int(11) NOT NULL DEFAULT '0',
  `botPlays` int(11) NOT NULL DEFAULT '0',
  `date` date DEFAULT NULL,
  `mapName` varchar(100) DEFAULT NULL,
  `hidden` tinyint(4) NOT NULL DEFAULT '0',
  PRIMARY KEY (`map`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of maps
-- ----------------------------

-- ----------------------------
-- Table structure for `maps2`
-- ----------------------------
DROP TABLE IF EXISTS `maps2`;
CREATE TABLE `maps2` (
  `map` varchar(50) NOT NULL,
  `date` date NOT NULL DEFAULT '0000-00-00',
  `plays` int(11) NOT NULL DEFAULT '0',
  `botPlays` int(11) NOT NULL DEFAULT '0',
  `hidden` tinyint(4) NOT NULL DEFAULT '0',
  PRIMARY KEY (`map`)
) ENGINE=MEMORY DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of maps2
-- ----------------------------

-- ----------------------------
-- Table structure for `perf`
-- ----------------------------
DROP TABLE IF EXISTS `perf`;
CREATE TABLE `perf` (
  `file` varchar(40) NOT NULL,
  `date` datetime NOT NULL,
  `time` float(11,0) NOT NULL DEFAULT '0',
  `avrg` float(11,0) NOT NULL DEFAULT '0',
  `requests` int(11) NOT NULL DEFAULT '0',
  `score` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`file`)
) ENGINE=MEMORY DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of perf
-- ----------------------------

-- ----------------------------
-- Table structure for `refererload`
-- ----------------------------
DROP TABLE IF EXISTS `refererload`;
CREATE TABLE `refererload` (
  `ID` int(11) NOT NULL AUTO_INCREMENT,
  `pageloaded` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `Referers_ID` int(11) NOT NULL,
  `IP` varchar(45) DEFAULT NULL,
  `Country` varchar(45) DEFAULT NULL,
  `Device` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`ID`,`Referers_ID`),
  KEY `fk_table1_Referers1_idx` (`Referers_ID`),
  KEY `IPINDEX` (`IP`),
  KEY `pageloaded` (`pageloaded`),
  CONSTRAINT `fk_table1_Referers1` FOREIGN KEY (`Referers_ID`) REFERENCES `referers2` (`ID`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of refererload
-- ----------------------------

-- ----------------------------
-- Table structure for `referers`
-- ----------------------------
DROP TABLE IF EXISTS `referers`;
CREATE TABLE `referers` (
  `referer` varchar(100) NOT NULL,
  `count` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`referer`)
) ENGINE=MEMORY DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of referers
-- ----------------------------

-- ----------------------------
-- Table structure for `referers2`
-- ----------------------------
DROP TABLE IF EXISTS `referers2`;
CREATE TABLE `referers2` (
  `ID` int(11) NOT NULL AUTO_INCREMENT,
  `URL` varchar(64) NOT NULL,
  `PageFound` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `Allowed` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of referers2
-- ----------------------------

-- ----------------------------
-- Table structure for `reports`
-- ----------------------------
DROP TABLE IF EXISTS `reports`;
CREATE TABLE `reports` (
  `name` text NOT NULL,
  `ip` varchar(40) NOT NULL,
  `reason` text NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00' ON UPDATE CURRENT_TIMESTAMP,
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`id`),
  KEY `time` (`timestamp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of reports
-- ----------------------------

-- ----------------------------
-- Table structure for `servers`
-- ----------------------------
DROP TABLE IF EXISTS `servers`;
CREATE TABLE `servers` (
  `ip` varchar(50) NOT NULL,
  `count` int(11) NOT NULL DEFAULT '0',
  `name` text,
  `lastPlayed` datetime DEFAULT NULL,
  `up` int(11) NOT NULL DEFAULT '1',
  PRIMARY KEY (`ip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of servers
-- ----------------------------

-- ----------------------------
-- Table structure for `topkills`
-- ----------------------------
DROP TABLE IF EXISTS `topkills`;
CREATE TABLE `topkills` (
  `user` varchar(20) NOT NULL,
  `kills` decimal(32,0) DEFAULT NULL,
  `deaths` decimal(32,0) DEFAULT NULL,
  `place` int(11) NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`place`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of topkills
-- ----------------------------

-- ----------------------------
-- Table structure for `topkillstable`
-- ----------------------------
DROP TABLE IF EXISTS `topkillstable`;
CREATE TABLE `topkillstable` (
  `user` varchar(20) NOT NULL,
  `rank` float NOT NULL,
  PRIMARY KEY (`user`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of topkillstable
-- ----------------------------

-- ----------------------------
-- Table structure for `topplayerstoday`
-- ----------------------------
DROP TABLE IF EXISTS `topplayerstoday`;
CREATE TABLE `topplayerstoday` (
  `user` varchar(20) NOT NULL,
  `kills` decimal(32,0) DEFAULT NULL,
  `deaths` decimal(32,0) DEFAULT NULL,
  `place` int(11) NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`place`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of topplayerstoday
-- ----------------------------

-- ----------------------------
-- Table structure for `topplayersweek`
-- ----------------------------
DROP TABLE IF EXISTS `topplayersweek`;
CREATE TABLE `topplayersweek` (
  `user` varchar(20) NOT NULL,
  `kills` decimal(32,0) DEFAULT NULL,
  `deaths` decimal(32,0) DEFAULT NULL,
  `place` int(11) NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`place`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of topplayersweek
-- ----------------------------

-- ----------------------------
-- Table structure for `topranktable`
-- ----------------------------
DROP TABLE IF EXISTS `topranktable`;
CREATE TABLE `topranktable` (
  `user` varchar(20) NOT NULL,
  `rank` float NOT NULL,
  PRIMARY KEY (`user`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of topranktable
-- ----------------------------

-- ----------------------------
-- Table structure for `topranktodaytable`
-- ----------------------------
DROP TABLE IF EXISTS `topranktodaytable`;
CREATE TABLE `topranktodaytable` (
  `user` varchar(20) NOT NULL,
  `rank` float NOT NULL,
  PRIMARY KEY (`user`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of topranktodaytable
-- ----------------------------

-- ----------------------------
-- Table structure for `toprankweektable`
-- ----------------------------
DROP TABLE IF EXISTS `toprankweektable`;
CREATE TABLE `toprankweektable` (
  `user` varchar(20) NOT NULL,
  `rank` float NOT NULL,
  PRIMARY KEY (`user`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of toprankweektable
-- ----------------------------

-- ----------------------------
-- Table structure for `topzombiekillstable`
-- ----------------------------
DROP TABLE IF EXISTS `topzombiekillstable`;
CREATE TABLE `topzombiekillstable` (
  `user` varchar(20) NOT NULL,
  `rank` float NOT NULL,
  PRIMARY KEY (`user`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of topzombiekillstable
-- ----------------------------

-- ----------------------------
-- Table structure for `topzombiekillstoday`
-- ----------------------------
DROP TABLE IF EXISTS `topzombiekillstoday`;
CREATE TABLE `topzombiekillstoday` (
  `user` varchar(20) NOT NULL,
  `kills` decimal(32,0) DEFAULT NULL,
  `deaths` decimal(32,0) DEFAULT NULL,
  `place` int(11) NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`place`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of topzombiekillstoday
-- ----------------------------

-- ----------------------------
-- Table structure for `usercount2`
-- ----------------------------
DROP TABLE IF EXISTS `usercount2`;
CREATE TABLE `usercount2` (
  `ip` varchar(100) NOT NULL,
  `country` varchar(10) NOT NULL,
  `device` varchar(20) NOT NULL,
  `count` int(11) NOT NULL DEFAULT '1',
  PRIMARY KEY (`ip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of usercount2
-- ----------------------------

-- ----------------------------
-- Table structure for `usercountresult`
-- ----------------------------
DROP TABLE IF EXISTS `usercountresult`;
CREATE TABLE `usercountresult` (
  `dt` date NOT NULL DEFAULT '0000-00-00',
  `device` varchar(20) NOT NULL,
  `count(*)` bigint(21) NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Records of usercountresult
-- ----------------------------

-- ----------------------------
-- Table structure for `users`
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `name` varchar(20) NOT NULL,
  `password` varchar(50) NOT NULL,
  `clan` varchar(10) NOT NULL DEFAULT '',
  `msgID` bigint(20) NOT NULL DEFAULT '1',
  `friends` text,
  `country` varchar(11) DEFAULT NULL,
  `regdate` date NOT NULL,
  `lastLogin` date DEFAULT NULL,
  `ipaddress` text,
  `Kills` int(11) NOT NULL DEFAULT '0',
  `Deaths` int(11) NOT NULL DEFAULT '0',
  `KillsWeek` int(11) NOT NULL DEFAULT '0',
  `DeathsWeek` int(11) NOT NULL DEFAULT '0',
  `KillsToday` int(11) NOT NULL DEFAULT '0',
  `DeathsToday` int(11) NOT NULL DEFAULT '0',
  `SurvivalKills` int(11) NOT NULL DEFAULT '0',
  `LastTimeOnline` datetime DEFAULT NULL,
  `AndroidKills` int(11) NOT NULL DEFAULT '0',
  `AndroidDeaths` int(11) NOT NULL DEFAULT '0',
  `Device` text,
  `goldMedals` int(11) NOT NULL DEFAULT '0',
  `playing` text,
  `email` varchar(50) DEFAULT NULL,
  `mod` int(11) NOT NULL DEFAULT '0',
  `money` int(11) NOT NULL DEFAULT '100',
  `captures` int(11) NOT NULL DEFAULT '0',
  `rankKills` int(11) NOT NULL DEFAULT '0',
  `rankKillsToday` int(11) NOT NULL DEFAULT '0',
  `rankGoldMedals` int(11) NOT NULL DEFAULT '0',
  `rankSurvivalKills` int(11) NOT NULL DEFAULT '0',
  `rankCaptures` int(11) NOT NULL DEFAULT '0',
  `rankAndroidKills` int(11) NOT NULL DEFAULT '0',
  `rankKillsDeaths` int(11) NOT NULL DEFAULT '0',
  `votesLeft` int(11) NOT NULL DEFAULT '3',
  `awards` text,
  `awardsCount` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`name`),
  KEY `Kills` (`Kills`) USING BTREE,
  KEY `Deaths` (`Deaths`),
  KEY `KillsToday` (`KillsToday`),
  KEY `DeathsToday` (`DeathsToday`),
  KEY `SurvivalKills` (`SurvivalKills`),
  KEY `goldMedals` (`goldMedals`),
  KEY `LastTimeOnline` (`LastTimeOnline`),
  KEY `regdate` (`regdate`),
  KEY `AndroidKills` (`AndroidKills`),
  KEY `captures` (`captures`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ----------------------------
-- Records of users
-- ----------------------------
