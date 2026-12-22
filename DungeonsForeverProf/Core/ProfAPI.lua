local _, ns = ...
if type(ns) ~= "table" then ns = _G.DF_NS or {} end

local gns = _G.DF_NS

local API = {}
local delegates = {}
local itemNameMemo = {}

local function getDS()
  return ns.ProfDataStore or (type(gns) == "table" and gns.ProfDataStore) or nil
end

local function getCond()
  return ns.ProfConditions or (type(gns) == "table" and gns.ProfConditions) or nil
end

local function getProfCfg()
  return ns.ProfessionsConfig or (type(gns) == "table" and gns.ProfessionsConfig) or nil
end

local function getBridge()
  return ns.ProfHostBridge or (type(gns) == "table" and gns.ProfHostBridge) or nil
end

local function pickExportFn(name)
  local ex = delegates.exports
  if type(ex) == "table" and type(ex[name]) == "function" then
    return ex[name]
  end
  local ui = delegates.ui
  if type(ui) == "table" and type(ui[name]) == "function" then
    return ui[name]
  end
  return nil
end

function API.RegisterDelegate(name, impl)
  if type(name) ~= "string" then return end
  if impl == nil then
    delegates[name] = nil
  elseif type(impl) == "table" then
    delegates[name] = impl
  end
end

function API.GetDelegate(name)
  return type(name) == "string" and delegates[name] or nil
end

function API.SetProviders(tbl)
  if type(tbl) ~= "table" then return end
  for k, v in pairs(tbl) do
    API.RegisterDelegate(k, v)
  end
end

function API.ProfessionList()
  local cfg = getProfCfg()
  local out = {}
  if type(cfg) == "table" and type(cfg.ORDER) == "table" then
    for i = 1, #cfg.ORDER do
      out[i] = cfg.ORDER[i]
    end
    return out
  end
  local DS = getDS()
  if DS then
    for slug in pairs(DS.Professions()) do
      out[#out + 1] = slug
    end
    table.sort(out)
  end
  return out
end

local function normalizeIconValue(icon)
  if type(icon) == "number" then
    return icon > 0 and icon or nil
  end
  if type(icon) == "string" and icon ~= "" then
    if icon:match("^%d+$") then
      local num = tonumber(icon)
      return (num and num > 0) and num or nil
    end
    return icon
  end
  return nil
end

local function normalizeIconTexture(icon)
  local norm = normalizeIconValue(icon)
  if type(norm) == "number" then return norm end
  if type(norm) == "string" and norm ~= "" then
    if not norm:find("[/\\]") then
      return "Interface\\Icons\\" .. norm
    end
    return norm
  end
  return nil
end

function API.ProfessionInfo(slug)
  if type(slug) ~= "string" then return nil end
  local cfg = getProfCfg()
  local DS = getDS()
  local pcfg = type(cfg) == "table" and type(cfg.BY_SLUG) == "table" and cfg.BY_SLUG[slug] or nil
  local vcfg = type(cfg) == "table" and type(cfg.VIRTUAL_ENTRIES) == "table" and cfg.VIRTUAL_ENTRIES[slug] or nil
  local pdata = DS and DS.Profession(slug) or nil
  if not pcfg and not vcfg and not pdata then return nil end

  local srcCfg = pcfg or vcfg or {}
  local name = DS and DS.RawText("profession", slug) or nil
  if not name and slug == "crates" then
    local b = getBridge()
    local lt = b and type(b.LocaleRaw) == "function" and b.LocaleRaw() or nil
    name = (type(lt) == "table" and lt["板条箱/工匠文书"]) or "Crates & Writs"
  end
  name = name or slug

  return {
    slug = slug,
    name = name,
    kind = (pdata and pdata.kind) or srcCfg.kind or srcCfg.navGroup,
    navGroup = srcCfg.navGroup or (pdata and pdata.kind),
    section = srcCfg.section,
    guideKey = srcCfg.guideKey,
    icon = normalizeIconValue(pdata and pdata.icon) or normalizeIconValue(srcCfg.icon),
    maxSkillCap = pdata and pdata.maxSkillCap or nil,
    categories = pdata and pdata.categories or nil,
    perkKeys = pdata and pdata.perkKeys or nil,
    racialKeys = pdata and pdata.racialKeys or nil,
    order = srcCfg.order,
    inGetProfessions = srcCfg.inGetProfessions == true,
    supportsAutoRoute = srcCfg.supportsAutoRoute == true,
    supportsExecution = srcCfg.supportsExecution == true,
    fixedOnly = srcCfg.fixedOnly == true,
    gatherOnly = srcCfg.gatherOnly == true,
    hasTrainers = srcCfg.hasTrainers == true,
    hasRecipes = srcCfg.hasRecipes == true,
    hasCert = srcCfg.hasCert == true,
    hasEssences = srcCfg.hasEssences == true,
    skipEconomy = srcCfg.skipEconomy == true,
    subRank = srcCfg.subRank,
    tabs = srcCfg.tabs,
  }
end

function API.SkillLineToSlug(skillLineID)
  local DS = getDS()
  if DS then
    local slug = DS.SkillLineToSlug(skillLineID)
    if slug then return slug end
  end
  local cfg = getProfCfg()
  if type(cfg) == "table" and type(cfg.SKILL_LINE_TO_SLUG) == "table" then
    return cfg.SKILL_LINE_TO_SLUG[skillLineID]
  end
  return nil
end

function API.PlayerProfSet()
  local out = {}
  if type(_G.GetProfessions) == "function" and type(_G.GetProfessionInfo) == "function" then
    local ok, a, b, c, d, e, f = pcall(_G.GetProfessions)
    if ok then
      local slots = { a, b, c, d, e, f }
      for i = 1, 6 do
        local idx = slots[i]
        if idx then
          local oki, _, _, cur, _, _, _, sid = pcall(_G.GetProfessionInfo, idx)
          local slug = oki and API.SkillLineToSlug(sid) or nil
          if slug then
            local val = tonumber(cur) or 0
            if not out[slug] or val > out[slug] then
              out[slug] = val
            end
          end
        end
      end
      return out
    end
  end
  out.__unknown = true
  return out
end

function API.HasProf(slug)
  if not slug then return true end
  local set = API.PlayerProfSet()
  if set.__unknown then return true end
  return set[slug] ~= nil
end

function API.ProfLevel(slug)
  if not slug then return 0 end
  local set = API.PlayerProfSet()
  return tonumber(set[slug]) or 0
end

function API.ProfLearned(cached)
  local fn = pickExportFn("ProfLearned")
  if fn then
    return fn(cached)
  end
  local out = {}
  if type(_G.GetProfessions) == "function" and type(_G.GetProfessionInfo) == "function" then
    local ok, a, b, c, d, e, f = pcall(_G.GetProfessions)
    if ok then
      local slots = { a, b, c, d, e, f }
      for i = 1, 6 do
        local idx = slots[i]
        if idx then
          local oki, _, _, cur, maxRank, _, _, sid = pcall(_G.GetProfessionInfo, idx)
          local slug = oki and API.SkillLineToSlug(sid) or nil
          if slug then
            local curVal = tonumber(cur) or 0
            local maxVal = tonumber(maxRank) or 0
            local prev = out[slug]
            if prev then
              if curVal > prev.cur then
                prev.cur = curVal
                prev.skillLineID = sid
              end
              if maxVal > prev.max then
                prev.max = maxVal
              end
            else
              out[slug] = {
                cur = curVal,
                max = maxVal,
                skillLineID = sid,
              }
            end
          end
        end
      end
    end
  end
  return out
end

function API.EnsureRecipes(slugOrList)
  local DS = getDS()
  if not DS then return false end
  if type(slugOrList) == "string" then
    return DS.EnsureRecipes(slugOrList) ~= nil
  end
  local list = type(slugOrList) == "table" and slugOrList or DS.RecipeProfessions()
  for i = 1, #list do
    DS.EnsureRecipes(list[i])
  end
  return true
end

function API.CraftProfessionOf(itemID)
  local DS = getDS()
  if not DS or type(itemID) ~= "number" then return nil end
  local spells = DS.CraftIndex(itemID)
  if type(spells) == "table" and #spells > 0 then
    return DS.RecipeProfession(spells[1]), spells
  end
  return nil
end

local craftRecipesMemo = {}
local enchantEntriesMemo = nil
local enchantEntriesLocale = nil
local armorKitEntriesMemo = nil
local armorKitEntriesLocale = nil

local function copyReagentsAsPairs(reagents)
  local out = {}
  if type(reagents) ~= "table" then return out end
  for i = 1, #reagents do
    local m = reagents[i]
    if type(m) == "table" and type(m.itemID) == "number" and m.itemID > 0 then
      out[#out + 1] = { m.itemID, tonumber(m.count) or 1 }
    end
  end
  return out
end

local function extractShortEnchantName(fullName)
  if type(fullName) ~= "string" or fullName == "" then return "" end
  local afterDash = fullName:match("%s%-%s(.+)$") or fullName:match("：(.+)$")
  if type(afterDash) == "string" and afterDash ~= "" then
    return afterDash
  end
  return fullName
end

local function fallbackSpellDescription(spellID)
  if type(spellID) ~= "number" or spellID <= 0 then return nil end
  if type(_G.C_Spell) == "table" and type(_G.C_Spell.GetSpellDescription) == "function" then
    local ok, txt = pcall(_G.C_Spell.GetSpellDescription, spellID)
    if ok and type(txt) == "string" and txt ~= "" then return txt end
  end
  if type(_G.GetSpellDescription) == "function" then
    local ok, txt = pcall(_G.GetSpellDescription, spellID)
    if ok and type(txt) == "string" and txt ~= "" then return txt end
  end
  return nil
end

function API.CraftRecipesForItem(itemID)
  local id = tonumber(itemID)
  if not id or id <= 0 then return nil end
  local cached = craftRecipesMemo[id]
  if cached ~= nil then
    return cached ~= false and cached or nil
  end
  local DS = getDS()
  if not DS then return nil end
  local spells = DS.CraftIndex(id)
  if type(spells) ~= "table" or #spells == 0 then
    craftRecipesMemo[id] = false
    return nil
  end
  local out = {}
  for i = 1, #spells do
    local sid = tonumber(spells[i])
    local slug = sid and DS.RecipeProfession(sid) or nil
    if sid and slug then
      local bucket = DS.EnsureRecipes(slug)
      local rec = type(bucket) == "table" and type(bucket.recipes) == "table" and bucket.recipes[sid] or nil
      if type(rec) == "table" and rec.availability == "live" then
        out[#out + 1] = {
          slug = slug,
          spellID = sid,
          count = tonumber(rec.outputCountMin) or 1,
          learnedAt = tonumber(rec.learnedAt) or 0,
          mats = copyReagentsAsPairs(rec.reagents),
        }
      end
    end
  end
  if #out == 0 then
    craftRecipesMemo[id] = false
    return nil
  end
  craftRecipesMemo[id] = out
  return out
end

local recipesUsingMemo = nil

local function buildRecipesUsing()
  if recipesUsingMemo then return recipesUsingMemo end
  local idx = {}
  local DS = getDS()
  if DS and type(DS.RecipeProfessions) == "function" and type(DS.EnsureRecipes) == "function" then
    local slugs = DS.RecipeProfessions() or {}
    for i = 1, #slugs do
      local slug = slugs[i]
      local got = DS.EnsureRecipes(slug)
      local bucket = type(got) == "table" and got or nil
      local recipes = type(bucket) == "table" and bucket.recipes or nil
      if type(recipes) == "table" then
        for sid, rec in pairs(recipes) do
          if type(rec) == "table" and rec.availability == "live" and type(rec.reagents) == "table" then
            local added = {}
            for j = 1, #rec.reagents do
              local m = rec.reagents[j]
              local iid = type(m) == "table" and (tonumber(m.itemID) or tonumber(m[1])) or nil
              if iid and iid > 0 and not added[iid] then
                added[iid] = true
                local list = idx[iid]
                if not list then list = {}; idx[iid] = list end
                list[#list + 1] = {
                  slug = slug,
                  spellID = tonumber(sid) or sid,
                  outputItemID = tonumber(rec.outputItemID) or 0,
                  count = tonumber(rec.outputCountMin) or 1,
                  learnedAt = tonumber(rec.learnedAt) or 0,
                  orange = tonumber(rec.orange) or 0,
                  yellow = tonumber(rec.yellow) or 0,
                  green = tonumber(rec.green) or 0,
                  grey = tonumber(rec.grey) or 0,
                  qty = tonumber(m.count) or tonumber(m[2]) or 1,
                }
              end
            end
          end
        end
      end
    end
  end
  for _, list in pairs(idx) do
    table.sort(list, function(a, b)
      if (a.orange or 0) ~= (b.orange or 0) then return (a.orange or 0) < (b.orange or 0) end
      if (a.yellow or 0) ~= (b.yellow or 0) then return (a.yellow or 0) < (b.yellow or 0) end
      if (a.green or 0) ~= (b.green or 0) then return (a.green or 0) < (b.green or 0) end
      if (a.grey or 0) ~= (b.grey or 0) then return (a.grey or 0) < (b.grey or 0) end
      return (a.spellID or 0) < (b.spellID or 0)
    end)
  end
  recipesUsingMemo = idx
  return idx
end

function API.RecipesUsingItem(itemID)
  local id = tonumber(itemID)
  if not id or id <= 0 then return nil end
  local list = buildRecipesUsing()[id]
  if type(list) ~= "table" or #list == 0 then return nil end
  return list
end

local gatherLocsMemo = nil

local function buildGatherLocs()
  if gatherLocsMemo then return gatherLocsMemo end
  local idx = {}
  local DS = getDS()
  if DS and type(DS.GatheringGuide) == "function" then
    local slugs = { "herbalism", "mining", "skinning" }
    for si = 1, #slugs do
      local slug = slugs[si]
      local gg = DS.GatheringGuide(slug)
      local bands = type(gg) == "table" and gg.bands or nil
      if type(bands) == "table" then
        for bi = 1, #bands do
          local b = bands[bi]
          if type(b) == "table" and type(b.itemIDs) == "table" and type(b.zones) == "table" then
            local zones = {}
            for zi = 1, #b.zones do
              local z = b.zones[zi]
              local aid = type(z) == "table" and tonumber(z.areaID or z[1]) or nil
              if aid and aid > 0 then
                zones[#zones + 1] = { areaID = aid, count = tonumber(z.count) or tonumber(z[2]) or 0 }
              end
            end
            if #zones > 0 then
              for ii = 1, #b.itemIDs do
                local iid = tonumber(b.itemIDs[ii])
                if iid and iid > 0 then
                  local list = idx[iid]
                  if not list then list = {}; idx[iid] = list end
                  list[#list + 1] = {
                    slug = slug,
                    minSkill = tonumber(b.minSkill) or 0,
                    maxSkill = tonumber(b.maxSkill) or 0,
                    mobLevelMin = tonumber(b.mobLevelMin),
                    mobLevelMax = tonumber(b.mobLevelMax),
                    zones = zones,
                  }
                end
              end
            end
          end
        end
      end
    end
  end
  for _, list in pairs(idx) do
    table.sort(list, function(a, b)
      if (a.minSkill or 0) ~= (b.minSkill or 0) then return (a.minSkill or 0) < (b.minSkill or 0) end
      return tostring(a.slug) < tostring(b.slug)
    end)
  end
  gatherLocsMemo = idx
  return idx
end

function API.GatherLocations(itemID)
  local id = tonumber(itemID)
  if not id or id <= 0 then return nil end
  local list = buildGatherLocs()[id]
  if type(list) ~= "table" or #list == 0 then return nil end
  return list
end

function API.EnchantEntries()
  local DS = getDS()
  if not DS then return {} end
  local curLoc = type(DS.GetLocale) == "function" and DS.GetLocale() or "default"
  if enchantEntriesMemo and enchantEntriesLocale == curLoc then
    return enchantEntriesMemo
  end
  local bucket = DS.EnsureRecipes("enchanting")
  local recipes = type(bucket) == "table" and type(bucket.recipes) == "table" and bucket.recipes or nil
  if not recipes then return {} end
  local sids = {}
  for sid, rec in pairs(recipes) do
    if type(sid) == "number" and type(rec) == "table"
       and rec.availability == "live" and rec.outputKind == "enchant"
       and type(rec.enchantSlot) == "string" and rec.enchantSlot ~= "" then
      sids[#sids + 1] = sid
    end
  end
  table.sort(sids)
  local out = {}
  for i = 1, #sids do
    local sid = sids[i]
    local rec = recipes[sid]
    local fullName = DS.RawText("spell", sid) or DS.SpellName(sid) or ""
    local eff = (type(DS.SpellEffect) == "function" and DS.SpellEffect(sid))
      or DS.RawText("spell_effect", sid)
      or fallbackSpellDescription(sid)
      or ""
    out[#out + 1] = {
      spellID = sid,
      enchantSlot = rec.enchantSlot,
      name = fullName,
      shortName = extractShortEnchantName(fullName),
      effect = eff,
      learnedAt = tonumber(rec.learnedAt) or nil,
      mats = copyReagentsAsPairs(rec.reagents),
    }
  end
  enchantEntriesMemo = out
  enchantEntriesLocale = curLoc
  return out
end

function API.ArmorKitEntries()
  local DS = getDS()
  if not DS then return {} end
  local curLoc = type(DS.GetLocale) == "function" and DS.GetLocale() or "default"
  if armorKitEntriesMemo and armorKitEntriesLocale == curLoc then
    return armorKitEntriesMemo
  end
  local bucket = DS.EnsureRecipes("leatherworking")
  local recipes = type(bucket) == "table" and type(bucket.recipes) == "table" and bucket.recipes or nil
  if not recipes then return {} end
  local sids = {}
  for sid, rec in pairs(recipes) do
    if type(sid) == "number" and type(rec) == "table"
       and rec.availability == "live" and rec.categoryKey == "armor_kits"
       and type(rec.outputItemID) == "number" and rec.outputItemID > 0 then
      sids[#sids + 1] = sid
    end
  end
  table.sort(sids)
  local out = {}
  for i = 1, #sids do
    local sid = sids[i]
    local rec = recipes[sid]
    local iid = rec.outputItemID
    local eff = (type(DS.SpellEffect) == "function" and DS.SpellEffect(sid))
      or DS.RawText("spell_effect", sid)
      or fallbackSpellDescription(sid)
      or ""
    local reqIlvl = type(rec.stats) == "table" and tonumber(rec.stats.reqItemLevel) or nil
    out[#out + 1] = {
      spellID = sid,
      itemID = iid,
      name = DS.RawText("item", iid) or DS.ItemName(iid) or "",
      effect = eff,
      learnedAt = tonumber(rec.learnedAt) or nil,
      reqItemLevel = reqIlvl,
      mats = copyReagentsAsPairs(rec.reagents),
    }
  end
  armorKitEntriesMemo = out
  armorKitEntriesLocale = curLoc
  return out
end

function API.PatternIndex()
  local fn = pickExportFn("PatternIndex")
  if fn then
    return fn()
  end
  local DS = getDS()
  if not DS then return {} end
  local out = {}
  local slugs = DS.RecipeProfessions()
  for i = 1, #slugs do
    local slug = slugs[i]
    local bucket = DS.EnsureRecipes(slug)
    if type(bucket) == "table" and type(bucket.recipes) == "table" then
      local spellIDs = {}
      for spellID, recipe in pairs(bucket.recipes) do
        if type(spellID) == "number" and type(recipe) == "table" and recipe.availability == "live" then
          spellIDs[#spellIDs + 1] = spellID
        end
      end
      table.sort(spellIDs)
      for j = 1, #spellIDs do
        local spellID = spellIDs[j]
        local recipe = bucket.recipes[spellID]
        local tids = {}
        local lr = type(DS.LearningRoutes) == "function" and DS.LearningRoutes(spellID) or nil
        if type(lr) == "table" and type(lr.routes) == "table" then
          local seenTid = {}
          for k = 1, #lr.routes do
            local route = lr.routes[k]
            if type(route) == "table" and route.kind == "item" and type(route.teachingItemID) == "number" and not seenTid[route.teachingItemID] then
              seenTid[route.teachingItemID] = true
              tids[#tids + 1] = route.teachingItemID
            end
          end
        end
        local tid = tids[1]
        local compatMats = {}
        for k = 1, #(recipe.reagents or {}) do
          local m = recipe.reagents[k]
          if type(m) == "table" and type(m.itemID) == "number" then
            compatMats[#compatMats + 1] = { m.itemID, m.count or 1 }
          end
        end
        local compatR = {
          [1] = spellID,
          [2] = recipe.outputItemID,
          [3] = recipe.outputCountMin or 1,
          [7] = recipe.learnedAt,
          [12] = compatMats,
          [13] = tid,
        }
        local entry = {
          spellID = spellID,
          itemID = recipe.outputItemID,
          outputItemID = recipe.outputItemID,
          profession = slug,
          recipe = recipe,
          teachingItemID = tid,
          teachingItemIDs = tids,
          pid = tid,
          r = compatR,
        }
        for k = 1, #tids do
          local t = tids[k]
          if not out[t] then
            out[t] = entry
          end
        end
        if type(recipe.outputItemID) == "number" and not out[recipe.outputItemID] then
          out[recipe.outputItemID] = entry
        end
        if not out[spellID] then
          out[spellID] = entry
        end
      end
    end
  end
  return out
end

function API.CrateByItem(id)
  local DS = getDS()
  return DS and DS.Crate(id) or nil
end

function API.CratesList()
  local DS = getDS()
  if not DS then return {} end
  local out = {}
  for _, crate in pairs(DS.Crates()) do
    if type(crate) == "table" then
      out[#out + 1] = crate
    end
  end
  table.sort(out, function(a, b)
    return (a.itemID or 0) < (b.itemID or 0)
  end)
  return out
end

function API.CrateOf(id)
  local fn = pickExportFn("CrateOf")
  if fn then
    return fn(id)
  end
  local DS = getDS()
  if not DS or type(id) ~= "number" then return nil end
  local direct = DS.Crate(id)
  if direct then return direct end
  for _, crate in pairs(DS.Crates()) do
    if type(crate) == "table" and type(crate.options) == "table" then
      for i = 1, #crate.options do
        if crate.options[i].itemID == id then
          return crate
        end
      end
    end
  end
  return nil
end

function API.CrateIcon()
  local DS = getDS()
  if not DS then return nil end
  local firstID
  for id in pairs(DS.Crates()) do
    if not firstID or id < firstID then firstID = id end
  end
  if not firstID then return nil end
  local b = getBridge()
  if b and type(b.ItemIcon) == "function" then
    local fb = type(b.Const) == "function" and b.Const("FALLBACK_ICON") or nil
    local tex = b.ItemIcon(firstID)
    if tex and tex ~= "" and tex ~= fb then return tex end
  end
  if type(_G.C_Item) == "table" and type(_G.C_Item.GetItemIconByID) == "function" then
    local ok, tex = pcall(_G.C_Item.GetItemIconByID, firstID)
    if ok and tex and tex ~= "" then return tex end
  end
  local item = DS.Item(firstID)
  if type(item) == "table" then
    local tex = normalizeIconTexture(item.icon)
    if tex then return tex end
  end
  return nil
end

function API.WritsList()
  local DS = getDS()
  if not DS then return {} end
  local out = {}
  for _, writ in pairs(DS.Writs()) do
    if type(writ) == "table" then
      out[#out + 1] = writ
    end
  end
  table.sort(out, function(a, b)
    return (a.questID or 0) < (b.questID or 0)
  end)
  return out
end

function API.WritOf(itemID)
  local fn = pickExportFn("WritOf")
  if fn then
    return fn(itemID)
  end
  local DS = getDS()
  if not DS or type(itemID) ~= "number" then return nil end
  return DS.WritByItem(itemID) or DS.Writ(itemID) or DS.WritByTarget(itemID)
end

function API.WritDone(questID)
  local fn = pickExportFn("WritDone")
  if fn then
    return fn(questID)
  end
  if type(questID) ~= "number" then return nil end
  local cq = _G.C_QuestLog
  if type(cq) == "table" and type(cq.IsQuestFlaggedCompleted) == "function" then
    local ok, done = pcall(cq.IsQuestFlaggedCompleted, questID)
    if ok then return done and true or nil end
  end
  if type(_G.IsQuestFlaggedCompleted) == "function" then
    local ok, done = pcall(_G.IsQuestFlaggedCompleted, questID)
    if ok then return done and true or nil end
  end
  return nil
end

function API.WritTurnInOf(id)
  local fn = pickExportFn("WritTurnInOf")
  if fn then
    return fn(id)
  end
  local DS = getDS()
  if not DS or type(id) ~= "number" then return nil end
  local writ = (DS.Writ and DS.Writ(id))
    or (DS.WritByItem and DS.WritByItem(id))
    or (DS.WritByTarget and DS.WritByTarget(id))
  if not writ or type(writ.questID) ~= "number" then return nil end
  local q = DS.Quest and DS.Quest(writ.questID)
  if not q then return nil end
  local areaID = (type(q.areaID) == "number" and q.areaID > 0) and q.areaID or nil
  local uiMapID = (type(q.uiMapID) == "number" and q.uiMapID > 0) and q.uiMapID or nil
  local npcID, npcName, x, y = nil, nil, nil, nil
  local endNpcs = type(q.endNpcIDs) == "table" and q.endNpcIDs or nil
  if endNpcs and #endNpcs > 0 then
    for i = 1, #endNpcs do
      local nid = endNpcs[i]
      if type(nid) == "number" and nid > 0 then
        local npc = DS.Npc and DS.Npc(nid)
        local rawNpc = DS.RawText and DS.RawText("npc", nid) or nil
        if not npcID then
          npcID = nid
          npcName = (type(rawNpc) == "string" and rawNpc ~= "") and rawNpc or nil
        end
        local spawns = npc and type(npc.spawns) == "table" and npc.spawns or nil
        local sp = spawns and spawns[1] or nil
        if type(sp) == "table" then
          npcID = nid
          if type(rawNpc) == "string" and rawNpc ~= "" then npcName = rawNpc end
          if type(sp.areaID) == "number" and sp.areaID > 0 then areaID = sp.areaID end
          if type(sp.uiMapID) == "number" and sp.uiMapID > 0 then uiMapID = sp.uiMapID end
          if type(sp.x) == "number" and type(sp.y) == "number" then x, y = sp.x, sp.y end
          break
        end
      end
    end
  end
  if not uiMapID and areaID and DS.Zone then
    local z = DS.Zone(areaID)
    if type(z) == "table" and type(z.uiMapID) == "number" and z.uiMapID > 0 then
      uiMapID = z.uiMapID
    end
  end
  local zoneName = (areaID and DS.RawText and DS.RawText("zone", areaID)) or nil
  if not (areaID or uiMapID or npcID or zoneName) then return nil end
  return {
    questID = writ.questID,
    areaID = areaID,
    uiMapID = uiMapID,
    zoneName = zoneName,
    npcID = npcID,
    npcName = npcName,
    x = x,
    y = y,
  }
end

function API.WritTurnInZone(targetID)
  local info = API.WritTurnInOf(targetID)
  if not info then return nil end
  return info.areaID or info.uiMapID, info.uiMapID
end

function API.WritZoneOf(targetID)
  local fn = pickExportFn("WritZoneOf")
  if fn then
    return fn(targetID)
  end
  return API.WritTurnInZone(targetID)
end

local function isTeachingItem(e, id)
  if id == e.pid or id == e.teachingItemID then return true end
  local tids = type(e.teachingItemIDs) == "table" and e.teachingItemIDs or nil
  if tids then
    for i = 1, #tids do
      if tids[i] == id then return true end
    end
  end
  return false
end

function API.WritNeedOf(id, title)
  local fn = pickExportFn("WritNeedOf")
  if fn then
    return fn(id, title)
  end
  local DS = getDS()
  if not DS or type(id) ~= "number" then return nil end
  if DS.WritByTarget(id) then
    return id, false
  end
  local byItem = DS.WritByItem(id)
  if byItem then
    return byItem.targetItemID, true
  end
  local idx = API.PatternIndex()
  local e = type(idx) == "table" and idx[id] or nil
  if type(e) == "table" and e.pid then
    if not isTeachingItem(e, id) then
      local pname = API.ItemName(e.pid)
      if not (title == nil or title == "" or title == pname) then
        return nil
      end
    end
    local prod = e.itemID or e.outputItemID or (e.r and e.r[2])
    if type(prod) == "number" and prod ~= id and DS.WritByTarget(prod) then
      return prod, false
    end
  end
  return nil
end

function API.PlunderByItem(id)
  local DS = getDS()
  return DS and DS.Plunder(id) or nil
end

local function normalizeFaction(raw)
  if raw == "A" or raw == "Alliance" then return "A" end
  if raw == "H" or raw == "Horde" then return "H" end
  if raw == "N" or raw == "Neutral" then return "N" end
  return nil
end

local function resolvePlayerFaction(ctx)
  if type(ctx) == "table" then
    if ctx.faction ~= nil then
      return normalizeFaction(ctx.faction)
    end
    if ctx.strict == true then
      return nil
    end
  end
  if type(_G.UnitFactionGroup) == "function" then
    local ok, f = pcall(_G.UnitFactionGroup, "player")
    if ok then return normalizeFaction(f) end
  end
  return nil
end

local function scanVendorPrice(itemID, ctx, pureUnlimitedOnly)
  local DS = getDS()
  local Cond = getCond()
  if not DS or not Cond or type(itemID) ~= "number" then return nil end
  local vo = DS.VendorOffers(itemID)
  if type(vo) ~= "table" or type(vo.offers) ~= "table" then return nil end

  local playerFaction = resolvePlayerFaction(ctx)
  local bestPure, bestMixed
  for i = 1, #vo.offers do
    local offer = vo.offers[i]
    if type(offer) == "table" and offer.maxStock ~= 0 and type(offer.priceCopper) == "number" and offer.priceCopper >= 0 then
      local isPure = (type(offer.currencies) ~= "table" or #offer.currencies == 0)
        and (type(offer.costItems) ~= "table" or #offer.costItems == 0)
        and offer.hasExtendedCost ~= true
      local stockOk = (not pureUnlimitedOnly) or (offer.maxStock == -1 and isPure)
      if stockOk then
        local npc = type(offer.npcID) == "number" and DS.Npc(offer.npcID) or nil
        local npcFaction = npc and normalizeFaction(npc.faction) or nil
        local npcOk = true
        if playerFaction and (npcFaction == "A" or npcFaction == "H") and playerFaction ~= npcFaction then
          npcOk = false
        end
        if npcOk and npc and type(npc.accessConditions) == "table" and #npc.accessConditions > 0 then
          npcOk = Cond.IsMet(npc.accessConditions, ctx)
        end
        local offerOk = true
        if npcOk and type(offer.conditions) == "table" and #offer.conditions > 0 then
          offerOk = Cond.IsMet(offer.conditions, ctx)
        end
        if npcOk and offerOk then
          local bundle = (type(offer.bundleSize) == "number" and offer.bundleSize >= 1) and offer.bundleSize or 1
          local unit = offer.priceCopper / bundle
          local cand = {
            priceCopper = offer.priceCopper,
            unitCopper = unit,
            bundleSize = bundle,
            npcID = offer.npcID,
            optionIndex = offer.optionIndex,
            currencies = offer.currencies,
            costItems = offer.costItems,
            maxStock = offer.maxStock,
            priceVerified = offer.priceVerified == true,
            offer = offer,
          }
          if isPure then
            if not bestPure or cand.unitCopper < bestPure.unitCopper then
              bestPure = cand
            end
          elseif not pureUnlimitedOnly then
            if not bestMixed or cand.unitCopper < bestMixed.unitCopper then
              bestMixed = cand
            end
          end
        end
      end
    end
  end
  if pureUnlimitedOnly then return bestPure end
  return bestPure or bestMixed
end

function API.VendorPrice(itemID, ctx)
  local pricing = delegates.pricing
  if pricing and type(pricing.VendorPrice) == "function" then
    return pricing.VendorPrice(itemID, ctx)
  end
  return scanVendorPrice(itemID, ctx, false)
end

function API.AHPriceOf(itemID, ctx)
  if type(itemID) ~= "number" then return nil end
  if type(ctx) == "table" and type(ctx.ahPrices) == "table" and type(ctx.ahPrices[itemID]) == "number" then
    return ctx.ahPrices[itemID]
  end
  local pricing = delegates.pricing
  if pricing and type(pricing.AHPriceOf) == "function" then
    return pricing.AHPriceOf(itemID, ctx)
  end
  return nil
end

function API.EffectiveCost(itemID, qtyOrCtx, ctxOrNil)
  if type(itemID) ~= "number" then return nil end
  local qty, ctx
  if type(qtyOrCtx) == "table" and ctxOrNil == nil then
    qty, ctx = 1, qtyOrCtx
  else
    qty = tonumber(qtyOrCtx) or 1
    ctx = ctxOrNil
  end
  if qty <= 0 then return 0 end

  local pricing = delegates.pricing
  if pricing and type(pricing.EffectiveCost) == "function" then
    return pricing.EffectiveCost(itemID, qty, ctx)
  end

  local vendorUnit = nil
  if pricing and type(pricing.UnlimitedVendorUnit) == "function" then
    vendorUnit = pricing.UnlimitedVendorUnit(itemID, ctx)
  else
    local vp = scanVendorPrice(itemID, ctx, true)
    if vp and type(vp.unitCopper) == "number" then
      vendorUnit = vp.unitCopper
    end
  end
  local ahUnit = API.AHPriceOf(itemID, ctx)
  if type(ahUnit) ~= "number" or ahUnit <= 0 or ahUnit >= math.huge then ahUnit = nil end
  local bestUnit
  if type(vendorUnit) == "number" and type(ahUnit) == "number" then
    bestUnit = math.min(vendorUnit, ahUnit)
  elseif type(vendorUnit) == "number" then
    bestUnit = vendorUnit
  elseif type(ahUnit) == "number" then
    bestUnit = ahUnit
  end
  if not bestUnit then return nil end
  return bestUnit * qty
end

function API.MatPriceOf(itemID, ctx)
  local pricing = delegates.pricing
  if pricing and type(pricing.MatPriceOf) == "function" then
    return pricing.MatPriceOf(itemID, ctx)
  end
  return API.EffectiveCost(itemID, 1, ctx)
end

function API.NPCSellPriceOf(itemID)
  local pricing = delegates.pricing
  if pricing and type(pricing.NPCSellPriceOf) == "function" then
    return pricing.NPCSellPriceOf(itemID)
  end
  local DS = getDS()
  local item = DS and DS.Item(itemID) or nil
  return item and item.sellPriceCopper or nil
end

function API.AHAvailable()
  local pricing = delegates.pricing
  if pricing and type(pricing.Available) == "function" then
    local ok, v = pcall(pricing.Available)
    return (ok and v) and true or false
  end
  local ra = ns.ProfRouteAuto or (type(gns) == "table" and gns.ProfRouteAuto) or nil
  if ra and type(ra.Available) == "function" then
    local ok, v = pcall(ra.Available)
    return (ok and v) and true or false
  end
  return false
end

local function fallbackMoneyStr(copper)
  local v = tonumber(copper)
  if not v then return "—" end
  local sign = v < 0 and "-" or ""
  local a = math.floor(math.abs(v) + 0.5)
  local g = math.floor(a / 10000)
  local s = math.floor(a / 100) % 100
  local c = a % 100
  if g > 0 then
    return string.format("%s%dg %ds", sign, g, s)
  elseif s > 0 then
    return string.format("%s%ds %dc", sign, s, c)
  end
  return string.format("%s%dc", sign, c)
end

function API.MoneyStr(copper, opt)
  local pricing = delegates.pricing
  if pricing and type(pricing.MoneyStr) == "function" then
    local ok, s = pcall(pricing.MoneyStr, copper, opt)
    if ok and type(s) == "string" then return s end
  end
  local ra = ns.ProfRouteAuto or (type(gns) == "table" and gns.ProfRouteAuto) or nil
  if ra and type(ra.MoneyStr) == "function" then
    local ok, s = pcall(ra.MoneyStr, copper, opt)
    if ok and type(s) == "string" then return s end
  end
  return fallbackMoneyStr(copper)
end

function API.MoneyStrTip(copper)
  local pricing = delegates.pricing
  if pricing and type(pricing.MoneyStrTip) == "function" then
    local ok, s = pcall(pricing.MoneyStrTip, copper)
    if ok and type(s) == "string" then return s end
  end
  local ra = ns.ProfRouteAuto or (type(gns) == "table" and gns.ProfRouteAuto) or nil
  if ra and type(ra.MoneyStrTip) == "function" then
    local ok, s = pcall(ra.MoneyStrTip, copper)
    if ok and type(s) == "string" then return s end
  end
  return fallbackMoneyStr(copper)
end

function API.MatListCost(mats, ctx)
  local pricing = delegates.pricing
  if pricing and type(pricing.MatListCost) == "function" then
    return pricing.MatListCost(mats, ctx)
  end
  local ra = ns.ProfRouteAuto or (type(gns) == "table" and gns.ProfRouteAuto) or nil
  if ra and type(ra.MatListCost) == "function" then
    return ra.MatListCost(mats, ctx)
  end
  if type(mats) ~= "table" then return 0, 0 end
  local total, unpriced = 0, 0
  for i = 1, #mats do
    local m = mats[i]
    local id = type(m) == "table" and tonumber(m[1]) or tonumber(m)
    local cnt = type(m) == "table" and (tonumber(m[2]) or 1) or 1
    if id and id > 0 then
      local unit = API.MatPriceOf(id, ctx)
      if type(unit) == "number" and unit > 0 then
        total = total + unit * cnt
      else
        unpriced = unpriced + 1
      end
    end
  end
  return total, unpriced
end

function API.OnPricesChanged(fn)
  if type(fn) ~= "function" then return end
  local pricing = delegates.pricing
  if pricing and type(pricing.OnPricesChanged) == "function" then
    return pricing.OnPricesChanged(fn)
  end
  local ra = ns.ProfRouteAuto or (type(gns) == "table" and gns.ProfRouteAuto) or nil
  if ra and type(ra.OnPricesChanged) == "function" then
    return ra.OnPricesChanged(fn)
  end
end

function API.FullScanSnapshotStatus()
  local scanner = ns.ProfAuctionScanner or (type(gns) == "table" and gns.ProfAuctionScanner) or nil
  if scanner and type(scanner.FullScanSnapshotStatus) == "function" then
    local ok, snap = pcall(scanner.FullScanSnapshotStatus)
    if ok then return snap end
  end
  return nil
end

function API.OnAuctionDataChanged(fn)
  if type(fn) ~= "function" then return end
  local scanner = ns.ProfAuctionScanner or (type(gns) == "table" and gns.ProfAuctionScanner) or nil
  if scanner and type(scanner.OnChanged) == "function" then
    return scanner.OnChanged(fn)
  end
end

function API.ImportShoppingList(listName, items)
  local se = ns.ProfShoppingExport or (type(gns) == "table" and gns.ProfShoppingExport) or nil
  if se and type(se.DoImport) == "function" then
    return se.DoImport(listName, items)
  end
  local scanner = ns.ProfAuctionScanner or (type(gns) == "table" and gns.ProfAuctionScanner) or nil
  if scanner and type(scanner.DoImport) == "function" then
    return scanner.DoImport(listName, items)
  end
  return false
end

function API.MeasureTextWidth(text, fontSize)
  local ui = delegates.ui
  if ui and type(ui.TextW) == "function" then
    local ok, w = pcall(ui.TextW, text, fontSize or 14)
    if ok and type(w) == "number" and w > 0 then return w end
  end
  return #tostring(text or "") * (tonumber(fontSize) or 14) * 0.55
end

function API.InvalidatePricing()
  local pricing = delegates.pricing
  if pricing and type(pricing.Invalidate) == "function" then
    pcall(pricing.Invalidate)
  end
  local solver = delegates.solver
  if solver and type(solver.Invalidate) == "function" then
    pcall(solver.Invalidate)
  end
end

function API.ActiveCooldownAlerts()
  local cdwatch = delegates.cdwatch
  if cdwatch and type(cdwatch.TodoList) == "function" then
    local ok, list = pcall(cdwatch.TodoList)
    if ok and type(list) == "table" then return list end
  end
  return {}
end

function API.RefreshLearningObservations(...)
  local exec = delegates.execution
  if exec and type(exec.RefreshLearningObservations) == "function" then
    return exec.RefreshLearningObservations(...)
  end
  local eco = ns.ProfEconomy or (type(gns) == "table" and gns.ProfEconomy) or nil
  if eco and type(eco.RefreshLearningObservations) == "function" then
    return eco.RefreshLearningObservations(...)
  end
  local learning = delegates.learning
  if learning and type(learning.Refresh) == "function" then
    return learning.Refresh(...)
  end
  return nil
end

function API.ItemName(itemID)
  if type(itemID) ~= "number" then return "", false end
  local memo = itemNameMemo[itemID]
  if memo then return memo[1], memo[2] end

  local DS = getDS()
  local name = DS and DS.RawText("item", itemID) or nil
  if type(name) == "string" and name ~= "" then
    itemNameMemo[itemID] = { name, true }
    return name, true
  end
  if type(_G.C_Item) == "table" and type(_G.C_Item.GetItemNameByID) == "function" then
    local ok, n = pcall(_G.C_Item.GetItemNameByID, itemID)
    if ok and type(n) == "string" and n ~= "" then
      itemNameMemo[itemID] = { n, true }
      return n, true
    end
  end
  if type(_G.GetItemInfo) == "function" then
    local ok, n = pcall(_G.GetItemInfo, itemID)
    if ok and type(n) == "string" and n ~= "" then
      itemNameMemo[itemID] = { n, true }
      return n, true
    end
  end
  return "#" .. tostring(itemID), false
end

function API.ResetItemNameMemo(_hard)
  for k in pairs(itemNameMemo) do
    itemNameMemo[k] = nil
  end
  local ex = delegates.exports
  if ex and type(ex.ResetItemNameMemo) == "function" then
    pcall(ex.ResetItemNameMemo, _hard)
  end
  local ui = delegates.ui
  if ui and type(ui.ResetItemNameMemo) == "function" and (not ex or ui.ResetItemNameMemo ~= ex.ResetItemNameMemo) then
    pcall(ui.ResetItemNameMemo, _hard)
  end
end

function API.ProfKnows(itemID)
  local fn = pickExportFn("ProfKnows")
  if fn then
    return fn(itemID) == true
  end
  local DS = getDS()
  local Cond = getCond()
  local spells = DS and DS.CraftIndex(itemID) or nil
  if type(spells) == "table" and Cond then
    for i = 1, #spells do
      if Cond.Evaluate({ kind = "ability", spellID = spells[i] }) == true then
        return true
      end
    end
  end
  return false
end

function API.ProductCraftTitle(itemID)
  local fn = pickExportFn("ProductCraftTitle")
  if fn then
    return fn(itemID)
  end
  local slug = API.CraftProfessionOf(itemID)
  if not slug then return nil end
  local DS = getDS()
  return DS and DS.ProfessionName(slug) or slug
end

function API.PatternTipLines(id, title)
  local fn = pickExportFn("PatternTipLines")
  if fn then
    return fn(id, title)
  end
  return nil
end

function API.ProductTipLines(id, title)
  local fn = pickExportFn("ProductTipLines")
  if fn then
    return fn(id, title)
  end
  return nil
end

function API.CrateTipLines(id)
  local fn = pickExportFn("CrateTipLines")
  if fn then
    return fn(id)
  end
  return nil
end

function API.WritTipLines(id)
  local fn = pickExportFn("WritTipLines")
  if fn then
    return fn(id)
  end
  return nil
end

function API.CrateNeedLines(id, title)
  local fn = pickExportFn("CrateNeedLines")
  if fn then
    return fn(id, title)
  end
  return nil
end

function API.WritNeedLines(id, title)
  local fn = pickExportFn("WritNeedLines")
  if fn then
    return fn(id, title)
  end
  return nil
end

function API.Build(page)
  local ui = delegates.ui
  if ui and type(ui.Build) == "function" then return ui.Build(page) end
end

function API.Open()
  local ui = delegates.ui
  if ui and type(ui.Open) == "function" then return ui.Open() end
end

function API.Refresh()
  local ui = delegates.ui
  if ui and type(ui.Refresh) == "function" then return ui.Refresh() end
end

function API.Show(slug, tab, subTab)
  local ui = delegates.ui
  if ui and type(ui.Show) == "function" then return ui.Show(slug, tab, subTab) end
end

function API.OnItemData(itemID)
  local ui = delegates.ui
  if ui and type(ui.OnItemData) == "function" then return ui.OnItemData(itemID) end
end

function API.CraftNow(spellID)
  local ui = delegates.ui
  if ui and type(ui.CraftNow) == "function" then return ui.CraftNow(spellID) end
end

function API.CraftPanelShown()
  local ui = delegates.ui
  if ui and type(ui.CraftPanelShown) == "function" then return ui.CraftPanelShown() end
  return false
end

function API.CraftPanelSlug()
  local ui = delegates.ui
  if ui and type(ui.CraftPanelSlug) == "function" then return ui.CraftPanelSlug() end
  return nil
end

function API.Fit(s, fs, maxw)
  local ui = delegates.ui
  if ui and type(ui.Fit) == "function" then return ui.Fit(s, fs, maxw) end
  return s
end

function API.HoverRow()
  local ui = delegates.ui
  if ui and type(ui.HoverRow) == "function" then return ui.HoverRow() end
  return ui and ui.hoverRow or nil
end

function API.WrapRenderForProfile(wrapper)
  local ui = delegates.ui
  if ui and type(ui.WrapRenderForProfile) == "function" then
    return ui.WrapRenderForProfile(wrapper)
  end
  return nil
end

function API.MarketWatchlistMeta()
  local DS = getDS()
  return (DS and type(DS.MarketWatchlistMeta) == "function" and DS.MarketWatchlistMeta()) or { schemaVersion = 1, windowDays = 7, markets = {} }
end

function API.MarketWatchlistUpdatedAt()
  local DS = getDS()
  return (DS and type(DS.MarketWatchlistUpdatedAt) == "function" and DS.MarketWatchlistUpdatedAt()) or nil
end

function API.MarketWatchlist(marketKeyOrCode)
  local DS = getDS()
  return (DS and type(DS.MarketWatchlist) == "function" and DS.MarketWatchlist(marketKeyOrCode)) or {}
end

function API.MarketEasySellEntry(itemID, marketKeyOrCode)
  local DS = getDS()
  return (DS and type(DS.MarketEasySellEntry) == "function" and DS.MarketEasySellEntry(itemID, marketKeyOrCode)) or nil
end

function API.IsMarketEasySell(itemID, marketKeyOrCode)
  local DS = getDS()
  return (DS and type(DS.IsMarketEasySell) == "function" and DS.IsMarketEasySell(itemID, marketKeyOrCode)) or false
end

function API.GetExcludedRecoveryItems(slug)
  local rec = ns.ProfRecovery or (type(gns) == "table" and gns.ProfRecovery)
  if rec and type(rec.GetExcludedItems) == "function" then
    return rec.GetExcludedItems(slug)
  end
  local db = ns.ProfDB or (type(gns) == "table" and gns.ProfDB)
  if db and type(db.GetExcludedRecoveryItems) == "function" then
    return db.GetExcludedRecoveryItems(slug)
  end
  return {}
end

function API.IsExcludedRecoveryItem(slug, itemID)
  local rec = ns.ProfRecovery or (type(gns) == "table" and gns.ProfRecovery)
  if rec and type(rec.IsExcludedItem) == "function" then
    return rec.IsExcludedItem(slug, itemID)
  end
  local db = ns.ProfDB or (type(gns) == "table" and gns.ProfDB)
  if db and type(db.IsExcludedRecoveryItem) == "function" then
    return db.IsExcludedRecoveryItem(slug, itemID)
  end
  return false
end

function API.SetExcludedRecoveryItem(slug, itemID, excluded)
  local rec = ns.ProfRecovery or (type(gns) == "table" and gns.ProfRecovery)
  if rec and type(rec.SetExcludedItem) == "function" then
    return rec.SetExcludedItem(slug, itemID, excluded)
  end
  local db = ns.ProfDB or (type(gns) == "table" and gns.ProfDB)
  if db and type(db.SetExcludedRecoveryItem) == "function" then
    return db.SetExcludedRecoveryItem(slug, itemID, excluded)
  end
  return false
end

function API.ToggleExcludedRecoveryItem(slug, itemID)
  local rec = ns.ProfRecovery or (type(gns) == "table" and gns.ProfRecovery)
  if rec and type(rec.ToggleExcludedItem) == "function" then
    return rec.ToggleExcludedItem(slug, itemID)
  end
  local cur = API.IsExcludedRecoveryItem(slug, itemID)
  return API.SetExcludedRecoveryItem(slug, itemID, not cur)
end

function API.ResetRecoveryOverrides(slug)
  local rec = ns.ProfRecovery or (type(gns) == "table" and gns.ProfRecovery)
  if rec and type(rec.ResetOverrides) == "function" then
    return rec.ResetOverrides(slug)
  end
  local db = ns.ProfDB or (type(gns) == "table" and gns.ProfDB)
  if db and type(db.ResetRecoveryOverrides) == "function" then
    return db.ResetRecoveryOverrides(slug)
  end
  return false
end

function API.GetCustomRecoveryRecipes(slug)
  local rec = ns.ProfRecovery or (type(gns) == "table" and gns.ProfRecovery)
  if rec and type(rec.GetCustomRecipes) == "function" then
    return rec.GetCustomRecipes(slug)
  end
  local db = ns.ProfDB or (type(gns) == "table" and gns.ProfDB)
  if db and type(db.GetCustomRecoveryRecipes) == "function" then
    return db.GetCustomRecoveryRecipes(slug)
  end
  return {}
end

function API.IsCustomRecoveryRecipe(slug, spellID)
  local rec = ns.ProfRecovery or (type(gns) == "table" and gns.ProfRecovery)
  if rec and type(rec.IsCustomRecipe) == "function" then
    return rec.IsCustomRecipe(slug, spellID)
  end
  local db = ns.ProfDB or (type(gns) == "table" and gns.ProfDB)
  if db and type(db.IsCustomRecoveryRecipe) == "function" then
    return db.IsCustomRecoveryRecipe(slug, spellID)
  end
  return false
end

function API.SetCustomRecoveryRecipe(slug, spellID, enabled)
  local rec = ns.ProfRecovery or (type(gns) == "table" and gns.ProfRecovery)
  if rec and type(rec.SetCustomRecipe) == "function" then
    return rec.SetCustomRecipe(slug, spellID, enabled)
  end
  local db = ns.ProfDB or (type(gns) == "table" and gns.ProfDB)
  if db and type(db.SetCustomRecoveryRecipe) == "function" then
    return db.SetCustomRecoveryRecipe(slug, spellID, enabled)
  end
  return false
end

function API.ToggleCustomRecoveryRecipe(slug, spellID)
  local rec = ns.ProfRecovery or (type(gns) == "table" and gns.ProfRecovery)
  if rec and type(rec.ToggleCustomRecipe) == "function" then
    return rec.ToggleCustomRecipe(slug, spellID)
  end
  local cur = API.IsCustomRecoveryRecipe(slug, spellID)
  return API.SetCustomRecoveryRecipe(slug, spellID, not cur)
end

local function EnsureProfAPI()
  return API
end

ns.ProfAPI = API
ns.EnsureProfAPI = EnsureProfAPI
if type(gns) == "table" and gns ~= ns then
  gns.ProfAPI = API
  gns.EnsureProfAPI = EnsureProfAPI
end
