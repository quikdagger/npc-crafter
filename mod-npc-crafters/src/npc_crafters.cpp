#include "Creature.h"
#include "DatabaseEnv.h"
#include "GossipDef.h"
#include "Item.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "ScriptedGossip.h"
#include "ScriptMgr.h"
#include "SpellInfo.h"
#include "SpellMgr.h"

#include <algorithm>
#include <cmath>
#include <set>
#include <sstream>
#include <string>
#include <unordered_map>
#include <vector>

namespace
{
constexpr uint32 GOSSIP_TEXT_DEFAULT = 68;
constexpr uint32 PAGE_SIZE = 10;
constexpr uint32 ACTION_PAGE_BASE = GOSSIP_ACTION_INFO_DEF + 1000;
constexpr uint32 ACTION_RECIPE_BASE = GOSSIP_ACTION_INFO_DEF + 100000;
constexpr uint32 ACTION_CRAFT_BASE = GOSSIP_ACTION_INFO_DEF + 1000000;
constexpr uint32 ITEM_CLASS_RECIPE = 9;
constexpr uint32 ITEM_CLASS_CONSUMABLE = 0;
constexpr uint32 ITEM_SUBCLASS_ITEM_ENHANCEMENT = 6;
constexpr uint32 ITEM_SPELLTRIGGER_LEARN = 6;
constexpr uint32 SKILL_ENCHANTING = 333;

struct CrafterConfig
{
    std::string ProfileKey;
    uint32 SkillLine = 0;
    uint32 RecipeItemSubclass = 0;
    uint32 TrainerId = 0;
    uint32 MaxReqSkillRank = 0;
    float CostMultiplier = 1.0f;
    bool AllowCarriedPlans = false;
    bool IncludeRecipesWithoutAbility = true;
    std::vector<uint32> AllowedAbilities;
};

struct ReagentCost
{
    uint32 ItemId = 0;
    uint32 Count = 0;
};

struct CraftRecipe
{
    uint32 SpellId = 0;
    uint32 ReqSkillRank = 0;
    uint32 OutputItem = 0;
    uint32 OutputCount = 0;
    uint32 RecipeItem = 0;
    bool ConsumesRecipeItem = false;
    std::string OutputName;
    std::string RecipeItemName;
    std::vector<ReagentCost> Costs;
};

struct RecipeOverride
{
    bool Found = false;
    bool Excluded = false;
    uint32 CraftSpellId = 0;
};

bool IsCreateItemEffect(uint32 effect)
{
    return effect == SPELL_EFFECT_CREATE_ITEM || effect == SPELL_EFFECT_CREATE_ITEM_2;
}

uint32 FindEnchantingScrollItem(uint32 spellId)
{
    static bool scrollCacheLoaded = false;
    static std::unordered_map<uint32, uint32> scrollItemBySpell;

    if (!scrollCacheLoaded)
    {
        QueryResult result = WorldDatabase.Query(
            "SELECT spellid_1, MIN(entry) FROM item_template "
            "WHERE class = {} AND subclass = {} AND spellid_1 <> 0 AND name LIKE 'Scroll of Enchant%' "
            "GROUP BY spellid_1",
            ITEM_CLASS_CONSUMABLE, ITEM_SUBCLASS_ITEM_ENHANCEMENT);

        if (result)
        {
            do
            {
                Field* fields = result->Fetch();
                scrollItemBySpell[fields[0].Get<uint32>()] = fields[1].Get<uint32>();
            } while (result->NextRow());
        }

        scrollCacheLoaded = true;
    }

    auto scrollItr = scrollItemBySpell.find(spellId);
    if (scrollItr == scrollItemBySpell.end())
        return 0;

    return scrollItr->second;
}

std::string GetItemName(uint32 itemId)
{
    if (ItemTemplate const* itemTemplate = sObjectMgr->GetItemTemplate(itemId))
        return itemTemplate->Name1;

    std::ostringstream stream;
    stream << "Item " << itemId;
    return stream.str();
}

void PushUnique(std::vector<uint32>& values, uint32 value)
{
    if (value != 0 && std::find(values.begin(), values.end(), value) == values.end())
        values.push_back(value);
}

bool LoadProfileAbilities(CrafterConfig& config)
{
    QueryResult result = WorldDatabase.Query(
        "SELECT Ability FROM mod_npc_crafter_profile_abilities WHERE ProfileKey = '{}' ORDER BY Ability",
        config.ProfileKey);

    if (!result)
        return true;

    do
    {
        Field* fields = result->Fetch();
        PushUnique(config.AllowedAbilities, fields[0].Get<uint32>());
    } while (result->NextRow());

    return true;
}

bool LoadConfig(Creature* creature, CrafterConfig& config)
{
    QueryResult result = WorldDatabase.Query(
        "SELECT c.ProfileKey, p.SkillLine, p.RecipeItemSubclass, p.TrainerId, p.MaxReqSkillRank, "
        "p.CostMultiplier, p.AllowCarriedPlans, p.IncludeRecipesWithoutAbility "
        "FROM mod_npc_crafters c "
        "INNER JOIN mod_npc_crafter_profiles p ON p.ProfileKey = c.ProfileKey "
        "WHERE c.CreatureEntry = {} AND c.Enabled = 1 AND p.Enabled = 1",
        creature->GetEntry());

    if (!result)
        return false;

    Field* fields = result->Fetch();
    config.ProfileKey = fields[0].Get<std::string>();
    config.SkillLine = fields[1].Get<uint32>();
    config.RecipeItemSubclass = fields[2].Get<uint32>();
    config.TrainerId = fields[3].Get<uint32>();
    config.MaxReqSkillRank = fields[4].Get<uint32>();
    config.CostMultiplier = fields[5].Get<float>();
    config.AllowCarriedPlans = fields[6].Get<uint8>() != 0;
    config.IncludeRecipesWithoutAbility = fields[7].Get<uint8>() != 0;

    if (config.ProfileKey.empty() || config.TrainerId == 0 || config.SkillLine == 0)
        return false;

    if (config.CostMultiplier < 1.0f)
        config.CostMultiplier = 1.0f;

    return LoadProfileAbilities(config);
}

bool AbilityAllowed(CrafterConfig const& config, uint32 ability)
{
    return std::find(config.AllowedAbilities.begin(), config.AllowedAbilities.end(), ability) != config.AllowedAbilities.end();
}

bool RequiredAbilitiesAllowed(CrafterConfig const& config, std::vector<uint32> const& requiredAbilities)
{
    if (requiredAbilities.empty())
        return config.IncludeRecipesWithoutAbility;

    if (config.AllowedAbilities.empty())
        return false;

    for (uint32 ability : requiredAbilities)
        if (!AbilityAllowed(config, ability))
            return false;

    return true;
}

std::vector<uint32> BuildRequiredAbilities(uint32 ability1, uint32 ability2, uint32 ability3)
{
    std::vector<uint32> requiredAbilities;
    PushUnique(requiredAbilities, ability1);
    PushUnique(requiredAbilities, ability2);
    PushUnique(requiredAbilities, ability3);
    return requiredAbilities;
}

void AddRecipeReagents(SpellInfo const* spellInfo, float costMultiplier, CraftRecipe& recipe)
{
    for (uint32 i = 0; i < MAX_SPELL_REAGENTS; ++i)
    {
        if (spellInfo->Reagent[i] <= 0 || spellInfo->ReagentCount[i] == 0)
            continue;

        uint32 cost = std::max<uint32>(1, uint32(std::ceil(float(spellInfo->ReagentCount[i]) * costMultiplier)));
        recipe.Costs.push_back({ uint32(spellInfo->Reagent[i]), cost });
    }
}

void AddRecipesFromSpell(uint32 skillLine, uint32 spellId, uint32 reqSkillRank, float costMultiplier, uint32 recipeItem,
    std::string const& recipeItemName, bool consumesRecipeItem, std::vector<CraftRecipe>& recipes)
{
    SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId);
    if (!spellInfo)
        return;

    bool addedRecipe = false;

    for (SpellEffectInfo const& effect : spellInfo->Effects)
    {
        if (!IsCreateItemEffect(effect.Effect) || effect.ItemType == 0)
            continue;

        ItemTemplate const* outputTemplate = sObjectMgr->GetItemTemplate(effect.ItemType);
        if (!outputTemplate)
            continue;

        CraftRecipe recipe;
        recipe.SpellId = spellId;
        recipe.ReqSkillRank = reqSkillRank;
        recipe.OutputItem = effect.ItemType;
        int32 rawOutputCount = effect.CalcValue();
        recipe.OutputCount = std::min<uint32>(rawOutputCount > 0 ? uint32(rawOutputCount) : 1u, outputTemplate->GetMaxStackSize());
        recipe.RecipeItem = recipeItem;
        recipe.ConsumesRecipeItem = consumesRecipeItem;
        recipe.OutputName = outputTemplate->Name1;
        recipe.RecipeItemName = recipeItemName;
        AddRecipeReagents(spellInfo, costMultiplier, recipe);

        // Keep NPC crafting material-priced; skip training and no-cost utility spells.
        if (recipe.Costs.empty())
            continue;

        recipes.push_back(recipe);
        addedRecipe = true;
    }

    if (addedRecipe || skillLine != SKILL_ENCHANTING)
        return;

    uint32 scrollItem = FindEnchantingScrollItem(spellId);
    if (scrollItem == 0)
        return;

    ItemTemplate const* outputTemplate = sObjectMgr->GetItemTemplate(scrollItem);
    if (!outputTemplate)
        return;

    CraftRecipe recipe;
    recipe.SpellId = spellId;
    recipe.ReqSkillRank = reqSkillRank;
    recipe.OutputItem = scrollItem;
    recipe.OutputCount = 1;
    recipe.RecipeItem = recipeItem;
    recipe.ConsumesRecipeItem = consumesRecipeItem;
    recipe.OutputName = outputTemplate->Name1;
    recipe.RecipeItemName = recipeItemName;
    AddRecipeReagents(spellInfo, costMultiplier, recipe);

    if (!recipe.Costs.empty())
    {
        recipes.push_back(recipe);
    }
}

bool HasRecipeSpell(std::vector<CraftRecipe> const& recipes, uint32 spellId)
{
    return std::any_of(recipes.begin(), recipes.end(), [spellId](CraftRecipe const& recipe)
    {
        return recipe.SpellId == spellId;
    });
}

RecipeOverride LoadRecipeOverride(CrafterConfig const& config, uint32 recipeItem)
{
    RecipeOverride overrideData;

    QueryResult result = WorldDatabase.Query(
        "SELECT CraftSpellId, Excluded FROM mod_npc_crafter_recipe_overrides "
        "WHERE RecipeItem = {} AND (ProfileKey = '' OR ProfileKey = '{}') "
        "ORDER BY CASE WHEN ProfileKey = '{}' THEN 0 ELSE 1 END LIMIT 1",
        recipeItem, config.ProfileKey, config.ProfileKey);

    if (!result)
        return overrideData;

    Field* fields = result->Fetch();
    overrideData.Found = true;
    overrideData.CraftSpellId = fields[0].Get<uint32>();
    overrideData.Excluded = fields[1].Get<uint8>() != 0;
    return overrideData;
}

uint32 GetPlanCraftSpell(Field* fields, RecipeOverride const& overrideData)
{
    if (overrideData.Found)
        return overrideData.CraftSpellId;

    for (uint32 i = 0; i < 5; ++i)
    {
        uint32 spellId = fields[4 + i * 2].Get<uint32>();
        uint32 trigger = fields[5 + i * 2].Get<uint32>();

        if (spellId != 0 && trigger == ITEM_SPELLTRIGGER_LEARN)
            return spellId;
    }

    return 0;
}

std::vector<uint32> LoadRequiredAbilitiesForPlan(CrafterConfig const& config, uint32 craftSpellId, uint32 requiredSpell)
{
    std::vector<uint32> requiredAbilities;
    PushUnique(requiredAbilities, requiredSpell);

    QueryResult result = WorldDatabase.Query(
        "SELECT ReqAbility1, ReqAbility2, ReqAbility3 FROM trainer_spell "
        "WHERE SpellId = {} AND ReqSkillLine = {} AND ReqSkillRank <= {}",
        craftSpellId, config.SkillLine, config.MaxReqSkillRank);

    if (!result)
        return requiredAbilities;

    do
    {
        Field* fields = result->Fetch();
        PushUnique(requiredAbilities, fields[0].Get<uint32>());
        PushUnique(requiredAbilities, fields[1].Get<uint32>());
        PushUnique(requiredAbilities, fields[2].Get<uint32>());
    } while (result->NextRow());

    return requiredAbilities;
}

void LoadTrainerRecipes(CrafterConfig const& config, std::vector<CraftRecipe>& recipes)
{
    QueryResult result = WorldDatabase.Query(
        "SELECT SpellId, ReqSkillRank, ReqAbility1, ReqAbility2, ReqAbility3 FROM trainer_spell "
        "WHERE TrainerId = {} AND ReqSkillLine = {} AND ReqSkillRank <= {} ORDER BY ReqSkillRank, SpellId",
        config.TrainerId, config.SkillLine, config.MaxReqSkillRank);

    if (!result)
        return;

    do
    {
        Field* fields = result->Fetch();
        std::vector<uint32> requiredAbilities = BuildRequiredAbilities(
            fields[2].Get<uint32>(), fields[3].Get<uint32>(), fields[4].Get<uint32>());

        if (!RequiredAbilitiesAllowed(config, requiredAbilities))
            continue;

        uint32 spellId = fields[0].Get<uint32>();
        if (HasRecipeSpell(recipes, spellId))
            continue;

        AddRecipesFromSpell(config.SkillLine, spellId, fields[1].Get<uint32>(), config.CostMultiplier, 0, "", false, recipes);
    } while (result->NextRow());
}

void LoadCarriedPlanRecipes(Player* player, CrafterConfig const& config, std::vector<CraftRecipe>& recipes)
{
    if (!config.AllowCarriedPlans)
        return;

    std::string subclassFilter;
    if (config.RecipeItemSubclass != 0)
    {
        std::ostringstream stream;
        stream << "AND subclass = " << config.RecipeItemSubclass << " ";
        subclassFilter = stream.str();
    }

    QueryResult result = WorldDatabase.Query(
        "SELECT entry, name, RequiredSkillRank, requiredspell, "
        "spellid_1, spelltrigger_1, spellid_2, spelltrigger_2, spellid_3, spelltrigger_3, "
        "spellid_4, spelltrigger_4, spellid_5, spelltrigger_5 "
        "FROM item_template "
        "WHERE class = {} {}AND RequiredSkill = {} AND RequiredSkillRank <= {} "
        "ORDER BY RequiredSkillRank, entry",
        ITEM_CLASS_RECIPE, subclassFilter, config.SkillLine, config.MaxReqSkillRank);

    if (!result)
        return;

    do
    {
        Field* fields = result->Fetch();
        uint32 recipeItem = fields[0].Get<uint32>();

        if (!player->HasItemCount(recipeItem, 1, true))
            continue;

        RecipeOverride overrideData = LoadRecipeOverride(config, recipeItem);
        if (overrideData.Excluded)
            continue;

        uint32 craftSpellId = GetPlanCraftSpell(fields, overrideData);
        if (craftSpellId == 0 || HasRecipeSpell(recipes, craftSpellId))
            continue;

        std::vector<uint32> requiredAbilities = LoadRequiredAbilitiesForPlan(config, craftSpellId, fields[3].Get<uint32>());
        if (!RequiredAbilitiesAllowed(config, requiredAbilities))
            continue;

        AddRecipesFromSpell(config.SkillLine, craftSpellId, fields[2].Get<uint32>(), config.CostMultiplier, recipeItem,
            fields[1].Get<std::string>(), true, recipes);
    } while (result->NextRow());
}

std::vector<CraftRecipe> LoadRecipes(Player* player, CrafterConfig const& config)
{
    std::vector<CraftRecipe> recipes;
    LoadTrainerRecipes(config, recipes);
    LoadCarriedPlanRecipes(player, config, recipes);

    std::sort(recipes.begin(), recipes.end(), [](CraftRecipe const& left, CraftRecipe const& right)
    {
        if (left.ReqSkillRank != right.ReqSkillRank)
            return left.ReqSkillRank < right.ReqSkillRank;

        if (left.OutputName != right.OutputName)
            return left.OutputName < right.OutputName;

        if (left.ConsumesRecipeItem != right.ConsumesRecipeItem)
            return !left.ConsumesRecipeItem;

        return left.OutputItem < right.OutputItem;
    });

    return recipes;
}

int32 FindRecipeIndexBySpell(std::vector<CraftRecipe> const& recipes, uint32 spellId)
{
    for (std::size_t i = 0; i < recipes.size(); ++i)
        if (recipes[i].SpellId == spellId)
            return int32(i);

    return -1;
}

bool HasCraftMaterials(Player* player, CraftRecipe const& recipe)
{
    for (ReagentCost const& cost : recipe.Costs)
        if (!player->HasItemCount(cost.ItemId, cost.Count, true))
            return false;

    return true;
}

std::string BuildCostText(CraftRecipe const& recipe)
{
    std::ostringstream stream;
    bool needsSeparator = false;

    if (recipe.ConsumesRecipeItem)
    {
        stream << "1x " << recipe.RecipeItemName;
        needsSeparator = true;
    }

    for (ReagentCost const& cost : recipe.Costs)
    {
        if (needsSeparator)
            stream << ", ";

        stream << cost.Count << "x " << GetItemName(cost.ItemId);
        needsSeparator = true;
    }

    return stream.str();
}

void WhisperRecipe(Creature* creature, Player* player, CraftRecipe const& recipe)
{
    std::ostringstream stream;
    stream << recipe.OutputName << " costs " << BuildCostText(recipe) << ".";
    creature->Whisper(stream.str().c_str(), LANG_UNIVERSAL, player);
}

void SendRecipePage(Player* player, Creature* creature, uint32 page)
{
    CrafterConfig config;
    if (!LoadConfig(creature, config))
    {
        creature->Whisper("This crafter is not configured yet.", LANG_UNIVERSAL, player);
        CloseGossipMenuFor(player);
        return;
    }

    std::vector<CraftRecipe> recipes = LoadRecipes(player, config);
    if (recipes.empty())
    {
        creature->Whisper("I do not have any craftable recipes configured.", LANG_UNIVERSAL, player);
        CloseGossipMenuFor(player);
        return;
    }

    uint32 pageCount = uint32((recipes.size() + PAGE_SIZE - 1) / PAGE_SIZE);
    page = std::min(page, pageCount - 1);

    ClearGossipMenuFor(player);

    uint32 start = page * PAGE_SIZE;
    uint32 end = std::min<uint32>(start + PAGE_SIZE, recipes.size());

    for (uint32 index = start; index < end; ++index)
    {
        CraftRecipe const& recipe = recipes[index];

        std::ostringstream label;
        label << recipe.OutputName;
        if (recipe.OutputCount > 1)
            label << " x" << recipe.OutputCount;
        if (recipe.ConsumesRecipeItem)
            label << " (with plan)";

        AddGossipItemFor(player, GOSSIP_ICON_VENDOR, label.str(), GOSSIP_SENDER_MAIN, ACTION_RECIPE_BASE + recipe.SpellId);
    }

    if (page > 0)
        AddGossipItemFor(player, GOSSIP_ICON_CHAT, "Previous page", GOSSIP_SENDER_MAIN, ACTION_PAGE_BASE + page - 1);

    if (page + 1 < pageCount)
        AddGossipItemFor(player, GOSSIP_ICON_CHAT, "Next page", GOSSIP_SENDER_MAIN, ACTION_PAGE_BASE + page + 1);

    SendGossipMenuFor(player, GOSSIP_TEXT_DEFAULT, creature->GetGUID());
}

void SendRecipeDetail(Player* player, Creature* creature, uint32 spellId)
{
    CrafterConfig config;
    if (!LoadConfig(creature, config))
    {
        CloseGossipMenuFor(player);
        return;
    }

    std::vector<CraftRecipe> recipes = LoadRecipes(player, config);
    int32 recipeIndex = FindRecipeIndexBySpell(recipes, spellId);
    if (recipeIndex < 0)
    {
        SendRecipePage(player, creature, 0);
        return;
    }

    CraftRecipe const& recipe = recipes[recipeIndex];
    WhisperRecipe(creature, player, recipe);

    ClearGossipMenuFor(player);
    AddGossipItemFor(player, GOSSIP_ICON_VENDOR, "Craft this item", GOSSIP_SENDER_MAIN, ACTION_CRAFT_BASE + recipe.SpellId);
    AddGossipItemFor(player, GOSSIP_ICON_CHAT, "Back", GOSSIP_SENDER_MAIN, ACTION_PAGE_BASE + uint32(recipeIndex) / PAGE_SIZE);
    SendGossipMenuFor(player, GOSSIP_TEXT_DEFAULT, creature->GetGUID());
}

void CraftItem(Player* player, Creature* creature, uint32 spellId)
{
    CrafterConfig config;
    if (!LoadConfig(creature, config))
    {
        CloseGossipMenuFor(player);
        return;
    }

    std::vector<CraftRecipe> recipes = LoadRecipes(player, config);
    int32 recipeIndex = FindRecipeIndexBySpell(recipes, spellId);
    if (recipeIndex < 0)
    {
        SendRecipePage(player, creature, 0);
        return;
    }

    CraftRecipe const& recipe = recipes[recipeIndex];

    if (recipe.ConsumesRecipeItem && !player->HasItemCount(recipe.RecipeItem, 1, true))
    {
        creature->Whisper("You no longer have the required plan.", LANG_UNIVERSAL, player);
        SendRecipePage(player, creature, uint32(recipeIndex) / PAGE_SIZE);
        return;
    }

    if (!HasCraftMaterials(player, recipe))
    {
        std::ostringstream stream;
        stream << "You are missing materials. Required: " << BuildCostText(recipe) << ".";
        creature->Whisper(stream.str().c_str(), LANG_UNIVERSAL, player);
        SendRecipeDetail(player, creature, recipe.SpellId);
        return;
    }

    ItemPosCountVec dest;
    InventoryResult result = player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, recipe.OutputItem, recipe.OutputCount);
    if (result != EQUIP_ERR_OK)
    {
        player->SendEquipError(result, nullptr, nullptr, recipe.OutputItem);
        SendRecipeDetail(player, creature, recipe.SpellId);
        return;
    }

    if (recipe.ConsumesRecipeItem)
        player->DestroyItemCount(recipe.RecipeItem, 1, true);

    for (ReagentCost const& cost : recipe.Costs)
        player->DestroyItemCount(cost.ItemId, cost.Count, true);

    if (Item* item = player->StoreNewItem(dest, recipe.OutputItem, true, Item::GenerateItemRandomPropertyId(recipe.OutputItem)))
        player->SendNewItem(item, recipe.OutputCount, true, false);

    std::ostringstream stream;
    stream << "Crafted " << recipe.OutputName << ".";
    creature->Whisper(stream.str().c_str(), LANG_UNIVERSAL, player);
    SendRecipePage(player, creature, uint32(recipeIndex) / PAGE_SIZE);
}
}

class npc_profession_crafter : public CreatureScript
{
public:
    npc_profession_crafter() : CreatureScript("npc_profession_crafter") { }

    bool OnGossipHello(Player* player, Creature* creature) override
    {
        SendRecipePage(player, creature, 0);
        return true;
    }

    bool OnGossipSelect(Player* player, Creature* creature, uint32 /*sender*/, uint32 action) override
    {
        if (action >= ACTION_CRAFT_BASE)
        {
            CraftItem(player, creature, action - ACTION_CRAFT_BASE);
            return true;
        }

        if (action >= ACTION_RECIPE_BASE)
        {
            SendRecipeDetail(player, creature, action - ACTION_RECIPE_BASE);
            return true;
        }

        if (action >= ACTION_PAGE_BASE)
        {
            SendRecipePage(player, creature, action - ACTION_PAGE_BASE);
            return true;
        }

        SendRecipePage(player, creature, 0);
        return true;
    }
};

void AddSC_npc_profession_crafter()
{
    new npc_profession_crafter();
}
