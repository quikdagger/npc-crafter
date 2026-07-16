USE `acore_world`;

DELETE FROM `mod_npc_crafter_profile_abilities` WHERE `ProfileKey` LIKE 'jc\_%';
DELETE FROM `mod_npc_crafter_profiles` WHERE `ProfileKey` LIKE 'jc\_%';

INSERT INTO `mod_npc_crafter_profiles`
(`ProfileKey`, `SkillLine`, `RecipeItemSubclass`, `TrainerId`, `MaxReqSkillRank`, `CostMultiplier`, `AllowCarriedPlans`, `IncludeRecipesWithoutAbility`, `Enabled`, `Comment`)
VALUES
('jc_general_75', 755, 10, 113, 75, 2, 1, 1, 1, 'Jewelcrafting general apprentice crafts'),
('jc_general_150', 755, 10, 113, 150, 2, 1, 1, 1, 'Jewelcrafting general journeyman crafts'),
('jc_general_225', 755, 10, 113, 225, 2, 1, 1, 1, 'Jewelcrafting general expert crafts'),
('jc_general_300', 755, 10, 113, 300, 2, 1, 1, 1, 'Jewelcrafting general artisan crafts'),
('jc_general_375', 755, 10, 112, 375, 2, 1, 1, 1, 'Jewelcrafting general master crafts'),
('jc_general_450', 755, 10, 111, 450, 2, 1, 1, 1, 'Jewelcrafting general grand master crafts')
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
  SELECT 25229 AS `Ability`
  UNION SELECT 25230
  UNION SELECT 28894
  UNION SELECT 28895
  UNION SELECT 28897
) a
WHERE p.`ProfileKey` LIKE 'jc\_%'
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);
