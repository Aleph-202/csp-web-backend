
ALTER TABLE csmh 
    DROP PRIMARY KEY,
    ADD COLUMN `msgID` BIGINT(20) NOT NULL AUTO_INCREMENT FIRST,
    ADD PRIMARY KEY (`msgID`),
    ADD INDEX `idx_name` (`name`),
    ADD INDEX `idx_updateTime` (`updateTime`),
    ADD INDEX `idx_banned` (`banned`);


ALTER TABLE csmh 
    MODIFY COLUMN `banned` TINYINT(4) NOT NULL DEFAULT 1;


CREATE TABLE IF NOT EXISTS `chat_bans` (
    `name` varchar(12) NOT NULL,
    `ip` varchar(16) NOT NULL,
    `banned_by` varchar(12) DEFAULT NULL,
    `reason` text,
    `ban_time` datetime DEFAULT NULL,
    `unban_time` datetime DEFAULT NULL,
    PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;