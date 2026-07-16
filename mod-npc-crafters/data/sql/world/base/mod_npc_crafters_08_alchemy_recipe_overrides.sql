USE `acore_world`;

INSERT INTO `mod_npc_crafter_recipe_overrides` (`RecipeItem`, `ProfileKey`, `CraftSpellId`, `Excluded`, `Comment`)
VALUES
(2554, '', 0, 1, 'Deprecated Recipe: Elixir of Fortitude has no learn spell and is superseded by item 3830'),
(2556, '', 2336, 0, 'Recipe: Elixir of Tongues has no spellid_2 in item_template'),
(5641, '', 0, 1, 'Recipe: Cowardly Flight Potion has no matching craft spell in SpellMgr lookup'),
(13500, '', 17579, 0, 'Recipe: Greater Holy Protection Potion has no spellid_2 in item_template')
ON DUPLICATE KEY UPDATE
  `CraftSpellId` = VALUES(`CraftSpellId`),
  `Excluded` = VALUES(`Excluded`),
  `Comment` = VALUES(`Comment`);
