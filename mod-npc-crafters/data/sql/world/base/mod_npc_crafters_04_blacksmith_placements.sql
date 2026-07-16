USE `acore_world`;

CREATE TEMPORARY TABLE `tmp_mod_npc_crafter_sources` (
  `SourceGuid` int unsigned NOT NULL,
  `SourceEntry` mediumint unsigned NOT NULL,
  `ProfileKey` varchar(64) NOT NULL,
  `Slot` tinyint unsigned NOT NULL,
  `NpcName` varchar(100) NOT NULL,
  `NpcSubname` varchar(100) NOT NULL,
  `DisplayId` int unsigned NOT NULL,
  `OffsetX` float NOT NULL,
  `OffsetY` float NOT NULL
);

INSERT INTO `tmp_mod_npc_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `Slot`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE cdt.`TrainerId`
    WHEN 616 THEN 'bs_general_75'
    WHEN 617 THEN 'bs_general_150'
    WHEN 618 THEN 'bs_general_225'
    WHEN 60 THEN 'bs_general_300'
    WHEN 58 THEN 'bs_general_375'
    WHEN 59 THEN 'bs_general_450'
  END,
  1,
  CASE
    WHEN c.`guid` = 80336 THEN 'Alden Forgehand'
    WHEN cdt.`TrainerId` = 616 THEN 'Apprentice Forgehand'
    WHEN cdt.`TrainerId` = 617 THEN 'Journeyman Forgehand'
    WHEN cdt.`TrainerId` = 618 THEN 'Expert Forgehand'
    WHEN cdt.`TrainerId` = 60 THEN 'Artisan Forgehand'
    WHEN cdt.`TrainerId` = 58 THEN 'Master Forgehand'
    ELSE 'Grandmaster Forgehand'
  END,
  CASE
    WHEN cdt.`TrainerId` = 616 THEN 'Apprentice Blacksmith Crafter'
    WHEN cdt.`TrainerId` = 617 THEN 'Journeyman Blacksmith Crafter'
    WHEN cdt.`TrainerId` = 618 THEN 'Expert Blacksmith Crafter'
    WHEN cdt.`TrainerId` = 60 THEN 'Artisan Blacksmith Crafter'
    WHEN cdt.`TrainerId` = 58 THEN 'Master Blacksmith Crafter'
    ELSE 'Grand Master Blacksmith Crafter'
  END,
  1298,
  1.5,
  1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` IN (616, 617, 618, 60, 58, 59);

INSERT INTO `tmp_mod_npc_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `Slot`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN cdt.`TrainerId` = 104 THEN 'bs_armorsmith_450'
    WHEN c.`map` = 530 THEN 'bs_armorsmith_375'
    ELSE 'bs_armorsmith_300'
  END,
  2,
  'Armor Forgehand',
  CASE
    WHEN cdt.`TrainerId` = 104 THEN 'Grand Master Armorsmith Crafter'
    WHEN c.`map` = 530 THEN 'Master Armorsmith Crafter'
    ELSE 'Armorsmith Crafter'
  END,
  1310,
  1.8,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` IN (104, 124);

INSERT INTO `tmp_mod_npc_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `Slot`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN c.`map` = 571 THEN 'bs_weaponsmith_450'
    WHEN c.`map` = 530 THEN 'bs_weaponsmith_375'
    ELSE 'bs_weaponsmith_300'
  END,
  2,
  'Weapon Forgehand',
  CASE
    WHEN c.`map` = 571 THEN 'Grand Master Weaponsmith Crafter'
    WHEN c.`map` = 530 THEN 'Master Weaponsmith Crafter'
    ELSE 'Weaponsmith Crafter'
  END,
  1311,
  1.8,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 123;

INSERT INTO `tmp_mod_npc_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `Slot`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN c.`map` = 571 THEN 'bs_axesmith_450'
    WHEN c.`map` = 530 THEN 'bs_axesmith_375'
    ELSE 'bs_axesmith_300'
  END,
  3,
  'Axe Forgehand',
  'Axesmith Crafter',
  1313,
  -1.8,
  -1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 123;

INSERT INTO `tmp_mod_npc_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `Slot`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN c.`map` = 571 THEN 'bs_hammersmith_450'
    WHEN c.`map` = 530 THEN 'bs_hammersmith_375'
    ELSE 'bs_hammersmith_300'
  END,
  4,
  'Hammer Forgehand',
  'Hammersmith Crafter',
  1314,
  1.8,
  1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 123;

INSERT INTO `tmp_mod_npc_crafter_sources`
(`SourceGuid`, `SourceEntry`, `ProfileKey`, `Slot`, `NpcName`, `NpcSubname`, `DisplayId`, `OffsetX`, `OffsetY`)
SELECT
  c.`guid`,
  c.`id1`,
  CASE
    WHEN c.`map` = 571 THEN 'bs_swordsmith_450'
    WHEN c.`map` = 530 THEN 'bs_swordsmith_375'
    ELSE 'bs_swordsmith_300'
  END,
  5,
  'Sword Forgehand',
  'Swordsmith Crafter',
  1315,
  -1.8,
  1.0
FROM `creature` c
INNER JOIN `creature_default_trainer` cdt ON cdt.`CreatureId` = c.`id1`
WHERE cdt.`TrainerId` = 123;

CREATE TEMPORARY TABLE `tmp_mod_npc_crafter_numbered` AS
SELECT
  s.*,
  CASE
    WHEN s.`SourceGuid` = 80336 AND s.`Slot` = 1 THEN 900100
    ELSE 901000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`, s.`Slot`)
  END AS `NewEntry`,
  CASE
    WHEN s.`SourceGuid` = 80336 AND s.`Slot` = 1 THEN 900100
    ELSE 9001000 + ROW_NUMBER() OVER (ORDER BY s.`SourceGuid`, s.`Slot`)
  END AS `NewGuid`
FROM `tmp_mod_npc_crafter_sources` s;

CREATE TEMPORARY TABLE `tmp_mod_npc_crafter_old_entries` AS
SELECT `entry` AS `Entry`
FROM `creature_template`
WHERE `ScriptName` = 'npc_profession_crafter'
  AND `entry` BETWEEN 900100 AND 902000;

INSERT INTO `tmp_mod_npc_crafter_old_entries` (`Entry`)
SELECT `NewEntry`
FROM `tmp_mod_npc_crafter_numbered`;

DELETE FROM `creature`
WHERE `id1` IN (SELECT `Entry` FROM `tmp_mod_npc_crafter_old_entries`)
   OR `guid` IN (SELECT `NewGuid` FROM `tmp_mod_npc_crafter_numbered`);

DELETE FROM `creature_template_model`
WHERE `CreatureID` IN (SELECT `Entry` FROM `tmp_mod_npc_crafter_old_entries`);

DELETE FROM `mod_npc_crafters`
WHERE `CreatureEntry` IN (SELECT `Entry` FROM `tmp_mod_npc_crafter_old_entries`);

DELETE FROM `creature_template`
WHERE `entry` IN (SELECT `Entry` FROM `tmp_mod_npc_crafter_old_entries`);

CREATE TEMPORARY TABLE `tmp_mod_npc_crafter_templates` AS
SELECT
  n.`NewEntry`,
  n.`NpcName`,
  n.`NpcSubname`,
  ct.*
FROM `tmp_mod_npc_crafter_numbered` n
INNER JOIN `creature_template` ct ON ct.`entry` = n.`SourceEntry`;

UPDATE `tmp_mod_npc_crafter_templates`
SET
  `entry` = `NewEntry`,
  `name` = `NpcName`,
  `subname` = `NpcSubname`,
  `npcflag` = 1,
  `ScriptName` = 'npc_profession_crafter';

ALTER TABLE `tmp_mod_npc_crafter_templates`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NpcName`,
  DROP COLUMN `NpcSubname`;

INSERT INTO `creature_template`
SELECT * FROM `tmp_mod_npc_crafter_templates`;

INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT `NewEntry`, 0, `DisplayId`, 1, 1, NULL
FROM `tmp_mod_npc_crafter_numbered`;

CREATE TEMPORARY TABLE `tmp_mod_npc_crafter_creatures` AS
SELECT
  n.`NewEntry`,
  n.`NewGuid`,
  n.`OffsetX`,
  n.`OffsetY`,
  n.`ProfileKey`,
  c.*
FROM `tmp_mod_npc_crafter_numbered` n
INNER JOIN `creature` c ON c.`guid` = n.`SourceGuid`;

UPDATE `tmp_mod_npc_crafter_creatures`
SET
  `guid` = `NewGuid`,
  `id1` = `NewEntry`,
  `position_x` = `position_x` + `OffsetX`,
  `position_y` = `position_y` + `OffsetY`,
  `equipment_id` = 0,
  `ScriptName` = '',
  `Comment` = CONCAT('mod-npc-crafters: ', `ProfileKey`);

ALTER TABLE `tmp_mod_npc_crafter_creatures`
  DROP COLUMN `NewEntry`,
  DROP COLUMN `NewGuid`,
  DROP COLUMN `OffsetX`,
  DROP COLUMN `OffsetY`,
  DROP COLUMN `ProfileKey`;

INSERT INTO `creature`
SELECT * FROM `tmp_mod_npc_crafter_creatures`;

INSERT INTO `mod_npc_crafters` (`CreatureEntry`, `ProfileKey`, `Enabled`, `Comment`)
SELECT `NewEntry`, `ProfileKey`, 1, CONCAT('Generated blacksmith crafter from source guid ', `SourceGuid`)
FROM `tmp_mod_npc_crafter_numbered`
ON DUPLICATE KEY UPDATE
  `ProfileKey` = VALUES(`ProfileKey`),
  `Enabled` = VALUES(`Enabled`),
  `Comment` = VALUES(`Comment`);
