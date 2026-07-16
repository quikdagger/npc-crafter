USE `acore_world`;

DELETE FROM `mod_npc_crafter_profile_abilities` WHERE `ProfileKey` LIKE 'alch\_%';
DELETE FROM `mod_npc_crafter_profiles` WHERE `ProfileKey` LIKE 'alch\_%';

INSERT INTO `mod_npc_crafter_profiles`
(`ProfileKey`, `SkillLine`, `RecipeItemSubclass`, `TrainerId`, `MaxReqSkillRank`, `CostMultiplier`, `AllowCarriedPlans`, `IncludeRecipesWithoutAbility`, `Enabled`, `Comment`)
VALUES
('alch_general_75', 171, 6, 611, 75, 2, 1, 1, 1, 'Alchemy general apprentice crafts'),
('alch_general_150', 171, 6, 612, 150, 2, 1, 1, 1, 'Alchemy general journeyman crafts'),
('alch_general_225', 171, 6, 613, 225, 2, 1, 1, 1, 'Alchemy general expert crafts'),
('alch_general_300', 171, 6, 67, 300, 2, 1, 1, 1, 'Alchemy general artisan crafts'),
('alch_general_375', 171, 6, 66, 375, 2, 1, 1, 1, 'Alchemy general master crafts'),
('alch_general_450', 171, 6, 122, 450, 2, 1, 1, 1, 'Alchemy general grand master crafts')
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
  SELECT 2259 AS `Ability`
  UNION SELECT 3101
  UNION SELECT 3464
  UNION SELECT 11611
  UNION SELECT 28596
  UNION SELECT 51304
) a
WHERE p.`ProfileKey` LIKE 'alch\_%'
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);
