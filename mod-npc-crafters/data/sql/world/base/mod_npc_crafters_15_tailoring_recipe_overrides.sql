USE `acore_world`;

INSERT INTO `mod_npc_crafter_recipe_overrides` (`RecipeItem`, `ProfileKey`, `CraftSpellId`, `Excluded`, `Comment`)
VALUES
(6273, '', 7636, 0, 'Pattern: Green Woolen Robe has no spellid_2 in item_template'),
(7093, '', 8778, 0, 'Pattern: Boots of Darkness has no spellid_2 in item_template'),
(10303, '', 12062, 0, 'Pattern: Stormcloth Pants has no spellid_2 in item_template'),
(10304, '', 12063, 0, 'Pattern: Stormcloth Gloves has no spellid_2 in item_template'),
(10313, '', 12068, 0, 'Pattern: Stormcloth Vest has no spellid_2 in item_template'),
(10319, '', 12083, 0, 'Pattern: Stormcloth Headband has no spellid_2 in item_template'),
(10322, '', 12087, 0, 'Pattern: Stormcloth Shoulders has no spellid_2 in item_template'),
(10324, '', 12090, 0, 'Pattern: Stormcloth Boots has no spellid_2 in item_template'),
(21369, '', 26086, 0, 'Pattern: Felcloth Bag has no spellid_2 in item_template'),
(22684, '', 28205, 0, 'Pattern: Glacial Gloves has no spellid_2 in item_template'),
(22685, '', 28208, 0, 'Pattern: Glacial Cloak has no spellid_2 in item_template'),
(22686, '', 28207, 0, 'Pattern: Glacial Vest has no spellid_2 in item_template'),
(22687, '', 28209, 0, 'Pattern: Glacial Wrists has no spellid_2 in item_template'),
(35544, '', 46129, 0, 'Pattern: Hands of Eternal Light uses a non-learn item trigger'),
(35548, '', 46131, 0, 'Pattern: Robe of Eternal Light uses a non-learn item trigger'),
(35551, '', 46128, 0, 'Pattern: Sunfire Handwraps uses a non-learn item trigger'),
(35518, '', 41205, 0, 'Pattern: Bracers of Nimble Thought uses a non-learn item trigger'),
(35522, '', 41206, 0, 'Pattern: Mantle of Nimble Thought uses a non-learn item trigger'),
(35525, '', 41208, 0, 'Pattern: Swiftheal Mantle uses a non-learn item trigger'),
(35526, '', 41207, 0, 'Pattern: Swiftheal Wraps uses a non-learn item trigger')
ON DUPLICATE KEY UPDATE
  `CraftSpellId` = VALUES(`CraftSpellId`),
  `Excluded` = VALUES(`Excluded`),
  `Comment` = VALUES(`Comment`);
