USE `acore_world`;

INSERT INTO `mod_npc_crafter_recipe_overrides` (`RecipeItem`, `ProfileKey`, `CraftSpellId`, `Excluded`, `Comment`)
VALUES
(6891, '', 8604, 0, 'Recipe: Herb Baked Egg has no spell trigger'),
(4997, '', 0, 1, 'Deprecated Recipe: Kodo Skin Bag is not a cooking craft'),
(16072, '', 0, 1, 'Expert Cookbook is a profession-rank book, not a craft'),
(16073, '', 0, 1, 'Artisan Cookbook is a profession-rank book, not a craft'),
(23690, '', 0, 1, 'Recipe: Crystal Flake Throat Lozenge has no matching WotLK craft spell'),
(27736, '', 0, 1, 'Master Cookbook is a profession-rank book, not a craft'),
(34126, '', 44438, 0, 'Recipe: Shoveltusk Soup uses a non-learn item trigger'),
(39692, '', 45547, 0, 'Recipe: Succulent Orca Stew uses a non-learn item trigger')
ON DUPLICATE KEY UPDATE
  `CraftSpellId` = VALUES(`CraftSpellId`),
  `Excluded` = VALUES(`Excluded`),
  `Comment` = VALUES(`Comment`);
