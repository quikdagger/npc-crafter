USE `acore_world`;

DELETE FROM `mod_npc_crafter_profile_abilities` WHERE `ProfileKey` LIKE 'ench\_%';
DELETE FROM `mod_npc_crafter_profiles` WHERE `ProfileKey` LIKE 'ench\_%';

INSERT INTO `mod_npc_crafter_profiles`
(`ProfileKey`, `SkillLine`, `RecipeItemSubclass`, `TrainerId`, `MaxReqSkillRank`, `CostMultiplier`, `AllowCarriedPlans`, `IncludeRecipesWithoutAbility`, `Enabled`, `Comment`)
VALUES
('ench_general_75', 333, 8, 621, 75, 2, 1, 1, 1, 'Enchanting general apprentice scroll crafts'),
('ench_general_150', 333, 8, 622, 150, 2, 1, 1, 1, 'Enchanting general journeyman scroll crafts'),
('ench_general_225', 333, 8, 623, 225, 2, 1, 1, 1, 'Enchanting general expert scroll crafts'),
('ench_general_300', 333, 8, 96, 300, 2, 1, 1, 1, 'Enchanting general artisan scroll crafts'),
('ench_general_375', 333, 8, 95, 375, 2, 1, 1, 1, 'Enchanting general master scroll crafts'),
('ench_general_450', 333, 8, 94, 450, 2, 1, 1, 1, 'Enchanting general grand master scroll crafts')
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
  SELECT 7411 AS `Ability`
  UNION SELECT 7412
  UNION SELECT 7413
  UNION SELECT 13920
  UNION SELECT 28029
) a
WHERE p.`ProfileKey` LIKE 'ench\_%'
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);
