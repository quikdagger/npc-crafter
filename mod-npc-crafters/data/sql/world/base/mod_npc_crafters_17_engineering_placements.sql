USE `acore_world`;

CREATE TEMPORARY TABLE `tmp_mod_npc_engineering_crafter_sources` (
  `SourceGuid` int unsigned NOT NULL,
  `SourceEntry` mediumint unsigned NOT NULL,
  `ProfileKey` varchar(64) NOT NULL,
  `NpcName` varchar(100) NOT NULL,
  `NpcSubname` varchar(100) NOT NULL,
  `DisplayId` int unsigned NOT NULL,
  `OffsetX` float NOT NULL,
  `OffsetY` float NOT NULL
);

INSERT INTO `tmp_mod_npc_engineering_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN cdt.`TrainerId` = 626 THEN 'eng_general_75'
    WHEN cdt.`TrainerId` = 627 THEN 'eng_general_150'
    WHEN cdt.`TrainerId` = 628 THEN 'eng_general_225'
    WHEN cdt.`TrainerId` = 92 THEN 'eng_general_300'
    WHEN cdt.`TrainerId` IN (84, 85, 86, 87, 88, 118) THEN 'eng_general_375'
    ELSE 'eng_general_450'
  END,
  CASE
    WHEN cdt.`TrainerId` = 626 THEN 'Apprentice Gearhand'
    WHEN cdt.`TrainerId` = 627 THEN 'Journeyman Gearhand'
    WHEN cdt.`TrainerId` = 628 THEN 'Expert Gearhand'
    WHEN cdt.`TrainerId` = 92 THEN 'Artisan Gearhand'
    WHEN cdt.`TrainerId` IN (84, 85, 86, 87, 88, 118) THEN 'Master Gearhand'
    ELSE 'Grandmaster Gearhand'
  END,
  CASE
    WHEN cdt.`TrainerId` = 626 THEN 'Apprentice Engineering Crafter'
    WHEN cdt.`TrainerId` = 627 THEN 'Journeyman Engineering Crafter'
    WHEN cdt.`TrainerId` = 628 THEN 'Expert Engineering Crafter'
    WHEN cdt.`TrainerId` = 92 THEN 'Artisan Engineering Crafter'
    WHEN cdt.`TrainerId` IN (84, 85, 86, 87, 88, 118) THEN 'Master Engineering Crafter'
    ELSE 'Grand Master Engineering Crafter'
  END,
  CASE
    WHEN cdt.`TrainerId` = 626 THEN 1340
    WHEN cdt.`TrainerId` = 627 THEN 1341
    WHEN cdt.`TrainerId` = 628 THEN 1342
    WHEN cdt.`TrainerId` = 92 THEN 1343
    WHEN cdt.`TrainerId` IN (84, 85, 86, 87, 88, 118) THEN 1344
    ELSE 1345
  END,
  1.5,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` IN (626, 627, 628, 92, 84, 85, 86, 87, 88, 118, 89);

INSERT INTO `tmp_mod_npc_engineering_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN c.`map` = 571 THEN 'eng_goblin_450'
    WHEN c.`map` = 530 THEN 'eng_goblin_375'
    ELSE 'eng_goblin_300'
  END,
  'Goblin Gearhand',
  CASE
    WHEN c.`map` = 571 THEN 'Grand Master Goblin Crafter'
    WHEN c.`map` = 530 THEN 'Master Goblin Crafter'
    ELSE 'Goblin Engineering Crafter'
  END,
  1346,
  1.8,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 103;

INSERT INTO `tmp_mod_npc_engineering_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN c.`map` = 571 THEN 'eng_gnomish_450'
    WHEN c.`map` = 530 THEN 'eng_gnomish_375'
    ELSE 'eng_gnomish_300'
  END,
  'Gnomish Gearhand',
  CASE
    WHEN c.`map` = 571 THEN 'Grand Master Gnomish Crafter'
    WHEN c.`map` = 530 THEN 'Master Gnomish Crafter'
    ELSE 'Gnomish Engineering Crafter'
  END,
  1348,
  -1.8,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 109;

INSERT INTO `tmp_mod_npc_engineering_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  'eng_goblin_transport_375',
  'Transport Gearhand',
  'Goblin Transport Crafter',
  1349,
  1.8,
  1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 115;

INSERT INTO `tmp_mod_npc_engineering_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  'eng_gnomish_transport_375',
  'Transport Gearhand',
  'Gnomish Transport Crafter',
  1350,
  -1.8,
  1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 116;

CREATE TEMPORARY TABLE `tmp_mod_npc_engineering_crafter_numbered` AS
SELECT
  s.*,
  905000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`, s.`ProfileKey`) AS `NewEntry`,
  9005000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`, s.`ProfileKey`) AS `NewGuid`
FROM `tmp_mod_npc_engineering_crafter_sources` s;

CREATE TEMPORARY TABLE `tmp_mod_npc_engineering_crafter_old_entries` AS
SELECT `entry` AS `Entry`
FROM `creature_template`
WHERE `ScriptName` = 'npc_profession_crafter'
  AND `entry` BETWEEN 905000 AND 905999;

INSERT INTO `tmp_mod_npc_engineering_crafter_old_entries` (`Entry`)
SELECT `NewEntry`
FROM `tmp_mod_npc_engineering_crafter_numbered`;

DELETE FROM `creature`
WHERE `id1` IN (SELECT `Entry` FROM `tmp_mod_npc_engineering_crafter_old_entries`)
   OR `guid` IN (SELECT `NewGuid` FROM `tmp_mod_npc_engineering_crafter_numbered`);

DELETE FROM `creature_template_model`
WHERE `CreatureID` IN (SELECT `Entry` FROM `tmp_mod_npc_engineering_crafter_old_entries`);

DELETE FROM `mod_npc_crafters`
WHERE `CreatureEntry` IN (SELECT `Entry` FROM `tmp_mod_npc_engineering_crafter_old_entries`);

DELETE FROM `creature_template`
WHERE `entry` IN (SELECT `Entry` FROM `tmp_mod_npc_engineering_crafter_old_entries`);

CREATE TEMPORARY TABLE `tmp_mod_npc_engineering_crafter_templates` AS
SELECT
  n.`NewEntry`,
  n.`NpcName`,
  n.`NpcSubname`,
  ct.*
FROM `tmp_mod_npc_engineering_crafter_numbered` n
INNER JOIN `creature_template` ct ON ct.`entry` = n.`SourceEntry`;

UPDATE `tmp_mod_npc_engineering_crafter_templates`
SET
  `entry` = `NewEntry`,
  `name` = `NpcName`,
  `subname` = `NpcSubname`,
  `npcflag` = 1,
  `ScriptName` = 'npc_profession_crafter';

ALTER TABLE `tmp_mod_npc_engineering_crafter_templates`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NpcName`,
  DROP COLUMN `NpcSubname`;

INSERT INTO `creature_template`
SELECT * FROM `tmp_mod_npc_engineering_crafter_templates`;

INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT `NewEntry`, 0, `DisplayId`, 1, 1, NULL
FROM `tmp_mod_npc_engineering_crafter_numbered`;

CREATE TEMPORARY TABLE `tmp_mod_npc_engineering_crafter_creatures` AS
SELECT
  n.`NewEntry`,
  n.`NewGuid`,
  n.`OffsetX`,
  n.`OffsetY`,
  n.`ProfileKey`,
  c.*
FROM `tmp_mod_npc_engineering_crafter_numbered` n
INNER JOIN `creature` c ON c.`guid` = n.`SourceGuid`;

UPDATE `tmp_mod_npc_engineering_crafter_creatures`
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

ALTER TABLE `tmp_mod_npc_engineering_crafter_creatures`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NewGuid`,
  DROP COLUMN `OffsetX`,
  DROP COLUMN `OffsetY`,
  DROP COLUMN `ProfileKey`;

INSERT INTO `creature`
SELECT * FROM `tmp_mod_npc_engineering_crafter_creatures`;

INSERT INTO `mod_npc_crafters` (`CreatureEntry`, `ProfileKey`, `Enabled`, `Comment`)
SELECT `NewEntry`, `ProfileKey`, 1, CONCAT('Generated engineering crafter from source guid ', `SourceGuid`)
FROM `tmp_mod_npc_engineering_crafter_numbered`
ON DUPLICATE KEY UPDATE
  `ProfileKey` = VALUES(`ProfileKey`),
  `Enabled` = VALUES(`Enabled`),
  `Comment` = VALUES(`Comment`);
