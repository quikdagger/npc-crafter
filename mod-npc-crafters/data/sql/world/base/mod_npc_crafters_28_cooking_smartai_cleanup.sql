USE `acore_world`;

UPDATE `creature_template`
SET `AIName` = ''
WHERE `ScriptName` = 'npc_profession_crafter'
  AND `entry` BETWEEN 908000 AND 908999;
