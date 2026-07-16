USE `acore_world`;

INSERT INTO `mod_npc_crafter_recipe_overrides` (`RecipeItem`, `ProfileKey`, `CraftSpellId`, `Excluded`, `Comment`)
VALUES
(6222, '', 0, 1, 'Formula: Imbue Chest - Minor Spirit has no matching WotLK spell'),
(6343, '', 0, 1, 'Formula: Imbue Chest - Spirit has no matching WotLK spell'),
(6345, '', 0, 1, 'Formula: Imbue Cloak - Protection has no matching WotLK spell'),
(6376, '', 7863, 0, 'Formula: Enchant Boots - Minor Stamina has no spell trigger')
ON DUPLICATE KEY UPDATE
  `CraftSpellId` = VALUES(`CraftSpellId`),
  `Excluded` = VALUES(`Excluded`),
  `Comment` = VALUES(`Comment`);
