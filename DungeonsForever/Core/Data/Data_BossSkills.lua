local _, ns = ...

ns.BossSkills = {
    onyxias_lair = {
        [10184] = {
            { "", "火息术", 18435, "spell_fire_fire" },
            { "", "龙翼攻击", 18500, "inv_misc_monsterscales_14" },
            { "", "龙尾扫击", 15847, "inv_misc_monsterscales_05" },
            { "", "顺劈斩", 19983, "ability_warrior_cleave" },
            { "", "击退", 19633, "inv_gauntlets_05" },
            { "", "火球术", 18392, "spell_fire_flamebolt" },
            { "", "吐息", 17086, "spell_fire_fire" },
            { "", "低沉咆哮", 22686, "spell_shadow_charm" },
        },
    },
    barrow_deeps = {
        [259867] = {
            { "", "石笋爆发", 1302987, "spell_frost_iceshard" },
            { "", "严寒狂风", 1302882, "spell_shadow_soulleech_2" },
            { "", "狂怒重击", 1304936, "ability_deathknight_pillaroffrost" },
            { "", "暴风雪", 1311628, "spell_frost_icestorm" },
            { "", "雪岩投掷", 1302766, "inv_ammo_snowball" },
            { "", "霜寒重击", 1302623, "spell_frost_iceclaw" },
            { "", "严寒", 1302609, "ability_mage_freeze" },
        },
        [259904] = {
            { "", "召唤图腾", 1298801, "trade_engineering" },
            { "", "烈焰新星", 1298920, "spell_shaman_improvedfirenova" },
            { "", "图腾复苏", 1302496, "ability_shaman_totemrelocation" },
            { "", "闪电链", 1302131, "spell_nature_chainlightning" },
            { "", "碾水牢笼", 1301177, "inv_elemental_primal_water" },
            { "", "狂怒突袭", 1299004, "ability_skyreach_four_wind" },
            { "", "大地召唤", 1299020, "spell_nature_earthelemental_totem" },
        },
        [259902] = {
            { "", "生命伴侣", 1308290, "inv_minespider2_blood" },
            { "", "毁灭凋零", 1292328, "inv_ability_poison_orb" },
            { "", "恐惧穿刺", 1292327, "inv_minespider2_blood" },
            { "", "锁定", 1308207, "ability_fixated_state_red" },
            { "", "盘绕绞架", 1308194, "inv_misc_web_01" },
        },
        [259866] = {
            { "", "力压全场", 1311134, "inv_artifact_powerofthedarkside" },
            { "", "剧烈狂涌", 1293604, "ability_shawaterelemental_split" },
            { "", "无情洪流", 1293569, "shaman_pvp_ripplingwaters" },
            { "", "液压碾压", 1293599, "shaman_pvp_ripplingwaters" },
            { "", "召唤腐化之泪", 1293401, "inv_maldraxxusslime_green" },
            { "", "邪能浸透", 1293383, "spell_fel_elementaldevastation" },
        },
        [259907] = {
            { "", "晶簇脉冲", 1305867, "inv_datacrystal07" },
            { "", "碎晶打击", 1322304, "inv_weapon_hand_08" },
            { "", "紫水晶喷发", 1305127, "inv_ore_eternium" },
            { "", "不稳定紫水晶", 1306262, "inv_ability_spellslingermage_splinterspurple" },
            { "", "紫水晶调谐", 1304518, "inv_jewelcrafting_nightseye_02" },
            { "", "冰霜光环", 1334683, "spell_frost_arcticwinds" },
        },
        [259911] = {
            { "", "奥术法球", 1295764, "spell_mage_arcaneorb" },
            { "", "符文风暴", 1295651, "spell_mage_nethertempest" },
            { "", "异星临在", 1297898, "ability_mage_massinvisibility" },
            { "", "法力溢出", 1297904, "ability_mage_netherwindpresence" },
            { "", "时间停止", 1297966, "spell_mage_altertime_active" },
            { "", "星界庇佑", 1297871, "spell_arcane_arcaneresilience" },
        },
        [259905] = {
            { "", "原始引力", 1292375, "inv_valentinescardtornleft" },
            { "", "眷属", 1293030, "achievement_character_human_female" },
            { "", "拉弗斯的倾慕者，达莉莎的信徒", 1292369, "ability_warlock_incubus" },
            { "", "爱之狂乱", 1292383, "spell_brokenheart" },
            { "", "永恒束缚", 1292353, "ability_warlock_randomizesuccubusincubus" },
        },
        [259912] = {
            { "", "暗影弹幕", 1305053, "spell_holy_circleofrenewal_shadow" },
            { "", "暗影波", 1293251, "spell_holy_circleofrenewal_shadow" },
            { "", "刀扇", 1292395, "ability_rogue_fanofknives" },
            { "", "暗影喷发", 1289433, "ability_rogue_envelopingshadows" },
            { "", "暗影步", 1271753, "ability_rogue_shadowstep" },
            { "", "包覆之影", 1292989, "spell_shadow_auraofdarkness" },
        },
        [259913] = {
            { "", "军团印记", 1296016, "ability_demonhunter_empowerwards" },
            { "", "毁灭印记", 1295704, "spell_warlock_demonbolt" },
            { "", "混乱印记", 1295767, "spell_fel_incinerate" },
            { "", "虚空之泪", 1295984, "spell_warlock_demonicportal_green" },
            { "", "相位爆发", 1296425, "spell_fel_elementaldevastation" },
            { "", "炽炎残骸", 1308537, "spell_warlock_demonicempowerment" },
        },
    },
    hyjal_summit = {
        [249790] = {
            { "", "荆棘光环", 1250462, "creatureportrait_infernal_ball_02" },
            { "", "野性斩击", 1250494, "inv_sword_1h_nature_d_01" },
            { "", "天堂之怒", 1250387, "ability_vehicle_electrocharge" },
            { "", "自然之力", 1250316, "spell_nature_naturesblessing" },
            { "", "纠缠根须", 1250381, "spell_nature_stranglevines" },
            { "", "宁静", 1250468, "spell_nature_tranquility" },
        },
        [250076] = {
            { "", "霉菌感染", 1258971, "inv_mushroom_09" },
            { "", "孢子爆炸", 1315458, "inv_helm_armor_fungarian_d_01_red" },
            { "", "腐烂吐息", 1258572, "spell_deathknight_necroticplague" },
            { "", "腐臭打击", 1258277, "ability_smash" },
            { "", "孢子蚀痕", 1258753, "spell_nature_corrosivebreath" },
        },
        time_lost_battalion = {
            { "", "混乱攻击", 1294592, "creatureportrait_infernal_ball_02" },
            { "", "混乱烙印", 1290793, "creatureportrait_infernal_ball_02" },
            { "", "邪能火焰", 1313148, "spell_fire_felimmolation" },
            { "", "邪能引燃", 1290729, "spell_fire_felimmolation" },
            { "", "恶魔变形", 1291019, "spell_shadow_shadowform" },
            { "", "投掷巨石", 1291088, "inv_stone_14" },
            { "", "雪崩波", 1291138, "spell_shaman_earthquake" },
            { "", "相位撕裂", 1291146, "inv_jewelcrafting_90_reagent_purple" },
            { "", "棱光之盾", 1291152, "spell_arcane_arcanetorrent" },
            { "", "奥术绽放", 1291383, "spell_arcane_invocation" },
            { "", "迷时之箭", 1294122, "inv_ammo_arrow_01" },
            { "", "月刃飞掷", 1289449, "inv_jewelcrafting_90_reagent_purple" },
            { "", "剧毒长矛", 1294189, "ability_creature_poison_01" },
            { "", "召唤部队", 1291629, "creatureportrait_infernal_ball_02" },
        },
        [257638] = {
            { "", "永恒羁绊", 0, "inv_misc_questionmark" },
            { "", "艾露恩的赐福", 1272794, "spell_holy_elunesgrace" },
            { "", "弹射", 1272758, "inv_ability_darkrangerhunter_blackarrow" },
            { "", "箭雨", 1272606, "inv_ammo_arrow_01" },
            { "", "陨灭", 1272973, "ability_creature_cursed_03" },
            { "", "充能射击", 1272771, "ability_hunter_zenarchery" },
            { "", "射击", 1272941, "inv_ammo_arrow_01" },
            { "", "风暴之跃", 1272959, "ability_thunderking_thunderstruck" },
            { "", "崩裂", 1272982, "ability_ironmaidens_corruptedblood" },
            { "", "闪电光环", 1307007, "spell_frost_arcticwinds" },
            { "", "雷能灌注", 1299303, "spell_arcane_arcanetorrent" },
        },
        [250070] = {
            { "", "祈求迷雾", 1315307, "ability_vanish" },
            { "", "扭曲折磨", 1271867, "spell_warlock_soulburn" },
            { "", "复苏之雾", 1289927, "ability_monk_renewingmists" },
            { "", "阴森哀嚎", 1271848, "spell_shadow_deathscream" },
            { "", "悲哀之击", 1306438, "ability_kick" },
        },
        [250075] = {
            { "", "沸腾尖啸", 1263086, "ability_ironmaidens_corruptedblood" },
            { "", "恶臭瘴气", 1298627, "ability_creature_poison_01" },
            { "", "沸水", 1328846, "spell_yorsahj_bloodboil_blue" },
            { "", "腐烂喷吐", 1263733, "spell_yorsahj_bloodboil_purple" },
            { "", "恶毒之咬", 1263129, "ability_racial_cannibalize" },
            { "", "穿透哀嚎", 1287735, "spell_shadow_psychicscream" },
        },
        [250077] = {
            { "", "夺魂", 0, "inv_misc_questionmark" },
            { "", "碎裂之魂", 0, "inv_misc_questionmark" },
            { "", "尖啸", 0, "inv_misc_questionmark" },
            { "", "灵魂束缚", 1270498, "inv_shadowflame_orb" },
            { "", "灵魂活力", 1270187, "inv_shadowflame_orb" },
            { "", "鬼影缠身", 1269872, "ability_warlock_haunt" },
            { "", "笼罩之箭", 1269404, "spell_shadow_shadowbolt" },
            { "", "受折磨的心智", 1289435, "spell_shadow_possession" },
            { "", "碎裂之魂", 1269557, "spell_shadow_soulleech_2" },
            { "", "暗影喷发", 1289433, "spell_shadow_shadowbolt" },
        },
        [249787] = {
            { "", "月光印记", 1271351, "spell_nature_moonglow" },
            { "", "晦暗印记", 1271352, "artifactability_balancedruid_newmoon" },
            { "", "晦暗喷发", 1271047, "ability_warlock_shadowfurytga" },
            { "", "星辰坠落", 1286114, "ability_druid_starfall" },
            { "", "月神瀑流", 1288388, "spell_arcane_starfire" },
            { "", "月光之火", 1270650, "spell_nature_starfall" },
            { "", "奇点", 1293989, "ability_priest_cascade_shadow" },
        },
        [253861] = {
            { "", "月火术", 1280468, "spell_nature_starfall" },
            { "", "晶化", 1293889, "spell_frost_ice-shards" },
            { "", "月神之怒", 1306794, "inv_ability_eluneschosendruid_boundlessmoonlight" },
            { "", "辉光射线", 1288490, "ability_druid_cresentburn" },
            { "", "月刃", 1288471, "spell_arcane_invocation" },
            { "", "狂暴", 1331089, "spell_shadow_unholyfrenzy" },
            { "", "旋风", 1289916, "ability_druid_cyclone" },
            { "", "绽放", 1288559, "spell_nature_nullifypoison" },
            { "", "衰弱", 1293874, "spell_shadow_psychicscream" },
            { "", "月光之力", 1307848, "spell_arcane_starfire" },
        },
        [250074] = {
            { "", "酷寒", 1289375, "spell_frost_arcticwinds" },
            { "", "毒蛇钉刺", 1287976, "ability_hunter_barbedshot" },
            { "", "多重射击", 1288961, "inv_111_hunter_ability_doubleknock" },
            { "", "冰冻箭", 1288847, "inv_ammo_arrow_01" },
            { "", "冰冻陷阱", 1294353, "spell_frost_ice-shards" },
            { "", "刺穿护甲", 1288908, "ability_warrior_riposte" },
            { "", "火焰武装", 1294270, "spell_shaman_unleashweapon_flame" },
            { "", "寒霜武装", 1294274, "spell_frost_frostbolt02" },
            { "", "呼嚎之风", 1285990, "spell_nature_cyclone" },
        },
        council_of_thorns = {
            { "", "树皮术", 1289128, "spell_nature_stoneclawtotem" },
            { "", "重殴", 1289144, "ability_druid_maul" },
            { "", "撕扯/割裂/凶猛撕咬", 1289140, "ability_ironmaidens_corruptedblood" },
            { "", "猛虎之怒", 1289238, "spell_shadow_unholyfrenzy" },
            { "", "激励咆哮", 1289145, "spell_nature_naturesblessing" },
            { "", "昏迷", 1289143, "spell_shadow_teleport" },
            { "", "奥术之怒", 1280471, "spell_arcane_starfire" },
            { "", "星涌术", 1280472, "spell_arcane_invocation" },
            { "", "月火术", 1280468, "spell_nature_starfall" },
            { "", "奥术易伤", 1335345, "spell_frost_ice-shards" },
            { "", "自然之力", 1281765, "spell_nature_naturesblessing" },
            { "", "飓风", 1289129, "spell_nature_cyclone" },
            { "", "群体虫群", 1289133, "spell_nature_insectswarm" },
            { "", "阳炎术", 1280669, "spell_fire_fire" },
            { "", "宁静", 1280634, "spell_nature_tranquility" },
            { "", "回春术", 1280564, "spell_nature_rejuvenation" },
        },
        [250078] = {
            { "", "根须折磨", 1270257, "inv_misc_root_02" },
            { "", "凋零吐息", 1315237, "spell_deathknight_necroticplague" },
            { "", "碎骨拥抱", 1334278, "inv_misc_web_01" },
            { "", "翡翠闪电", 1270262, "ability_deathwing_grasping_tendrilsgreen" },
            { "", "不稳定的梦境", 1270643, "spell_fire_burnoutgreen" },
            { "", "梦魇侵染", 1270810, "spell_fire_burnoutgreen" },
            { "", "无梦苏醒", 1270648, "inv_legion_faction_dreamweavers" },
            { "", "翡翠凝滞", 1319611, "ability_druid_cyclone" },
        },
        [256466] = {
            { "", "梦境陨落", 1269045, "spell_druid_sunfall" },
            { "", "恶性", 1269624, "spell_nature_corrosivebreath" },
            { "", "丝质坟墓", 0, "inv_misc_questionmark" },
            { "", "宇宙之怒", 1270178, "spell_nature_wispsplode" },
            { "", "野性重击", 1269868, "ability_ironmaidens_corruptedblood" },
            { "", "闪电链", 1269904, "spell_nature_chainlightning" },
            { "", "惊惧尖啸", 1269585, "spell_nzinsanity_fearofdeath" },
            { "", "重度撕裂", 1269603, "ability_ironmaidens_corruptedblood" },
            { "", "万灵之召", 1269047, "spell_nature_wispsplode" },
            { "", "同化", 1269532, "spell_fire_moltenbloodgreen" },
            { "", "野性形态", 1269150, "spell_shadow_shadowform" },
            { "", "王者信念", 1294510, "spell_fire_felimmolation" },
        },
    },
    hall_of_thanes = {
        [261306] = {
            { "", "", 26048, "spell_shadow_unholyfrenzy" },
            { "", "", 1292602, "achievement_bg_killingblow_startingrock" },
        },
        [261316] = {
            { "", "", 1293228, "spell_fire_incinerate" },
        },
        [261311] = {
            { "", "", 10101, "inv_gauntlets_05" },
        },
        [261319] = {
            { "", "", 26070, "spell_shadow_possession" },
            { "", "", 12054, "ability_gouge" },
        },
    },
    ragefire_chasm = {
        [11517] = {
            { "", "", 15496, "ability_warrior_cleave" },
        },
        [11520] = {
            { "", "", 11970, "spell_fire_sealoffire" },
            { "", "", 18072, "inv_gauntlets_05" },
        },
        [11518] = {
            { "", "", 18267, "spell_shadow_curseofmannoroth" },
            { "", "", 20800, "spell_fire_immolation" },
        },
        [11519] = {
            { "", "", 14873, "spell_shadow_ritualofsacrifice" },
            { "", "", 2818, "ability_rogue_dualweild" },
        },
    },
    ruins_of_lordaeron = {
        [250660] = {
            { "", "", 17307, "inv_gauntlets_05" },
        },
        [250483] = {
            { "", "", 3358, "spell_nature_nullifypoison" },
        },
        [250631] = {
            { "", "", 1220855, "spell_frost_frostnova" },
            { "", "", 1266011, "spell_shadow_lifedrain02" },
        },
        [256097] = {
            { "", "", 1301635, "spell_shadow_antimagicshell" },
        },
        [250657] = {
            { "", "", 1279983, "spell_fire_selfdestruct" },
        },
        [256035] = {
            { "", "", 3358, "spell_nature_nullifypoison" },
        },
    },
    wailing_caverns = {
        [3669] = {
            { "", "", 5187, "spell_nature_healingtouch" },
            { "", "", 9532, "spell_nature_lightning" },
            { "", "", 8040, "spell_nature_sleep" },
            { "", "", 7965, "spell_nature_guardianward" },
        },
        [3671] = {
            { "", "", 5187, "spell_nature_healingtouch" },
            { "", "", 9532, "spell_nature_lightning" },
            { "", "", 700, "spell_nature_sleep" },
            { "", "", 8148, "spell_nature_thorns" },
        },
        [3653] = {
            { "", "", 13496, "spell_frost_stun" },
        },
        [3670] = {
            { "", "", 5187, "spell_nature_healingtouch" },
            { "", "", 9532, "spell_nature_lightning" },
            { "", "", 700, "spell_nature_sleep" },
            { "", "", 8147, "spell_nature_thunderclap" },
        },
        [3674] = {
            { "", "", 6254, "spell_nature_chainlightning" },
        },
        [3673] = {
            { "", "", 5187, "spell_nature_healingtouch" },
            { "", "", 9532, "spell_nature_lightning" },
            { "", "", 700, "spell_nature_sleep" },
        },
        [5775] = {
            { "", "", 8142, "spell_nature_earthquake" },
        },
        [3654] = {
            { "", "", 8150, "spell_nature_thunderclap" },
            { "", "", 7399, "ability_physical_taunt" },
            { "", "", 7967, "spell_nature_sleep" },
        },
    },
    the_deadmines = {
        [644] = {
            { "", "", 6304, "inv_gauntlets_05" },
        },
        [3586] = {
            { "", "", 12097, "spell_shadow_vampiricaura" },
        },
        [643] = {
            { "", "", 3603, "ability_racial_cannibalize" },
            { "", "", 7399, "ability_physical_taunt" },
            { "", "", 6713, "ability_warrior_disarm" },
        },
        [642] = {
            { "", "", 3603, "ability_racial_cannibalize" },
            { "", "", 7399, "ability_physical_taunt" },
            { "", "", 6713, "ability_warrior_disarm" },
        },
        [1763] = {
            { "", "", 3605, "ability_repair" },
            { "", "", 5213, "spell_fire_fireball" },
        },
        [646] = {
            { "", "", 674, "ability_dualwield" },
            { "", "", 6264, "ability_meleedamage" },
            { "", "", 6435, "inv_gauntlets_05" },
            { "", "", 6432, "ability_warstomp" },
            { "", "", 3391, "ability_ghoulfrenzy" },
        },
        [647] = {
            { "", "", 15496, "ability_warrior_cleave" },
            { "", "", 5208, "ability_poisons" },
        },
        [639] = {
            { "", "", 674, "ability_dualwield" },
            { "", "", 853, "spell_holy_sealofmight" },
            { "", "", 3391, "ability_ghoulfrenzy" },
        },
        [645] = {
            { "", "", 6306, "inv_drink_06" },
            { "", "", 5174, "spell_holy_heal" },
        },
    },
    shadowfang_keep = {
        [3914] = {
            { "", "", 7295, "spell_shadow_lifedrain02" },
        },
        [3864] = {
            { "", "", 7139, "ability_warstomp" },
        },
        [3886] = {
            { "", "", 7485, "spell_shadow_siphonmana" },
        },
        [3887] = {
            { "", "", 7068, "spell_shadow_gathershadows" },
        },
        [4278] = {
            { "", "", 5588, "spell_holy_sealofmight" },
            { "", "", 1026, "spell_holy_holybolt" },
        },
        [4279] = {
            { "", "", 7481, "ability_bullrush" },
        },
        [3872] = {
            { "", "", 15496, "ability_warrior_cleave" },
            { "", "", 9080, "ability_shockwave" },
        },
        [4274] = {
            { "", "", 7125, "spell_nature_corrosivebreath" },
        },
        [3927] = {
            { "", "", 7487, "spell_shadow_chilltouch" },
            { "", "", 7489, "spell_shadow_chilltouch" },
            { "", "", 7488, "spell_shadow_chilltouch" },
        },
        [4275] = {
            { "", "", 7621, "spell_shadow_gathershadows" },
            { "", "", 7587, "spell_shadow_antishadow" },
            { "", "", 7803, "spell_lightning_lightningbolt01" },
            { "", "", 22709, "spell_shadow_shadowbolt" },
        },
    },
    excavation_wetlands = {
        [260322] = {
            { "", "", 3604, "ability_criticalstrike" },
            { "", "", 1316382, "spell_shadow_mindsteal" },
        },
        [260325] = {
            { "", "", 12054, "ability_gouge" },
            { "", "", 14100, "ability_devour" },
            { "", "", 18501, "spell_shadow_unholyfrenzy" },
        },
        [260326] = {
            { "", "", 15588, "spell_nature_thunderclap" },
        },
    },
    blackfathom_deeps = {
        [4887] = {
            { "", "", 5568, "spell_nature_natureswrath" },
        },
        [4831] = {
            { "", "", 8435, "spell_nature_chainlightning" },
            { "", "", 865, "spell_frost_frostnova" },
            { "", "", 6660, "ability_marksmanship" },
            { "", "", 246, "spell_nature_slow" },
        },
        [6243] = {
            { "", "", 6533, "ability_ensnare" },
        },
        [4832] = {
            { "", "", 15587, "spell_shadow_unholyfrenzy" },
            { "", "", 8399, "spell_nature_sleep" },
        },
        [4829] = {
            { "", "", 1715 },
            { "", "", 2974 },
            { "", "", 3490, "spell_shadow_unholyfrenzy" },
            { "", "", 3815, "spell_nature_regenerate" },
        },
    },
    the_stockade = {
        [1666] = {
            { "", "", 7164, "ability_warrior_defensivestance" },
            { "", "", 3419, "spell_fire_firearmor" },
            { "", "", 8242, "ability_warrior_shieldbash" },
        },
        [1696] = {
            { "", "", 674, "ability_dualwield" },
            { "", "", 8599, "spell_shadow_unholyfrenzy" },
            { "", "", 3391, "ability_ghoulfrenzy" },
        },
        [1717] = {
            { "", "", 6742, "spell_nature_bloodlust" },
            { "", "", 421, "spell_nature_chainlightning" },
        },
        [1716] = {
            { "", "", 9128, "ability_warrior_battleshout" },
            { "", "", 674, "ability_dualwield" },
            { "", "", 7964, "ability_hibernation" },
        },
        [1663] = {
            { "", "", 7165, "ability_warrior_offensivestance" },
            { "", "", 5246, "ability_golemthunderclap" },
            { "", "", 11976, "ability_rogue_ambush" },
        },
        [1720] = {
            { "", "", 13496, "spell_frost_stun" },
        },
    },
    city_of_dalaran = {
        [247126] = {
            { "", "", 6713, "ability_warrior_disarm" },
            { "", "", 1303266, "spell_shadow_raisedead" },
            { "", "", 1303264, "spell_shadow_unholyfrenzy" },
            { "", "", 3391, "ability_ghoulfrenzy" },
            { "", "", 12057, "ability_rogue_ambush" },
        },
        [247032] = {
            { "", "", 17228, "spell_shadow_shadowbolt" },
            { "", "", 1304473, "spell_shadow_antishadow" },
            { "", "", 1303266, "spell_shadow_raisedead" },
        },
        [245999] = {
            { "", "", 1241501, "ability_mage_arcanesurge" },
            { "", "", 15230, "spell_arcane_starfire" },
        },
        arcanic_enigma = {
            { "", "", 1240869, "spell_nature_wispsplode" },
            { "", "", 1224125, "spell_holy_silence" },
            { "", "", 1304455, "spell_holy_mindsooth" },
        },
        [246017] = {
            { "", "", 1241329, "spell_arcane_blast" },
        },
        [246008] = {
            { "", "", 1240738, "ability_druid_twilightswrath" },
            { "", "", 1240750, "spell_shadow_chilltouch" },
        },
        [246003] = {
            { "", "", 22994, "spell_nature_stranglevines" },
            { "", "", 1240706, "spell_fire_felflamering" },
        },
        [246020] = {
            { "", "", 1303598, "spell_nature_doublepolymorph2" },
            { "", "", 1303599, "spell_nature_purge" },
            { "", "", 15230, "spell_arcane_starfire" },
            { "", "", 28450, "spell_nature_wispsplode" },
            { "", "", 1241515, "ability_mage_netherwindpresence" },
        },
    },
    gnomeregan = {
        [6235] = {
            { "", "", 11085, "spell_nature_chainlightning" },
            { "", "", 11082, "spell_nature_chainlightning" },
            { "", "", 11084, "spell_nature_wispheal" },
        },
        [6229] = {
            { "", "", 8374, "ability_warrior_cleave" },
            { "", "", 10887, "inv_gauntlets_04" },
            { "", "", 5568, "spell_nature_natureswrath" },
        },
        [6228] = {
            { "", "", 184, "spell_fire_immolation" },
            { "", "", 9053, "spell_fire_flamebolt" },
            { "", "", 10870, "spell_fire_fire" },
        },
        [7800] = {
            { "", "", 7915, "inv_misc_foot_kodo" },
            { "", "", 11130, "inv_gauntlets_05" },
        },
    },
    razorfen_kraul = {
        [4424] = {
            { "", "", 8286, "spell_magic_polymorphpig" },
        },
        [4428] = {
            { "", "", 14515, "spell_shadow_shadowworddominate" },
            { "", "", 9613, "spell_shadow_shadowbolt" },
        },
        [6168] = {
            { "", "", 9532, "spell_nature_lightning" },
            { "", "", 8270, "spell_nature_earthquake" },
        },
        [4420] = {
            { "", "", 8259, "inv_spear_05" },
            { "", "", 15548, "spell_nature_thunderclap" },
        },
        [4422] = {
            { "", "", 8260, "ability_warstomp" },
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
        },
        [4425] = {
            { "", "", 8281, "spell_shadow_teleport" },
            { "", "", 3242, "ability_ghoulfrenzy" },
        },
        [4421] = {
            { "", "", 8292, "spell_nature_chainlightning" },
            { "", "", 8361, "spell_holy_holybolt" },
            { "", "", 6077, "spell_holy_renew" },
        },
        [4842] = {
            { "", "", 2484, "spell_nature_strengthofearthtotem02" },
            { "", "", 9532, "spell_nature_lightning" },
            { "", "", 8270, "spell_nature_earthquake" },
        },
    },
    sm_graveyard = {
        [3983] = {
            { "", "", 9034, "spell_fire_immolation" },
        },
        [6490] = {
            { "", "", 5137, "spell_shadow_chilltouch" },
            { "", "", 9373, "spell_shadow_lifedrain02" },
            { "", "", 7399, "ability_physical_taunt" },
        },
        [6488] = {
            { "", "", 7369, "ability_warrior_cleave" },
            { "", "", 7366, "ability_racial_avatar" },
            { "", "", 15496, "ability_warrior_cleave" },
        },
        [6489] = {
            { "", "", 3815, "spell_nature_regenerate" },
            { "", "", 21007, "spell_shadow_curseofmannoroth" },
        },
        [4543] = {
            { "", "", 9613, "spell_shadow_shadowbolt" },
            { "", "", 8814, "spell_fire_selfdestruct" },
            { "", "", 12470, "spell_fire_sealoffire" },
        },
    },
    sm_library = {
        [3974] = {
            { "", "", 12824, "spell_nature_polymorph" },
            { "", "", 6742, "spell_nature_bloodlust" },
            { "", "", 4304, "ability_meleedamage" },
            { "", "", 11549, "ability_warrior_battleshout" },
        },
        [6487] = {
            { "", "", 9435, "spell_fire_selfdestruct" },
            { "", "", 1449, "spell_nature_wispsplode" },
            { "", "", 30225, "spell_holy_silence" },
            { "", "", 9438, "spell_holy_divineintervention" },
            { "", "", 9433, "spell_nature_wispsplode" },
            { "", "", 13323, "spell_nature_polymorph" },
            { "", "", 8988, "spell_holy_silence" },
        },
    },
    the_drowned_city = {
        [270882] = {
            { "", "", 1282504 },
            { "", "", 1282517 },
            { "", "", 1282511 },
        },
        [270883] = {
            { "", "", 1282615 },
            { "", "", 1283413 },
        },
        [270884] = {
            { "", "", 1282842 },
            { "", "", 1282860 },
        },
        [270885] = {
            { "", "", 1283034 },
            { "", "", 1283081 },
        },
        [270887] = {
            { "", "", 1290978 },
            { "", "", 1290980 },
        },
        [270888] = {
            { "", "", 1291692 },
        },
        [270886] = {
            { "", "", 1283250 },
            { "", "", 1283233 },
            { "", "", 1283313 },
            { "", "", 1283347 },
        },
        [264172] = {
            { "", "", 1290240 },
        },
    },
    sm_armory = {
        [3975] = {
            { "", "", 1680, "ability_whirlwind" },
            { "", "", 22540, "ability_warrior_cleave" },
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
            { "", "", 8260, "ability_warstomp" },
            { "", "", 8989, "ability_whirlwind" },
        },
    },
    razorfen_downs = {
        [7355] = {
            { "", "", 12255, "spell_nature_drowsy" },
            { "", "", 12254, "spell_shadow_requiem" },
            { "", "", 12252, "ability_ensnare" },
        },
        [7357] = {
            { "", "", 12470, "spell_fire_sealoffire" },
            { "", "", 12466, "spell_fire_flamebolt" },
        },
        [8567] = {
            { "", "", 12627, "spell_nature_abolishmagic" },
            { "", "", 12795, "spell_shadow_unholyfrenzy" },
        },
        [7354] = {
            { "", "", 7645, "spell_shadow_shadowworddominate" },
            { "", "", 10892, "spell_shadow_shadowwordpain" },
            { "", "", 11659, "spell_shadow_shadowbolt" },
            { "", "", 12039, "spell_holy_heal" },
        },
        [7358] = {
            { "", "", 13009, "ability_kick" },
            { "", "", 15531, "spell_frost_frostnova" },
            { "", "", 15530, "spell_frost_frostbolt02" },
            { "", "", 12642, "spell_shadow_summonvoidwalker" },
        },
        [7356] = {
            { "", "", 12946, "spell_shadow_callofbone" },
            { "", "", 12947, "spell_shadow_requiem" },
        },
    },
    sm_cathedral = {
        [4542] = {
            { "", "", 16098, "spell_shadow_ritualofsacrifice" },
            { "", "", 6213, "spell_shadow_possession" },
            { "", "", 700, "spell_nature_sleep" },
            { "", "", 17, "spell_holy_powerwordshield" },
            { "", "", 6064, "spell_holy_heal02" },
            { "", "", 8282, "spell_shadow_ritualofsacrifice" },
            { "", "", 12039, "spell_holy_heal" },
            { "", "", 11647, "spell_holy_powerwordshield" },
            { "", "", 8399, "spell_nature_sleep" },
        },
        [3976] = {
            { "", "", 853, "spell_holy_sealofmight" },
            { "", "", 642, "spell_holy_divineintervention" },
            { "", "", 8990, "spell_holy_auraoflight" },
            { "", "", 14518, "spell_holy_holysmite" },
            { "", "", 9257, "spell_holy_layonhands" },
        },
        [3977] = {
            { "", "", 25054, "spell_holy_holysmite" },
            { "", "", 700, "spell_nature_sleep" },
            { "", "", 9232, "spell_holy_resurrection" },
            { "", "", 2054, "spell_holy_heal" },
            { "", "", 9481, "spell_holy_holysmite" },
            { "", "", 12039, "spell_holy_heal" },
            { "", "", 9256, "spell_nature_sleep" },
            { "", "", 22187, "spell_holy_powerwordshield" },
        },
    },
    kroldok_stronghold = {
        [258966] = {
            { "", "", 1245940 },
        },
        [258972] = {
            { "", "", 1296130 },
        },
        [259281] = {
            { "", "", 1282076 },
        },
        [258964] = {
            { "", "", 1314274 },
        },
        [264773] = {
            { "", "", 1328019 },
            { "", "", 1213464 },
            { "", "", 1310515 },
        },
        [258968] = {
            { "", "", 1282396 },
            { "", "", 1282386 },
        },
    },
    uldaman = {
        [6906] = {
            { "", "", 20252, "ability_rogue_sprint" },
            { "", "", 8242, "ability_warrior_shieldbash" },
        },
        [6910] = {
            { "", "", 16033, "spell_nature_chainlightning" },
            { "", "", 9532, "spell_nature_lightning" },
        },
        [7228] = {
            { "", "", 8374, "ability_warrior_cleave" },
            { "", "", 45, "ability_bullrush" },
            { "", "", 18670, "inv_gauntlets_05" },
        },
        [7023] = {
            { "", "", 10072, "spell_shadow_burningspirit" },
            { "", "", 10061, "spell_shadow_teleport" },
        },
        [7206] = {
            { "", "", 10094, "spell_nature_earthbind" },
        },
        [7291] = {
            { "", "", 15039, "spell_fire_flameshock" },
            { "", "", 9482, "spell_fire_fireball" },
            { "", "", 3356, "spell_fire_fireball" },
            { "", "", 11970, "spell_fire_sealoffire" },
        },
        [4854] = {
            { "", "", 7289, "spell_shadow_antishadow" },
            { "", "", 9532, "spell_nature_lightning" },
            { "", "", 8292, "spell_nature_chainlightning" },
            { "", "", 6742, "spell_nature_bloodlust" },
        },
        [2748] = {
            { "", "", 6524, "spell_nature_earthquake" },
            { "", "", 10252, "spell_nature_earthquake" },
            { "", "", 10258, "spell_nature_earthquake" },
        },
    },
    zul_farrak = {
        [8127] = {
            { "", "", 8376, "spell_nature_naturetouchdecay" },
            { "", "", 11899, "spell_holy_layonhands" },
            { "", "", 11894, "classic_temp" },
            { "", "", 11895, "spell_holy_heal02" },
        },
        [7272] = {
            { "", "", 8600, "spell_nature_nullifydisease" },
            { "", "", 11089, "spell_shadow_antishadow" },
        },
        [7271] = {
            { "", "", 12491, "spell_nature_magicimmunity" },
            { "", "", 12739, "spell_shadow_shadowbolt" },
            { "", "", 15245, "spell_shadow_shadowbolt" },
            { "", "", 11086, "spell_totem_wardofdraining" },
        },
        [7796] = {
            { "", "", 12039, "spell_holy_heal" },
            { "", "", 13704, "spell_shadow_psychicscream" },
            { "", "", 8362, "spell_holy_renew" },
            { "", "", 15537, "spell_shadow_shadowbolt" },
        },
        [7275] = {
            { "", "", 12039, "spell_holy_heal" },
            { "", "", 13704, "spell_shadow_psychicscream" },
            { "", "", 8362, "spell_holy_renew" },
            { "", "", 15537, "spell_shadow_shadowbolt" },
        },
        [7604] = {
            { "", "", 12170, "ability_warrior_revenge" },
            { "", "", 11972, "ability_warrior_shieldbash" },
        },
        [7795] = {
            { "", "", 12491, "spell_nature_magicimmunity" },
            { "", "", 12739, "spell_shadow_shadowbolt" },
            { "", "", 15245, "spell_shadow_shadowbolt" },
            { "", "", 11086, "spell_totem_wardofdraining" },
        },
        [7273] = {
            { "", "", 11836, "spell_frost_glacier" },
            { "", "", 11902, "ability_devour" },
            { "", "", 11131, "spell_frost_frostbolt02" },
        },
        [7267] = {
            { "", "", 11837, "ability_warrior_cleave" },
            { "", "", 15496, "ability_warrior_cleave" },
            { "", "", 7366, "ability_racial_avatar" },
        },
        [10082] = {
            { "", "", 12551, "spell_ice_magicdamage" },
            { "", "", 6533, "ability_ensnare" },
            { "", "", 15547, "ability_marksmanship" },
        },
    },
    maraudon = {
        [13282] = {
            { "", "", 21687, "spell_nature_corrosivebreath" },
            { "", "", 18072, "inv_gauntlets_05" },
        },
        [12258] = {
            { "", "", 15284, "ability_warrior_cleave" },
            { "", "", 15976, "ability_gouge" },
        },
        [12236] = {
            { "", "", 14443, "ability_upgrademoonglaive" },
            { "", "", 7964, "ability_hibernation" },
            { "", "", 1953, "spell_arcane_blink" },
        },
        [12237] = {
            { "", "", 11876, "ability_bullrush" },
            { "", "", 15501, "spell_nature_earthshock" },
            { "", "", 13446, "ability_rogue_ambush" },
        },
        [12225] = {
            { "", "", 9739, "spell_nature_lightning" },
            { "", "", 6913, "spell_nature_forceofnature" },
            { "", "", 12747, "spell_nature_stranglevines" },
            { "", "", 21793, "spell_nature_tranquility" },
        },
        [12203] = {
            { "", "", 5568, "spell_nature_natureswrath" },
            { "", "", 10101, "inv_gauntlets_05" },
        },
        [13601] = {
            { "", "", 13183, "spell_fire_incinerate" },
            { "", "", 6660, "ability_marksmanship" },
            { "", "", 8858, "spell_fire_selfdestruct" },
        },
        [13596] = {
            { "", "", 15976, "ability_gouge" },
            { "", "", 16495, "ability_backstab" },
        },
        [12201] = {
            { "", "", 21868, "spell_nature_cyclone" },
            { "", "", 21869, "ability_golemthunderclap" },
            { "", "", 9483, "ability_throw" },
            { "", "", 6346, "spell_holy_excorcism" },
            { "", "", 18499, "spell_nature_ancestralguardian" },
            { "", "", 8143, "spell_nature_tremortotem" },
        },
    },
    sunken_temple = {
        [8443] = {
            { "", "", 12888, "spell_shadow_shadowworddominate" },
            { "", "", 12889, "spell_shadow_curseoftounges" },
            { "", "", 25852, "ability_criticalstrike" },
            { "", "", 10896, "spell_shadow_shadowwordpain" },
        },
        [5721] = {
            { "", "", 12533, "spell_nature_acid_01" },
            { "", "", 12882, "spell_nature_earthbind" },
        },
        [5720] = {
            { "", "", 12533, "spell_nature_acid_01" },
            { "", "", 12882, "spell_nature_earthbind" },
        },
        [5722] = {
            { "", "", 12533, "spell_nature_acid_01" },
            { "", "", 12882, "spell_nature_earthbind" },
        },
        [5719] = {
            { "", "", 12533, "spell_nature_acid_01" },
            { "", "", 12882, "spell_nature_earthbind" },
        },
        [5709] = {
            { "", "", 16740, "ability_bullrush" },
            { "", "", 12890, "spell_shadow_cripple" },
            { "", "", 3391, "ability_ghoulfrenzy" },
            { "", "", 12533, "spell_nature_acid_01" },
            { "", "", 10941, "spell_magic_lesserinvisibilty" },
            { "", "", 1038, "spell_holy_sealofsalvation" },
            { "", "", 11303, "ability_rogue_feint" },
        },
    },
    blackrock_depths = {
        [9025] = {
            { "", "", 13728, "spell_nature_earthshock" },
            { "", "", 13729, "spell_fire_flameshock" },
        },
        [9018] = {
            { "", "", 13704, "spell_shadow_psychicscream" },
            { "", "", 18499, "spell_nature_ancestralguardian" },
            { "", "", 14032, "spell_shadow_shadowwordpain" },
            { "", "", 14033, "spell_shadow_manaburn" },
            { "", "", 12040, "spell_shadow_antishadow" },
        },
        [9319] = {
            { "", "", 21049, "spell_nature_bloodlust" },
            { "", "", 13730, "ability_warrior_warcry" },
            { "", "", 15615, "inv_gauntlets_04" },
        },
        [9027] = {
            { "", "", 15589, "ability_whirlwind" },
            { "", "", 15708, "ability_warrior_savageblow" },
            { "", "", 21049, "spell_nature_bloodlust" },
        },
        [9028] = {
            { "", "", 13728, "spell_nature_earthshock" },
            { "", "", 6524, "spell_nature_earthquake" },
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
        },
        [9029] = {
            { "", "", 28599, "spell_shadow_shadowbolt" },
            { "", "", 16874, "spell_shadow_antishadow" },
            { "", "", 7121, "spell_shadow_antimagicshell" },
            { "", "", 16095, "ability_gouge" },
        },
        [9030] = {
            { "", "", 14621, "spell_nature_polymorph" },
            { "", "", 26192, "spell_nature_wispsplode" },
            { "", "", 25055, "spell_arcane_starfire" },
            { "", "", 13747, "spell_nature_slow" },
        },
        [9031] = {
            { "", "", 15470, "spell_shadow_curseoftounges" },
            { "", "", 15471, "spell_nature_earthbind" },
            { "", "", 15472, "spell_shadow_shadowbolt" },
            { "", "", 12493, "spell_shadow_curseofmannoroth" },
            { "", "", 13787, "spell_shadow_ragingscream" },
        },
        [9032] = {
            { "", "", 15475, "spell_nature_corrosivebreath" },
            { "", "", 3609, "ability_poisonsting" },
            { "", "", 15474, "ability_ensnare" },
        },
        [9024] = {
            { "", "", 15038, "spell_fire_searingtotem" },
            { "", "", 15095, "spell_fire_fire" },
            { "", "", 15616, "spell_fire_flameshock" },
            { "", "", 15041, "spell_fire_firearmor" },
        },
        [9041] = {
            { "", "", 12675, "spell_frost_frostbolt02" },
            { "", "", 15044, "spell_frost_frostward" },
            { "", "", 12674, "spell_frost_frostnova" },
            { "", "", 12556, "spell_frost_frostarmor02" },
        },
        [9042] = {
            { "", "", 12675, "spell_frost_frostbolt02" },
            { "", "", 15044, "spell_frost_frostward" },
            { "", "", 12674, "spell_frost_frostnova" },
            { "", "", 12556, "spell_frost_frostarmor02" },
        },
        [9056] = {
            { "", "", 8258, "spell_holy_devotionaura" },
            { "", "", 15493, "spell_holy_holybolt" },
            { "", "", 13953, "ability_thunderbolt" },
            { "", "", 11978, "ability_kick" },
            { "", "", 15346, "spell_holy_sealofwrath" },
        },
        [9017] = {
            { "", "", 26977, "spell_fire_lavaspawn" },
            { "", "", 13900, "spell_fire_firebolt" },
            { "", "", 13899, "spell_fire_selfdestruct" },
            { "", "", 14099, "inv_gauntlets_05" },
        },
        [9016] = {
            { "", "", 13880, "spell_fire_immolation" },
            { "", "", 13895, "spell_fire_lavaspawn" },
        },
        [9033] = {
            { "", "", 15572, "ability_warrior_sunder" },
        },
        [8983] = {
            { "", "", 15305, "spell_nature_chainlightning" },
            { "", "", 15507, "spell_nature_lightningshield" },
            { "", "", 15605, "spell_nature_wispheal" },
        },
        [9502] = {
            { "", "", 14099, "inv_gauntlets_05" },
            { "", "", 15588, "spell_nature_thunderclap" },
            { "", "", 15285, "spell_fire_flamebolt" },
        },
        [9156] = {
            { "", "", 13489, "spell_fire_fire" },
            { "", "", 14744, "spell_fire_fire" },
        },
        [8923] = {
            { "", "", 9941, "spell_shadow_teleport" },
        },
        [9938] = {
            { "", "", 13900, "spell_fire_firebolt" },
            { "", "", 24375, "ability_bullrush" },
        },
        [9019] = {
            { "", "", 17492, "spell_fire_fireball" },
            { "", "", 15636, "spell_fire_incinerate" },
            { "", "", 15642, "spell_holy_auraoflight" },
        },
    },
    dire_maul_east = {
        [14354] = {
            { "", "", 17145, "spell_holy_excorcism_02" },
            { "", "", 14145, "spell_fire_fireball" },
            { "", "", 15242, "spell_fire_flamebolt" },
            { "", "", 22735, "inv_misc_food_55" },
            { "", "", 1769, "ability_kick" },
            { "", "", 2139, "spell_frost_iceshock" },
        },
        [11490] = {
            { "", "", 22478, "spell_shadow_shadowwordpain" },
            { "", "", 22651, "spell_shadow_antimagicshell" },
            { "", "", 10894, "spell_shadow_shadowwordpain" },
        },
        [13280] = {
            { "", "", 22419, "ability_warrior_disarm" },
            { "", "", 22420, "spell_shadow_demonbreath" },
            { "", "", 22421, "spell_frost_summonwaterelemental" },
            { "", "", 22714, "spell_frost_chillingblast" },
            { "", "", 22715, "spell_frost_chillingblast" },
        },
        [14327] = {
            { "", "", 22709, "spell_shadow_shadowbolt" },
            { "", "", 14887, "spell_shadow_shadowbolt" },
            { "", "", 20787, "spell_fire_immolation" },
            { "", "", 13338, "spell_shadow_curseoftounges" },
            { "", "", 16247, "spell_shadow_antishadow" },
            { "", "", 22710, "spell_nature_strength" },
        },
        [11492] = {
            { "", "", 22661, "ability_creature_poison_03" },
            { "", "", 22662, "spell_nature_nullifydisease" },
            { "", "", 22128, "spell_nature_thorns" },
            { "", "", 22691, "ability_warrior_disarm" },
            { "", "", 10101, "inv_gauntlets_05" },
            { "", "", 7948, "spell_nature_rejuvenation" },
            { "", "", 22660, "spell_nature_spiritwolf" },
            { "", "", 22689, "ability_druid_disembowel" },
            { "", "", 19319, "ability_racial_cannibalize" },
            { "", "", 11599, "ability_warrior_sunder" },
            { "", "", 11198, "ability_warrior_riposte" },
            { "", "", 768, "ability_druid_catform" },
        },
    },
    lower_blackrock_spire = {
        [9196] = {
            { "", "", 5532, "ability_warrior_cleave" },
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
            { "", "", 18945, "inv_gauntlets_05" },
        },
        [9236] = {
            { "", "", 8282, "spell_shadow_ritualofsacrifice" },
            { "", "", 22566, "spell_nature_polymorph" },
        },
        [9237] = {
            { "", "", 5532, "ability_warrior_cleave" },
        },
        [10596] = {
            { "", "", 16104, "spell_shadow_teleport" },
            { "", "", 16468, "ability_creature_poison_02" },
        },
        [10584] = {
            { "", "", 16508, "ability_golemthunderclap" },
            { "", "", 13443, "ability_gouge" },
            { "", "", 13446, "ability_rogue_ambush" },
        },
        [10220] = {
            { "", "", 13443, "ability_gouge" },
            { "", "", 3391, "ability_ghoulfrenzy" },
        },
        [10268] = {
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
            { "", "", 20539, "ability_backstab" },
            { "", "", 16128, "spell_shadow_callofbone" },
        },
        [9568] = {
            { "", "", 19983, "ability_warrior_cleave" },
            { "", "", 23511, "ability_warrior_warcry" },
            { "", "", 25322, "ability_devour" },
        },
    },
    dire_maul_north = {
        [14326] = {
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
            { "", "", 10101, "inv_gauntlets_05" },
            { "", "", 11972, "ability_warrior_shieldbash" },
            { "", "", 15749, "ability_warrior_charge" },
            { "", "", 15580, "ability_rogue_ambush" },
        },
        [14322] = {
            { "", "", 22833, "inv_drink_05" },
            { "", "", 22835, "spell_shadow_sacrificialshield" },
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
            { "", "", 16740, "ability_bullrush" },
            { "", "", 15577, "ability_whirlwind" },
        },
        [14321] = {
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
            { "", "", 10101, "inv_gauntlets_05" },
            { "", "", 11972, "ability_warrior_shieldbash" },
            { "", "", 15749, "ability_warrior_charge" },
            { "", "", 15580, "ability_rogue_ambush" },
        },
        [14323] = {
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
            { "", "", 10101, "inv_gauntlets_05" },
            { "", "", 11972, "ability_warrior_shieldbash" },
            { "", "", 15749, "ability_warrior_charge" },
            { "", "", 15580, "ability_rogue_ambush" },
        },
        [14325] = {
            { "", "", 22860, "ability_bullrush" },
            { "", "", 8599, "spell_shadow_unholyfrenzy" },
            { "", "", 19134, "ability_golemthunderclap" },
            { "", "", 22859, "ability_warrior_savageblow" },
            { "", "", 22857, "ability_warrior_challange" },
        },
        [14324] = {
            { "", "", 17194, "spell_shadow_unholyfrenzy" },
            { "", "", 22884, "spell_shadow_psychicscream" },
            { "", "", 17139, "spell_holy_powerwordshield" },
            { "", "", 11642, "spell_holy_heal" },
        },
        [11501] = {
            { "", "", 22886, "ability_warrior_charge" },
            { "", "", 15708, "ability_warrior_savageblow" },
            { "", "", 15572, "ability_warrior_sunder" },
            { "", "", 16727, "ability_bullrush" },
        },
    },
    dire_maul_west = {
        [11489] = {
            { "", "", 22994, "spell_nature_stranglevines" },
            { "", "", 22924, "spell_nature_earthquake" },
            { "", "", 5568, "spell_nature_natureswrath" },
            { "", "", 22916, "inv_gauntlets_05" },
        },
        [11488] = {
            { "", "", 20904, "inv_spear_07" },
            { "", "", 22914, "spell_frost_stun" },
            { "", "", 22910, "spell_fire_flameshock" },
            { "", "", 22908, "ability_marksmanship" },
        },
        [11487] = {
            { "", "", 7645, "spell_shadow_shadowworddominate" },
            { "", "", 15587, "spell_shadow_unholyfrenzy" },
            { "", "", 22919, "spell_shadow_siphonmana" },
            { "", "", 15654, "spell_shadow_shadowwordpain" },
            { "", "", 22917, "spell_shadow_summonvoidwalker" },
        },
        [11467] = {
            { "", "", 15657, "ability_backstab" },
            { "", "", 21060, "spell_shadow_mindsteal" },
            { "", "", 12540, "ability_gouge" },
            { "", "", 15667, "spell_shadow_ritualofsacrifice" },
        },
        [11496] = {
            { "", "", 8269, "spell_shadow_unholyfrenzy" },
            { "", "", 22899, "spell_shadow_detectinvisibility" },
            { "", "", 16128, "spell_shadow_callofbone" },
            { "", "", 22950, "spell_arcane_portalironforge" },
            { "", "", 5568, "spell_nature_natureswrath" },
        },
        [11486] = {
            { "", "", 22920, "spell_shadow_deathpact" },
            { "", "", 20537, "spell_frost_iceshock" },
            { "", "", 22995, "spell_arcane_portalironforge" },
            { "", "", 15589, "ability_whirlwind" },
        },
        [14506] = {
            { "", "", 20812, "spell_shadow_cripple" },
            { "", "", 22665, "spell_shadow_shadowbolt" },
        },
    },
    scholomance = {
        [14861] = {
            { "", "", 22371, "spell_nature_drowsy" },
            { "", "", 11708, "spell_shadow_curseofmannoroth" },
            { "", "", 3609, "ability_poisonsting" },
        },
        [10506] = {
            { "", "", 22371, "spell_nature_drowsy" },
            { "", "", 11708, "spell_shadow_curseofmannoroth" },
            { "", "", 3609, "ability_poisonsting" },
        },
        [10503] = {
            { "", "", 8282, "spell_shadow_ritualofsacrifice" },
            { "", "", 18647, "spell_shadow_cripple" },
        },
        [11622] = {
            { "", "", 18945, "inv_gauntlets_05" },
            { "", "", 15580, "ability_rogue_ambush" },
            { "", "", 11876, "ability_bullrush" },
            { "", "", 11597, "ability_warrior_sunder" },
            { "", "", 11198, "ability_warrior_riposte" },
        },
        [10433] = {
            { "", "", 11609, "ability_warrior_cleave" },
            { "", "", 17695, "spell_shadow_unholystrength" },
            { "", "", 12040, "spell_shadow_antishadow" },
        },
        [10432] = {
            { "", "", 13021, "spell_holy_excorcism_02" },
            { "", "", 10216, "spell_fire_selfdestruct" },
        },
        [10508] = {
            { "", "", 18099, "spell_frost_frostnova" },
            { "", "", 18100, "spell_frost_frostarmor02" },
            { "", "", 6215, "spell_shadow_possession" },
            { "", "", 16350, "spell_frost_glacier" },
            { "", "", 8398, "spell_frost_frostbolt02" },
        },
        [10505] = {
            { "", "", 5137, "spell_shadow_chilltouch" },
            { "", "", 25311, "spell_shadow_abominationexplosion" },
            { "", "", 6064, "spell_holy_heal02" },
            { "", "", 25315, "spell_holy_renew" },
            { "", "", 6146, "spell_nature_slow" },
        },
        [11261] = {
            { "", "", 11130, "inv_gauntlets_05" },
            { "", "", 11574, "ability_gouge" },
        },
        [10901] = {
            { "", "", 8245, "spell_nature_acid_01" },
            { "", "", 5413, "spell_holy_harmundeadaura" },
            { "", "", 3586, "spell_holy_harmundeadaura" },
        },
        [10507] = {
            { "", "", 20569, "ability_warrior_cleave" },
            { "", "", 11130, "inv_gauntlets_05" },
            { "", "", 25174, "ability_warrior_sunder" },
            { "", "", 5568, "spell_nature_natureswrath" },
        },
        [10504] = {
            { "", "", 25309, "spell_fire_immolation" },
            { "", "", 28340, "spell_shadow_unholystrength" },
            { "", "", 17820, "spell_shadow_gathershadows" },
            { "", "", 10955, "spell_nature_slow" },
            { "", "", 10326, "spell_holy_turnundead" },
        },
        [10502] = {
            { "", "", 11713, "spell_shadow_curseofsargeras" },
            { "", "", 14515, "spell_shadow_shadowworddominate" },
            { "", "", 6215, "spell_shadow_possession" },
            { "", "", 12528, "spell_holy_silence" },
            { "", "", 17289, "spell_shadow_shadowbolt" },
        },
        [1853] = {
            { "", "", 25346, "spell_nature_starfall" },
            { "", "", 18702, "spell_shadow_antishadow" },
            { "", "", 12040, "spell_shadow_antishadow" },
            { "", "", 17802, "spell_shadow_shadowbolt" },
        },
    },
    stratholme_main = {
        [10393] = {
            { "", "", 15230, "spell_arcane_starfire" },
            { "", "", 15499, "spell_frost_frostshock" },
            { "", "", 16799, "spell_frost_frostbolt02" },
        },
        [10558] = {
            { "", "", 16798, "spell_shadow_soothingkiss" },
            { "", "", 14443, "ability_upgrademoonglaive" },
        },
        [11143] = {
            { "", "", 7713, "spell_shadow_possession" },
            { "", "", 6253, "inv_gauntlets_05" },
            { "", "", 13338, "spell_shadow_curseoftounges" },
            { "", "", 12741, "spell_shadow_curseofmannoroth" },
            { "", "", 12542, "spell_shadow_possession" },
        },
        [10808] = {
            { "", "", 17470, "ability_ghoulfrenzy" },
            { "", "", 8599, "spell_shadow_unholyfrenzy" },
        },
        [11032] = {
            { "", "", 17233, "spell_holy_layonhands" },
        },
        [10811] = {
            { "", "", 17293, "spell_nature_cyclone" },
            { "", "", 17366, "spell_fire_sealoffire" },
        },
        [10813] = {
            { "", "", 17405, "spell_shadow_shadowworddominate" },
            { "", "", 13704, "spell_shadow_psychicscream" },
            { "", "", 15587, "spell_shadow_unholyfrenzy" },
            { "", "", 17399, "spell_shadow_shadowbolt" },
            { "", "", 15970, "spell_nature_sleep" },
        },
    },
    stratholme_service = {
        [10435] = {
            { "", "", 16793, "spell_shadow_chilltouch" },
            { "", "", 10887, "inv_gauntlets_04" },
            { "", "", 16791, "spell_shadow_unholyfrenzy" },
            { "", "", 14099, "inv_gauntlets_05" },
        },
        [10809] = {
            { "", "", 14331, "ability_gouge" },
        },
        [10436] = {
            { "", "", 16867, "spell_nature_drowsy" },
            { "", "", 16868, "spell_shadow_shadowbolt" },
            { "", "", 17244, "spell_shadow_charm" },
            { "", "", 18327, "spell_holy_silence" },
        },
        [10437] = {
            { "", "", 16418, "spell_shadow_carrionswarm" },
            { "", "", 4962, "spell_nature_earthbind" },
            { "", "", 6016, "spell_shadow_vampiricaura" },
            { "", "", 17235, "spell_shadow_contagion" },
        },
        [10438] = {
            { "", "", 17620, "spell_shadow_lifedrain02" },
            { "", "", 13322, "spell_frost_frostbolt02" },
            { "", "", 16869, "spell_frost_glacier" },
        },
        [10439] = {
            { "", "", 17687, "ability_ghoulfrenzy" },
            { "", "", 17307, "inv_gauntlets_05" },
            { "", "", 5568, "spell_nature_natureswrath" },
        },
        [10440] = {
            { "", "", 15496, "ability_warrior_cleave" },
            { "", "", 16856, "ability_warrior_savageblow" },
            { "", "", 17393, "spell_shadow_shadowbolt" },
            { "", "", 17467, "spell_shadow_unholystrength" },
        },
    },
}
