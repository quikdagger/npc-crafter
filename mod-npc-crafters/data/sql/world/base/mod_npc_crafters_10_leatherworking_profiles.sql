USE `acore_world`;

DELETE FROM `mod_npc_crafter_profile_abilities` WHERE `ProfileKey` LIKE 'lw\_%';
DELETE FROM `mod_npc_crafter_profiles` WHERE `ProfileKey` LIKE 'lw\_%';

INSERT INTO `mod_npc_crafter_profiles`
(`ProfileKey`, `SkillLine`, `RecipeItemSubclass`, `TrainerId`, `MaxReqSkillRank`, `CostMultiplier`, `AllowCarriedPlans`, `IncludeRecipesWithoutAbility`, `Enabled`, `Comment`)
VALUES
('lw_general_75', 165, 0, 631, 75, 2, 1, 1, 1, 'Leatherworking general apprentice crafts'),
('lw_general_150', 165, 0, 632, 150, 2, 1, 1, 1, 'Leatherworking general journeyman crafts'),
('lw_general_225', 165, 0, 633, 225, 2, 1, 1, 1, 'Leatherworking general expert crafts'),
('lw_general_300', 165, 0, 61, 300, 2, 1, 1, 1, 'Leatherworking general artisan crafts'),
('lw_general_375', 165, 0, 62, 375, 2, 1, 1, 1, 'Leatherworking general master crafts'),
('lw_general_450', 165, 0, 63, 450, 2, 1, 1, 1, 'Leatherworking general grand master crafts'),
('lw_dragonscale_300', 165, 0, 105, 300, 2, 1, 1, 1, 'Dragonscale Leatherworking classic crafts'),
('lw_dragonscale_375', 165, 0, 105, 375, 2, 1, 1, 1, 'Dragonscale Leatherworking Outland crafts'),
('lw_dragonscale_450', 165, 0, 105, 450, 2, 1, 1, 1, 'Dragonscale Leatherworking Northrend crafts'),
('lw_tribal_300', 165, 0, 106, 300, 2, 1, 1, 1, 'Tribal Leatherworking classic crafts'),
('lw_tribal_375', 165, 0, 106, 375, 2, 1, 1, 1, 'Tribal Leatherworking Outland crafts'),
('lw_tribal_450', 165, 0, 106, 450, 2, 1, 1, 1, 'Tribal Leatherworking Northrend crafts'),
('lw_elemental_300', 165, 0, 107, 300, 2, 1, 1, 1, 'Elemental Leatherworking classic crafts'),
('lw_elemental_375', 165, 0, 107, 375, 2, 1, 1, 1, 'Elemental Leatherworking Outland crafts'),
('lw_elemental_450', 165, 0, 107, 450, 2, 1, 1, 1, 'Elemental Leatherworking Northrend crafts')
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
SELECT p.`ProfileKey`, a.`Ability`
FROM `mod_npc_crafter_profiles` p
CROSS JOIN (
  SELECT 2108 AS `Ability`
  UNION SELECT 3104
  UNION SELECT 3811
  UNION SELECT 10662
  UNION SELECT 32549
  UNION SELECT 51302
) a
WHERE p.`ProfileKey` LIKE 'lw\_%'
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);

INSERT INTO `mod_npc_crafter_profile_abilities` (`ProfileKey`, `Ability`)
VALUES
('lw_dragonscale_300', 10656),
('lw_dragonscale_375', 10656),
('lw_dragonscale_450', 10656),
('lw_tribal_300', 10660),
('lw_tribal_375', 10660),
('lw_tribal_450', 10660),
('lw_elemental_300', 10658),
('lw_elemental_375', 10658),
('lw_elemental_450', 10658)
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);
