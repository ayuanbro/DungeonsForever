local ns = _G.DF_NS or {}

-- 仅英文客户端：给 SpellStore 补上游没有打包的英文数据（武器训练师、SpellExtra），
-- 并把英文技能书里残留的中文（种族、页签名）换成英文。中文/繁中客户端不加载本文件。
-- English client only: fills in the data upstream does not pack for English
-- (weapon masters, SpellExtra) and replaces the Chinese left in the English
-- spellbook payload (races, tab names). Not loaded on zhCN / zhTW clients.

local Store = ns.SpellStore
if not Store then return end

local function isEN()
    return type(DF_Locale) == "function" and DF_Locale() == "enUS"
end
if not isEN() then return end

local WEAPON_NPC = {
    [2704]  = "Hanashi",
    [11865] = "Buliwyf Stonehand",
    [11866] = "Ilyenia Moonfire",
    [11867] = "Woo Ping",
    [11868] = "Sayoc",
    [11869] = "Ansekhwa",
    [11870] = "Archibald",
    [13084] = "Bixi Wobblebonk",
}

local RACES = {
    ["人类"] = "Human",
    ["矮人"] = "Dwarf",
    ["侏儒"] = "Gnome",
    ["暗夜精灵"] = "Night Elf",
    ["高阶会天裔"] = "High Order Skyborne",
    ["兽人"] = "Orc",
    ["巨魔"] = "Troll",
    ["亡灵"] = "Undead",
}

local TABS = {
    ["理解"] = "Comprehension",
    ["坐骑"] = "Mounts",
}

local origExtra = Store.SpellExtra
function Store.SpellExtra()
    local v = origExtra()
    if not isEN() then return v end
    if type(v) ~= "table" then v = Store.Read("SPELLEXTRA-CN") end
    if type(v) == "table" and type(v.raceSide) == "table" then
        for cn, en in pairs(RACES) do
            if v.raceSide[cn] and not v.raceSide[en] then
                v.raceSide[en] = v.raceSide[cn]
            end
        end
    end
    return v
end

local origWeapon = Store.WeaponTraining
function Store.WeaponTraining()
    local v = origWeapon()
    if not isEN() then return v end
    if type(v) ~= "table" then v = Store.Read("WEAPON-CN") end
    if type(v) == "table" and type(v.skills) == "table" then
        for _, sk in pairs(v.skills) do
            if type(sk) == "table" and type(sk.trainers) == "table" then
                for _, tr in ipairs(sk.trainers) do
                    local name = tr.npc and WEAPON_NPC[tr.npc]
                    if name then tr.name = name end
                end
            end
        end
    end
    return v
end

local origClass = Store.SpellBookClass
function Store.SpellBookClass(cls)
    local v = origClass(cls)
    if not isEN() or type(v) ~= "table" or type(v.tabs) ~= "table" then return v end
    for _, tab in ipairs(v.tabs) do
        if type(tab) == "table" then
            if TABS[tab.name] then tab.name = TABS[tab.name] end
            if type(tab.spells) == "table" then
                for _, sp in ipairs(tab.spells) do
                    if type(sp) == "table" and type(sp.races) == "string" then
                        sp.races = (sp.races:gsub("[^/]+", RACES))
                    end
                end
            end
        end
    end
    return v
end
