USE `acore_world`;

CREATE TABLE IF NOT EXISTS `mod_npc_crafter_profiles` (
  `ProfileKey` varchar(64) NOT NULL,
  `SkillLine` int unsigned NOT NULL,
  `RecipeItemSubclass` int unsigned NOT NULL DEFAULT 0,
  `TrainerId` int unsigned NOT NULL,
  `MaxReqSkillRank` smallint unsigned NOT NULL,
  `CostMultiplier` float NOT NULL DEFAULT 2,
  `AllowCarriedPlans` tinyint unsigned NOT NULL DEFAULT 1,
  `IncludeRecipesWithoutAbility` tinyint unsigned NOT NULL DEFAULT 1,
  `Enabled` tinyint unsigned NOT NULL DEFAULT 1,
  `Comment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`ProfileKey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mod_npc_crafter_profile_abilities` (
  `ProfileKey` varchar(64) NOT NULL,
  `Ability` int unsigned NOT NULL,
  PRIMARY KEY (`ProfileKey`, `Ability`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `mod_npc_crafters`;
CREATE TABLE `mod_npc_crafters` (
  `CreatureEntry` int unsigned NOT NULL,
  `ProfileKey` varchar(64) NOT NULL,
  `Enabled` tinyint unsigned NOT NULL DEFAULT 1,
  `Comment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`CreatureEntry`),
  KEY `idx_mod_npc_crafters_profile` (`ProfileKey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mod_npc_crafter_recipe_overrides` (
  `RecipeItem` int unsigned NOT NULL,
  `ProfileKey` varchar(64) NOT NULL DEFAULT '',
  `CraftSpellId` int unsigned NOT NULL DEFAULT 0,
  `Excluded` tinyint unsigned NOT NULL DEFAULT 0,
  `Comment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`RecipeItem`, `ProfileKey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DELETE FROM `mod_npc_crafter_profile_abilities` WHERE `ProfileKey` LIKE 'bs\_%';
DELETE FROM `mod_npc_crafter_profiles` WHERE `ProfileKey` LIKE 'bs\_%';

INSERT INTO `mod_npc_crafter_profiles`
(`ProfileKey`, `SkillLine`, `RecipeItemSubclass`, `TrainerId`, `MaxReqSkillRank`, `CostMultiplier`, `AllowCarriedPlans`, `IncludeRecipesWithoutAbility`, `Enabled`, `Comment`)
VALUES
('bs_general_75', 164, 4, 616, 75, 2, 1, 1, 1, 'Blacksmithing general apprentice crafts'),
('bs_general_150', 164, 4, 617, 150, 2, 1, 1, 1, 'Blacksmithing general journeyman crafts'),
('bs_general_225', 164, 4, 618, 225, 2, 1, 1, 1, 'Blacksmithing general expert crafts'),
('bs_general_300', 164, 4, 60, 300, 2, 1, 1, 1, 'Blacksmithing general artisan crafts'),
('bs_general_375', 164, 4, 58, 375, 2, 1, 1, 1, 'Blacksmithing general master crafts'),
('bs_general_450', 164, 4, 59, 450, 2, 1, 1, 1, 'Blacksmithing general grand master crafts'),
('bs_armorsmith_300', 164, 4, 124, 300, 2, 1, 1, 1, 'Armorsmith classic crafts'),
('bs_armorsmith_375', 164, 4, 124, 375, 2, 1, 1, 1, 'Armorsmith Outland crafts'),
('bs_armorsmith_450', 164, 4, 104, 450, 2, 1, 1, 1, 'Armorsmith Northrend crafts'),
('bs_weaponsmith_300', 164, 4, 123, 300, 2, 1, 1, 1, 'Weaponsmith classic crafts'),
('bs_weaponsmith_375', 164, 4, 123, 375, 2, 1, 1, 1, 'Weaponsmith Outland crafts'),
('bs_weaponsmith_450', 164, 4, 123, 450, 2, 1, 1, 1, 'Weaponsmith Northrend crafts'),
('bs_axesmith_300', 164, 4, 123, 300, 2, 1, 1, 1, 'Axesmith classic crafts'),
('bs_axesmith_375', 164, 4, 123, 375, 2, 1, 1, 1, 'Axesmith Outland crafts'),
('bs_axesmith_450', 164, 4, 123, 450, 2, 1, 1, 1, 'Axesmith Northrend crafts'),
('bs_hammersmith_300', 164, 4, 123, 300, 2, 1, 1, 1, 'Hammersmith classic crafts'),
('bs_hammersmith_375', 164, 4, 123, 375, 2, 1, 1, 1, 'Hammersmith Outland crafts'),
('bs_hammersmith_450', 164, 4, 123, 450, 2, 1, 1, 1, 'Hammersmith Northrend crafts'),
('bs_swordsmith_300', 164, 4, 123, 300, 2, 1, 1, 1, 'Swordsmith classic crafts'),
('bs_swordsmith_375', 164, 4, 123, 375, 2, 1, 1, 1, 'Swordsmith Outland crafts'),
('bs_swordsmith_450', 164, 4, 123, 450, 2, 1, 1, 1, 'Swordsmith Northrend crafts')
ON DUPLICATE KEY UPDATE
  `SkillLine` = VALUES(`SkillLine`),
  `RecipeItemSubclass` = VALUES(`RecipeItemSubclass`),
  `TrainerId` = VALUES(`TrainerId`),
  `MaxReqSkillRank` = VALUES(`MaxReqSkillRank`),
  `CostMultiplier` = VALUES(`CostMultiplier`),
  `AllowCarriedPlans` = VALUES(`AllowCarriedPlans`),
  `IncludeRecipesWithoutAbility` = VALUES(`IncludeRecipesWithoutAbility`),
  `Enabled` = VALUES(`Enabled`),
  `Comment` = VALUES(`Comment`);

INSERT INTO `mod_npc_crafter_profile_abilities` (`ProfileKey`, `Ability`)
VALUES
('bs_armorsmith_300', 9788),
('bs_armorsmith_375', 9788),
('bs_armorsmith_450', 9788),
('bs_weaponsmith_300', 9787),
('bs_weaponsmith_375', 9787),
('bs_weaponsmith_450', 9787),
('bs_axesmith_300', 9787),
('bs_axesmith_300', 17041),
('bs_axesmith_375', 9787),
('bs_axesmith_375', 17041),
('bs_axesmith_450', 9787),
('bs_axesmith_450', 17041),
('bs_hammersmith_300', 9787),
('bs_hammersmith_300', 17040),
('bs_hammersmith_375', 9787),
('bs_hammersmith_375', 17040),
('bs_hammersmith_450', 9787),
('bs_hammersmith_450', 17040),
('bs_swordsmith_300', 9787),
('bs_swordsmith_300', 17039),
('bs_swordsmith_375', 9787),
('bs_swordsmith_375', 17039),
('bs_swordsmith_450', 9787),
('bs_swordsmith_450', 17039)
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);
