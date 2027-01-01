local gl = (type(DF_Locale) == "function") and DF_Locale() or "zhCN"
if gl ~= 'zhTW' then return end

local _, ns = ...

-- 台服客户端的首领战名称和生物名称不同的首领：[副本] = { [首领战名称] = 英文名 }
-- 击杀记录按名称比对时两种写法都认
ns.BossAlias = {
    blackfathom_deeps = { ["薩利維絲女士"] = "Lady Sarevess", ["暮光領主克爾里斯"] = "Twilight Lord Kelris", ["老瑟拉吉斯"] = "Old Serra'kis" },
    blackrock_depths = { ["達格蘭‧索瑞森大帝"] = "Emperor Dagran Thaurissan" },
    dire_maul_west = { ["伊琳娜·鴉橡"] = "Illyanna Ravenoak", ["博學者卡雷迪斯"] = "Magister Kalendris", ["赫爾努拉斯領主"] = "Lord Hel'nurath" },
    lower_blackrock_spire = { ["維姆薩拉克主宰"] = "Overlord Wyrmthalak", ["莫爾‧灰蹄"] = "Mor Grayhoof" },
    maraudon = { ["維利塔恩領主"] = "Lord Vyletongue", ["技工吉茲洛克"] = "Tinkerer Gizlock" },
    ragefire_chasm = { ["『飢餓者』塔拉加曼"] = "Taragaman the Hungerer", ["『塑能師』耶戈什"] = "Jergosh the Invoker" },
    razorfen_kraul = { ["拉姆塔斯主宰"] = "Overlord Ramtusk", ["卡爾加‧刺肋"] = "Charlga Razorflank" },
    scholomance = { ["阿萊克斯·巴羅夫領主"] = "Lord Alexei Barov", ["伊露希亞·巴羅夫女士"] = "Lady Illucia Barov" },
    shadowfang_keep = { ["『屠夫』銳爪"] = "Razorclaw the Butcher", ["『盲眼守衛』奧杜"] = "Odo the Blindwatcher", ["『吞噬者』芬魯斯"] = "Fenrus the Devourer" },
    sm_cathedral = { ["高等審判官法爾班克斯"] = "High Inquisitor Fairbanks", ["高等審判官懷特邁恩"] = "High Inquisitor Whitemane" },
    stratholme_main = { ["砲手威利"] = "Cannon Master Willey" },
    stratholme_service = { ["黑衣守衛劍類鍛造師"] = "Black Guard Swordsmith" },
    sunken_temple = { ["『預言者』迦瑪蘭"] = "Jammal'an the Prophet", ["編織者"] = "Weaver", ["伊蘭尼庫斯之影"] = "Shade of Eranikus" },
    the_deadmines = { ["礦工強森"] = "Miner Johnson", ["艾德溫‧范克里夫"] = "Edwin VanCleef", ["餅乾"] = "Cookie" },
    uldaman = { ["失蹤的矮人"] = "The Lost Dwarves" },
    upper_blackrock_spire = { ["瓦薩拉克領主"] = "Lord Valthalak" },
    wailing_caverns = { ["永生的沃爾丹"] = "Verdan the Everliving" },
}
