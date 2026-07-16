USE `acore_world`;

INSERT INTO `mod_npc_crafter_recipe_overrides` (`RecipeItem`, `ProfileKey`, `CraftSpellId`, `Excluded`, `Comment`)
VALUES
(2404, '', 0, 1, 'Deprecated Pattern: Light Winter Cloak is excluded from NPC carried-pattern crafting'),
(2405, '', 0, 1, 'Deprecated Pattern: Light Winter Boots is excluded from NPC carried-pattern crafting'),
(2599, '', 0, 1, 'Deprecated Pattern: Forest Silk Gloves has no matching craft spell in SpellMgr lookup'),
(2600, '', 0, 1, 'Deprecated Pattern: Trogg Vest has no matching craft spell in SpellMgr lookup'),
(2602, '', 0, 1, 'Deprecated Pattern: Feathered Robe has no matching craft spell in SpellMgr lookup'),
(4295, '', 0, 1, 'Pattern: Double-stitched Leather Gloves OLD has no matching craft spell in SpellMgr lookup'),
(8388, '', 10550, 0, 'Pattern: Nightscape Cloak has no spellid_2 in item_template'),
(15769, '', 19093, 0, 'Pattern: Onyxia Scale Cloak has no spellid_2 in item_template'),
(22692, '', 28219, 0, 'Pattern: Polar Tunic has no spellid_2 in item_template'),
(22694, '', 28220, 0, 'Pattern: Polar Gloves has no spellid_2 in item_template'),
(22695, '', 28221, 0, 'Pattern: Polar Bracers has no spellid_2 in item_template'),
(22696, '', 28222, 0, 'Pattern: Icy Scale Breastplate has no spellid_2 in item_template'),
(22697, '', 28223, 0, 'Pattern: Icy Scale Gauntlets has no spellid_2 in item_template'),
(22698, '', 28224, 0, 'Pattern: Icy Scale Bracers has no spellid_2 in item_template'),
(35539, '', 46138, 0, 'Pattern: Carapace of Sun and Shadow uses a non-learn item trigger'),
(35541, '', 46133, 0, 'Pattern: Fletcher''s Gloves of the Phoenix uses a non-learn item trigger'),
(35545, '', 46136, 0, 'Pattern: Leather Chestguard of the Sun uses a non-learn item trigger'),
(35546, '', 46132, 0, 'Pattern: Leather Gauntlets of the Sun uses a non-learn item trigger'),
(35549, '', 46139, 0, 'Pattern: Sun-Drenched Scale Chestguard uses a non-learn item trigger'),
(35550, '', 46135, 0, 'Pattern: Sun-Drenched Scale Gloves uses a non-learn item trigger'),
(35517, '', 41161, 0, 'Pattern: Bindings of Lightning Reflexes uses a non-learn item trigger'),
(35519, '', 41156, 0, 'Pattern: Bracers of Renewed Life uses a non-learn item trigger'),
(35520, '', 41163, 0, 'Pattern: Living Earth Bindings uses a non-learn item trigger'),
(35521, '', 41164, 0, 'Pattern: Living Earth Shoulders uses a non-learn item trigger'),
(35523, '', 41157, 0, 'Pattern: Shoulderpads of Renewed Life uses a non-learn item trigger'),
(35524, '', 41162, 0, 'Pattern: Shoulders of Lightning Reflexes uses a non-learn item trigger'),
(35527, '', 41158, 0, 'Pattern: Swiftstrike Bracers uses a non-learn item trigger'),
(35528, '', 41160, 0, 'Pattern: Swiftstrike Shoulders uses a non-learn item trigger')
ON DUPLICATE KEY UPDATE
  `CraftSpellId` = VALUES(`CraftSpellId`),
  `Excluded` = VALUES(`Excluded`),
  `Comment` = VALUES(`Comment`);
