USE `acore_world`;

DELETE FROM `mod_npc_crafter_profile_abilities` WHERE `ProfileKey` LIKE 'tailor\_%';
DELETE FROM `mod_npc_crafter_profiles` WHERE `ProfileKey` LIKE 'tailor\_%';

INSERT INTO `mod_npc_crafter_profiles`
(`ProfileKey`, `SkillLine`, `RecipeItemSubclass`, `TrainerId`, `MaxReqSkillRank`, `CostMultiplier`, `AllowCarriedPlans`, `IncludeRecipesWithoutAbility`, `Enabled`, `Comment`)
VALUES
('tailor_general_75', 197, 2, 636, 75, 2, 1, 1, 1, 'Tailoring general apprentice crafts'),
('tailor_general_150', 197, 2, 637, 150, 2, 1, 1, 1, 'Tailoring general journeyman crafts'),
('tailor_general_225', 197, 2, 638, 225, 2, 1, 1, 1, 'Tailoring general expert crafts'),
('tailor_general_300', 197, 2, 74, 300, 2, 1, 1, 1, 'Tailoring general artisan crafts'),
('tailor_general_375', 197, 2, 73, 375, 2, 1, 1, 1, 'Tailoring general master crafts'),
('tailor_general_450', 197, 2, 72, 450, 2, 1, 1, 1, 'Tailoring general grand master crafts'),
('tailor_shadoweave_300', 197, 2, 108, 300, 2, 1, 1, 1, 'Classic Shadoweave Tailoring crafts'),
('tailor_shadoweave_375', 197, 2, 73, 375, 2, 1, 1, 1, 'Shadoweave Tailoring Outland crafts'),
('tailor_shadoweave_450', 197, 2, 72, 450, 2, 1, 1, 1, 'Shadoweave Tailoring Northrend crafts'),
('tailor_spellfire_375', 197, 2, 73, 375, 2, 1, 1, 1, 'Spellfire Tailoring Outland crafts'),
('tailor_spellfire_450', 197, 2, 72, 450, 2, 1, 1, 1, 'Spellfire Tailoring Northrend crafts'),
('tailor_mooncloth_375', 197, 2, 73, 375, 2, 1, 1, 1, 'Mooncloth Tailoring Outland crafts'),
('tailor_mooncloth_450', 197, 2, 72, 450, 2, 1, 1, 1, 'Mooncloth Tailoring Northrend crafts')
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
  SELECT 3908 AS `Ability`
  UNION SELECT 3909
  UNION SELECT 3910
  UNION SELECT 12180
  UNION SELECT 26790
  UNION SELECT 34090
  UNION SELECT 34091
) a
WHERE p.`ProfileKey` LIKE 'tailor\_%'
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);

INSERT INTO `mod_npc_crafter_profile_abilities` (`ProfileKey`, `Ability`)
VALUES
('tailor_spellfire_375', 26797),
('tailor_spellfire_450', 26797),
('tailor_mooncloth_375', 26798),
('tailor_mooncloth_450', 26798),
('tailor_shadoweave_300', 26801),
('tailor_shadoweave_375', 26801),
('tailor_shadoweave_450', 26801)
ON DUPLICATE KEY UPDATE `Ability` = VALUES(`Ability`);
