local _, ns = ...

if (type(DF_Locale) ~= "function") or DF_Locale() ~= "enUS" then return end
local _, ns = ...

ns.MapPins = {
    ["barrow_deeps"] = {
        entrance = { { 10.8, 19, nil, 1 }, { 21.2, 62.9, nil, 1 }, { 41.8, 95.1, nil, 1 } },
    },
    ["hyjal_summit"] = {
        prev = { { 52.2, 31.6, 2, nil, nil, 1, 52.2, 30.5 } },
        next = { { 52.2, 30.5, 1, nil, nil, 2, 52.2, 31.6 } },
    },
    ["shapers_terrace"] = {
        entrance = { { 32.4, 65.9, nil, 1 } },
    },
    ["blackmaw_hold"] = {
        quest = { { 82.8, 21.9, 97173, 1 }, { 82.7, 21.9, 97198, 1 } },
        entrance = { { 14.5, 55.2, nil, 1 }, { 80, 77.2, nil, 1 } },
        prev = { { 56.6, 46.7, 1, nil, nil, 1, 49.5, 46.1 }, { 88.5, 89.1, 1, nil, nil, 1, 80, 51.6 }, { 31.1, 26, 1, nil, nil, 1, 28.1, 27.2 }, { 49.2, 30.1, 1, nil, nil, 1, 49.6, 34.7 } },
        next = { { 28.1, 27.2, 1, nil, nil, 1, 31.1, 26 }, { 49.5, 46.1, 1, nil, nil, 1, 56.6, 46.7 }, { 80, 51.6, 1, nil, nil, 1, 88.5, 89.1 }, { 49.6, 34.7, 1, nil, nil, 1, 49.2, 30.1 } },
    },
    ["alcaz_prison"] = {
        quest = { { 20.2, 84.5, 95262, 1 }, { 47.1, 33.9, 96332, 1 }, { 26.6, 80.2, 96335, 1 }, { 17.1, 79.7, 96772, 1 } },
        entrance = { { 89.8, 34.4, nil, 1 } },
        prev = { { 32.6, 33.5, 1, nil, nil, 1, 64.3, 21.6 } },
        next = { { 64.3, 21.6, 1, nil, nil, 1, 32.6, 33.5 } },
    },
    ["kroldok_stronghold"] = {
        quest = { { 69.1, 46.8, 94973, 1 }, { 69.1, 46.6, 94980, 1 } },
        entrance = { { 20.4, 80.6, nil, 1 } },
    },
    ["the_drowned_city"] = {
        entrance = { { 91.6, 45.2, nil, 1 } },
        prev = { { 76.1, 68.1, 1, nil, nil, 1, 55.1, 57.4 }, { 79.8, 94.7, 1, nil, nil, 1, 57.3, 86.5 } },
        next = { { 58.4, 87.1, 1, "Underwater", nil, 1, 79.8, 94.7 }, { 55.1, 57.4, 1, "Underwater", nil, 1, 76.1, 68.1 } },
    },
    ["blackrock_mountain"] = {
        prev = { { 58.8, 89, 2, nil, nil, 1, 43.9, 44.3 } },
        next = { { 43.9, 44.3, 1, nil, nil, 2, 58.8, 89 } },
        dungeon = { { 78.9, 33.2, 1, "upper_blackrock_spire", "Upper Blackrock Spire" }, { 82, 43.3, 1, "lower_blackrock_spire", "Lower Blackrock Spire" }, { 63.9, 71.5, 1, "" }, { 53.6, 81.4, 2, "" }, { 39.2, 18.8, 2, "" } },
    },
    ["lower_blackrock_spire"] = {
        quest = { { 52.4, 35, 4867, 4 } },
        entrance = { { 25.1, 38.6, nil, 1 }, { 37.5, 32.5, nil, 1 }, { 36.8, 42.2, nil, 4, nil, 9, 81.7, 43.5 }, { 65.9, 41.4, nil, 9 }, { 81.7, 43.5, nil, 9, nil, 4, 36.8, 42.2 }, { 78.9, 33.3, nil, 9 } },
        prev = { { 59.5, 57.8, 1, nil, nil, 2, 63.4, 58.1 }, { 64.3, 70, 1, nil, nil, 2, 65.2, 69.3 }, { 51.4, 74.3, 2, nil, nil, 3, 50.4, 73.8 }, { 57.9, 50.9, 2, nil, nil, 4, 53.4, 51 }, { 46.9, 65.9, 3, nil, nil, 4, 46.5, 66.2 }, { 54.3, 37.4, 3, nil, nil, 4, 53.9, 38 }, { 43, 77.3, 4, nil, nil, 5, 42.8, 74 }, { 40.6, 60.5, 6, nil, nil, 5, 40.1, 59.9 } },
        next = { { 38.2, 50, 1, nil, nil, 4, 36.8, 42.2 }, { 59.5, 58, 2, nil, nil, 1, 64.1, 58.1 }, { 65.2, 69.3, 2, nil, nil, 1, 64.3, 70 }, { 53.3, 50.8, 3, nil, nil, 2, 57.9, 50.9 }, { 50.4, 73.8, 3, nil, nil, 2, 51.4, 74.3 }, { 46.5, 66.2, 4, nil, nil, 3, 46.9, 65.9 }, { 53.4, 51, 4, nil, nil, 2, 57.9, 50.9 }, { 53.9, 38, 4, nil, nil, 3, 53.5, 38.2 }, { 43, 74.1, 5, nil, nil, 4, 43, 77.3 }, { 40.1, 59.9, 5, nil, nil, 6, 40.6, 60.5 } },
    },
    ["upper_blackrock_spire"] = {
        quest = { { 48.6, 38, 5160, 3 } },
        entrance = { { 37.3, 32.4, nil, 1 }, { 54.7, 20.9, nil, 3 } },
        prev = { { 30.3, 15.1, 2, nil, nil, 1, 30.2, 15.9 }, { 29.2, 41, 3, nil, nil, 2, 29, 40.9 } },
        next = { { 30.2, 15.9, 1, nil, nil, 2, 30.3, 15.1 }, { 29, 40.9, 2, nil, nil, 3, 29.2, 41 } },
    },
    ["stratholme_main"] = {
        entrance = { { 68.9, 88.2, nil, 1 }, { 64.1, 88, nil, 1 } },
        dungeon = { { 90, 32.9, 1, "stratholme_service" } },
    },
    ["stratholme_service"] = {

        entrance = { { 65.8, 90.7, nil, 2 } },
        dungeon = { { 58.6, 76.9, 2, "stratholme_main" } },
    },
    ["dire_maul_north"] = {

        entrance = { { 72.2, 92.5, nil, 1 } },
        dungeon = { { 62.8, 82.2, 1, "dire_maul_west" } },
    },
    ["maraudon"] = {
        quest = { { 57.7, 65.5, 7029, 3 }, { 57.7, 66, 7041, 3 }, { 48, 51.8, 7044, 3 }, { 23.7, 78, 7066, 2 }, { 45.6, 80.3, 93404, 2, "Small water orb above the water surface" }, { 42.6, 46.9, 96776, 2 } },
        entrance = { { 76.7, 65.6, nil, 1, nil, 4, 58, 32.2 }, { 62.3, 28.1, nil, 1, nil, 3, 78.8, 63.2 }, { 78.8, 63.2, nil, 3, nil, 1, 62.3, 28.1 }, { 55.6, 23.4, nil, 4, nil, 1, 76.7, 65.6 } },
        prev = { { 30, 4.4, 2, nil, nil, 1, 13.4, 58.4 }, { 23.9, 43.4, 3, "World map entrance" }, { 46.9, 88.2, 4, nil, nil, 3, 30.1, 43 }, { 47.9, 77.8, 4, nil, nil, 3, 27.7, 32 } },
        next = { { 13.4, 58.4, 1, nil, nil, 2, 30, 4.4 }, { 30.1, 43, 3, nil, nil, 4, 46.9, 88.2 }, { 27.7, 32, 3, nil, nil, 4, 47.9, 77.8 } },
    },
    ["scholomance"] = {
        quest = { { 52.9, 71.9, 4771, 2 } },
        entrance = { { 38.8, 65.4, nil, 1 } },
        prev = { { 62.4, 29.6, 2, nil, nil, 1, 66.6, 32.9 }, { 35.5, 80.4, 3, nil, nil, 2, 29.7, 86.8 }, { 58.3, 62.1, 3, nil, nil, 2, 64.5, 54 }, { 62.1, 30.3, 4, nil, nil, 3, 70.6, 46 }, { 48.2, 55.7, 4, nil, nil, 2, 41.1, 89.3 } },
        next = { { 66.6, 32.9, 1, nil, nil, 2, 62.4, 29.6 }, { 28.9, 32.7, 2, nil, nil, 3, 28.6, 18.7 }, { 64.5, 54, 2, nil, nil, 3, 58.3, 62.1 }, { 41.1, 89.3, 2, nil, nil, 4, 48.2, 55.7 }, { 29.7, 86.8, 2, nil, nil, 3, 35.5, 80.4 }, { 70.6, 46, 3, nil, nil, 4, 62.1, 30.3 }, { 28.6, 18.7, 3, nil, nil, 2, 28.9, 32.7 } },
    },
    ["dire_maul_west"] = {
        entrance = { { 93.5, 72.1, nil, 2 } },
        prev = { { 42.5, 12, 3, nil, nil, 2, 26.4, 18.8 }, { 56.7, 26, 3, nil, nil, 2, 39.3, 33.5 }, { 48.7, 73.3, 3, nil, nil, 2, 39.1, 72.1 }, { 77.1, 39.9, 4, nil, nil, 3, 56.3, 27.3 } },
        next = { { 39.3, 33.5, 2, nil, nil, 3, 56.7, 26 }, { 29.8, 42.5, 2, nil, nil, 4, 77.1, 39.9 }, { 26.4, 18.8, 2, nil, nil, 3, 42.5, 12 }, { 39.1, 72.1, 2, nil, nil, 3, 48.7, 73.3 } },
        dungeon = { { 85.7, 13.1, 4, "dire_maul_north" } },
    },
    ["dire_maul_east"] = {
        entrance = { { 7.1, 38.9, nil, 5 }, { 16.2, 85.4, nil, 5 }, { 95.3, 50.7, nil, 5 }, { 28, 55.2, nil, 6 } },
        prev = { { 62.1, 82.9, 6, nil, nil, 5, 51.3, 62.8 } },
        next = { { 51.3, 62.8, 5, nil, nil, 6, 62.1, 82.9 } },
    },
    ["blackrock_depths"] = {
        quest = { { 56.1, 96.8, 3802, 2 }, { 23.9, 50.9, 4024, 1, "Use the quest item Special Black Dragon Skin on the corpse to complete" }, { 61.5, 67.6, 4123, 2, "Open it with 12 keys, then activate and kill the boss to loot it" }, { 47.6, 57.5, 4126, 2, "Smash 3 Thunderbrew kegs to spawn Hurley Blackbreath; kill him and loot quest item \"Lost Thunderbrew Recipe\"" }, { 49.2, 63.9, 4136, 2, "Talk to Ribbly Screwspigot by the outside tables to start the fight" }, { 50.8, 60.9, 4201, 2, "Succubus quest pickup" }, { 34.5, 82.6, 4282, 2 }, { 52.1, 81.4, 4341, 1 }, { 65.7, 29.6, 7848, 2 }, { 53.5, 75.3, 82062, 2 } },
        entrance = { { 33.2, 79.2, nil, 1, nil, 4, 39.5, 17.9 }, { 67.2, 35.6, nil, 2 }, { 39.5, 17.9, nil, 4, nil, 1, 33.3, 78.9 } },
        prev = { { 66, 30.8, 1, nil, nil, 2, 60.8, 59.9 }, { 41.1, 64.6, 1, nil, nil, 2, 42, 94.1 }, { 47.9, 62.8, 1, nil, nil, 2, 45.8, 92.4 }, { 46.5, 50, 1, "Jump down", nil, 2, 47, 77.4 }, { 58.1, 87.8, 4, nil, nil, 3, 44.1, 44.6 } },
        next = { { 45.8, 92.4, 2, nil, nil, 1, 47.9, 62.8 }, { 42, 94.1, 2, nil, nil, 1, 41.1, 64.6 }, { 47, 77.4, 2, "Jump down", nil, 1, 46.5, 50 }, { 60.8, 59.9, 2, nil, nil, 1, 65.8, 30.3 }, { 44.1, 44.6, 3, nil, nil, 4, 58.1, 87.8 } },
    },
    ["sunken_temple"] = {
        quest = { { 70.7, 81.5, 3373, 1 }, { 50.1, 63.1, 3447, 3 }, { 21.2, 45.1, 3528, 1 } },
        entrance = { { 50, 32.7, nil, 2 } },
        prev = { { 77.8, 37.9, 2, nil, nil, 1, 59.5, 13.6 }, { 67.1, 57.8, 2, nil, nil, 1, 59.1, 20.9 }, { 20.1, 72.2, 2, nil, nil, 1, 39.8, 21.6 }, { 39.4, 20.5, 3, nil, nil, 2, 26.3, 39.4 }, { 39.3, 90.1, 3, nil, nil, 1, 42.3, 70.8 }, { 61.9, 90.6, 3, nil, nil, 1, 60, 70.3 }, { 61.9, 31.3, 3, nil, nil, 2, 67.7, 67 }, { 40.3, 28.5, 3, nil, nil, 2, 20.5, 71 } },
        next = { { 59.5, 13.6, 1, nil, nil, 2, 77.8, 37.9 }, { 42.3, 70.8, 1, nil, nil, 3, 39.3, 90.1 }, { 60, 70.3, 1, nil, nil, 3, 61.9, 90.6 }, { 59.1, 20.9, 1, nil, nil, 2, 66.8, 58 }, { 39.8, 21.6, 1, nil, nil, 2, 27.2, 73.3 }, { 26.3, 39.4, 2, nil, nil, 3, 39.4, 20.5 }, { 67.7, 67, 2, nil, nil, 3, 61.9, 31.3 }, { 25.9, 75.8, 2, nil, nil, 3, 40.3, 28.5 } },
    },
    ["zul_farrak"] = {
        quest = { { 28.9, 21.4, 2768, 1 }, { 29, 44.2, 2770, 1 }, { 26.4, 37.1, 2846, 1 }, { 55.1, 26.6, 2936, 1 } },
        entrance = { { 56.5, 90.1, nil, 1 } },
    },
    ["uldaman"] = {
        quest = { { 60.2, 51.5, 704, 3, "Loot the Carved Stone Urn nearby" }, { 54.4, 64.7, 709, 3 }, { 48.3, 28.7, 721, 3 }, { 54.5, 70, 722, 3, "Quest mob Magregan Deepshadow" }, { 38.6, 85.7, 1360, 3, "Loot Krom Stoutarm's Treasure from the chest on the ground" }, { 38.6, 5.5, 2278, 1, "After the final boss, enter The Hidden Chamber" }, { 54.2, 63.2, 2318, 1 }, { 33, 61.1, 2342, 3, "Loot Garrett Family Treasure from the chest on the ground" }, { 38.9, 14.4, 2361, 1 } },
        entrance = { { 68.1, 72.3, nil, 1, nil, 3, 36.8, 28.3 }, { 63.1, 62.1, nil, 2, nil, 1, 46.5, 22 }, { 36.8, 28.3, nil, 3, nil, 1 } },
        prev = { { 76, 37, 3, "Cave entrance" } },
        next = { { 46.5, 22, 1, nil, nil, 2, 63.1, 62.1 } },
    },
    ["razorfen_downs"] = {
        quest = { { 46, 62.5, 3341, 1 }, { 80.2, 21.7, 3523, 1 }, { 82.2, 19.6, 3525, 1 }, { 43.9, 56.4, 96773, 1, "Small orb next to the boss" }, { 43.9, 56.3, 97196, 1, "Small orb next to the boss" } },
        entrance = { { 24.4, 19, nil, 1 } },
    },
    ["sm_cathedral"] = {
        entrance = { { 62.3, 92, nil, 1, nil, 2, 80.3, 26.8 }, { 80.3, 26.8, nil, 2, nil, 1, 62.3, 92 } },
    },
    ["sm_armory"] = {
        entrance = { { 61.1, 95.6, nil, 1, nil, 2, 84.7, 43.1 }, { 84.9, 43.9, nil, 2, nil, 1, 61.1, 95.6 } },
    },
    ["sm_library"] = {
        quest = { { 83.4, 13.5, 1049, 1 }, { 45.5, 29.6, 1160, 1 } },
        entrance = { { 13, 24.5, nil, 1, nil, 2, 79.1, 60 }, { 79.1, 60, nil, 2, nil, 1, 13, 24.5 } },
    },
    ["sm_graveyard"] = {
        quest = { { 73.6, 57.2, 1051, 1 } },
        entrance = { { 84.4, 82.7, nil, 1, nil, 2, 68.2, 21.2 }, { 68.2, 21.2, nil, 2, nil, 1, 84.4, 82.7 } },
    },
    ["razorfen_kraul"] = {
        quest = { { 25.8, 27.4, 1102, 1 }, { 37, 31.9, 1144, 1 } },
        entrance = { { 71.6, 83.8, nil, 1 } },
    },
    ["gnomeregan"] = {
        quest = { { 37, 19.2, 2841, 4, "Search around here" }, { 82.8, 81, 2904, 2, "Escort quest: escort them back out the way you came" }, { 35.1, 62.8, 2945, 4, "Better drop rate here; clear more if it hasn't dropped" }, { 37.5, 65.7, 2951, 1 } },
        entrance = { { 64.4, 27.4, nil, 1, nil, 5, 29.3, 74.8 }, { 87, 48.1, nil, 3, nil, 5, 42.3, 12.9 }, { 29.3, 74.8, nil, 5, nil, 1, 64.4, 27.4 }, { 42.3, 12.9, nil, 5, nil, 3, 87, 48.1 } },
        prev = { { 61, 57.9, 2, nil, nil, 1, 34.8, 64.1 }, { 75.7, 80.6, 2, nil, nil, 1, 47.5, 83.6 }, { 46.6, 53.2, 4, nil, nil, 3, 22.9, 52.5 }, { 72.4, 76.2, 4, nil, nil, 3, 49.4, 71.3 }, { 45.5, 42.6, 3, nil, nil, 2, 43.2, 84.2 } },
        next = { { 47.5, 83.6, 1, nil, nil, 2, 75.7, 80.6 }, { 34.8, 64.1, 1, nil, nil, 2, 61, 57.9 }, { 43.2, 84.2, 2, nil, nil, 3, 45.5, 42.6 }, { 22.9, 52.5, 3, nil, nil, 4, 46.6, 53.2 }, { 49.4, 71.3, 3, nil, nil, 4, 72.4, 76.2 } },
    },
    ["the_stockade"] = {
        quest = { { 12.2, 15.2, 377, 1 }, { 69.7, 24.2, 378, 1 }, { 42, 40.8, 386, 1, "Targorr is inside the dungeon. He usually spawns in the first cell on the right or the second cell on the left of the central wing; rarely, in the northernmost cell between the two wings." }, { 88.2, 48, 391, 1 } },
        entrance = { { 50.1, 81.3, nil, 1 } },
    },
    ["blackfathom_deeps"] = {
        quest = { { 33.2, 40.4, 971, 1 }, { 20.8, 73.8, 1200, 1 }, { 20.9, 73.7, 6561, 1 }, { 41.9, 19.2, 6565, 2, "Lorgus Jett has multiple spawn points; use a macro to find him" }, { 42.5, 74.6, 6921, 2, "Water below the platform" } },
        entrance = { { 45.7, 11.5, nil, 1 }, { 39.1, 31.5, nil, 2, nil, 1, 61.9, 74.7 } },
        prev = { { 40.1, 61.7, 3, nil, nil, 2, 47.1, 72.4 } },
        next = { { 61.9, 74.7, 1, nil, nil, 2, 39.1, 31.5 }, { 45.8, 76.9, 2, nil, nil, 3, 40.1, 61.7 } },
    },
    ["onyxias_lair"] = {
        entrance = { { 33.9, 20.7 } },
    },
    ["city_of_dalaran"] = {
        quest = { { 45.5, 17.7, 92458, 1, "After the final boss, loot the corpse" }, { 59, 62.7, 96986, 1 }, { 54, 59.4, 96986, 2 }, { 34, 36.9, 96987, 1, "Get the quest from the goblin at the sewer entrance" }, { 37.1, 41, 96987, 2, "Get the quest from the goblin at the sewer entrance" }, { 48.9, 43.3, 96988, 1, "Loot sentinel corpses; damaged ones work too" } },
        entrance = { { 15.5, 26.3, nil, 2 } },
        prev = { { 59, 79.4, 2, nil, nil, 1, 56.3, 63.4 }, { 64.3, 40.7, 2, "You can jump here from above", nil, 1, 45.5, 55.9 } },
        next = { { 56.3, 63.4, 1, nil, nil, 2, 65.6, 46.5 }, { 45.5, 55.9, 1, "Can jump into the sewer below", nil, 2, 44.5, 25.8 } },
    },
    ["excavation_wetlands"] = {
        quest = { { 25.4, 51.3, 95646, 1 }, { 44.1, 80.5, 95647, 1 }, { 28.2, 67.2, 95682, 1 }, { 24.4, 61, 95772, 1 } },
        entrance = { { 83.7, 40.1, nil, 1 } },
    },
    ["hall_of_thanes"] = {
        quest = { { 41.5, 65, 96395, 1 }, { 55, 22, 98423, 1 } },
        entrance = { { 50.5, 94.9, nil, 1 } },
    },
    ["ragefire_chasm"] = {
        quest = { { 56, 34.1, 5724, 1 } },
        entrance = { { 61, 7.4, nil, 1 } },
    },
    ["ruins_of_lordaeron"] = {

        quest = { { 46.7, 59.4, 92401, 1 }, { 31.3, 21.2, 95189, 1, "Lordaeron Shield spawn" }, { 34.3, 47.2, 95189, 1, "Lordaeron Shield spawn" }, { 40.2, 26.4, 95189, 1, "Lordaeron Shield spawn" }, { 55.7, 58.4, 95189, 1, "Lordaeron Shield spawn" }, { 67, 47.6, 95189, 1, "Lordaeron Shield spawn" }, { 31.3, 21.4, 95204, 1, "Lordaeron Shield spawn" }, { 34.3, 47.3, 95204, 1, "Lordaeron Shield spawn" }, { 40.1, 26.3, 95204, 1, "Lordaeron Shield spawn" }, { 55.7, 58.3, 95204, 1, "Lordaeron Shield spawn" }, { 66.8, 47.6, 95204, 1, "Lordaeron Shield spawn" } },
        entrance = { { 61.2, 21.5, nil, 1 } },
    },
    ["shadowfang_keep"] = {
        quest = { { 46.1, 62.6, 1013, 4, "One reset per 30s" }, { 62.5, 15.7, 1014, 6 }, { 56.5, 58.5, 1098, 1 } },
        entrance = { { 70.4, 60.9, nil, 1 } },
        prev = { { 35.9, 66.9, 1, nil, nil, 7, 23.8, 76 }, { 27.1, 88.6, 2, nil, nil, 1, 36.1, 39.8 }, { 62, 12.6, 2, nil, nil, 1, 15.1, 85.9 }, { 52.7, 89.2, 3, nil, nil, 4, 52.3, 87.7 }, { 52.6, 89.1, 4, nil, nil, 5, 49.2, 77.5 }, { 42.7, 73.2, 5, nil, nil, 6, 41.5, 84.4 }, { 43.4, 33, 7, nil, nil, 3, 53.7, 59.8 } },
        next = { { 15.1, 85.9, 1, "Dining hall", nil, 2 }, { 36.1, 39.8, 1, "Dining hall", nil, 2 }, { 53.7, 59.8, 3, nil, nil, 7, 43.4, 33 }, { 45.6, 75.7, 4, nil, nil, 3, 52.7, 89.2 }, { 49.2, 77.5, 5, nil, nil, 4, 52.6, 89.1 }, { 41.5, 84.4, 6, nil, nil, 5, 49.2, 77.5 }, { 23.8, 76, 7, nil, nil, 1, 35.9, 66.9 } },
    },
    ["the_deadmines"] = {
        quest = { { 54.6, 90.2, 167, 3 }, { 45.4, 79.7, 168, 3 }, { 12.6, 82.4, 92753, 2 } },
        entrance = { { 30.8, 15.7, nil, 1, nil, 3, 24.8, 50.7 }, { 84.5, 43, nil, 2 }, { 24.8, 50.7, nil, 3, nil, 1, 30.8, 15.7 } },
        next = { { 65.8, 69.5, 1, nil, nil, 2 }, { 12.5, 70.4, 2, nil, nil, 1 } },
    },
    ["wailing_caverns"] = {
        quest = { { 37.9, 60.8, 959, 2, "Stealthed goblin: Mad Magglish, loot 99-Year-Old Port" }, { 39.2, 63.4, 962, 1, "Obtainable inside or outside the dungeon" }, { 45.1, 63.7, 1486, 1, "Obtainable inside or outside the dungeon" }, { 69.9, 89.8, 1487, 1, "Clear extra wind serpents or you'll have to farm more" }, { 42.3, 63.5, 1491, 1, "Obtainable inside or outside the dungeon" }, { 36.9, 15.4, 6981, 1 } },
        entrance = { { 46.3, 59.2, nil, 1, nil, 2, 54.9, 66.7 }, { 54.9, 66.7, nil, 2, nil, 1, 47.1, 60.3 } },
    },
}
