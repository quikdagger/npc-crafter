USE `acore_world`;

UPDATE `creature`
SET `equipment_id` = 0
WHERE `guid` = 900100
  AND `id1` = 900100;
