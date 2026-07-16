USE `acore_world`;

INSERT INTO `mod_npc_crafter_recipe_overrides` (`RecipeItem`, `ProfileKey`, `CraftSpellId`, `Excluded`, `Comment`)
VALUES
(35535, '', 46127, 0, 'Design: Hard Khorium Choker uses a non-learn item trigger'),
(35537, '', 46125, 0, 'Design: Pendant of Sunfire uses a non-learn item trigger'),
(35538, '', 46123, 0, 'Design: Ring of Flowing Life uses a non-learn item trigger')
ON DUPLICATE KEY UPDATE
  `CraftSpellId` = VALUES(`CraftSpellId`),
  `Excluded` = VALUES(`Excluded`),
  `Comment` = VALUES(`Comment`);
