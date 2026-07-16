# NPC Crafter

NPC Crafter is an AzerothCore module that adds profession crafter NPCs. These NPCs let players commission crafted profession items by paying the required materials instead of gold.

The module was built for solo, LAN, and small private-server environments where the normal player economy may not exist. It is meant to preserve the feeling of finding recipes and gathering materials while removing the hard dependency on another player being online with the right profession.

## What It Does

NPC Crafter adds gossip-based profession vendors that can craft items for players.

A player talks to a crafter, browses craftable recipes, selects an item, reviews the required materials, and confirms the craft. The NPC then creates the crafted item if the player has the required materials and enough bag space.

By default, material costs are multiplied by `2x`. This makes NPC crafting convenient, but still more expensive than crafting the item yourself or asking another player.

For example, if a recipe normally requires:

```text
12x Greater Eternal Essence
2x Large Brilliant Shard
```

The NPC version costs:

```text
24x Greater Eternal Essence
4x Large Brilliant Shard
```

Recipe items used as commission tokens are not multiplied. If a carried plan is required, the NPC consumes `1x` recipe item plus the multiplied materials.

## Supported Professions

This release includes profiles, generated NPC templates, placement SQL, and recipe override SQL for:

- Blacksmithing
- Alchemy
- Leatherworking
- Tailoring
- Engineering
- Jewelcrafting
- Enchanting
- Cooking

Gathering professions are intentionally not included.

## Core Features

- Profile-driven profession crafters
- Profession rank caps such as apprentice, journeyman, expert, artisan, master, and grand master
- Trainer-backed recipes loaded from existing AzerothCore trainer data
- Carried drop, vendor, and quest recipe support
- Specialization separation for professions that need it
- Material-based pricing instead of gold pricing
- Configurable material multiplier per profile
- Enchanting support through crafted enchant scroll output items
- Safety checks so failed crafts do not consume materials
- Generated NPCs across Azeroth, Outland, and Northrend
- No IndividualProgression requirement in this release

## How The System Works

The module uses a small set of custom world database tables.

### `mod_npc_crafters`

Maps a creature template entry to a crafter profile.

Each spawned crafter NPC uses the C++ script:

```text
npc_profession_crafter
```

When a player talks to that creature, the module looks up the creature entry in `mod_npc_crafters`, finds its profile, and builds the recipe list from that profile.

### `mod_npc_crafter_profiles`

Defines what a crafter can do.

Important profile fields include:

- `ProfileKey`: unique profile name, such as `bs_general_150`
- `SkillLine`: profession skill line, such as `164` for Blacksmithing
- `RecipeItemSubclass`: recipe item subclass filter, or `0` for all recipe subclasses
- `TrainerId`: trainer source used for trainer-backed recipes
- `MaxReqSkillRank`: maximum recipe skill rank shown by this profile
- `CostMultiplier`: material cost multiplier, usually `2`
- `AllowCarriedPlans`: whether carried recipe items can unlock extra crafts
- `IncludeRecipesWithoutAbility`: whether recipes with no required ability are allowed

### `mod_npc_crafter_profile_abilities`

Defines allowed specialization or prerequisite abilities for a profile.

This prevents general crafters from showing specialization recipes and lets specialized crafters handle recipes such as Armorsmith, Weaponsmith, Goblin Engineering, Gnomish Engineering, tailoring specializations, and similar profession branches.

### `mod_npc_crafter_recipe_overrides`

Handles odd recipe items.

Some recipe items do not expose their craft spell in the expected item spell field, or need to be excluded from a profile. Override rows can map a recipe item directly to a craft spell or mark that recipe item as excluded.

## Trainer Recipes vs Carried Plans

NPC Crafter has two recipe sources.

### Trainer Recipes

Trainer recipes are always visible to that crafter profile if they match:

- the profile's trainer id
- the profession skill line
- the profile's max skill rank
- the profile's allowed abilities

This is how ordinary profession crafter NPCs get their baseline recipe lists.

### Carried Plans

Drop, vendor, and quest recipes are handled differently.

A carried-plan recipe appears only if the player has the matching recipe item in their bags. If the player crafts through the NPC, the recipe item is consumed as a one-use commission token.

This means rare or earned recipes still matter. A player has to bring the plan and the materials to the appropriate crafter.

Carried plan behavior:

- Plan not in bags: recipe is hidden
- Plan in bags: recipe appears if the crafter profile supports it
- Craft succeeds: consumes `1x` plan plus multiplied materials
- Missing materials: consumes nothing
- No bag space: consumes nothing
- Bad or unsupported output item: consumes nothing

## Enchanting

Enchanting is a special case because enchant spells normally apply an enchant instead of creating a normal crafted item.

For enchanting profiles, the module looks for matching `Scroll of Enchant ...` item templates and uses those scrolls as the crafted output. This allows enchanting NPCs to sell crafted enchant scrolls for enchanting materials.

The enchanting scroll lookup is cached to avoid slow page changes in large enchanting lists.

## NPC Placement

The SQL files generate crafter NPCs near existing profession trainers across Azeroth, Outland, and Northrend.

The generated entry ranges are:

| Profession | Entry Range |
| --- | --- |
| Blacksmithing | `900100`, `901001`-`901069` |
| Alchemy | `902001`-`902045` |
| Leatherworking | `903001`-`903055` |
| Tailoring | `904001`-`904066` |
| Engineering | `905001`-`905043` |
| Jewelcrafting | `906001`-`906013` |
| Enchanting | `907001`-`907033` |
| Cooking | `908001`-`908044` |

The generated placement is a starting point. Server owners can move, rename, restyle, or manually place NPCs as desired.

To spawn another copy manually in-game:

```text
.npc add <entry>
```

Example:

```text
.npc add 900100
```

If you hand-place final NPCs, it is best to export those final `creature` rows into a dedicated placement SQL file. Re-running generated placement SQL may delete and recreate generated spawn rows in the module's reserved ranges.

## Installation

This is a source module. It requires AzerothCore source access and a rebuild.

It is not a SQL-only patch and it is not a drop-in module for repacks that do not provide source.

### 1. Copy The Module

Copy the module folder into your AzerothCore `modules` directory:

```text
azerothcore-wotlk/modules/mod-npc-crafters
```

The module folder should contain:

```text
mod-npc-crafters/
  include.sh
  README.md
  src/
  data/sql/world/base/
```

### 2. Reconfigure And Rebuild AzerothCore

Run CMake again so AzerothCore detects the module, then rebuild `worldserver`.

The exact commands depend on your operating system and AzerothCore build layout. A typical Linux build flow looks like:

```bash
cd /path/to/azerothcore-wotlk
cmake --build var/build/obj --target worldserver -j2
```

If this is a fresh module install, make sure your normal AzerothCore CMake configure step has already included modules from the `modules` directory.

### 3. Install The Updated Worldserver

After rebuilding, install or copy the rebuilt `worldserver` binary into your server runtime folder using your normal AzerothCore process.

### 4. Apply SQL

AzerothCore's module SQL updater should apply the files under:

```text
mod-npc-crafters/data/sql/world/base
```

The SQL files are numbered and intended to run in order.

The files create the module tables, seed profession profiles, create NPC templates, create generated spawn rows, add recipe overrides, and apply cleanup/identity overrides.

### 5. Restart Worldserver

Restart `worldserver` after the module and SQL are installed.

## SQL File Overview

The SQL rollout is split into small files so each profession and cleanup pass is easy to inspect.

| File Group | Purpose |
| --- | --- |
| `mod_npc_crafters.sql` | Original Goldshire prototype seed |
| `01`-`02` | Initial model/spawn cleanup |
| `03`-`05` | Profile schema and Blacksmithing rollout |
| `06`-`08` | Alchemy rollout |
| `09` | Movement cleanup |
| `10`-`12` | Leatherworking rollout |
| `13`-`15` | Tailoring rollout |
| `16`-`18` | Engineering rollout |
| `19`-`21` | Jewelcrafting rollout |
| `22`-`24` | Enchanting rollout |
| `25`-`27` | Cooking rollout |
| `28`-`29` | SmartAI and inherited AI cleanup |
| `30` | Name and display model identity overrides |

## Customizing Crafters

### Change A Crafter's Name

Update `creature_template.name` for the crafter entry.

Example:

```sql
UPDATE creature_template
SET name = 'Alden Forgehand'
WHERE entry = 900100;
```

### Change A Crafter's Appearance

Update `creature_template_model` for the crafter entry.

Example:

```sql
DELETE FROM creature_template_model WHERE CreatureID = 900100;

INSERT INTO creature_template_model
  (CreatureID, Idx, CreatureDisplayID, DisplayScale, Probability, VerifiedBuild)
VALUES
  (900100, 0, 3340, 1, 1, NULL);
```

### Change The Material Multiplier

Update `CostMultiplier` on the desired profile.

Example:

```sql
UPDATE mod_npc_crafter_profiles
SET CostMultiplier = 1.5
WHERE ProfileKey = 'bs_general_150';
```

The module enforces a minimum multiplier of `1.0`.

### Disable A Profile

```sql
UPDATE mod_npc_crafter_profiles
SET Enabled = 0
WHERE ProfileKey = 'eng_goblin_300';
```

### Disable A Specific Crafter NPC

```sql
UPDATE mod_npc_crafters
SET Enabled = 0
WHERE CreatureEntry = 905001;
```

## Compatibility Notes

- Built for AzerothCore WotLK-style server source.
- Requires source and a rebuild of `worldserver`.
- Not compatible with repacks that do not provide source unless the repack maintainer builds the module into the core.
- No IndividualProgression checks are included in this release.
- Expansion access naturally gates Outland and Northrend crafters if your server already restricts travel.
- SQL assumes standard AzerothCore world table structure for creature templates, trainer data, item templates, and spell data.

## Known Limitations

- Generated placements are functional but may not be aesthetically perfect for every server.
- Carried plans are treated as one-use commission tokens.
- The module does not currently require the player to know the profession.
- The module does not currently require the player to know the recipe.
- Recipes without material costs are skipped.
- Recipes that do not create items need overrides or custom handling.
- Some highly custom databases may need recipe override adjustments.

## Troubleshooting

### The NPC Has No Gossip

Check that the creature template has:

```text
ScriptName = npc_profession_crafter
npcflag = 1
```

Also verify that the creature entry exists in `mod_npc_crafters` and points to an enabled profile.

### The NPC Shows No Recipes

Check:

- profile is enabled
- profile has the correct `TrainerId`
- profile has the correct `SkillLine`
- profile `MaxReqSkillRank` is high enough
- required abilities are present in `mod_npc_crafter_profile_abilities`
- the trainer has matching `trainer_spell` rows
- the craft spells create items and have reagents

### Carried Plans Do Not Show

Check:

- `AllowCarriedPlans = 1` on the profile
- player has the recipe item in bags
- recipe item `RequiredSkill` matches the profile skill line
- recipe item `RequiredSkillRank` is within the profile cap
- recipe item subclass matches `RecipeItemSubclass`, unless the profile uses `0`
- an override is not excluding the recipe item

### Crafting Fails But Nothing Is Consumed

That is intentional. The module checks for supported output, materials, recipe item, and bag space before consuming anything.

### Enchanting Is Slow

This release includes cached enchanting scroll lookup. If enchanting page changes are slow, verify you are running the latest C++ source from this module and have rebuilt `worldserver`.

## Credits

Created for a private AzerothCore WotLK server project to support solo and LAN play with profession commission NPCs.

This project depends on AzerothCore's module system and database structures.
