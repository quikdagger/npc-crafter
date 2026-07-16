USE `acore_world`;

SET @ENTRY := 900100;
SET @GUID := 900100;
SET @SOURCE_ENTRY := 514; -- Smith Argus, Goldshire blacksmith trainer
SET @SOURCE_GUID := 80336;

CREATE TABLE IF NOT EXISTS `mod_npc_crafters` (
  `CreatureEntry` int unsigned NOT NULL,
  `TrainerId` int unsigned NOT NULL,
  `MaxReqSkillRank` smallint unsigned NOT NULL DEFAULT 75,
  `CostMultiplier` float NOT NULL DEFAULT 2,
  `Enabled` tinyint unsigned NOT NULL DEFAULT 1,
  `Comment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`CreatureEntry`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DELETE FROM `creature` WHERE `guid` = @GUID;
DELETE FROM `creature_template` WHERE `entry` = @ENTRY;
DELETE FROM `mod_npc_crafters` WHERE `CreatureEntry` = @ENTRY;

CREATE TEMPORARY TABLE `tmp_mod_npc_crafters_template` LIKE `creature_template`;
INSERT INTO `tmp_mod_npc_crafters_template`
SELECT * FROM `creature_template` WHERE `entry` = @SOURCE_ENTRY;

UPDATE `tmp_mod_npc_crafters_template`
SET
  `entry` = @ENTRY,
  `name` = 'Alden Forgehand',
  `subname` = 'Apprentice Blacksmith Crafter',
  `npcflag` = 1,
  `ScriptName` = 'npc_profession_crafter';

INSERT INTO `creature_template`
SELECT * FROM `tmp_mod_npc_crafters_template`;
DROP TEMPORARY TABLE `tmp_mod_npc_crafters_template`;

CREATE TEMPORARY TABLE `tmp_mod_npc_crafters_creature` LIKE `creature`;
INSERT INTO `tmp_mod_npc_crafters_creature`
SELECT * FROM `creature` WHERE `guid` = @SOURCE_GUID;

UPDATE `tmp_mod_npc_crafters_creature`
SET
  `guid` = @GUID,
  `id1` = @ENTRY,
  `position_x` = `position_x` + 1.5,
  `position_y` = `position_y` + 1.0,
  `orientation` = 2.40855,
  `ScriptName` = '',
  `Comment` = 'mod-npc-crafters: Goldshire apprentice blacksmith';

INSERT INTO `creature`
SELECT * FROM `tmp_mod_npc_crafters_creature`;
DROP TEMPORARY TABLE `tmp_mod_npc_crafters_creature`;

INSERT INTO `mod_npc_crafters` (`CreatureEntry`, `TrainerId`, `MaxReqSkillRank`, `CostMultiplier`, `Enabled`, `Comment`)
VALUES (@ENTRY, 616, 75, 2, 1, 'Goldshire apprentice blacksmith from Smith Argus trainer list')
ON DUPLICATE KEY UPDATE
  `TrainerId` = VALUES(`TrainerId`),
  `MaxReqSkillRank` = VALUES(`MaxReqSkillRank`),
  `CostMultiplier` = VALUES(`CostMultiplier`),
  `Enabled` = VALUES(`Enabled`),
  `Comment` = VALUES(`Comment`);
