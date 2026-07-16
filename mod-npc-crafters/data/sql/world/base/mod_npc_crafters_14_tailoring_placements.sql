USE `acore_world`;

CREATE TEMPORARY TABLE `tmp_mod_npc_tailoring_crafter_sources` (
  `SourceGuid` int unsigned NOT NULL,
  `SourceEntry` mediumint unsigned NOT NULL,
  `ProfileKey` varchar(64) NOT NULL,
  `NpcName` varchar(100) NOT NULL,
  `NpcSubname` varchar(100) NOT NULL,
  `DisplayId` int unsigned NOT NULL,
  `OffsetX` float NOT NULL,
  `OffsetY` float NOT NULL
);

INSERT INTO `tmp_mod_npc_tailoring_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN cdt.`TrainerId` = 636 THEN 'tailor_general_75'
    WHEN cdt.`TrainerId` = 637 THEN 'tailor_general_150'
    WHEN cdt.`TrainerId` = 638 THEN 'tailor_general_225'
    WHEN cdt.`TrainerId` = 74 THEN 'tailor_general_300'
    WHEN cdt.`TrainerId` = 73 THEN 'tailor_general_375'
    ELSE 'tailor_general_450'
  END,
  CASE
    WHEN cdt.`TrainerId` = 636 THEN 'Apprentice Threadhand'
    WHEN cdt.`TrainerId` = 637 THEN 'Journeyman Threadhand'
    WHEN cdt.`TrainerId` = 638 THEN 'Expert Threadhand'
    WHEN cdt.`TrainerId` = 74 THEN 'Artisan Threadhand'
    WHEN cdt.`TrainerId` = 73 THEN 'Master Threadhand'
    ELSE 'Grandmaster Threadhand'
  END,
  CASE
    WHEN cdt.`TrainerId` = 636 THEN 'Apprentice Tailoring Crafter'
    WHEN cdt.`TrainerId` = 637 THEN 'Journeyman Tailoring Crafter'
    WHEN cdt.`TrainerId` = 638 THEN 'Expert Tailoring Crafter'
    WHEN cdt.`TrainerId` = 74 THEN 'Artisan Tailoring Crafter'
    WHEN cdt.`TrainerId` = 73 THEN 'Master Tailoring Crafter'
    ELSE 'Grand Master Tailoring Crafter'
  END,
  CASE
    WHEN cdt.`TrainerId` = 636 THEN 1330
    WHEN cdt.`TrainerId` = 637 THEN 1331
    WHEN cdt.`TrainerId` = 638 THEN 1332
    WHEN cdt.`TrainerId` = 74 THEN 1333
    WHEN cdt.`TrainerId` = 73 THEN 1334
    ELSE 1335
  END,
  1.5,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` IN (636, 637, 638, 74, 73, 72);

INSERT INTO `tmp_mod_npc_tailoring_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  'tailor_shadoweave_300',
  'Shadoweave Threadhand',
  'Shadoweave Crafter',
  1338,
  1.8,
  1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 108;

INSERT INTO `tmp_mod_npc_tailoring_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE WHEN cdt.`TrainerId` = 72 THEN 'tailor_spellfire_450' ELSE 'tailor_spellfire_375' END,
  'Spellfire Threadhand',
  CASE WHEN cdt.`TrainerId` = 72 THEN 'Grand Master Spellfire Crafter' ELSE 'Master Spellfire Crafter' END,
  1336,
  1.8,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` IN (73, 72);

INSERT INTO `tmp_mod_npc_tailoring_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE WHEN cdt.`TrainerId` = 72 THEN 'tailor_mooncloth_450' ELSE 'tailor_mooncloth_375' END,
  'Mooncloth Threadhand',
  CASE WHEN cdt.`TrainerId` = 72 THEN 'Grand Master Mooncloth Crafter' ELSE 'Master Mooncloth Crafter' END,
  1337,
  -1.8,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` IN (73, 72);

INSERT INTO `tmp_mod_npc_tailoring_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE WHEN cdt.`TrainerId` = 72 THEN 'tailor_shadoweave_450' ELSE 'tailor_shadoweave_375' END,
  'Shadoweave Threadhand',
  CASE WHEN cdt.`TrainerId` = 72 THEN 'Grand Master Shadoweave Crafter' ELSE 'Master Shadoweave Crafter' END,
  1338,
  -1.8,
  1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` IN (73, 72);

CREATE TEMPORARY TABLE `tmp_mod_npc_tailoring_crafter_numbered` AS
SELECT
  s.*,
  904000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`, s.`ProfileKey`) AS `NewEntry`,
  9004000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`, s.`ProfileKey`) AS `NewGuid`
FROM `tmp_mod_npc_tailoring_crafter_sources` s;

CREATE TEMPORARY TABLE `tmp_mod_npc_tailoring_crafter_old_entries` AS
SELECT `entry` AS `Entry`
FROM `creature_template`
WHERE `ScriptName` = 'npc_profession_crafter'
  AND `entry` BETWEEN 904000 AND 904999;

INSERT INTO `tmp_mod_npc_tailoring_crafter_old_entries` (`Entry`)
SELECT `NewEntry`
FROM `tmp_mod_npc_tailoring_crafter_numbered`;

DELETE FROM `creature`
WHERE `id1` IN (SELECT `Entry` FROM `tmp_mod_npc_tailoring_crafter_old_entries`)
   OR `guid` IN (SELECT `NewGuid` FROM `tmp_mod_npc_tailoring_crafter_numbered`);

DELETE FROM `creature_template_model`
WHERE `CreatureID` IN (SELECT `Entry` FROM `tmp_mod_npc_tailoring_crafter_old_entries`);

DELETE FROM `mod_npc_crafters`
WHERE `CreatureEntry` IN (SELECT `Entry` FROM `tmp_mod_npc_tailoring_crafter_old_entries`);

DELETE FROM `creature_template`
WHERE `entry` IN (SELECT `Entry` FROM `tmp_mod_npc_tailoring_crafter_old_entries`);

CREATE TEMPORARY TABLE `tmp_mod_npc_tailoring_crafter_templates` AS
SELECT
  n.`NewEntry`,
  n.`NpcName`,
  n.`NpcSubname`,
  ct.*
FROM `tmp_mod_npc_tailoring_crafter_numbered` n
INNER JOIN `creature_template` ct ON ct.`entry` = n.`SourceEntry`;

UPDATE `tmp_mod_npc_tailoring_crafter_templates`
SET
  `entry` = `NewEntry`,
  `name` = `NpcName`,
  `subname` = `NpcSubname`,
  `npcflag` = 1,
  `ScriptName` = 'npc_profession_crafter';

ALTER TABLE `tmp_mod_npc_tailoring_crafter_templates`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NpcName`,
  DROP COLUMN `NpcSubname`;

INSERT INTO `creature_template`
SELECT * FROM `tmp_mod_npc_tailoring_crafter_templates`;

INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT `NewEntry`, 0, `DisplayId`, 1, 1, NULL
FROM `tmp_mod_npc_tailoring_crafter_numbered`;

CREATE TEMPORARY TABLE `tmp_mod_npc_tailoring_crafter_creatures` AS
SELECT
  n.`NewEntry`,
  n.`NewGuid`,
  n.`OffsetX`,
  n.`OffsetY`,
  n.`ProfileKey`,
  c.*
FROM `tmp_mod_npc_tailoring_crafter_numbered` n
INNER JOIN `creature` c ON c.`guid` = n.`SourceGuid`;

UPDATE `tmp_mod_npc_tailoring_crafter_creatures`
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

ALTER TABLE `tmp_mod_npc_tailoring_crafter_creatures`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NewGuid`,
  DROP COLUMN `OffsetX`,
  DROP COLUMN `OffsetY`,
  DROP COLUMN `ProfileKey`;

INSERT INTO `creature`
SELECT * FROM `tmp_mod_npc_tailoring_crafter_creatures`;

INSERT INTO `mod_npc_crafters` (`CreatureEntry`, `ProfileKey`, `Enabled`, `Comment`)
SELECT `NewEntry`, `ProfileKey`, 1, CONCAT('Generated tailoring crafter from source guid ', `SourceGuid`)
FROM `tmp_mod_npc_tailoring_crafter_numbered`
ON DUPLICATE KEY UPDATE
  `ProfileKey` = VALUES(`ProfileKey`),
  `Enabled` = VALUES(`Enabled`),
  `Comment` = VALUES(`Comment`);
