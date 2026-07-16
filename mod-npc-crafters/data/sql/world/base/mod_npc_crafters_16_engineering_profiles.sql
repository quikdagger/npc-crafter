USE `acore_world`;

DELETE FROM `mod_npc_crafter_profile_abilities` WHERE `ProfileKey` LIKE 'eng\_%';
DELETE FROM `mod_npc_crafter_profiles` WHERE `ProfileKey` LIKE 'eng\_%';

INSERT INTO `mod_npc_crafter_profiles`
(`ProfileKey`, `SkillLine`, `RecipeItemSubclass`, `TrainerId`, `MaxReqSkillRank`, `CostMultiplier`, `AllowCarriedPlans`, `IncludeRecipesWithoutAbility`, `Enabled`, `Comment`)
VALUES
('eng_general_75', 202, 3, 626, 75, 2, 1, 1, 1, 'Engineering general apprentice crafts'),
('eng_general_150', 202, 3, 627, 150, 2, 1, 1, 1, 'Engineering general journeyman crafts'),
('eng_general_225', 202, 3, 628, 225, 2, 1, 1, 1, 'Engineering general expert crafts'),
('eng_general_300', 202, 3, 92, 300, 2, 1, 1, 1, 'Engineering general artisan crafts'),
('eng_general_375', 202, 3, 84, 375, 2, 1, 1, 1, 'Engineering general master crafts'),
('eng_general_450', 202, 3, 89, 450, 2, 1, 1, 1, 'Engineering general grand master crafts'),
('eng_goblin_300', 202, 3, 103, 300, 2, 1, 1, 1, 'Goblin Engineering classic crafts'),
('eng_goblin_375', 202, 3, 103, 375, 2, 1, 1, 1, 'Goblin Engineering Outland crafts'),
('eng_goblin_450', 202, 3, 103, 450, 2, 1, 1, 1, 'Goblin Engineering Northrend crafts'),
('eng_gnomish_300', 202, 3, 109, 300, 2, 1, 1, 1, 'Gnomish Engineering classic crafts'),
('eng_gnomish_375', 202, 3, 109, 375, 2, 1, 1, 1, 'Gnomish Engineering Outland crafts'),
('eng_gnomish_450', 202, 3, 109, 450, 2, 1, 1, 1, 'Gnomish Engineering Northrend crafts'),
('eng_goblin_transport_375', 202, 3, 115, 375, 2, 1, 1, 1, 'Goblin Engineering transport crafts'),
('eng_gnomish_transport_375', 202, 3, 116, 375, 2, 1, 1, 1, 'Gnomish Engineering transport crafts')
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
  SELECT 4036 AS `Ability`
  UNION SELECT 4037
  UNION SELECT 4038
  UNION SELECT 12656
  UNION SELECT 30350
  UNION SELECT 34090
  UNION SELECT 34091
) a
WHERE p.`ProfileKey` LIKE 'eng\_%'
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);

INSERT INTO `mod_npc_crafter_profile_abilities` (`ProfileKey`, `Ability`)
VALUES
('eng_goblin_300', 20222),
('eng_goblin_375', 20222),
('eng_goblin_450', 20222),
('eng_goblin_transport_375', 20222),
('eng_gnomish_300', 20219),
('eng_gnomish_375', 20219),
('eng_gnomish_450', 20219),
('eng_gnomish_transport_375', 20219)
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);
