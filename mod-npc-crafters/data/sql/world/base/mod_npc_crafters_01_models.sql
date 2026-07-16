USE `acore_world`;

SET @ENTRY := 900100;
SET @SOURCE_ENTRY := 514; -- Smith Argus, Goldshire blacksmith trainer

DELETE FROM `creature_template_model` WHERE `CreatureID` = @ENTRY;

INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT @ENTRY, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`
FROM `creature_template_model`
WHERE `CreatureID` = @SOURCE_ENTRY;
