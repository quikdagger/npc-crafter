USE `acore_world`;

INSERT INTO `mod_npc_crafter_recipe_overrides` (`RecipeItem`, `ProfileKey`, `CraftSpellId`, `Excluded`, `Comment`)
VALUES
(7192, '', 8895, 0, 'Plans: Goblin Rocket Boots has no spellid_2 in item_template'),
(18235, '', 22704, 0, 'Schematic: Field Repair Bot 74A has no spellid_2 in item_template')
ON DUPLICATE KEY UPDATE
  `CraftSpellId` = VALUES(`CraftSpellId`),
  `Excluded` = VALUES(`Excluded`),
  `Comment` = VALUES(`Comment`);
