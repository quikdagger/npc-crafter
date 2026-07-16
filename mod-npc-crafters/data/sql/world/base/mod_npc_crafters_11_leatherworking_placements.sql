USE `acore_world`;

CREATE TEMPORARY TABLE `tmp_mod_npc_leatherworking_crafter_sources` (
  `SourceGuid` int unsigned NOT NULL,
  `SourceEntry` mediumint unsigned NOT NULL,
  `ProfileKey` varchar(64) NOT NULL,
  `NpcName` varchar(100) NOT NULL,
  `NpcSubname` varchar(100) NOT NULL,
  `DisplayId` int unsigned NOT NULL,
  `OffsetX` float NOT NULL,
  `OffsetY` float NOT NULL
);

INSERT INTO `tmp_mod_npc_leatherworking_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN cdt.`TrainerId` = 631 THEN 'lw_general_75'
    WHEN cdt.`TrainerId` = 632 THEN 'lw_general_150'
    WHEN cdt.`TrainerId` = 633 THEN 'lw_general_225'
    WHEN cdt.`TrainerId` = 61 THEN 'lw_general_300'
    WHEN cdt.`TrainerId` IN (62, 651) THEN 'lw_general_375'
    ELSE 'lw_general_450'
  END,
  CASE
    WHEN cdt.`TrainerId` = 631 THEN 'Apprentice Hidehand'
    WHEN cdt.`TrainerId` = 632 THEN 'Journeyman Hidehand'
    WHEN cdt.`TrainerId` = 633 THEN 'Expert Hidehand'
    WHEN cdt.`TrainerId` = 61 THEN 'Artisan Hidehand'
    WHEN cdt.`TrainerId` IN (62, 651) THEN 'Master Hidehand'
    ELSE 'Grandmaster Hidehand'
  END,
  CASE
    WHEN cdt.`TrainerId` = 631 THEN 'Apprentice Leatherworking Crafter'
    WHEN cdt.`TrainerId` = 632 THEN 'Journeyman Leatherworking Crafter'
    WHEN cdt.`TrainerId` = 633 THEN 'Expert Leatherworking Crafter'
    WHEN cdt.`TrainerId` = 61 THEN 'Artisan Leatherworking Crafter'
    WHEN cdt.`TrainerId` IN (62, 651) THEN 'Master Leatherworking Crafter'
    ELSE 'Grand Master Leatherworking Crafter'
  END,
  CASE
    WHEN cdt.`TrainerId` = 631 THEN 1320
    WHEN cdt.`TrainerId` = 632 THEN 1321
    WHEN cdt.`TrainerId` = 633 THEN 1322
    WHEN cdt.`TrainerId` = 61 THEN 1323
    WHEN cdt.`TrainerId` IN (62, 651) THEN 1324
    ELSE 1325
  END,
  1.5,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` IN (631, 632, 633, 61, 62, 651, 63, 64);

INSERT INTO `tmp_mod_npc_leatherworking_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN c.`map` = 571 THEN 'lw_dragonscale_450'
    WHEN c.`map` = 530 THEN 'lw_dragonscale_375'
    ELSE 'lw_dragonscale_300'
  END,
  'Dragonscale Hidehand',
  CASE
    WHEN c.`map` = 571 THEN 'Grand Master Dragonscale Crafter'
    WHEN c.`map` = 530 THEN 'Master Dragonscale Crafter'
    ELSE 'Dragonscale Crafter'
  END,
  1326,
  1.8,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 105;

INSERT INTO `tmp_mod_npc_leatherworking_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN c.`map` = 571 THEN 'lw_tribal_450'
    WHEN c.`map` = 530 THEN 'lw_tribal_375'
    ELSE 'lw_tribal_300'
  END,
  'Tribal Hidehand',
  CASE
    WHEN c.`map` = 571 THEN 'Grand Master Tribal Crafter'
    WHEN c.`map` = 530 THEN 'Master Tribal Crafter'
    ELSE 'Tribal Crafter'
  END,
  1327,
  -1.8,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 106;

INSERT INTO `tmp_mod_npc_leatherworking_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN c.`map` = 571 THEN 'lw_elemental_450'
    WHEN c.`map` = 530 THEN 'lw_elemental_375'
    ELSE 'lw_elemental_300'
  END,
  'Elemental Hidehand',
  CASE
    WHEN c.`map` = 571 THEN 'Grand Master Elemental Crafter'
    WHEN c.`map` = 530 THEN 'Master Elemental Crafter'
    ELSE 'Elemental Crafter'
  END,
  1328,
  1.8,
  1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 107;

CREATE TEMPORARY TABLE `tmp_mod_npc_leatherworking_crafter_numbered` AS
SELECT
  s.*,
  903000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`, s.`ProfileKey`) AS `NewEntry`,
  9003000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`, s.`ProfileKey`) AS `NewGuid`
FROM `tmp_mod_npc_leatherworking_crafter_sources` s;

CREATE TEMPORARY TABLE `tmp_mod_npc_leatherworking_crafter_old_entries` AS
SELECT `entry` AS `Entry`
FROM `creature_template`
WHERE `ScriptName` = 'npc_profession_crafter'
  AND `entry` BETWEEN 903000 AND 903999;

INSERT INTO `tmp_mod_npc_leatherworking_crafter_old_entries` (`Entry`)
SELECT `NewEntry`
FROM `tmp_mod_npc_leatherworking_crafter_numbered`;

DELETE FROM `creature`
WHERE `id1` IN (SELECT `Entry` FROM `tmp_mod_npc_leatherworking_crafter_old_entries`)
   OR `guid` IN (SELECT `NewGuid` FROM `tmp_mod_npc_leatherworking_crafter_numbered`);

DELETE FROM `creature_template_model`
WHERE `CreatureID` IN (SELECT `Entry` FROM `tmp_mod_npc_leatherworking_crafter_old_entries`);

DELETE FROM `mod_npc_crafters`
WHERE `CreatureEntry` IN (SELECT `Entry` FROM `tmp_mod_npc_leatherworking_crafter_old_entries`);

DELETE FROM `creature_template`
WHERE `entry` IN (SELECT `Entry` FROM `tmp_mod_npc_leatherworking_crafter_old_entries`);

CREATE TEMPORARY TABLE `tmp_mod_npc_leatherworking_crafter_templates` AS
SELECT
  n.`NewEntry`,
  n.`NpcName`,
  n.`NpcSubname`,
  ct.*
FROM `tmp_mod_npc_leatherworking_crafter_numbered` n
INNER JOIN `creature_template` ct ON ct.`entry` = n.`SourceEntry`;

UPDATE `tmp_mod_npc_leatherworking_crafter_templates`
SET
  `entry` = `NewEntry`,
  `name` = `NpcName`,
  `subname` = `NpcSubname`,
  `npcflag` = 1,
  `ScriptName` = 'npc_profession_crafter';

ALTER TABLE `tmp_mod_npc_leatherworking_crafter_templates`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NpcName`,
  DROP COLUMN `NpcSubname`;

INSERT INTO `creature_template`
SELECT * FROM `tmp_mod_npc_leatherworking_crafter_templates`;

INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT `NewEntry`, 0, `DisplayId`, 1, 1, NULL
FROM `tmp_mod_npc_leatherworking_crafter_numbered`;

CREATE TEMPORARY TABLE `tmp_mod_npc_leatherworking_crafter_creatures` AS
SELECT
  n.`NewEntry`,
  n.`NewGuid`,
  n.`OffsetX`,
  n.`OffsetY`,
  n.`ProfileKey`,
  c.*
FROM `tmp_mod_npc_leatherworking_crafter_numbered` n
INNER JOIN `creature` c ON c.`guid` = n.`SourceGuid`;

UPDATE `tmp_mod_npc_leatherworking_crafter_creatures`
SET
  `guid` = `NewGuid`,
  `id1` = `NewEntry`,
  `position_x` = `position_x` + `OffsetX`,
  `position_y` = `position_y` + `OffsetY`,
  `equipment_id` = 0,
  `MovementType` = 0,
  `wander_distance` = 0,
  `currentwaypoint` = 0,
  `ScriptName` = '',
  `Comment` = CONCAT('mod-npc-crafters: ', `ProfileKey`);

ALTER TABLE `tmp_mod_npc_leatherworking_crafter_creatures`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NewGuid`,
  DROP COLUMN `OffsetX`,
  DROP COLUMN `OffsetY`,
  DROP COLUMN `ProfileKey`;

INSERT INTO `creature`
SELECT * FROM `tmp_mod_npc_leatherworking_crafter_creatures`;

INSERT INTO `mod_npc_crafters` (`CreatureEntry`, `ProfileKey`, `Enabled`, `Comment`)
SELECT `NewEntry`, `ProfileKey`, 1, CONCAT('Generated leatherworking crafter from source guid ', `SourceGuid`)
FROM `tmp_mod_npc_leatherworking_crafter_numbered`
ON DUPLICATE KEY UPDATE
  `ProfileKey` = VALUES(`ProfileKey`),
  `Enabled` = VALUES(`Enabled`),
  `Comment` = VALUES(`Comment`);
