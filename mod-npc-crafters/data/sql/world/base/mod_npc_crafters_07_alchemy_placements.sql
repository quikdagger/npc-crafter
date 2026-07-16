USE `acore_world`;

CREATE TEMPORARY TABLE `tmp_mod_npc_alchemy_crafter_sources` (
  `SourceGuid` int unsigned NOT NULL,
  `SourceEntry` mediumint unsigned NOT NULL,
  `ProfileKey` varchar(64) NOT NULL,
  `NpcName` varchar(100) NOT NULL,
  `NpcSubname` varchar(100) NOT NULL,
  `DisplayId` int unsigned NOT NULL,
  `OffsetX` float NOT NULL,
  `OffsetY` float NOT NULL
);

INSERT INTO `tmp_mod_npc_alchemy_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN cdt.`TrainerId` IN (68, 611) THEN 'alch_general_75'
    WHEN cdt.`TrainerId` = 612 THEN 'alch_general_150'
    WHEN cdt.`TrainerId` = 613 THEN 'alch_general_225'
    WHEN cdt.`TrainerId` = 67 THEN 'alch_general_300'
    WHEN cdt.`TrainerId` = 66 THEN 'alch_general_375'
    ELSE 'alch_general_450'
  END,
  CASE
    WHEN cdt.`TrainerId` IN (68, 611) THEN 'Apprentice Mixhand'
    WHEN cdt.`TrainerId` = 612 THEN 'Journeyman Mixhand'
    WHEN cdt.`TrainerId` = 613 THEN 'Expert Mixhand'
    WHEN cdt.`TrainerId` = 67 THEN 'Artisan Mixhand'
    WHEN cdt.`TrainerId` = 66 THEN 'Master Mixhand'
    ELSE 'Grandmaster Mixhand'
  END,
  CASE
    WHEN cdt.`TrainerId` IN (68, 611) THEN 'Apprentice Alchemy Crafter'
    WHEN cdt.`TrainerId` = 612 THEN 'Journeyman Alchemy Crafter'
    WHEN cdt.`TrainerId` = 613 THEN 'Expert Alchemy Crafter'
    WHEN cdt.`TrainerId` = 67 THEN 'Artisan Alchemy Crafter'
    WHEN cdt.`TrainerId` = 66 THEN 'Master Alchemy Crafter'
    ELSE 'Grand Master Alchemy Crafter'
  END,
  CASE
    WHEN cdt.`TrainerId` IN (68, 611) THEN 1302
    WHEN cdt.`TrainerId` = 612 THEN 1303
    WHEN cdt.`TrainerId` = 613 THEN 1304
    WHEN cdt.`TrainerId` = 67 THEN 1305
    WHEN cdt.`TrainerId` = 66 THEN 1306
    ELSE 1307
  END,
  1.5,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` IN (68, 611, 612, 613, 67, 66, 122);

CREATE TEMPORARY TABLE `tmp_mod_npc_alchemy_crafter_numbered` AS
SELECT
  s.*,
  902000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`) AS `NewEntry`,
  9002000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`) AS `NewGuid`
FROM `tmp_mod_npc_alchemy_crafter_sources` s;

CREATE TEMPORARY TABLE `tmp_mod_npc_alchemy_crafter_old_entries` AS
SELECT `entry` AS `Entry`
FROM `creature_template`
WHERE `ScriptName` = 'npc_profession_crafter'
  AND `entry` BETWEEN 902000 AND 902999;

INSERT INTO `tmp_mod_npc_alchemy_crafter_old_entries` (`Entry`)
SELECT `NewEntry`
FROM `tmp_mod_npc_alchemy_crafter_numbered`;

DELETE FROM `creature`
WHERE `id1` IN (SELECT `Entry` FROM `tmp_mod_npc_alchemy_crafter_old_entries`)
   OR `guid` IN (SELECT `NewGuid` FROM `tmp_mod_npc_alchemy_crafter_numbered`);

DELETE FROM `creature_template_model`
WHERE `CreatureID` IN (SELECT `Entry` FROM `tmp_mod_npc_alchemy_crafter_old_entries`);

DELETE FROM `mod_npc_crafters`
WHERE `CreatureEntry` IN (SELECT `Entry` FROM `tmp_mod_npc_alchemy_crafter_old_entries`);

DELETE FROM `creature_template`
WHERE `entry` IN (SELECT `Entry` FROM `tmp_mod_npc_alchemy_crafter_old_entries`);

CREATE TEMPORARY TABLE `tmp_mod_npc_alchemy_crafter_templates` AS
SELECT
  n.`NewEntry`,
  n.`NpcName`,
  n.`NpcSubname`,
  ct.*
FROM `tmp_mod_npc_alchemy_crafter_numbered` n
INNER JOIN `creature_template` ct ON ct.`entry` = n.`SourceEntry`;

UPDATE `tmp_mod_npc_alchemy_crafter_templates`
SET
  `entry` = `NewEntry`,
  `name` = `NpcName`,
  `subname` = `NpcSubname`,
  `npcflag` = 1,
  `ScriptName` = 'npc_profession_crafter';

ALTER TABLE `tmp_mod_npc_alchemy_crafter_templates`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NpcName`,
  DROP COLUMN `NpcSubname`;

INSERT INTO `creature_template`
SELECT * FROM `tmp_mod_npc_alchemy_crafter_templates`;

INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT `NewEntry`, 0, `DisplayId`, 1, 1, NULL
FROM `tmp_mod_npc_alchemy_crafter_numbered`;

CREATE TEMPORARY TABLE `tmp_mod_npc_alchemy_crafter_creatures` AS
SELECT
  n.`NewEntry`,
  n.`NewGuid`,
  n.`OffsetX`,
  n.`OffsetY`,
  n.`ProfileKey`,
  c.*
FROM `tmp_mod_npc_alchemy_crafter_numbered` n
INNER JOIN `creature` c ON c.`guid` = n.`SourceGuid`;

UPDATE `tmp_mod_npc_alchemy_crafter_creatures`
SET
  `guid` = `NewGuid`,
  `id1` = `NewEntry`,
  `position_x` = `position_x` + `OffsetX`,
  `position_y` = `position_y` + `OffsetY`,
  `equipment_id` = 0,
  `ScriptName` = '',
  `Comment` = CONCAT('mod-npc-crafters: ', `ProfileKey`);

ALTER TABLE `tmp_mod_npc_alchemy_crafter_creatures`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NewGuid`,
  DROP COLUMN `OffsetX`,
  DROP COLUMN `OffsetY`,
  DROP COLUMN `ProfileKey`;

INSERT INTO `creature`
SELECT * FROM `tmp_mod_npc_alchemy_crafter_creatures`;

INSERT INTO `mod_npc_crafters` (`CreatureEntry`, `ProfileKey`, `Enabled`, `Comment`)
SELECT `NewEntry`, `ProfileKey`, 1, CONCAT('Generated alchemy crafter from source guid ', `SourceGuid`)
FROM `tmp_mod_npc_alchemy_crafter_numbered`
ON DUPLICATE KEY UPDATE
  `ProfileKey` = VALUES(`ProfileKey`),
  `Enabled` = VALUES(`Enabled`),
  `Comment` = VALUES(`Comment`);
