USE `acore_world`;

UPDATE `creature`
SET
  `MovementType` = 0,
  `wander_distance` = 0,
  `currentwaypoint` = 0
WHERE `id1` IN (SELECT `CreatureEntry` FROM `mod_npc_crafters`);
