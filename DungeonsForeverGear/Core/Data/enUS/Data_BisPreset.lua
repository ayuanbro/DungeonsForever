local ns = _G.DF_NS or {}

if (type(DF_Locale) ~= "function") or DF_Locale() ~= "enUS" then return end

ns.BisPreset = {
    { slug = "warrior", specs = { { key = "arms", label = "Arms", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {278488}, neck = {279498}, shoulder = {273946}, back = {18204}, chest = {278452}, wrist = {278977}, hands = {278537}, waist = {278308}, legs = {278486}, feet = {280900}, finger = {280212}, finger2 = {278311}, trinket = {11815}, trinket2 = {22321}, main = {272604}, ranged = {278666} }, missingSlots = {} }, { id = "alt2", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {12640}, neck = {15411}, shoulder = {22241}, back = {272414}, chest = {252484}, wrist = {13400}, hands = {15063}, waist = {272403}, legs = {15062}, feet = {226857}, finger = {272408}, finger2 = {19325}, trinket = {22321}, trinket2 = {13965}, main = {647}, ranged = {19107} }, missingSlots = {} } } }, { key = "fury", label = "Fury", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {278488}, neck = {279498}, shoulder = {280903}, back = {18204}, chest = {278452}, wrist = {278977}, hands = {278537}, waist = {278308}, legs = {278486}, feet = {280900}, finger = {280212}, finger2 = {278311}, trinket = {19289}, trinket2 = {22321}, main = {17068}, off = {278224}, ranged = {278666} }, missingSlots = {} }, { id = "alt2", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {12640}, neck = {15411}, shoulder = {22241}, back = {272414}, chest = {252484}, wrist = {12936}, hands = {15063}, waist = {272403}, legs = {15062}, feet = {226857}, finger = {272408}, finger2 = {19325}, trinket = {22321}, trinket2 = {13965}, main = {22384}, off = {871}, ranged = {12651} }, missingSlots = {} } } }, { key = "prot", label = "Protection", presets = { { id = "pre", label = "Raid · Balanced", tab = "Raid · Balanced", level = 60, items = { head = {280910}, neck = {278475}, shoulder = {280909}, back = {278412}, chest = {280902}, wrist = {278549}, hands = {280899}, waist = {278303}, legs = {280907}, feet = {280906}, finger = {278426}, finger2 = {19325}, trinket = {272437}, trinket2 = {18466}, main = {280207}, off = {278216}, ranged = {278666} }, missingSlots = {} }, { id = "alt2", label = "Raid · Offensive", tab = "Raid · Offensive", level = 60, items = { head = {280904}, neck = {278475}, shoulder = {278297}, back = {278412}, chest = {280902}, wrist = {278322}, hands = {280899}, waist = {278303}, legs = {280901}, feet = {278961}, finger = {275981}, finger2 = {19325}, trinket = {272437}, trinket2 = {18466}, main = {280207}, off = {278216}, ranged = {278666} }, missingSlots = {} }, { id = "alt3", label = "Raid · Defensive", tab = "Raid · Defensive", level = 60, items = { head = {280910}, neck = {18404}, shoulder = {280909}, back = {278550}, chest = {280902}, wrist = {278549}, hands = {280905}, waist = {278240}, legs = {280907}, feet = {280906}, finger = {278426}, finger2 = {278269}, trinket = {272437}, trinket2 = {278208}, main = {280207}, off = {278216}, ranged = {278666} }, missingSlots = {} }, { id = "alt4", label = "Pre · Balanced", tab = "Pre · Balanced", level = 60, items = { head = {272787}, neck = {22150}, shoulder = {272789}, back = {272415}, chest = {226862}, wrist = {12936}, hands = {226861}, waist = {272403}, legs = {13498}, feet = {226857}, finger = {272408}, finger2 = {19325}, trinket = {272437}, trinket2 = {18466}, main = {11684}, off = {19321}, ranged = {18323} }, missingSlots = {} }, { id = "alt5", label = "Pre · Budget", tab = "Pre · Budget", level = 60, items = { head = {22411}, neck = {275736}, shoulder = {287022}, back = {272415}, chest = {15413}, wrist = {12936}, hands = {13162}, waist = {272403}, legs = {13498}, feet = {16734}, finger = {272408}, finger2 = {280015}, trinket = {272437}, trinket2 = {18466}, main = {13952}, off = {18696}, ranged = {18323} }, missingSlots = {} } } } } },
    { slug = "paladin", specs = { { key = "holy", label = "Holy", presets = { { id = "pre", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {226981}, neck = {278453}, shoulder = {280935}, back = {18510}, chest = {280934}, wrist = {278321}, hands = {274250}, waist = {278272}, legs = {280933}, feet = {280932}, finger = {280213}, finger2 = {275983}, trinket = {272439}, trinket2 = {18472}, main = {278551}, off = {279262}, ranged = {279248} }, missingSlots = {} } } }, { key = "prot", label = "Protection", presets = { { id = "pre", label = "Raid · Balanced", tab = "Raid · Balanced", level = 60, items = { head = {280937}, neck = {278475}, shoulder = {278297}, back = {278446}, chest = {280941}, wrist = {278507}, hands = {278418}, waist = {278240}, legs = {280940}, feet = {280939}, finger = {275984}, finger2 = {278426}, trinket = {272438}, trinket2 = {278208}, main = {280207}, off = {278216}, ranged = {23203} }, missingSlots = {} }, { id = "alt2", label = "Raid · Offensive", tab = "Raid · Offensive", level = 60, items = { head = {280937}, neck = {278475}, shoulder = {280942}, back = {278446}, chest = {280928}, wrist = {278507}, hands = {280925}, waist = {278240}, legs = {280940}, feet = {280939}, finger = {275982}, finger2 = {278921}, trinket = {22321}, trinket2 = {272437}, main = {280207}, off = {278216}, ranged = {23203} }, missingSlots = {} }, { id = "alt3", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {250597}, neck = {275736}, shoulder = {14552}, back = {18495}, chest = {226992}, wrist = {226985}, hands = {226990}, waist = {14620}, legs = {226988}, feet = {14621}, finger = {272409}, finger2 = {10795}, trinket = {14557}, trinket2 = {272440}, main = {22383}, off = {19321}, ranged = {23203} }, missingSlots = {} }, { id = "alt4", label = "Pre · Budget", tab = "Pre · Budget", level = 60, items = { head = {276071}, neck = {275736}, shoulder = {14552}, back = {18495}, chest = {14624}, wrist = {250583}, hands = {14622}, waist = {14620}, legs = {14623}, feet = {14621}, finger = {272409}, finger2 = {10795}, trinket = {20071}, trinket2 = {272440}, main = {22332}, off = {12602}, ranged = {272435} }, missingSlots = {} } } }, { key = "ret", label = "Retribution", presets = { { id = "pre", label = "Raid · Trad.", tab = "Raid · Trad.", level = 60, items = { head = {280930}, neck = {18404}, shoulder = {280929}, back = {278412}, chest = {280928}, wrist = {280211}, hands = {280925}, waist = {278616}, legs = {278932}, feet = {280926}, finger = {19325}, finger2 = {278921}, trinket = {19289}, trinket2 = {22321}, main = {272682}, ranged = {23203} }, missingSlots = {} }, { id = "alt2", label = "Raid · SP", tab = "Raid · SP", level = 60, items = { head = {250599}, neck = {278495}, shoulder = {280929}, back = {278539}, chest = {280928}, wrist = {280211}, hands = {280925}, waist = {278424}, legs = {278932}, feet = {280926}, finger = {19325}, finger2 = {278921}, trinket = {19289}, trinket2 = {22321}, main = {272682}, ranged = {23203} }, missingSlots = {} }, { id = "alt3", label = "Pre · 6-set", tab = "Pre · 6-set", level = 60, items = { head = {12640}, neck = {15411}, shoulder = {226969}, back = {272411}, chest = {226973}, wrist = {226970}, hands = {226975}, waist = {226971}, legs = {252606}, feet = {226974}, finger = {19325}, finger2 = {272406}, trinket = {13965}, trinket2 = {22321}, main = {647}, ranged = {23203} }, missingSlots = {} }, { id = "alt4", label = "Pre · 4-set", tab = "Pre · 4-set", level = 60, items = { head = {12640}, neck = {15411}, shoulder = {226969}, back = {272411}, chest = {252484}, wrist = {226970}, hands = {226975}, waist = {226971}, legs = {252606}, feet = {287033}, finger = {19325}, finger2 = {272406}, trinket = {13965}, trinket2 = {22321}, main = {647}, ranged = {23203} }, missingSlots = {} }, { id = "alt5", label = "Pre · SP", tab = "Pre · SP", level = 60, items = { head = {250599}, neck = {22403}, shoulder = {226969}, back = {272411}, chest = {226973}, wrist = {226970}, hands = {226975}, waist = {226971}, legs = {252606}, feet = {226974}, finger = {22339}, finger2 = {272406}, trinket = {13965}, trinket2 = {272438}, main = {647}, ranged = {23203} }, missingSlots = {} } } } } },
    { slug = "hunter", specs = { { key = "bm", label = "Beast Mastery", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {280898}, neck = {18404}, shoulder = {280897}, back = {278259}, chest = {252483}, wrist = {278473}, hands = {280893}, waist = {278308}, legs = {280895}, feet = {280894}, finger = {278426}, finger2 = {19325}, trinket = {19120}, trinket2 = {13965}, main = {278669}, ranged = {272594} }, missingSlots = {} }, { id = "alt2", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {252605}, neck = {15411}, shoulder = {272106}, back = {13340}, chest = {252483}, wrist = {18296}, hands = {15063}, waist = {22232}, legs = {15062}, feet = {226881}, finger = {272408}, finger2 = {19325}, trinket = {13965}, trinket2 = {22321}, main = {250619}, ranged = {19107} }, missingSlots = {} } } }, { key = "mm", label = "Marksmanship", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {252605}, neck = {18404}, shoulder = {280897}, back = {278259}, chest = {252483}, wrist = {278473}, hands = {278205}, waist = {278308}, legs = {278436}, feet = {280894}, finger = {278426}, finger2 = {19325}, trinket = {19120}, trinket2 = {22321}, main = {278669}, ranged = {272594} }, missingSlots = {} }, { id = "alt2", label = "Pre · Theory", tab = "Pre · Theory", level = 60, items = { head = {252605}, neck = {22340}, shoulder = {272106}, back = {13340}, chest = {252483}, wrist = {22011}, hands = {15063}, waist = {272397}, legs = {15062}, feet = {13967}, finger = {272408}, finger2 = {19325}, trinket = {13965}, trinket2 = {22321}, main = {250619}, ranged = {19107} }, missingSlots = {} }, { id = "alt3", label = "Pre · Mana", tab = "Pre · Mana", level = 60, items = { head = {22013}, neck = {12103}, shoulder = {13374}, back = {272414}, chest = {22060}, wrist = {226885}, hands = {226883}, waist = {272397}, legs = {226882}, feet = {226881}, finger = {272408}, finger2 = {19325}, trinket = {13965}, trinket2 = {22321}, main = {279910}, ranged = {19107} }, missingSlots = {} } } }, { key = "surv", label = "Survival", presets = { { id = "pre", label = "Raid · Full melee", tab = "Raid · Full melee", level = 60, items = { head = {278488}, neck = {18404}, shoulder = {280897}, back = {13340}, chest = {252483}, wrist = {278473}, hands = {278205}, waist = {278616}, legs = {278436}, feet = {280894}, finger = {19325}, finger2 = {278433}, trinket = {22321}, trinket2 = {19120}, main = {272452}, off = {18392}, ranged = {278666} }, missingSlots = {} }, { id = "alt2", label = "Raid · Weaving", tab = "Raid · Weaving", level = 60, items = { head = {252605}, neck = {18404}, shoulder = {280897}, back = {278259}, chest = {252483}, wrist = {278473}, hands = {278205}, waist = {278308}, legs = {278436}, feet = {280894}, finger = {19325}, finger2 = {278433}, trinket = {22321}, trinket2 = {19120}, main = {278614}, ranged = {278219} }, missingSlots = {} }, { id = "alt3", label = "Pre · Full melee", tab = "Pre · Full melee", level = 60, items = { head = {252605}, neck = {15411}, shoulder = {271956}, back = {13340}, chest = {252483}, wrist = {18375}, hands = {15063}, waist = {272397}, legs = {15062}, feet = {22061}, finger = {19325}, finger2 = {13098}, trinket = {22321}, trinket2 = {13965}, main = {1728}, off = {18392}, ranged = {18323} }, missingSlots = {} }, { id = "alt4", label = "Pre · Weaving", tab = "Pre · Weaving", level = 60, items = { head = {252605}, neck = {15411}, shoulder = {272106}, back = {13340}, chest = {252483}, wrist = {18375}, hands = {272099}, waist = {272397}, legs = {18736}, feet = {13967}, finger = {272408}, finger2 = {19325}, trinket = {22321}, trinket2 = {13965}, main = {13285}, ranged = {19107} }, missingSlots = {} } } } } },
    { slug = "rogue", specs = { { key = "assa", label = "Assassination", presets = { { id = "pre", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {226829}, neck = {15411}, shoulder = {15058}, back = {272414}, chest = {15056}, wrist = {226830}, hands = {21278}, waist = {272395}, legs = {226827}, feet = {226831}, finger = {19325}, finger2 = {272408}, trinket = {11815}, trinket2 = {22321}, main = {12590}, off = {18392}, ranged = {18323} }, missingSlots = {} } } }, { key = "combat", label = "Combat", presets = { { id = "pre", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {22005}, neck = {15411}, shoulder = {22008}, back = {272414}, chest = {252483}, wrist = {226830}, hands = {15063}, waist = {272395}, legs = {15062}, feet = {22003}, finger = {19325}, finger2 = {272408}, trinket = {13965}, trinket2 = {22321}, main = {1728}, off = {871}, ranged = {2100} }, missingSlots = {} } } }, { key = "sub", label = "Subtlety", presets = { { id = "pre", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {226829}, neck = {15411}, shoulder = {226826}, back = {272414}, chest = {252483}, wrist = {226830}, hands = {15063}, waist = {272395}, legs = {15062}, feet = {226831}, finger = {19325}, finger2 = {272408}, trinket = {260205}, trinket2 = {22321}, main = {12590}, off = {18392}, ranged = {2100} }, missingSlots = {} } } } } },
    { slug = "priest", specs = { { key = "disc", label = "Discipline", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {278318}, neck = {18723}, shoulder = {280917}, back = {278317}, chest = {280912}, wrist = {278505}, hands = {280913}, waist = {278272}, legs = {280915}, feet = {280914}, finger = {275983}, finger2 = {278519}, trinket = {19288}, trinket2 = {272439}, main = {278551}, off = {15805}, ranged = {279246} }, missingSlots = {} }, { id = "alt2", label = "Pre · High-end", tab = "Pre · High-end", level = 60, items = { head = {226947}, neck = {18723}, shoulder = {226951}, back = {18510}, chest = {14154}, wrist = {226949}, hands = {226950}, waist = {272394}, legs = {226946}, feet = {226952}, finger = {272407}, finger2 = {16058}, trinket = {18469}, trinket2 = {272439}, main = {13360}, off = {15805}, ranged = {22254} }, missingSlots = {} }, { id = "alt3", label = "Pre · Budget", tab = "Pre · Budget", level = 60, items = { head = {260212}, neck = {18723}, shoulder = {22405}, back = {272413}, chest = {13346}, wrist = {13958}, hands = {12554}, waist = {272394}, legs = {18386}, feet = {13282}, finger = {272407}, finger2 = {16058}, trinket = {18469}, trinket2 = {272439}, main = {13360}, off = {15805}, ranged = {22254} }, missingSlots = {} } } }, { key = "holy", label = "Holy", presets = { { id = "pre", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {226947}, neck = {1443}, shoulder = {226951}, back = {18510}, chest = {14154}, wrist = {226949}, hands = {226950}, waist = {272394}, legs = {226946}, feet = {226952}, finger = {16058}, finger2 = {272407}, trinket = {272439}, trinket2 = {18469}, main = {13360}, off = {15805}, ranged = {22254} }, missingSlots = {} } } }, { key = "shadow", label = "Shadow", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {278615}, neck = {278546}, shoulder = {278946}, back = {278270}, chest = {278236}, wrist = {278210}, hands = {278971}, waist = {18405}, legs = {279495}, feet = {278463}, finger = {278981}, finger2 = {275982}, trinket = {272438}, trinket2 = {278304}, main = {278229}, ranged = {278226} }, missingSlots = {} }, { id = "alt2", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {226955}, back = {272411}, chest = {14136}, wrist = {13409}, hands = {14146}, waist = {18405}, legs = {10252}, feet = {10247}, finger = {21563}, finger2 = {12545}, trinket = {272438}, trinket2 = {13968}, main = {13937}, ranged = {13396} }, missingSlots = {} }, { id = "alt3", label = "Pre · Budget", tab = "Pre · Budget", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {14112}, back = {272411}, chest = {14136}, wrist = {18497}, hands = {18407}, waist = {11662}, legs = {22342}, feet = {11822}, finger = {22339}, finger2 = {22433}, trinket = {272438}, trinket2 = {13968}, main = {18372}, off = {18316}, ranged = {13396} }, missingSlots = {} } } } } },
    { slug = "shaman", specs = { { key = "ele", label = "Elemental", presets = { { id = "pre", label = "Raid · T1 set", tab = "Raid · T1 set", level = 60, items = { head = {278457}, neck = {278495}, shoulder = {278959}, back = {278270}, chest = {278236}, wrist = {279494}, hands = {278552}, waist = {279489}, legs = {278414}, feet = {278301}, finger = {275982}, finger2 = {278395}, trinket = {272438}, trinket2 = {278304}, main = {278209}, off = {278658}, ranged = {23199} }, missingSlots = {} }, { id = "alt2", label = "Pre · Theory", tab = "Pre · Theory", level = 60, items = { head = {227002}, neck = {22403}, shoulder = {227003}, back = {272411}, chest = {280057}, wrist = {227001}, hands = {227006}, waist = {227008}, legs = {252486}, feet = {227007}, finger = {22339}, finger2 = {272406}, trinket = {272438}, trinket2 = {18471}, main = {20069}, ranged = {23199} }, missingSlots = {} }, { id = "alt3", label = "Pre · Easy", tab = "Pre · Easy", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {15067}, back = {272411}, chest = {15066}, wrist = {10265}, hands = {20133}, waist = {11662}, legs = {252486}, feet = {22240}, finger = {22339}, finger2 = {272406}, trinket = {272438}, trinket2 = {18471}, main = {13937}, ranged = {23199} }, missingSlots = {} } } }, { key = "enh", label = "Enhancement", presets = { { id = "pre", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {227021}, neck = {22403}, shoulder = {227003}, back = {272411}, chest = {227024}, wrist = {227017}, hands = {227006}, waist = {227018}, legs = {252486}, feet = {14616}, finger = {272406}, finger2 = {19325}, trinket = {22321}, trinket2 = {13965}, main = {19323}, ranged = {272432} }, missingSlots = {} }, { id = "alt2", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {278488}, neck = {18404}, shoulder = {278607}, back = {278539}, chest = {278314}, wrist = {278542}, hands = {278496}, waist = {278616}, legs = {278414}, feet = {278444}, finger = {278921}, finger2 = {278433}, trinket = {22321}, trinket2 = {278304}, main = {272858}, ranged = {272432} }, missingSlots = {} } } }, { key = "resto", label = "Restoration", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {278940}, neck = {278913}, shoulder = {278481}, back = {278317}, chest = {278422}, wrist = {278505}, hands = {278947}, waist = {278272}, legs = {278408}, feet = {278522}, finger = {278498}, finger2 = {275983}, trinket = {272439}, trinket2 = {11819}, main = {278664}, ranged = {249398} }, missingSlots = {} }, { id = "alt1", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {252561}, neck = {18723}, shoulder = {274222}, back = {18510}, chest = {13346}, wrist = {13969}, hands = {12554}, waist = {14553}, legs = {18386}, feet = {274217}, finger = {22334}, finger2 = {16058}, trinket = {272439}, trinket2 = {11819}, main = {13360}, off = {19312}, ranged = {249398} }, missingSlots = {} } } } } },
    { slug = "mage", specs = { { key = "arcane", label = "Arcane", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {280455}, neck = {278495}, shoulder = {280454}, back = {278270}, chest = {280450}, wrist = {280208}, hands = {280451}, waist = {18405}, legs = {278520}, feet = {280452}, finger = {278981}, finger2 = {278395}, trinket = {272438}, trinket2 = {278304}, main = {278229}, ranged = {278226} }, missingSlots = {} }, { id = "alt2", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {226935}, neck = {22403}, shoulder = {226936}, back = {272411}, chest = {14152}, wrist = {226929}, hands = {226930}, waist = {18405}, legs = {226933}, feet = {226931}, finger = {272406}, finger2 = {12543}, trinket = {13968}, trinket2 = {22268}, main = {22383}, off = {19315}, ranged = {13938} }, missingSlots = {} }, { id = "alt3", label = "Pre · Budget", tab = "Pre · Budget", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {18681}, back = {272411}, chest = {280057}, wrist = {16683}, hands = {16684}, waist = {11662}, legs = {16687}, feet = {22231}, finger = {272406}, finger2 = {12543}, trinket = {272438}, trinket2 = {22268}, main = {13937}, ranged = {13938} }, missingSlots = {} } } }, { key = "fire", label = "Fire", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {280455}, neck = {278495}, shoulder = {280454}, back = {278539}, chest = {280450}, wrist = {279047}, hands = {280451}, waist = {18405}, legs = {278389}, feet = {280452}, finger = {272406}, finger2 = {278395}, trinket = {272438}, trinket2 = {278304}, main = {944}, ranged = {278226} }, missingSlots = {} }, { id = "alt2", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {226935}, neck = {22403}, shoulder = {226936}, back = {272411}, chest = {14152}, wrist = {226929}, hands = {226930}, waist = {11662}, legs = {226933}, feet = {226931}, finger = {272406}, finger2 = {22339}, trinket = {272438}, trinket2 = {13968}, main = {944}, ranged = {13938} }, missingSlots = {} }, { id = "alt3", label = "Pre · Budget", tab = "Pre · Budget", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {18720}, back = {272411}, chest = {280057}, wrist = {10248}, hands = {18408}, waist = {11662}, legs = {13170}, feet = {22231}, finger = {272406}, finger2 = {22339}, trinket = {272438}, trinket2 = {13968}, main = {22335}, ranged = {13938} }, missingSlots = {} } } }, { key = "frost", label = "Frost", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {280455}, neck = {278495}, shoulder = {280454}, back = {278539}, chest = {14152}, wrist = {19595}, hands = {280451}, waist = {278659}, legs = {280453}, feet = {280452}, finger = {272406}, finger2 = {278395}, trinket = {272438}, trinket2 = {278304}, main = {944}, ranged = {278226} }, missingSlots = {} }, { id = "alt2", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {226935}, neck = {22403}, shoulder = {226936}, back = {272411}, chest = {14152}, wrist = {226929}, hands = {226930}, waist = {18405}, legs = {226933}, feet = {226931}, finger = {272406}, finger2 = {12543}, trinket = {13968}, trinket2 = {22268}, main = {944}, ranged = {19108} }, missingSlots = {} }, { id = "alt3", label = "Pre · Quick", tab = "Pre · Quick", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {18681}, back = {272411}, chest = {16688}, wrist = {16683}, hands = {13253}, waist = {272393}, legs = {16687}, feet = {22231}, finger = {272406}, finger2 = {22339}, trinket = {13968}, trinket2 = {22268}, main = {13964}, off = {22253}, ranged = {13938} }, missingSlots = {} } } } } },
    { slug = "warlock", specs = { { key = "affli", label = "Affliction", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {278280}, neck = {278495}, shoulder = {278946}, back = {278539}, chest = {14153}, wrist = {19595}, hands = {278971}, waist = {18405}, legs = {279495}, feet = {278463}, finger = {278981}, finger2 = {275982}, trinket = {18467}, trinket2 = {272438}, main = {278229}, ranged = {278226} }, missingSlots = {} }, { id = "alt2", label = "Raid · Demon Heart", tab = "Raid · Demon Heart", level = 60, items = { head = {280887}, neck = {278495}, shoulder = {280882}, back = {278539}, chest = {280883}, wrist = {19595}, hands = {280888}, waist = {18405}, legs = {279495}, feet = {280889}, finger = {278981}, finger2 = {275982}, trinket = {18467}, trinket2 = {272438}, main = {278229}, ranged = {278226} }, missingSlots = {} }, { id = "alt3", label = "Pre · Theory", tab = "Pre · Theory", level = 60, items = { head = {22267}, neck = {18691}, shoulder = {19050}, back = {272411}, chest = {14153}, wrist = {19595}, hands = {18407}, waist = {18405}, legs = {22342}, feet = {10247}, finger = {12545}, finger2 = {272406}, trinket = {272438}, trinket2 = {18467}, main = {20220}, ranged = {13396} }, missingSlots = {} }, { id = "alt4", label = "Pre · Realistic", tab = "Pre · Realistic", level = 60, items = { head = {22267}, neck = {18691}, shoulder = {14112}, back = {272411}, chest = {14136}, wrist = {18497}, hands = {18407}, waist = {272393}, legs = {22342}, feet = {11822}, finger = {12545}, finger2 = {272406}, trinket = {272438}, trinket2 = {18467}, main = {18534}, ranged = {13396} }, missingSlots = {} } } }, { key = "demo", label = "Demonology", presets = { { id = "pre", label = "Pre · Fire real.", tab = "Pre · Fire real.", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {18681}, back = {272411}, chest = {280057}, wrist = {18497}, hands = {18408}, waist = {11662}, legs = {13170}, feet = {11822}, finger = {22339}, finger2 = {272406}, trinket = {272438}, trinket2 = {18467}, main = {280082}, ranged = {13938} }, missingSlots = {} }, { id = "alt2", label = "Pre · Fire theory", tab = "Pre · Fire theory", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {19050}, back = {272411}, chest = {14153}, wrist = {19595}, hands = {22077}, waist = {18405}, legs = {22747}, feet = {11822}, finger = {22339}, finger2 = {272406}, trinket = {272438}, trinket2 = {18467}, main = {20220}, ranged = {13938} }, missingSlots = {} }, { id = "alt3", label = "Pre · Shadow real.", tab = "Pre · Shadow real.", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {18681}, back = {272411}, chest = {280057}, wrist = {18497}, hands = {18407}, waist = {11662}, legs = {22342}, feet = {22231}, finger = {22339}, finger2 = {272406}, trinket = {272438}, trinket2 = {13968}, main = {280082}, ranged = {13938} }, missingSlots = {} }, { id = "alt4", label = "Pre · Shadow theory", tab = "Pre · Shadow theory", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {19050}, back = {272411}, chest = {14153}, wrist = {19595}, hands = {22077}, waist = {18405}, legs = {22747}, feet = {22231}, finger = {22339}, finger2 = {272406}, trinket = {272438}, trinket2 = {13968}, main = {22383}, off = {19315}, ranged = {13938} }, missingSlots = {} } } }, { key = "destro", label = "Destruction", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {280887}, neck = {278495}, shoulder = {280882}, back = {278270}, chest = {280883}, wrist = {279047}, hands = {280888}, waist = {18405}, legs = {278520}, feet = {280889}, finger = {275982}, finger2 = {278395}, trinket = {18467}, trinket2 = {272438}, main = {278229}, ranged = {278226} }, missingSlots = {} }, { id = "alt2", label = "Pre · Theory", tab = "Pre · Theory", level = 60, items = { head = {22267}, neck = {19426}, shoulder = {19050}, back = {272411}, chest = {14153}, wrist = {19595}, hands = {14146}, waist = {18405}, legs = {22747}, feet = {11822}, finger = {12545}, finger2 = {272406}, trinket = {272438}, trinket2 = {18467}, main = {272603}, ranged = {13938} }, missingSlots = {} }, { id = "alt3", label = "Pre · Realistic", tab = "Pre · Realistic", level = 60, items = { head = {22267}, neck = {22403}, shoulder = {18681}, back = {272411}, chest = {13314}, wrist = {18497}, hands = {13253}, waist = {272393}, legs = {13170}, feet = {11822}, finger = {12545}, finger2 = {272406}, trinket = {272438}, trinket2 = {18467}, main = {944}, ranged = {13938} }, missingSlots = {} } } } } },
    { slug = "druid", specs = { { key = "balance", label = "Balance", presets = { { id = "pre", label = "Raid Recommended", tab = "Raid Recommended", level = 60, items = { head = {278457}, neck = {278495}, shoulder = {278607}, back = {278270}, chest = {278236}, wrist = {280208}, hands = {279485}, waist = {18405}, legs = {278414}, feet = {278274}, finger = {278395}, finger2 = {275982}, trinket = {272438}, trinket2 = {278304}, ranged = {272430} }, missingSlots = {} }, { id = "alt2", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {226773}, neck = {19426}, shoulder = {226778}, back = {272411}, chest = {226776}, wrist = {226775}, hands = {226777}, waist = {18405}, legs = {252486}, feet = {226774}, finger = {12543}, finger2 = {22339}, trinket = {272438}, trinket2 = {13968}, ranged = {272430} }, missingSlots = {} } } }, { key = "cat", label = "Feral (Cat)", presets = { { id = "pre", label = "Raid · Realistic", tab = "Raid · Realistic", level = 60, items = { head = {278488}, neck = {19491}, shoulder = {271955}, back = {278412}, chest = {252484}, wrist = {278435}, hands = {280209}, waist = {272396}, legs = {15065}, feet = {278930}, finger = {19325}, finger2 = {278426}, trinket = {13965}, trinket2 = {280065}, main = {278477}, ranged = {220606} }, missingSlots = {} }, { id = "alt2", label = "Raid · Alt", tab = "Raid · Alt", level = 60, items = { head = {278488}, neck = {19491}, shoulder = {280993}, back = {278412}, chest = {280994}, wrist = {278435}, hands = {280997}, waist = {272396}, legs = {280995}, feet = {280996}, finger = {19325}, finger2 = {278426}, trinket = {13965}, trinket2 = {280065}, main = {278477}, ranged = {220606} }, missingSlots = {} }, { id = "alt3", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {12587}, neck = {19491}, shoulder = {22241}, back = {13340}, chest = {252484}, wrist = {270124}, hands = {19049}, waist = {272396}, legs = {15065}, feet = {12553}, finger = {272408}, finger2 = {19325}, trinket = {13965}, trinket2 = {280065}, main = {19323}, ranged = {220606} }, missingSlots = {} } } }, { key = "bear", label = "Feral (Bear)", presets = { { id = "pre", label = "Raid · 5-set test", tab = "Raid · 5-set test", level = 60, items = { head = {278488}, neck = {278323}, shoulder = {280987}, back = {278446}, chest = {280988}, wrist = {278300}, hands = {280991}, waist = {278497}, legs = {280989}, feet = {280990}, finger = {279518}, finger2 = {278506}, trinket = {10418}, trinket2 = {278208}, main = {278228}, ranged = {23198} }, missingSlots = {} }, { id = "alt2", label = "Pre-Raid Recommended", tab = "Pre-Raid Recommended", level = 60, items = { head = {226801}, neck = {275736}, shoulder = {226798}, back = {272415}, chest = {226804}, wrist = {226796}, hands = {13258}, waist = {287040}, legs = {226799}, feet = {226803}, finger = {260216}, finger2 = {15855}, trinket = {272437}, trinket2 = {20071}, main = {18531}, ranged = {23198} }, missingSlots = {} } } }, { key = "resto", label = "Restoration", presets = { { id = "pre", label = "Pre · P1 test", tab = "Pre · P1 test", level = 60, items = { head = {280977}, neck = {278913}, shoulder = {280976}, back = {278317}, chest = {280974}, wrist = {278505}, hands = {280965}, waist = {278272}, legs = {280971}, feet = {278522}, finger = {278498}, finger2 = {275983}, trinket = {272439}, trinket2 = {19288}, main = {266153}, ranged = {279250} }, missingSlots = {} }, { id = "alt2", label = "Pre · Best", tab = "Pre · Best", level = 60, items = { head = {252561}, neck = {18723}, shoulder = {226785}, back = {18510}, chest = {12462}, wrist = {226782}, hands = {226784}, waist = {14553}, legs = {16694}, feet = {226781}, finger = {22334}, finger2 = {272407}, trinket = {272439}, trinket2 = {19288}, main = {13360}, off = {19312}, ranged = {272429} }, missingSlots = {} }, { id = "alt3", label = "Pre · Low-effort", tab = "Pre · Low-effort", level = 60, items = { head = {260212}, neck = {18723}, shoulder = {15061}, back = {272413}, chest = {13346}, wrist = {13208}, hands = {12554}, waist = {19047}, legs = {16694}, feet = {18507}, finger = {275740}, finger2 = {16058}, trinket = {272439}, trinket2 = {11832}, main = {13360}, off = {15805}, ranged = {272429} }, missingSlots = {} } } } } },
    }

ns.BisSrcFix = {
    [18316] = "Boss drop|Dire Maul: East · Pusillin",
    [18873] = "Vendor|PvP quartermaster",
    [23053] = "Boss drop|Naxxramas · Kel'Thuzad",
    [220606] = "Enchanting (320)|Crafted",
    [260212] = "Quest reward|Azshara",
    [260216] = "Quest reward|Blackmaw Hold",
    [270124] = "Quest reward|Dire Maul",
    [270226] = "Quest reward|Stranglethorn Vale",
    [275976] = "Vendor|Wardens",
    [280020] = "Boss drop|Shaper's Terrace · Thunderhoof",
    [280057] = "Boss drop|Blackmaw Hold · Impaan the Imprisoner",
    [280065] = "Boss drop|Blackmaw Hold · Blackmaw Behemoth",
    [281637] = "Quest reward",
}

-- 团本前 BIS 方案的专精标签（定义在 Data_BIS.lua）/ pre-raid BIS spec labels (defined in Data_BIS.lua)
do
    local EN = {
        ["元素"] = "Elemental", ["兽王"] = "Beast Mastery", ["冰霜"] = "Frost", ["增强"] = "Enhancement",
        ["奇袭"] = "Assassination", ["奥术"] = "Arcane", ["守护"] = "Guardian", ["射击"] = "Marksmanship",
        ["平衡"] = "Balance", ["恢复"] = "Restoration", ["恶魔"] = "Demonology", ["惩戒"] = "Retribution",
        ["戒律"] = "Discipline", ["战斗"] = "Combat", ["敏锐"] = "Subtlety", ["暗影"] = "Shadow",
        ["武器"] = "Arms", ["毁灭"] = "Destruction", ["火焰"] = "Fire", ["狂怒"] = "Fury",
        ["生存"] = "Survival", ["痛苦"] = "Affliction", ["神圣"] = "Holy", ["野性"] = "Feral",
        ["防护"] = "Protection",
    }
    local d = ns.BisPre
    for _, c in ipairs((type(d) == "table" and d.classes) or {}) do
        for _, sp in ipairs(c.specs or {}) do
            if type(sp) == "table" and sp.label then sp.label = EN[sp.label] or sp.label end
        end
    end
end

-- 团本前 BIS 方案的来源文字（副本/首领/任务/NPC/地区，定义在 Data_BIS.lua）
-- pre-raid BIS source text (dungeon / boss / quest / NPC / zone names, defined in Data_BIS.lua).
-- Boss names follow Data_DungeonLoot.lua so the boss jump keeps working on English clients.
do
    local EN = {
        ["2个区域"] = "2 zones",
        ["PvP 军需官"] = "PvP quartermaster",
        ["七贤之箱"] = "Chest of The Seven",
        ["不可宽恕者"] = "The Unforgiven",
        ["东瘟疫之地"] = "Eastern Plaguelands",
        ["为部落而战！"] = "For The Horde!",
        ["乌洛克"] = "Urok Doomhowl",
        ["伊兰尼库斯的阴影"] = "Shade of Eranikus",
        ["伊琳娜·暗木"] = "Illyanna Ravenoak",
        ["伊莫塔尔"] = "Immol'thar",
        ["传令官基尔图诺斯"] = "Kirtonos the Herald",
        ["傀儡统帅阿格曼奇"] = "Golem Lord Argelmach",
        ["克罗卡斯"] = "Captain Kromcrush",
        ["军官高图斯"] = "Warlord Goretooth",
        ["北方的死木熊怪"] = "Deadwood of the North",
        ["博学者麦库斯"] = "Lorekeeper Mykos",
        ["卡雷迪斯镇长"] = "Magister Kalendris",
        ["厄运之槌"] = "Dire Maul",
        ["厄运之槌 - 东"] = "Dire Maul East",
        ["厄运之槌 - 北"] = "Dire Maul North",
        ["厄运之槌 - 西"] = "Dire Maul West",
        ["古拉鲁克"] = "Goraluk Anvilcrack",
        ["吞咽者拉姆斯登"] = "Ramstein the Gorger",
        ["哈雷肯"] = "Halycon",
        ["国王麦格尼·铜须"] = "King Magni Bronzebeard",
        ["圣光之力"] = "The Light and How to Swing It",
        ["在梦中"] = "In Dreams",
        ["地下城"] = "Dungeon",
        ["塔纳利斯"] = "Tanaris",
        ["塞勒斯·萨雷芬图斯"] = "Cyrus Therepentous",
        ["多个首领"] = "Multiple bosses",
        ["多彩巨龙胸甲"] = "Breastplate of the Chromatic Flight",
        ["多彩挑战者腿甲"] = "Legplates of the Chromatic Defier",
        ["大酋长雷德·黑手"] = "Warchief Rend Blackhand",
        ["大领主泰兰·弗丁"] = "Highlord Taelan Fordring",
        ["奈鲁布恩坎"] = "Nerub'enkan",
        ["奥兹恩"] = "Alzzin the Wildshaper",
        ["奥格瑞玛"] = "Orgrimmar",
        ["奴役者基兹鲁尔"] = "Gizrul the Slavener",
        ["娜玛拉小姐"] = "Mistress Nagmara",
        ["安娜丝塔丽男爵夫人"] = "Baroness Anastari",
        ["安格弗将军"] = "General Angerforge",
        ["小个子约翰·米斯瑞尔"] = "Short John Mithril",
        ["小小的补偿"] = "Just Compensation",
        ["尖石首席法师"] = "Spirestone Lord Magus",
        ["巴瑟拉斯镇长"] = "Magistrate Barthilas",
        ["巴纳扎尔"] = "Balnazzar",
        ["库尔莫克"] = "Kormok",
        ["弗莱拉斯大使"] = "Ambassador Flamelash",
        ["弗雷斯特恩"] = "Hearthsinger Forresten",
        ["德莉亚娜"] = "Deliana",
        ["戈多克大王"] = "King Gordok",
        ["戈多克食人魔的事务"] = "Unfinished Gordok Business",
        ["托塞德林王子"] = "Prince Tortheldrin",
        ["指挥官沃恩"] = "War Master Voone",
        ["斯坦索姆"] = "Stratholme",
        ["斯坦索姆（主门）"] = "Stratholme Main Gate",
        ["斯坦索姆（后门）"] = "Stratholme Service Gate",
        ["无敌的潘佐尔"] = "Panzor the Invincible",
        ["暗影猎手沃什加斯"] = "Shadow Hunter Vosh'gajin",
        ["暴风城"] = "Stormwind",
        ["木喉要塞"] = "Timbermaw Hold",
        ["机器的崛起"] = "The Rise of the Machines",
        ["杰德"] = "Jed Runewatcher",
        ["档案管理员加尔福特"] = "Archivist Galford",
        ["欧莫克大王"] = "Highlord Omokk",
        ["残忍的提米"] = "Timmy the Cruel",
        ["比斯巨兽"] = "The Beast",
        ["沉没的神庙"] = "Sunken Temple",
        ["法尔林·树影"] = "Falrin Treeshaper",
        ["法尔林的复仇"] = "Falrin's Vendetta",
        ["洛考尔"] = "Lord Roccor",
        ["活跃的探子"] = "The Active Agent",
        ["海多斯博恩"] = "Hydrospawn",
        ["灼热峡谷"] = "Searing Gorge",
        ["炮手威利"] = "Cannon Master Willey",
        ["烈焰卫士艾博希尔"] = "Pyroguard Emberseer",
        ["烈焰精华"] = "A Taste of Flame",
        ["烟网蛛后"] = "Mother Smolderweb",
        ["热心的建议"] = "An Earnest Proposition",
        ["燃烧平原"] = "Burning Steppes",
        ["爱情药水"] = "The Love Potion",
        ["特迪斯·扭木"] = "Tendris Warpwood",
        ["玛亚拉·布莱特文"] = "Mayara Brightwing",
        ["玛格姆斯"] = "Magmus",
        ["瑞文戴尔男爵"] = "Baron Rivendare",
        ["瑞治维尔的箱子"] = "Delivery to Ridgewell",
        ["瑟雷姆·刺蹄"] = "Zevrim Thornhoof",
        ["瓦塔拉克公爵"] = "Lord Valthalak",
        ["石脊"] = "Stonespine",
        ["秩序竞技场: Gorosh the Dervish"] = "Ring of Law: Gorosh the Dervish",
        ["秩序竞技场: Grizzle"] = "Ring of Law: Grizzle",
        ["竞技场大师"] = "Arena Grandmaster",
        ["精英"] = "Elite",
        ["纳菲恩"] = "Nafien",
        ["维克图斯"] = "Vectus",
        ["维姆萨拉克"] = "Overlord Wyrmthalak",
        ["维雷克"] = "Verek",
        ["艾瓦·萨克霍夫"] = "Eva Sarkhoff",
        ["苍白的玛勒基"] = "Maleki the Pallid",
        ["苏斯"] = "Tsu'zee",
        ["荆棘谷"] = "Stranglethorn Vale",
        ["荆棘谷·[Pix Xizzix]"] = "Stranglethorn Vale · [Pix Xizzix]",
        ["荒芜之地"] = "Badlands",
        ["莫克瓦尔"] = "Mokvar",
        ["莱斯·霜语"] = "Ras Frostwhisper",
        ["菲拉斯"] = "Feralas",
        ["萨尔"] = "Thrall",
        ["萨格尼"] = "Sagorne Creststrider",
        ["落锤镇·卢瑟弗·图恩"] = "Hammerfall · Rutherford Twing",
        ["血骨傀儡"] = "Rattlegore",
        ["西瘟疫之地"] = "Western Plaguelands",
        ["观察者克鲁什"] = "Cho'Rush the Observer",
        ["詹迪斯·巴罗夫"] = "Jandice Barov",
        ["语出惊人的公主"] = "The Princess's Surprise",
        ["贝蒂娜·比格辛克"] = "Betina Bigglezink",
        ["贡品"] = "Tribute",
        ["赫尔努拉斯"] = "Lord Hel'nurath",
        ["辛德拉古灵"] = "Shen'dralar Ancient",
        ["辛德拉的宝藏"] = "The Treasure of the Shen'dralar",
        ["达克雷尔的威胁"] = "The Darkreaver Menace",
        ["达基萨斯将军"] = "General Drakkisath",
        ["达格兰·索瑞森大帝"] = "Emperor Dagran Thaurissan",
        ["迦罗娜：潜行与诡计研究"] = "Garona: A Study on Stealth and Treachery",
        ["通灵学院"] = "Scholomance",
        ["铁炉堡"] = "Ironforge",
        ["铁炉堡公主茉艾拉·铜须"] = "Princess Moira Bronzebeard",
        ["阿拉希高地"] = "Arathi Highlands",
        ["雷明顿·瑞治维尔伯爵"] = "Count Remington Ridgewell",
        ["首领掉落"] = "Boss drop",
        ["马杜克·布莱克波尔"] = "Marduk Blackpool",
        ["高图斯的命令"] = "Warlord's Command",
        ["鲁特维尔·沃拉图斯"] = "Lotwil Veriatus",
        ["黑暗院长加丁"] = "Darkmaster Gandling",
        ["黑石塔"] = "Blackrock Spire",
        ["黑石塔上层"] = "Upper Blackrock Spire",
        ["黑石塔下层"] = "Lower Blackrock Spire",
        ["黑石深渊"] = "Blackrock Depths",
        ["黑铁酒吧"] = "Grim Guzzler",
    }
    local function tr(v)
        if type(v) == "string" then return EN[v] or v end
        return v
    end
    local d = ns.BisPre
    for _, c in ipairs((type(d) == "table" and d.classes) or {}) do
        for _, sp in ipairs(c.specs or {}) do
            for _, list in pairs((type(sp) == "table" and type(sp.slots) == "table" and sp.slots) or {}) do
                if type(list) == "table" then
                    for _, it in ipairs(list) do
                        if type(it) == "table" then
                            it[3] = tr(it[3])
                            it[4] = tr(it[4])
                            if type(it[7]) == "table" then
                                for i = 1, #it[7] do it[7][i] = tr(it[7][i]) end
                            end
                        end
                    end
                end
            end
        end
    end
end

return nil
