local ns = _G.DF_NS or {}

ns.ClassTier = {
    meta = {
        patch = "1.60.1",
        level = 60,
        updated = "2026/12/20",
    },

    specs = {
        WARRIOR = {
            { key = "arms", name = "武器", nameEn = "Arms", icon = "Interface\\Icons\\ability_warrior_savageblow" },
            { key = "fury", name = "狂怒", nameEn = "Fury", icon = "Interface\\Icons\\ability_warrior_innerrage" },
            { key = "prot", name = "防护", nameEn = "Protection", icon = "Interface\\Icons\\ability_warrior_defensivestance" },
        },
        PALADIN = {
            { key = "holy", name = "神圣", nameEn = "Holy", icon = "Interface\\Icons\\Spell_Holy_HolyBolt" },
            { key = "prot", name = "防护", nameEn = "Protection", icon = "Interface\\Icons\\Spell_Holy_DevotionAura" },
            { key = "ret", name = "惩戒", nameEn = "Retribution", icon = "Interface\\Icons\\Spell_Holy_AuraOfLight" },
        },
        HUNTER = {
            { key = "bm", name = "兽王", nameEn = "Beast Mastery", icon = "Interface\\Icons\\Ability_Hunter_BeastTaming" },
            { key = "mm", name = "射击", nameEn = "Marksmanship", icon = "Interface\\Icons\\Ability_Marksmanship" },
            { key = "surv", name = "生存", nameEn = "Survival", icon = "Interface\\Icons\\Ability_Hunter_SwiftStrike" },
        },
        ROGUE = {
            { key = "assa", name = "奇袭", nameEn = "Assassination", icon = "Interface\\Icons\\ability_rogue_eviscerate" },
            { key = "combat", name = "战斗", nameEn = "Combat", icon = "Interface\\Icons\\ability_backstab" },
            { key = "sub", name = "敏锐", nameEn = "Subtlety", icon = "Interface\\Icons\\ability_stealth" },
        },
        PRIEST = {
            { key = "disc", name = "戒律", nameEn = "Discipline", icon = "Interface\\Icons\\spell_holy_wordfortitude" },
            { key = "holy", name = "神圣", nameEn = "Holy", icon = "Interface\\Icons\\spell_holy_guardianspirit" },
            { key = "shadow", name = "暗影", nameEn = "Shadow", icon = "Interface\\Icons\\spell_shadow_shadowwordpain" },
        },
        SHAMAN = {
            { key = "ele", name = "元素", nameEn = "Elemental", icon = "Interface\\Icons\\spell_nature_lightning" },
            { key = "enh", name = "增强", nameEn = "Enhancement", icon = "Interface\\Icons\\spell_nature_lightningshield" },
            { key = "resto", name = "恢复", nameEn = "Restoration", icon = "Interface\\Icons\\Spell_Nature_HealingWaveGreater" },
        },
        MAGE = {
            { key = "arcane", name = "奥术", nameEn = "Arcane", icon = "Interface\\Icons\\inv_misc_rune_03" },
            { key = "fire", name = "火焰", nameEn = "Fire", icon = "Interface\\Icons\\spell_fire_firebolt02" },
            { key = "frost", name = "冰霜", nameEn = "Frost", icon = "Interface\\Icons\\spell_frost_frostbolt02" },
        },
        WARLOCK = {
            { key = "affli", name = "痛苦", nameEn = "Affliction", icon = "Interface\\Icons\\spell_shadow_deathcoil" },
            { key = "demo", name = "恶魔", nameEn = "Demonology", icon = "Interface\\Icons\\spell_shadow_metamorphosis" },
            { key = "destro", name = "毁灭", nameEn = "Destruction", icon = "Interface\\Icons\\spell_shadow_rainoffire" },
        },
        DRUID = {
            { key = "balance", name = "平衡", nameEn = "Balance", icon = "Interface\\Icons\\spell_nature_starfall" },
            { key = "feral", name = "野性", nameEn = "Feral", icon = "Interface\\Icons\\ability_racial_bearform" },
            { key = "bear", name = "守护", nameEn = "Guardian", icon = "Interface\\Icons\\ability_druid_demoralizingroar" },
            { key = "resto", name = "恢复", nameEn = "Restoration", icon = "Interface\\Icons\\Spell_Nature_HealingTouch" },
        },
    },

    pages = {
        {
            key = "dps",
            intro = "本页对无限服的输出专精排名，依据伤害、增益与生存价值。",
            tiers = {
                { key = "S", specs = { { class = "ROGUE", spec = "sub" }, { class = "SHAMAN", spec = "enh" }, { class = "ROGUE", spec = "assa" } } },
                { key = "A", specs = { { class = "WARLOCK", spec = "affli" }, { class = "WARRIOR", spec = "arms" }, { class = "PALADIN", spec = "ret" }, { class = "WARRIOR", spec = "fury" }, { class = "ROGUE", spec = "combat" }, { class = "HUNTER", spec = "surv" }, { class = "HUNTER", spec = "mm" }, { class = "DRUID", spec = "feral" }, { class = "PRIEST", spec = "shadow" } } },
                { key = "B", specs = { { class = "SHAMAN", spec = "ele" }, { class = "HUNTER", spec = "bm" }, { class = "DRUID", spec = "balance" }, { class = "MAGE", spec = "arcane" }, { class = "WARLOCK", spec = "demo" }, { class = "MAGE", spec = "fire" }, { class = "WARLOCK", spec = "destro" } } },
                { key = "C", specs = { { class = "MAGE", spec = "frost" } } },
                { key = "D", specs = {} },
            },
            factors = {
                { "输出强度", "为队伍贡献的伤害量。" },
                { "增益价值", "为队友与团队带来的增益。" },
                { "非增益价值", "难以量化但关键时刻有用，例如临时充当坦克。" },
                { "可堆叠性", "队伍愿意带几个同专精。" },
                { "生存价值", "权重较小，但活着才有输出。" },
            },
            notes = {
                "榜单是依据专精、装备与推测的伤害做出的早期判断，之后很可能继续调整，只作讨论。",
                "所有输出专精都能打通全部内容，排在低档只是更吃力。",
                "S 档值得堆叠，A 档出场率高，B 档不优先但不差，C 档最弱、照样能玩。",
                "当前没有专精处于 D 档。",
            },
        },
        {
            key = "tank",
            intro = "本页对无限服的坦克专精排名，依据生存、功能性与输出。",
            tiers = {
                { key = "S", specs = { { class = "DRUID", spec = "feral" } } },
                { key = "A", specs = { { class = "PALADIN", spec = "prot" }, { class = "WARRIOR", spec = "prot" } } },
                { key = "B", specs = {} },
                { key = "C", specs = {} },
                { key = "D", specs = {} },
            },
            factors = {
                { "主坦生存", "承受高伤害的能力：减伤、大招、耐久与自愈。" },
                { "副坦能力", "不扛怪时的输出，以及能给主坦与治疗的帮助。" },
                { "主坦伤害与仇恨", "履行主坦职责时的伤害与仇恨量。" },
                { "小怪与群拉", "群体仇恨与小怪阶段的生存。" },
                { "团队增益", "对整支团队的价值。" },
            },
            notes = {
                "任何坦克都能打通全部内容，排名只说明谁更省力。",
                "野性德最稳：护甲与有效生命值最高，不扛怪还能变豹输出，是最好的副坦。",
                "防战是主坦首选：有全游戏最强的防御大招，还能把碾压与暴击挤出战斗表；防骑伤害与仇恨最高、擅长应对魔法伤害，但主坦不如防战、副坦不如野德。",
                "荣誉提名：增强萨能当副本坦，但没有完整的坦克工具箱，别带去团本。",
            },
        },
        {
            key = "healer",
            intro = "本页对无限服的治疗专精排名，依据治疗与吸收、功能性与输出。",
            tiers = {
                { key = "S", specs = { { class = "DRUID", spec = "resto" }, { class = "PRIEST", spec = "holy" } } },
                { key = "A", specs = { { class = "PRIEST", spec = "disc" }, { class = "SHAMAN", spec = "resto" } } },
                { key = "B", specs = { { class = "PALADIN", spec = "holy" } } },
                { key = "C", specs = {} },
                { key = "D", specs = {} },
            },
            factors = {
                { "治疗与吸收", "治疗或预防伤害的表现。" },
                { "法力效率", "治疗效率与缺蓝程度。" },
                { "大招覆盖", "应对高额伤害期的手段。" },
                { "团队增益", "对整支团队的增益与功能性。" },
                { "输出贡献", "战斗允许时能贡献的伤害。" },
            },
            notes = {
                "治疗之间差距很小、各有所长，这份榜单只是个基准。",
                "所有治疗都能打通全部内容。",
                "恢复德 S：团刷产出最高，持续掉血的战斗最依赖它。",
                "神圣牧 S 法力效率高、团刷能力强；戒律牧 A 适合团刷压力小、专注照顾坦克的场合。",
                "恢复萨 A 靠图腾与链刷依然抢手；神圣骑 B 坦刷很稳，但产出与功能不如萨满。",
            },
        },
    },
}
