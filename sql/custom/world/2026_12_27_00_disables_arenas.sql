-- Dalaran Sewers (10) and the Ring of Valor (11): TrinityCore disables these two arenas in its world
-- database, AzerothCore does not. Enabled for the npcbot arena skirmishes on every arena.
DELETE FROM `disables` WHERE `sourceType` = 3 AND `entry` IN (10, 11);
