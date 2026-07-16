USE `acore_world`;

DELETE FROM `mod_npc_crafter_profile_abilities` WHERE `ProfileKey` LIKE 'cook\_%';
DELETE FROM `mod_npc_crafter_profiles` WHERE `ProfileKey` LIKE 'cook\_%';

INSERT INTO `mod_npc_crafter_profiles`
(`ProfileKey`, `SkillLine`, `RecipeItemSubclass`, `TrainerId`, `MaxReqSkillRank`, `CostMultiplier`, `AllowCarriedPlans`, `IncludeRecipesWithoutAbility`, `Enabled`, `Comment`)
VALUES
('cook_general_75', 185, 5, 77, 75, 2, 1, 1, 1, 'Cooking general apprentice crafts'),
('cook_general_150', 185, 5, 77, 150, 2, 1, 1, 1, 'Cooking general journeyman crafts'),
('cook_general_225', 185, 5, 77, 225, 2, 1, 1, 1, 'Cooking general expert crafts'),
('cook_general_300', 185, 5, 77, 300, 2, 1, 1, 1, 'Cooking general artisan crafts'),
('cook_general_375', 185, 5, 76, 375, 2, 1, 1, 1, 'Cooking general master crafts'),
('cook_general_450', 185, 5, 75, 450, 2, 1, 1, 1, 'Cooking general grand master crafts'),
('cook_butcher_225', 185, 5, 93, 225, 2, 1, 1, 1, 'Classic butcher cooking crafts'),
('cook_barmaid_375', 185, 5, 117, 375, 2, 1, 1, 1, 'Shattrath specialty cooking crafts')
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
  SELECT 2550 AS `Ability`
  UNION SELECT 3102
  UNION SELECT 3413
  UNION SELECT 18260
  UNION SELECT 33359
  UNION SELECT 51296
) a
WHERE p.`ProfileKey` LIKE 'cook\_%'
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);
