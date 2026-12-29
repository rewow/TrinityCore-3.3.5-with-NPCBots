-- The wander nodes' wait times and proximity: upstream added them on 2026-01-07 with an update file that was dropped when
-- the npcbots sql moved to sql/base (f4d8a1c2b1), so a world database from before that never gets the columns. Added here
-- when they are missing (all three came together).
SET @add_columns := IF(EXISTS (
    SELECT 1 FROM `information_schema`.`COLUMNS`
    WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'creature_template_npcbot_wander_nodes' AND `COLUMN_NAME` = 'proximity'),
  'DO 0',
  'ALTER TABLE `creature_template_npcbot_wander_nodes`
     ADD `minwaittime` int unsigned NOT NULL DEFAULT ''3000'' AFTER `maxlevel`,
     ADD `maxwaittime` int unsigned NOT NULL DEFAULT ''7000'' AFTER `minwaittime`,
     ADD `proximity` float NOT NULL DEFAULT ''0'' AFTER `maxwaittime`');
PREPARE stmt FROM @add_columns;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Dropped the same way (2026-03-12): NorthCoastC and DurotarCanyon1_8 are horde-only
UPDATE `creature_template_npcbot_wander_nodes` SET `flags` = `flags` | 4 WHERE `id` IN (283, 1379);
