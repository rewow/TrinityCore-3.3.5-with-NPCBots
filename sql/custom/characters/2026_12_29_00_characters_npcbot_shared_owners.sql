-- characters_npcbot.shared_owners: upstream added it on 2026-01-15 (098b1b64ef) with an update file that was dropped when
-- the npcbots sql moved to sql/base (f4d8a1c2b1), so a characters database from before that never gets the column and the
-- worldserver stops. Added here when it is missing.
SET @add_column := IF(EXISTS (
    SELECT 1 FROM `information_schema`.`COLUMNS`
    WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'characters_npcbot' AND `COLUMN_NAME` = 'shared_owners'),
  'DO 0',
  'ALTER TABLE `characters_npcbot` ADD `shared_owners` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci AFTER `hire_time`');
PREPARE stmt FROM @add_column;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
