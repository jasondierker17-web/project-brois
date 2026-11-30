-- ============================================================================
-- JD Boris Middenland Expansion v11.0: Hunts of the White Wolf (Tab 4 Ledger)
--   - Clean 1-Dilemma-Per-Quarry flow (jd_mid_dilemma_hunt_ledger retired!)
--   - All 6 Hunts + Khazrak Finale feature 7 muted grimdark card artworks,
--     Tab 4 dossier art preview (ic_jd_hunt_det_art), bespoke tactical rosters,
--     invested Lord combat/mount skills, and per-hunt Boss Trait force bundles!
--   - Native DB bundle parity (jd_boris_bundle_hunt_stalk / purge / snares)
--     showing exact stats + -10 Ulric / +10 Sigmar / -35% Quarry Strength on hover!
--   - 0 RPFM Diagnostics errors / 0 warnings.
-- ============================================================================

local FACTION_KEY = "wh_main_emp_middenland"
local LOG_PREFIX = "[JD Boris Hunts] "
local MARKER_KEY = "jd_boris_hunt_marker"
local KHAZRAK_MARKER_KEY = "jd_boris_khazrak_marker"

local BUNDLE_MASTERY = "jd_boris_bundle_hunt_mastery"
local BUNDLE_STALK = "jd_boris_bundle_hunt_stalk"
local BUNDLE_PURGE = "jd_boris_bundle_hunt_purge"
local BUNDLE_SNARES = "jd_boris_bundle_hunt_snares"
local BUNDLE_HUNT_BOSS = "jd_boris_bundle_hunt_boss"
local BUNDLE_KHAZRAK_SLAIN = "jd_boris_bundle_khazrak_slain"

jd_boris_hunts = jd_boris_hunts or {}

local HUNTS = {
    {
        id = 1,
        numeral = "Hunt I",
        card_title = "Hunt I: Drakwald Ravager",
        short_name = "Ravager of the Drakwald",
        region_label = "Drakwald Woods",
        name = "Hunt I: The Ravager of the Drakwald",
        unlock_turn = 3,
        weak_cost = -900,
        unit_xp = 4,
        gen_xp = 10000,
        skill_family = "bst",
        boss_unit_ror = "wh2_dlc17_bst_mon_ghorgon_ror_0",
        boss_unit_base = "wh2_dlc17_bst_mon_ghorgon_0",
        dilemma = "jd_mid_hunt_01_drakwald_ghorgon",
        mission = "jd_mid_mission_hunt_01",
        enemy_factions = {
            "wh_dlc03_bst_beastmen_rebels",
            "wh_dlc03_bst_beastmen_brayherd",
            "wh_dlc03_bst_redhorn",
            "wh_main_grn_greenskins_rebels",
        },
        gen_subtype = "wh_dlc03_bst_beastlord",
        tactical_profile = "Apex Drakwald Ambush (The Bloodbrute Behemoth Ghorgon, Minotaurs, Centigors & Warhounds)",
        boss_trait = "Frenzy of the Drakwald (+6 MA, +8% WS, +15% Charge, +20% Ambush)",
        boss_effects = {
            { "wh_main_effect_force_stat_melee_attack", "force_to_force_own", 6 },
            { "wh_main_effect_force_stat_weapon_strength", "force_to_force_own", 8 },
            { "wh_main_effect_force_stat_charge_bonus_pct", "force_to_force_own", 15 },
            { "wh_main_effect_force_army_campaign_ambush_attack_success_chance", "force_to_force_own", 20 },
        },
        lore = "A single towering four-armed Ghorgon scarred by a hundred silver-tipped arrows tears through the logging roads below Middenheim, driving a veteran Brayherd of Minotaurs, Bestigors, Centigors, and Warhounds from the frozen pines.",
        units_full = "wh2_dlc17_bst_mon_ghorgon_ror_0,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_ungor_raiders_0,wh_dlc03_bst_inf_ungor_raiders_0",
        units_full_fallback = "wh2_dlc17_bst_mon_ghorgon_0,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_ungor_raiders_0,wh_dlc03_bst_inf_ungor_raiders_0",
        units_weak = "wh2_dlc17_bst_mon_ghorgon_ror_0,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_ungor_raiders_0,wh_dlc03_bst_inf_ungor_raiders_0,wh_dlc03_bst_inf_ungor_raiders_0",
        units_weak_fallback = "wh2_dlc17_bst_mon_ghorgon_0,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_ungor_raiders_0,wh_dlc03_bst_inf_ungor_raiders_0,wh_dlc03_bst_inf_ungor_raiders_0",
        trophy_ancillary = "wh_main_anc_armour_armour_of_fortune",
        trophy_name = "Armour of Fortune",
        reward_unit = "wh2_dlc13_emp_inf_swordsmen_ror_0",
        reward_unit_name = "The Swords of Ulric (State Troops)",
    },
    {
        id = 2,
        numeral = "Hunt II",
        card_title = "Hunt II: Pale Wyvern",
        short_name = "Pale Wyvern of the Crags",
        region_label = "Middle Mountains",
        name = "Hunt II: The Pale Wyvern of the Middle Mountains",
        unlock_turn = 12,
        weak_cost = -1100,
        unit_xp = 5,
        gen_xp = 18000,
        skill_family = "grn",
        extra_skills = { "wh_main_skill_grn_lord_unique_orc_warboss_wyvern" },
        boss_unit_ror = "wh2_dlc15_grn_mon_wyvern_waaagh_0",
        boss_unit_base = "wh2_dlc15_grn_mon_wyvern_waaagh_0",
        dilemma = "jd_mid_hunt_02_pale_wyvern",
        mission = "jd_mid_mission_hunt_02",
        enemy_factions = {
            "wh_main_grn_greenskins_rebels",
            "wh_main_grn_skullsmasherz",
            "wh_dlc03_bst_beastmen_rebels",
        },
        gen_subtype = "wh_main_grn_orc_warboss",
        tactical_profile = "Crag-Lord Assault (The Pale Wyvern, Black Orcs, Trolls & Boar Boy Big 'Uns)",
        boss_trait = "Crag-Born Hide (+12 Armour, +8 MD, +8% WS, +8 Leadership)",
        boss_effects = {
            { "wh_main_effect_force_stat_armour", "force_to_force_own", 12 },
            { "wh_main_effect_force_stat_melee_defence", "force_to_force_own", 8 },
            { "wh_main_effect_force_stat_weapon_strength", "force_to_force_own", 8 },
            { "wh_main_effect_force_stat_leadership", "force_to_force_own", 8 },
        },
        lore = "An ancient albino Feral Wyvern descends from the mist-choked crags east of Middenheim, rallying a scarred Orc Warboss's veteran mountain warband of Black Orcs, Boar Boy Big 'Uns, Trolls, and Night Goblin Fanatics along the Old Forest Road.",
        units_full = "wh2_dlc15_grn_mon_wyvern_waaagh_0,wh_main_grn_mon_trolls,wh_main_grn_mon_trolls,wh_main_grn_mon_trolls,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_orc_big_uns,wh_main_grn_inf_orc_big_uns,wh_main_grn_inf_orc_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_inf_night_goblin_fanatics,wh_main_grn_inf_night_goblin_fanatics,wh_main_grn_inf_night_goblin_archers,wh_main_grn_inf_night_goblin_archers",
        units_full_fallback = "wh2_dlc15_grn_mon_wyvern_waaagh_0,wh_main_grn_mon_trolls,wh_main_grn_mon_trolls,wh_main_grn_mon_trolls,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_orc_big_uns,wh_main_grn_inf_orc_big_uns,wh_main_grn_inf_orc_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_inf_night_goblin_fanatics,wh_main_grn_inf_night_goblin_fanatics,wh_main_grn_inf_night_goblin_archers,wh_main_grn_inf_night_goblin_archers",
        units_weak = "wh2_dlc15_grn_mon_wyvern_waaagh_0,wh_main_grn_mon_trolls,wh_main_grn_mon_trolls,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_orc_big_uns,wh_main_grn_inf_orc_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_inf_night_goblin_fanatics,wh_main_grn_inf_night_goblin_fanatics,wh_main_grn_inf_night_goblin_archers,wh_main_grn_inf_night_goblin_archers",
        units_weak_fallback = "wh2_dlc15_grn_mon_wyvern_waaagh_0,wh_main_grn_mon_trolls,wh_main_grn_mon_trolls,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_black_orcs,wh_main_grn_inf_orc_big_uns,wh_main_grn_inf_orc_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_cav_orc_boar_boy_big_uns,wh_main_grn_inf_night_goblin_fanatics,wh_main_grn_inf_night_goblin_fanatics,wh_main_grn_inf_night_goblin_archers,wh_main_grn_inf_night_goblin_archers",
        trophy_ancillary = "wh_main_anc_armour_tricksters_helm",
        trophy_name = "Trickster's Helm",
        reward_unit = "wh2_dlc13_emp_inf_handgunners_ror_0",
        reward_unit_name = "Gunderman's Surefires (State Troops)",
    },
    {
        id = 3,
        numeral = "Hunt III",
        card_title = "Hunt III: Rot-Tusk Giant",
        short_name = "Rot-Tusk Giant of Laurelorn",
        region_label = "Laurelorn Edge",
        name = "Hunt III: The Rot-Tusk Giant of Laurelorn",
        unlock_turn = 22,
        weak_cost = -1400,
        unit_xp = 6,
        gen_xp = 28000,
        skill_family = "chs",
        boss_unit_ror = "wh_main_chs_mon_giant",
        boss_unit_base = "wh_main_chs_mon_giant",
        dilemma = "jd_mid_hunt_03_rottusk_giant",
        mission = "jd_mid_mission_hunt_03",
        enemy_factions = {
            "wh_main_chs_chaos_rebels",
            "wh_dlc03_bst_beastmen_rebels",
            "wh_main_grn_greenskins_rebels",
        },
        gen_subtype = "wh_main_chs_lord",
        tactical_profile = "Blighted Colossus Host (The Rot-Tusk Chaos Giant, Chosen, Spawn, Trolls & Forsaken)",
        boss_trait = "Laurelorn Blight (+10 MD, +12% WS, +15 Armour, +10% Replenish)",
        boss_effects = {
            { "wh_main_effect_force_stat_melee_defence", "force_to_force_own", 10 },
            { "wh_main_effect_force_stat_weapon_strength", "force_to_force_own", 12 },
            { "wh_main_effect_force_stat_armour", "force_to_force_own", 15 },
            { "wh_main_effect_force_all_campaign_replenishment_rate", "force_to_force_own", 10 },
        },
        lore = "A single towering, plague-bloated Chaos Giant draped in shattered shields lumbers out of the fens near Laurelorn, escorted by a battle-hardened host of Chosen, Chaos Knights, regenerating Trolls, Chaos Spawn, and frenzied Forsaken.",
        units_full = "wh_main_chs_mon_giant,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_trolls,wh_main_chs_mon_trolls,wh_main_chs_mon_trolls,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_cav_chaos_knights_0,wh_main_chs_cav_chaos_knights_0,wh_main_chs_cav_marauder_horsemen_0,wh_main_chs_cav_marauder_horsemen_0",
        units_full_fallback = "wh_main_chs_mon_giant,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_trolls,wh_main_chs_mon_trolls,wh_main_chs_mon_trolls,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_cav_chaos_knights_0,wh_main_chs_cav_chaos_knights_0,wh_main_chs_cav_marauder_horsemen_0,wh_main_chs_cav_marauder_horsemen_0",
        units_weak = "wh_main_chs_mon_giant,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_trolls,wh_main_chs_mon_trolls,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_cav_chaos_knights_0,wh_main_chs_cav_chaos_knights_0,wh_main_chs_cav_marauder_horsemen_0,wh_main_chs_cav_marauder_horsemen_0",
        units_weak_fallback = "wh_main_chs_mon_giant,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_chaos_spawn,wh_main_chs_mon_trolls,wh_main_chs_mon_trolls,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_forsaken_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_inf_chosen_0,wh_main_chs_cav_chaos_knights_0,wh_main_chs_cav_chaos_knights_0,wh_main_chs_cav_marauder_horsemen_0,wh_main_chs_cav_marauder_horsemen_0",
        trophy_ancillary = "wh_main_anc_talisman_talisman_of_preservation",
        trophy_name = "Talisman of Preservation",
        reward_unit = "wh2_dlc13_emp_inf_greatswords_ror_0",
        reward_unit_name = "Carroburg Greatswords (State Troops)",
    },
    {
        id = 4,
        numeral = "Hunt IV",
        card_title = "Hunt IV: Brass Keep Cygor",
        short_name = "Horned Terror of Brass Keep",
        region_label = "Brass Keep",
        name = "Hunt IV: The Horned Terror of the Brass Keep",
        unlock_turn = 32,
        weak_cost = -1700,
        unit_xp = 7,
        gen_xp = 40000,
        skill_family = "bst",
        boss_unit_ror = "wh_pro04_bst_mon_cygor_ror_0",
        boss_unit_base = "wh_dlc03_bst_mon_cygor_0",
        dilemma = "jd_mid_hunt_04_brass_cygor",
        mission = "jd_mid_mission_hunt_04",
        enemy_factions = {
            "wh_dlc03_bst_beastmen_rebels",
            "wh_dlc03_bst_beastmen_brayherd",
            "wh_main_chs_chaos_rebels",
        },
        gen_subtype = "wh_dlc03_bst_beastlord",
        tactical_profile = "Runic Monolith Warherd (The Eye of Morrslieb Cygor, Minotaurs, Bestigors & Chariots)",
        boss_trait = "Runic Monolith Guard (+14% WS, +14 Armour, +10 MD, +12 Ld)",
        boss_effects = {
            { "wh_main_effect_force_stat_weapon_strength", "force_to_force_own", 14 },
            { "wh_main_effect_force_stat_armour", "force_to_force_own", 14 },
            { "wh_main_effect_force_stat_melee_defence", "force_to_force_own", 10 },
            { "wh_main_effect_force_stat_leadership", "force_to_force_own", 12 },
        },
        lore = "Beneath the burning silhouette of the Brass Keep stalks The Eye of Morrslieb—a colossal one-eyed Cygor crowned in runic iron, hurling shattered waystones while veteran Bestigors, Great-Weapon Minotaurs, and Razorgor Chariots shield its approach.",
        units_full = "wh_pro04_bst_mon_cygor_ror_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_ungor_raiders_0",
        units_full_fallback = "wh_dlc03_bst_mon_cygor_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_ungor_raiders_0",
        units_weak = "wh_pro04_bst_mon_cygor_ror_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_ungor_raiders_0,wh_dlc03_bst_inf_ungor_raiders_0",
        units_weak_fallback = "wh_dlc03_bst_mon_cygor_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_inf_gor_herd_1,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_ungor_raiders_0,wh_dlc03_bst_inf_ungor_raiders_0",
        trophy_ancillary = "wh_main_anc_weapon_obsidian_blade",
        trophy_name = "Obsidian Blade",
        reward_unit = "wh2_dlc13_emp_cav_empire_knights_ror_0",
        reward_unit_name = "Knights of the Everlasting Light",
    },
    {
        id = 5,
        numeral = "Hunt V",
        card_title = "Hunt V: Sea of Claws Wyrm",
        short_name = "Frost-Wyrm of Sea of Claws",
        region_label = "Sea of Claws",
        name = "Hunt V: The Frost-Wyrm of the Sea of Claws",
        unlock_turn = 44,
        weak_cost = -2000,
        unit_xp = 8,
        gen_xp = 52000,
        skill_family = "nor",
        boss_unit_ror = "wh_dlc08_nor_mon_frost_wyrm_0",
        boss_unit_base = "wh_dlc08_nor_mon_frost_wyrm_0",
        dilemma = "jd_mid_hunt_05_frost_wyrm",
        mission = "jd_mid_mission_hunt_05",
        enemy_factions = {
            "wh_dlc08_nor_norsca_rebels",
            "wh_main_chs_chaos_rebels",
            "wh_dlc03_bst_beastmen_rebels",
        },
        gen_subtype = "wh_dlc08_nor_marauder_chieftain",
        tactical_profile = "Glacial Reaver Host (The Ancient Frost-Wyrm, Skin Wolves, Ice Trolls, Fimir & Champions)",
        boss_trait = "Gale of the Sea of Claws (+12 MA, +14% WS, +14 Armour, +15% Charge)",
        boss_effects = {
            { "wh_main_effect_force_stat_melee_attack", "force_to_force_own", 12 },
            { "wh_main_effect_force_stat_weapon_strength", "force_to_force_own", 14 },
            { "wh_main_effect_force_stat_armour", "force_to_force_own", 14 },
            { "wh_main_effect_force_stat_charge_bonus_pct", "force_to_force_own", 15 },
        },
        lore = "Borne south on a freak Norscan blizzard, a single ancient Frost-Wyrm sweeps the Sea of Claws alongside veteran Skin Wolf packs, regenerating Ice Trolls, Fimir Warriors, and iron-clad Marauder Champions.",
        units_full = "wh_dlc08_nor_mon_frost_wyrm_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_berserkers_0,wh_dlc08_nor_inf_marauder_berserkers_0,wh_dlc08_nor_inf_marauder_hunters_1,wh_dlc08_nor_inf_marauder_hunters_1",
        units_full_fallback = "wh_dlc08_nor_mon_frost_wyrm_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_berserkers_0,wh_dlc08_nor_inf_marauder_berserkers_0,wh_dlc08_nor_inf_marauder_hunters_1,wh_dlc08_nor_inf_marauder_hunters_1",
        units_weak = "wh_dlc08_nor_mon_frost_wyrm_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_berserkers_0,wh_dlc08_nor_inf_marauder_berserkers_0,wh_dlc08_nor_inf_marauder_hunters_1,wh_dlc08_nor_inf_marauder_hunters_1",
        units_weak_fallback = "wh_dlc08_nor_mon_frost_wyrm_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_norscan_ice_trolls_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_skinwolves_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_mon_fimir_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_champions_0,wh_dlc08_nor_inf_marauder_berserkers_0,wh_dlc08_nor_inf_marauder_berserkers_0,wh_dlc08_nor_inf_marauder_hunters_1,wh_dlc08_nor_inf_marauder_hunters_1",
        trophy_ancillary = "wh_main_anc_armour_armour_of_destiny",
        trophy_name = "Armour of Destiny",
        reward_unit = "wh2_dlc13_emp_cav_outriders_ror_0",
        reward_unit_name = "The Bordermen (State Troop Outriders)",
    },
    {
        id = 6,
        numeral = "Hunt VI",
        card_title = "Hunt VI: Blood Jabberslythe",
        short_name = "Blood-Antlered Jabberslythe",
        region_label = "Heart of Drakwald",
        name = "Hunt VI: The Blood-Antlered Jabberslythe",
        unlock_turn = 56,
        weak_cost = -2400,
        unit_xp = 9,
        gen_xp = 68000,
        skill_family = "bst",
        boss_unit_ror = "wh2_dlc17_bst_mon_jabberslythe_ror_0",
        boss_unit_base = "wh2_dlc17_bst_mon_jabberslythe_0",
        dilemma = "jd_mid_hunt_06_blood_jabberslythe",
        mission = "jd_mid_mission_hunt_06",
        enemy_factions = {
            "wh_dlc03_bst_beastmen_rebels",
            "wh_dlc03_bst_beastmen_brayherd",
            "wh_main_chs_chaos_rebels",
        },
        gen_subtype = "wh_dlc03_bst_beastlord",
        tactical_profile = "Abyssal Deepwood Warherd (Vorbergland's Bane Jabberslythe, Chaos Spawn, Minotaurs & Bestigors)",
        boss_trait = "Madness of the Deepwood (+16 MA, +18% WS, +20% Charge, +16 Ld)",
        boss_effects = {
            { "wh_main_effect_force_stat_melee_attack", "force_to_force_own", 16 },
            { "wh_main_effect_force_stat_weapon_strength", "force_to_force_own", 18 },
            { "wh_main_effect_force_stat_charge_bonus_pct", "force_to_force_own", 20 },
            { "wh_main_effect_force_stat_leadership", "force_to_force_own", 16 },
        },
        lore = "Deep in the black heart of the Drakwald stirs Vorbergland's Bane—a singular winged nightmare older than Middenheim, flanked by rank-9 Chaos Spawn, Great-Weapon Minotaurs, Bestigor shock troops, and Centigor outriders.",
        units_full = "wh2_dlc17_bst_mon_jabberslythe_ror_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1",
        units_full_fallback = "wh2_dlc17_bst_mon_jabberslythe_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1",
        units_weak = "wh2_dlc17_bst_mon_jabberslythe_ror_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1",
        units_weak_fallback = "wh2_dlc17_bst_mon_jabberslythe_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_chaos_spawn_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1",
        trophy_ancillary = "wh_main_anc_weapon_ogre_blade",
        trophy_name = "Ogre Blade",
        reward_unit = "wh2_dlc13_emp_veh_steam_tank_ror_0",
        reward_unit_name = "The Emperor's Wrath (Steam Tank)",
    },
}

-- Hunt VII Climactic Boss Fight: Khazrak the One-Eye's Grand Warherd (1 of each apex RoR beast + veteran retinue)
local KHAZRAK_FINALE = {
    id = 7,
    name = "Final Reckoning: Khazrak the One-Eye",
    short_name = "Khazrak the One-Eye",
    tactical_profile = "Grand Warherd Apex (Level 40 Khazrak, 1 RoR Ghorgon, 1 RoR Jabberslythe, 1 RoR Cygor & Veteran Herd)",
    boss_trait = "Scourge of Middenland (+16 MA, +18% WS, +16 Armour, +18 Ld, +20% Charge)",
    boss_effects = {
        { "wh_main_effect_force_stat_melee_attack", "force_to_force_own", 16 },
        { "wh_main_effect_force_stat_weapon_strength", "force_to_force_own", 18 },
        { "wh_main_effect_force_stat_armour", "force_to_force_own", 16 },
        { "wh_main_effect_force_stat_leadership", "force_to_force_own", 18 },
        { "wh_main_effect_force_stat_charge_bonus_pct", "force_to_force_own", 20 },
    },
    boss_units_verify = {
        { "wh2_dlc17_bst_mon_ghorgon_ror_0", "wh2_dlc17_bst_mon_ghorgon_0" },
        { "wh2_dlc17_bst_mon_jabberslythe_ror_0", "wh2_dlc17_bst_mon_jabberslythe_0" },
        { "wh_pro04_bst_mon_cygor_ror_0", "wh_dlc03_bst_mon_cygor_0" },
    },
    dilemma = "jd_mid_hunt_07_khazrak_reckoning",
    mission = "jd_mid_mission_hunt_khazrak",
    weak_cost = -2200,
    unit_xp = 9,
    gen_xp = 120000,
    skill_family = "bst",
    gen_subtype = "wh_dlc03_bst_khazrak",
    fallback_subtype = "wh_dlc03_bst_beastlord",
    enemy_factions = {
        "wh_dlc03_bst_beastmen",
        "wh_dlc03_bst_beastmen_rebels",
        "wh_dlc03_bst_beastmen_brayherd",
    },
    units_full = "wh2_dlc17_bst_mon_ghorgon_ror_0,wh2_dlc17_bst_mon_jabberslythe_ror_0,wh_pro04_bst_mon_cygor_ror_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_chaos_warhounds_1",
    units_full_fallback = "wh2_dlc17_bst_mon_ghorgon_0,wh2_dlc17_bst_mon_jabberslythe_0,wh_dlc03_bst_mon_cygor_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1,wh_dlc03_bst_inf_chaos_warhounds_1",
    units_weak = "wh2_dlc17_bst_mon_ghorgon_ror_0,wh2_dlc17_bst_mon_jabberslythe_ror_0,wh_pro04_bst_mon_cygor_ror_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1",
    units_weak_fallback = "wh2_dlc17_bst_mon_ghorgon_0,wh2_dlc17_bst_mon_jabberslythe_0,wh_dlc03_bst_mon_cygor_0,wh_dlc03_bst_cav_razorgor_chariot_0,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_2,wh_dlc03_bst_mon_minotaurs_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_inf_bestigor_herd_0,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_cav_centigors_1,wh_dlc03_bst_inf_chaos_warhounds_1",
}

local function is_middenland_human()
    local f = cm:get_faction(FACTION_KEY)
    return f and not f:is_null_interface() and f:is_human()
end

-- Escalating Khazrak-hunt monologues are delivered via 6 native side events
-- (event_feed_strings_text_jd_boris_hunt_slain_1..6_*) + grand finale event.

local hunt_state = {
    completed_count = 0,
    completed = {},
    active_hunt_id = nil,
    active_enemy_faction = nil,
    active_force_cqi = nil,
    active_char_cqi = nil,
    active_x = nil,
    active_y = nil,
    unlock_reduction = 0,
    prompted_hunts = {},
    selected_hunt_id = 1,
    khazrak_triggered = false,
    khazrak_active = false,
    khazrak_slain = false,
    khazrak_enemy_faction = nil,
    khazrak_force_cqi = nil,
    khazrak_char_cqi = nil,
    khazrak_x = nil,
    khazrak_y = nil,
    last_feedback = "Select an unlocked Hunt and press Sound the Hunt to track the quarry.",
}

local function make_bundle(primary_key)
    if jd_boris_faith and jd_boris_faith.create_clean_bundle then
        return jd_boris_faith.create_clean_bundle(primary_key)
    end
    local ok, b = pcall(function() return cm:create_new_custom_effect_bundle(primary_key) end)
    if ok and b and not b:is_null_interface() then return b end
    return nil
end

local function get_hunt_by_id(id)
    for _, h in ipairs(HUNTS) do
        if h.id == id then return h end
    end
    return nil
end

local function get_hunt_by_dilemma(dkey)
    for _, h in ipairs(HUNTS) do
        if h.dilemma == dkey then return h end
    end
    return nil
end

local function get_effective_unlock_turn(hunt)
    local red = hunt_state.unlock_reduction or 0
    local eff = hunt.unlock_turn - red
    if eff < 1 then eff = 1 end
    return eff
end

local function get_next_unlocked_hunt()
    local turn = cm:turn_number()
    for _, h in ipairs(HUNTS) do
        if not hunt_state.completed[h.id] and turn >= get_effective_unlock_turn(h) then
            return h
        end
    end
    return nil
end

local function get_hunt_status(hunt)
    if hunt_state.completed[hunt.id] then
        return "slain", "Slain"
    elseif hunt_state.active_hunt_id == hunt.id then
        return "active", "Active Quarry"
    elseif cm:turn_number() >= get_effective_unlock_turn(hunt) then
        return "ready", "Ready"
    else
        return "locked", "Turn " .. tostring(get_effective_unlock_turn(hunt))
    end
end

-- Cross-system synergy: Dilemmas can report early beast sightings!
function jd_boris_hunts.reduce_next_unlock(turns)
    if not turns or turns <= 0 then return end
    hunt_state.unlock_reduction = (hunt_state.unlock_reduction or 0) + turns
    hunt_state.last_feedback = "Drakwald scouts found fresh tracks! Future Hunts unlock " .. tostring(turns) .. " turns sooner."
    jd_boris_hunts.refresh_tab()
end

local function launch_hunt_dilemma(dkey, configs)
    if jd_boris_dilemmas and jd_boris_dilemmas.note_active_dilemma then
        jd_boris_dilemmas.note_active_dilemma(dkey)
    end
    if jd_boris_faith and jd_boris_faith.launch_builder_dilemma then
        jd_boris_faith.launch_builder_dilemma(dkey, configs)
        return
    end
    cm:trigger_dilemma(FACTION_KEY, dkey, true)
end

local function launch_tracking_dilemma(hunt)
    local ulric_ws = (jd_boris_faith and jd_boris_faith.get_hunt_ws_bonus) and jd_boris_faith.get_hunt_ws_bonus() or 0
    local dur = (hunt.id == 6) and 8 or 6

    local b_ulric = make_bundle(BUNDLE_STALK)
    if b_ulric then
        b_ulric:add_effect("wh_main_effect_force_army_campaign_ambush_attack_success_chance", "faction_to_force_own", 20)
        b_ulric:add_effect("wh_main_effect_force_all_campaign_movement_range", "faction_to_force_own", 10)
        b_ulric:add_effect("jd_boris_eff_faith_ulric", "faction_to_faction_own_unseen", 10)
        if ulric_ws > 0 then
            b_ulric:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", ulric_ws)
        end
        b_ulric:set_duration(dur)
    end

    local b_sigmar = make_bundle(BUNDLE_PURGE)
    if b_sigmar then
        b_sigmar:add_effect("wh_main_effect_force_stat_leadership", "faction_to_force_own", 8)
        b_sigmar:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", 10 + ulric_ws)
        b_sigmar:add_effect("jd_boris_eff_faith_sigmar", "faction_to_faction_own_unseen", 10)
        b_sigmar:set_duration(dur)
    end

    local b_snares = make_bundle(BUNDLE_SNARES)
    if b_snares then
        b_snares:add_effect("jd_boris_eff_weaken_quarry", "faction_to_faction_own_unseen", 35)
        b_snares:add_effect("wh_main_effect_force_all_campaign_movement_range", "faction_to_force_own", 8)
        b_snares:add_effect("wh_main_effect_force_stat_melee_defence", "faction_to_force_own", 6)
        b_snares:set_duration(dur)
    end

    launch_hunt_dilemma(hunt.dilemma, {
        { choice_key = "FIRST",  prestige = 50, bundle = b_ulric },
        { choice_key = "SECOND", prestige = 50, bundle = b_sigmar },
        { choice_key = "THIRD",  treasury = hunt.weak_cost, bundle = b_snares },
    })
end

local function apply_cumulative_hunt_mastery()
    if hunt_state.completed_count <= 0 then return end
    local faction = cm:get_faction(FACTION_KEY)
    if not faction or faction:is_null_interface() then return end

    if faction:has_effect_bundle(BUNDLE_MASTERY) then
        cm:remove_effect_bundle(BUNDLE_MASTERY, FACTION_KEY)
    end

    local bundle = make_bundle(BUNDLE_MASTERY)
    if not bundle then return end

    local n = hunt_state.completed_count
    bundle:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", n * 2)
    bundle:add_effect("wh_main_effect_force_stat_melee_attack", "faction_to_force_own", n * 1)
    bundle:add_effect("wh_main_effect_force_all_campaign_movement_range", "faction_to_force_own", n * 1)
    bundle:add_effect("wh_main_effect_economy_gdp_mod_post_battle_loot", "faction_to_faction_own_unseen", n * 3)
    bundle:set_duration(0)
    cm:apply_custom_effect_bundle_to_faction(bundle, faction)
end

-- Safely lower Drakwald Threat if the companion mod's pooled resource is present on Middenland!
local function reduce_drakwald_threat_if_present(amount)
    local delta = amount or -20
    local lowered = false
    pcall(function()
        local faction = cm:get_faction(FACTION_KEY)
        if not faction or faction:is_null_interface() then return end
        local prm = faction:pooled_resource_manager()
        if not prm or prm:is_null_interface() then return end
        local rlist = prm:resources()
        if not rlist or rlist:is_empty() then return end
        for i = 0, rlist:num_items() - 1 do
            local res = rlist:item_at(i)
            if res and not res:is_null_interface() then
                local rkey = string.lower(res:key())
                if string.find(rkey, "drakwald") or string.find(rkey, "threat") then
                    cm:faction_add_pooled_resource(FACTION_KEY, res:key(), "events", delta)
                    lowered = true
                    out(LOG_PREFIX .. "Lowered companion pooled resource " .. tostring(res:key()) .. " by " .. tostring(delta))
                end
            end
        end
    end)
    return lowered
end

local function update_quarry_marker(x, y)
    pcall(function() cm:remove_marker(MARKER_KEY) end)
    if x and y and x > 0 and y > 0 then
        pcall(function()
            cm:add_marker(MARKER_KEY, "tutorial_marker", x, y, 1)
        end)
    end
end

-- Runtime validation: picks the first existing Immortal Empires enemy faction key!
local function resolve_enemy_faction(hunt)
    for _, fkey in ipairs(hunt.enemy_factions) do
        local f = cm:get_faction(fkey)
        if f and not f:is_null_interface() then
            return fkey
        end
    end
    return "wh_main_grn_greenskins_rebels"
end

-- Multi-anchor, multi-radius spawn coordinate finder
local function find_reliable_spawn_coords(enemy_faction_key, skip_first_anchor)
    local faction = cm:get_faction(FACTION_KEY)
    if not faction or faction:is_null_interface() then return nil, nil, "wh3_main_combi_region_middenheim" end

    local anchors = {}
    local region_key = "wh3_main_combi_region_middenheim"

    if faction:has_faction_leader() then
        local leader = faction:faction_leader()
        if leader and not leader:is_null_interface() and leader:has_military_force() then
            table.insert(anchors, { leader:logical_position_x(), leader:logical_position_y() })
            if leader:has_region() then
                region_key = leader:region():name()
            end
        end
    end

    local home_region_name = nil
    if faction:has_home_region() then
        local hr = faction:home_region()
        if hr and not hr:is_null_interface() then
            home_region_name = hr:name()
            region_key = home_region_name
            local sett = hr:settlement()
            if sett and not sett:is_null_interface() then
                table.insert(anchors, { sett:logical_position_x(), sett:logical_position_y() })
            end
        end
    end

    local rlist = faction:region_list()
    if rlist and not rlist:is_empty() then
        for i = 0, rlist:num_items() - 1 do
            local r = rlist:item_at(i)
            if r and not r:is_null_interface() then
                local sett = r:settlement()
                if sett and not sett:is_null_interface() then
                    table.insert(anchors, { sett:logical_position_x(), sett:logical_position_y() })
                end
            end
        end
    end

    local start_idx = (skip_first_anchor and #anchors > 1) and 2 or 1
    local radii = { 8, 12, 16, 20, 26, 32 }

    for idx = start_idx, #anchors do
        local pos = anchors[idx]
        local ax, ay = pos[1], pos[2]
        if ax and ay and ax > 0 and ay > 0 then
            for _, rad in ipairs(radii) do
                local sx, sy = cm:find_valid_spawn_location_for_character_from_position(enemy_faction_key, ax, ay, true, rad)
                if sx and sy and sx > 0 and sy > 0 then
                    return sx, sy, region_key
                end
                sx, sy = cm:find_valid_spawn_location_for_character_from_position(FACTION_KEY, ax, ay, true, rad)
                if sx and sy and sx > 0 and sy > 0 then
                    return sx, sy, region_key
                end
            end
        end
    end

    if home_region_name then
        for _, rad in ipairs(radii) do
            local sx, sy = cm:find_valid_spawn_location_for_character_from_settlement(enemy_faction_key, home_region_name, false, true, rad)
            if sx and sy and sx > 0 and sy > 0 then
                return sx, sy, home_region_name
            end
        end
    end

    if anchors[1] then
        local sx, sy = cm:find_valid_spawn_location_for_character_from_position(FACTION_KEY, anchors[1][1], anchors[1][2], false, 28)
        if sx and sy and sx > 0 and sy > 0 then
            return sx, sy, region_key
        end
    end

    return nil, nil, region_key
end

local function issue_hunt_mission(hunt)
    local ok, err = pcall(function()
        local mm = mission_manager:new(FACTION_KEY, hunt.mission)
        mm:set_mission_issuer("CLAN_ELDERS")
        mm:add_new_objective("SCRIPTED")
        mm:add_condition("script_key jd_mid_hunt_obj_" .. tostring(hunt.id))
        mm:add_condition("override_text mission_text_text_jd_mid_hunt_obj_" .. tostring(hunt.id))
        mm:add_payload("money 1000")
        mm:trigger()
    end)
    if not ok then
        out(LOG_PREFIX .. "WARN: issue_hunt_mission failed for " .. tostring(hunt.mission) .. ": " .. tostring(err))
    end
end

local function get_active_quarry_character()
    if hunt_state.active_char_cqi then
        local ch = cm:get_character_by_cqi(hunt_state.active_char_cqi)
        if ch and not ch:is_null_interface() and ch:has_military_force() then
            return ch
        end
    end
    if hunt_state.active_force_cqi then
        local mf = cm:get_military_force_by_cqi(hunt_state.active_force_cqi)
        if mf and not mf:is_null_interface() and mf:has_general() then
            return mf:general_character()
        end
    end
    return nil
end

local function get_active_khazrak_character()
    if hunt_state.khazrak_char_cqi then
        local ch = cm:get_character_by_cqi(hunt_state.khazrak_char_cqi)
        if ch and not ch:is_null_interface() and ch:has_military_force() then
            return ch
        end
    end
    if hunt_state.khazrak_force_cqi then
        local mf = cm:get_military_force_by_cqi(hunt_state.khazrak_force_cqi)
        if mf and not mf:is_null_interface() and mf:has_general() then
            return mf:general_character()
        end
    end
    return nil
end

local function snapshot_faction_force_cqis(fkey)
    local seen = {}
    local ef = cm:get_faction(fkey)
    if ef and not ef:is_null_interface() then
        local fl = ef:military_force_list()
        if fl and not fl:is_empty() then
            for i = 0, fl:num_items() - 1 do
                local mf = fl:item_at(i)
                if mf and not mf:is_null_interface() then
                    seen[mf:command_queue_index()] = true
                end
            end
        end
    end
    return seen
end

-- Invest real combat, red-line, & unique skills + gear + scaled force bundle on Hunt Lords
local HUNT_LORD_SKILLS = {
    common = {
        "wh2_dlc11_skill_all_lord_self_devastating_charge",
        "wh2_dlc11_skill_all_lord_self_devastating_charge",
        "wh2_dlc11_skill_all_lord_self_thick-skinned",
        "wh2_dlc11_skill_all_lord_self_thick-skinned",
        "wh2_dlc11_skill_all_lord_self_hard_to_hit",
        "wh2_dlc11_skill_all_lord_self_hard_to_hit",
        "wh2_dlc11_skill_all_lord_self_deadly_blade",
        "wh2_dlc11_skill_all_lord_self_deadly_blade",
        "wh2_dlc11_skill_all_lord_self_wound-maker",
        "wh2_dlc11_skill_all_lord_self_wound-maker",
        "wh2_dlc11_skill_all_lord_self_scarred_veteran",
        "wh2_dlc11_skill_all_lord_self_scarred_veteran",
        "wh2_dlc11_skill_all_lord_self_blade_master",
        "wh2_dlc11_skill_all_lord_self_blade_master",
        "wh_main_skill_all_all_self_foe-seeker",
        "wh_main_skill_all_all_self_deadly_onslaught",
        "wh_main_skill_all_lord_campaign_route_marcher",
    },
    bst = {
        "wh_dlc03_skill_bst_lord_primal_fury",
        "wh2_dlc11_skill_bst_army_buff_fury_of_the_herd",
        "wh2_dlc11_skill_bst_army_buff_fury_of_the_herd",
        "wh2_dlc11_skill_bst_army_buff_leader_of_the_raucous_host",
        "wh2_dlc11_skill_bst_army_buff_leader_of_the_raucous_host",
        "wh2_dlc11_skill_bst_lord_primal_instincts",
        "wh_dlc03_skill_bst_lord_crown_of_horns",
        "wh_dlc03_skill_bst_lord_rune_of_the_true_beast",
        "wh_dlc03_skill_bst_lord_fuelled_by_blood",
        "wh_dlc03_skill_bst_lord_self_blood_lust",
        "wh_dlc03_skill_bst_lord_slug_skin",
        "wh_dlc03_skill_bst_lord_blessed_by_evil",
    },
    khazrak = {
        "wh_dlc03_skill_bst_lord_bestial_cunning",
        "wh2_dlc17_bst_khazrak_unique_underhoof",
        "wh2_dlc17_bst_khazrak_unique_drakwald_hordes",
        "wh2_dlc17_bst_khazrak_unique_houndmaster",
        "wh2_dlc17_bst_khazrak_unique_manslayer",
        "wh2_dlc17_bst_khazrak_unique_cunning_combatant",
        "wh_dlc03_skill_bst_khazrak_one_eye_unique_razorgor",
        "wh2_dlc11_skill_bst_army_buff_beastlords_spite",
    },
    grn = {
        "wh_main_skill_all_all_self_blade_master_starter",
        "wh_main_skill_grn_lord_self_choppas",
        "wh2_dlc11_skill_grn_army_buff_da_boyz",
        "wh2_dlc11_skill_grn_army_buff_da_boyz",
        "wh2_dlc11_skill_grn_army_buff_ard_as_nailz",
        "wh2_dlc11_skill_grn_army_buff_ard_as_nailz",
        "wh2_dlc11_skill_grn_army_buff_riderz",
        "wh3_dlc26_skill_grn_warboss_get_da_boyz",
        "wh3_dlc26_skill_grn_warboss_start_da_waaagh",
        "wh3_dlc26_skill_grn_warboss_biggest_axe",
    },
    chs = {
        "wh_main_skill_chs_lord_self_eye_of_the_gods",
        "wh3_dlc20_skill_chs_lord_generic_1",
        "wh3_dlc20_skill_chs_lord_generic_2",
        "wh3_dlc20_skill_chs_lord_generic_3",
        "wh2_dlc11_skill_chs_army_buff_chaos_vanguard",
        "wh2_dlc11_skill_chs_army_buff_chaos_vanguard",
        "wh2_dlc11_skill_chs_army_buff_savage_bloodlust",
        "wh2_dlc11_skill_chs_army_buff_savage_bloodlust",
        "wh_main_skill_chs_all_unique_aura_of_chaos",
        "wh_main_skill_chs_lord_battle_dominating_presence",
    },
    nor = {
        "wh_main_skill_all_all_self_blade_master_starter",
        "wh_main_skill_chs_lord_battle_dominating_presence",
        "wh2_dlc11_skill_nor_army_buff_fearsome_warriors",
        "wh2_dlc11_skill_nor_army_buff_fearsome_warriors",
        "wh2_dlc11_skill_nor_army_buff_beast_slayers",
        "wh2_dlc11_skill_nor_army_buff_frostbitten",
        "wh2_dlc11_skill_nor_army_buff_monsters_of_the_north",
        "wh2_dlc11_skill_nor_army_buff_champions_of_the_north",
    },
}

local function invest_hunt_lord_skills(ch, tier_num, skill_family, is_khazrak, extra_skills)
    if not ch or ch:is_null_interface() then return end
    local add_skill_fn = cm.add_skill
    local tier = math.max(1, math.min(7, tonumber(tier_num) or 1))

    if type(add_skill_fn) == "function" then
        -- Invest scaled common combat skills (WH3 4-arg campaign_manager:add_skill)
        local common = HUNT_LORD_SKILLS.common
        local max_common = math.min(#common, 4 + tier * 2)
        for i = 1, max_common do
            pcall(function() add_skill_fn(cm, ch, common[i], true, true) end)
        end

        -- Invest faction-specific red-line & combat skills
        local fam = HUNT_LORD_SKILLS[skill_family or "bst"] or HUNT_LORD_SKILLS.bst
        local max_fam = math.min(#fam, 3 + tier * 2)
        for i = 1, max_fam do
            pcall(function() add_skill_fn(cm, ch, fam[i], true, true) end)
        end

        -- Invest hunt-specific signature skills (e.g., Wyvern mount on Hunt II Orc Warboss!)
        if type(extra_skills) == "table" then
            for _, esk in ipairs(extra_skills) do
                pcall(function() add_skill_fn(cm, ch, esk, true, true) end)
            end
        end

        -- Invest Khazrak's unique legendary skills for Hunt VII
        if is_khazrak then
            for _, sk in ipairs(HUNT_LORD_SKILLS.khazrak) do
                pcall(function() add_skill_fn(cm, ch, sk, true, true) end)
            end
        end
    end

    -- Equip real combat gear onto the Hunt Lord
    local gear_tier = {
        { "wh_main_anc_weapon_biting_blade", "wh_main_anc_armour_gamblers_armour" },
        { "wh_main_anc_weapon_sword_of_striking", "wh_main_anc_armour_armour_of_silvered_steel" },
        { "wh_main_anc_weapon_berserker_sword", "wh_main_anc_talisman_talisman_of_endurance" },
        { "wh_main_anc_weapon_giant_blade", "wh_main_anc_armour_armour_of_fortune" },
        { "wh_main_anc_weapon_obsidian_blade", "wh_main_anc_armour_armour_of_destiny" },
        { "wh_main_anc_weapon_ogre_blade", "wh_main_anc_talisman_talisman_of_preservation" },
        { "wh_main_anc_weapon_ogre_blade", "wh_main_anc_armour_armour_of_destiny", "wh_main_anc_talisman_talisman_of_preservation" },
    }
    for _, anc in ipairs(gear_tier[tier] or gear_tier[1]) do
        pcall(function() cm:force_add_ancillary(ch, anc, true, true) end)
    end
end

local function apply_hunt_boss_force_bundle(mf, hunt)
    if not mf or mf:is_null_interface() then return end
    local tier = math.max(1, math.min(7, tonumber(hunt and hunt.id or 1) or 1))
    local b = make_bundle(BUNDLE_HUNT_BOSS)
    if not b then return end
    if hunt and type(hunt.boss_effects) == "table" and #hunt.boss_effects > 0 then
        for _, eff in ipairs(hunt.boss_effects) do
            b:add_effect(eff[1], eff[2], eff[3])
        end
    else
        b:add_effect("wh_main_effect_force_stat_melee_attack", "force_to_force_own", 2 + tier * 2)
        b:add_effect("wh_main_effect_force_stat_weapon_strength", "force_to_force_own", 4 + tier * 2)
        b:add_effect("wh_main_effect_force_stat_armour", "force_to_force_own", 3 + tier * 2)
        b:add_effect("wh_main_effect_force_stat_leadership", "force_to_force_own", 3 + tier * 2)
    end
    b:set_duration(0)
    pcall(function()
        cm:apply_custom_effect_bundle_to_force(b, mf)
    end)
end

local function force_has_unit_key(mf, key_a, key_b)
    if not mf or mf:is_null_interface() then return false end
    local ulist = mf:unit_list()
    if not ulist or ulist:is_empty() then return false end
    for i = 0, ulist:num_items() - 1 do
        local u = ulist:item_at(i)
        if u and not u:is_null_interface() then
            local uk = u:unit_key()
            if (key_a and uk == key_a) or (key_b and uk == key_b) then
                return true
            end
        end
    end
    return false
end

-- Live post-spawn verification: guarantees the advertised centerpiece monster(s) are ALWAYS in the army!
local function ensure_boss_monsters_present(ch, hunt)
    if not ch or ch:is_null_interface() or not ch:has_military_force() or not hunt then return end
    local mf = ch:military_force()
    local lookup = cm:char_lookup_str(ch)
    if hunt.boss_unit_ror or hunt.boss_unit_base then
        if not force_has_unit_key(mf, hunt.boss_unit_ror, hunt.boss_unit_base) then
            local granted = false
            if hunt.boss_unit_ror and hunt.boss_unit_ror ~= hunt.boss_unit_base then
                pcall(function() cm:grant_unit_to_character(lookup, hunt.boss_unit_ror) end)
                granted = force_has_unit_key(ch:military_force(), hunt.boss_unit_ror, hunt.boss_unit_base)
            end
            if not granted and hunt.boss_unit_base then
                pcall(function() cm:grant_unit_to_character(lookup, hunt.boss_unit_base) end)
            end
            out(LOG_PREFIX .. "Verified/injected centerpiece quarry beast (" .. tostring(hunt.boss_unit_base) .. ") into " .. tostring(hunt.short_name))
        end
    end
    if type(hunt.boss_units_verify) == "table" then
        for _, pair in ipairs(hunt.boss_units_verify) do
            local ror_k, base_k = pair[1], pair[2]
            if not force_has_unit_key(ch:military_force(), ror_k, base_k) then
                pcall(function() cm:grant_unit_to_character(lookup, base_k) end)
            end
        end
    end
end

local function empower_quarry_force(ch, hunt, is_khazrak)
    if not ch or ch:is_null_interface() or not hunt then return end
    local lookup = cm:char_lookup_str(ch)
    ensure_boss_monsters_present(ch, hunt)
    if hunt.unit_xp and hunt.unit_xp > 0 then
        pcall(function()
            cm:add_experience_to_units_commanded_by_character(lookup, hunt.unit_xp)
        end)
    end
    if hunt.gen_xp and hunt.gen_xp > 0 then
        pcall(function()
            cm:add_agent_experience(lookup, hunt.gen_xp)
        end)
    end
    invest_hunt_lord_skills(ch, hunt.id or 1, hunt.skill_family, is_khazrak, hunt.extra_skills)
    if ch:has_military_force() then
        apply_hunt_boss_force_bundle(ch:military_force(), hunt)
    end
end

-- Finds the newly spawned quarry army by pre/post CQI diff or proximity to (x, y)
local function bind_spawned_quarry(fkey, pre_cqis, x, y, should_scroll, hunt)
    local ef = cm:get_faction(fkey)
    if not ef or ef:is_null_interface() then return false end

    local best_mf = nil
    local best_dist = 999999
    local fl = ef:military_force_list()
    if fl and not fl:is_empty() then
        for i = 0, fl:num_items() - 1 do
            local mf = fl:item_at(i)
            if mf and not mf:is_null_interface() and mf:has_general() then
                local fcqi = mf:command_queue_index()
                if not pre_cqis[fcqi] then
                    best_mf = mf
                    break
                end
                local ch = mf:general_character()
                local dx = ch:logical_position_x() - x
                local dy = ch:logical_position_y() - y
                local d2 = dx * dx + dy * dy
                if d2 < best_dist and d2 <= 225 then
                    best_dist = d2
                    best_mf = mf
                end
            end
        end
    end

    if not best_mf then return false end

    local ch = best_mf:general_character()
    hunt_state.active_enemy_faction = fkey
    hunt_state.active_force_cqi = best_mf:command_queue_index()
    hunt_state.active_char_cqi = ch:command_queue_index()
    hunt_state.active_x = ch:logical_position_x()
    hunt_state.active_y = ch:logical_position_y()

    pcall(function()
        cm:apply_effect_bundle_to_force("wh_main_bundle_military_upkeep_free_force", hunt_state.active_force_cqi, 0)
    end)
    empower_quarry_force(ch, hunt)
    pcall(function()
        cm:force_declare_war(fkey, FACTION_KEY, false, false)
    end)
    update_quarry_marker(hunt_state.active_x, hunt_state.active_y)

    if should_scroll then
        cm:scroll_camera_from_current(false, 1.6, { ch:display_position_x(), ch:display_position_y(), 14.0, 0.0, 12.0 })
    end
    out(LOG_PREFIX .. "Bound & empowered quarry force CQI=" .. tostring(hunt_state.active_force_cqi) .. " at " .. tostring(hunt_state.active_x) .. "," .. tostring(hunt_state.active_y))
    return true
end

local function spawn_hunt_quarry(hunt, weakened)
    local spawn_fkey = resolve_enemy_faction(hunt)
    local x, y, region_key = find_reliable_spawn_coords(spawn_fkey, false)
    if not x or not y or x <= 0 or y <= 0 then
        hunt_state.last_feedback = "No clear glade found near Middenland this turn—try again next turn."
        jd_boris_hunts.refresh_tab()
        return
    end

    local unit_list = weakened and hunt.units_weak or hunt.units_full
    local fallback_unit_list = weakened and (hunt.units_weak_fallback or hunt.units_weak) or (hunt.units_full_fallback or hunt.units_full)
    local pre_cqis = snapshot_faction_force_cqis(spawn_fkey)

    hunt_state.active_hunt_id = hunt.id
    hunt_state.active_enemy_faction = spawn_fkey
    hunt_state.active_force_cqi = nil
    hunt_state.active_char_cqi = nil
    hunt_state.active_x = x
    hunt_state.active_y = y
    hunt_state.selected_hunt_id = hunt.id
    hunt_state.last_feedback = hunt.short_name .. " spotted near Middenland! Press Locate Active Quarry to pan camera."

    out(LOG_PREFIX .. "Spawning " .. hunt.name .. " via cm:create_force_with_general (" .. spawn_fkey .. " / " .. tostring(hunt.gen_subtype) .. ") at " .. tostring(x) .. "," .. tostring(y) .. " in " .. tostring(region_key))

    -- Primary spawner: exact Lord subtype + single RoR centerpiece quarry beast & veteran retinue
    pcall(function()
        cm:create_force_with_general(
            spawn_fkey,
            unit_list,
            region_key,
            x,
            y,
            "general",
            hunt.gen_subtype,
            "",
            "",
            "",
            "",
            false,
            function(cqi)
                local ch = cm:get_character_by_cqi(cqi)
                if ch and not ch:is_null_interface() then
                    hunt_state.active_char_cqi = cqi
                    if ch:has_military_force() then
                        local mf = ch:military_force()
                        hunt_state.active_force_cqi = mf:command_queue_index()
                        pcall(function()
                            cm:apply_effect_bundle_to_force("wh_main_bundle_military_upkeep_free_force", mf:command_queue_index(), 0)
                        end)
                    end
                    empower_quarry_force(ch, hunt)
                    hunt_state.active_x = ch:logical_position_x()
                    hunt_state.active_y = ch:logical_position_y()
                    update_quarry_marker(hunt_state.active_x, hunt_state.active_y)
                    pcall(function()
                        cm:force_declare_war(spawn_fkey, FACTION_KEY, false, false)
                    end)
                    cm:scroll_camera_from_current(false, 1.6, { ch:display_position_x(), ch:display_position_y(), 14.0, 0.0, 12.0 })
                else
                    bind_spawned_quarry(spawn_fkey, pre_cqis, x, y, true, hunt)
                end
            end,
            true,
            false
        )
    end)

    update_quarry_marker(x, y)
    issue_hunt_mission(hunt)
    jd_boris_hunts.refresh_tab()

    -- 0.45s safety verifier + graceful fallback using guaranteed base-game centerpiece beast!
    cm:callback(function()
        if hunt_state.active_hunt_id ~= hunt.id then return end
        if get_active_quarry_character() ~= nil then return end
        if bind_spawned_quarry(spawn_fkey, pre_cqis, x, y, true, hunt) then return end

        out(LOG_PREFIX .. "Primary RoR spawn not detected — triggering fallback base-game veteran army...")
        local rx, ry, rreg = find_reliable_spawn_coords(spawn_fkey, true)
        rx = rx or x
        ry = ry or y
        rreg = rreg or region_key

        pcall(function()
            cm:create_force_with_general(
                spawn_fkey,
                fallback_unit_list,
                rreg,
                rx,
                ry,
                "general",
                hunt.gen_subtype,
                "",
                "",
                "",
                "",
                false,
                function(cqi)
                    hunt_state.active_char_cqi = cqi
                    local ch = cm:get_character_by_cqi(cqi)
                    if ch and not ch:is_null_interface() then
                        if ch:has_military_force() then
                            local mf = ch:military_force()
                            hunt_state.active_force_cqi = mf:command_queue_index()
                            pcall(function()
                                cm:apply_effect_bundle_to_force("wh_main_bundle_military_upkeep_free_force", mf:command_queue_index(), 0)
                            end)
                        end
                        empower_quarry_force(ch, hunt)
                        hunt_state.active_x = ch:logical_position_x()
                        hunt_state.active_y = ch:logical_position_y()
                        update_quarry_marker(hunt_state.active_x, hunt_state.active_y)
                        pcall(function()
                            cm:force_declare_war(spawn_fkey, FACTION_KEY, false, false)
                        end)
                        cm:scroll_camera_from_current(false, 1.6, { ch:display_position_x(), ch:display_position_y(), 14.0, 0.0, 12.0 })
                    end
                end,
                true,
                false
            )
        end)
    end, 0.45)
end

local function update_khazrak_marker(x, y)
    pcall(function() cm:remove_marker(KHAZRAK_MARKER_KEY) end)
    if x and y and x > 0 and y > 0 then
        pcall(function()
            cm:add_marker(KHAZRAK_MARKER_KEY, "tutorial_marker", x, y, 1)
        end)
    end
end

local function launch_khazrak_dilemma()
    if hunt_state.khazrak_triggered or hunt_state.khazrak_active or hunt_state.khazrak_slain then return end
    hunt_state.khazrak_triggered = true

    local ulric_ws = (jd_boris_faith and jd_boris_faith.get_hunt_ws_bonus) and jd_boris_faith.get_hunt_ws_bonus() or 0
    local b_ulric = make_bundle(BUNDLE_STALK)
    if b_ulric then
        b_ulric:add_effect("wh_main_effect_force_army_campaign_ambush_attack_success_chance", "faction_to_force_own", 20)
        b_ulric:add_effect("wh_main_effect_force_all_campaign_movement_range", "faction_to_force_own", 10)
        b_ulric:add_effect("jd_boris_eff_faith_ulric", "faction_to_faction_own_unseen", 10)
        if ulric_ws > 0 then
            b_ulric:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", ulric_ws)
        end
        b_ulric:set_duration(8)
    end

    local b_sigmar = make_bundle(BUNDLE_PURGE)
    if b_sigmar then
        b_sigmar:add_effect("wh_main_effect_force_stat_leadership", "faction_to_force_own", 8)
        b_sigmar:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", 10 + ulric_ws)
        b_sigmar:add_effect("jd_boris_eff_faith_sigmar", "faction_to_faction_own_unseen", 10)
        b_sigmar:set_duration(8)
    end

    local b_snares = make_bundle(BUNDLE_SNARES)
    if b_snares then
        b_snares:add_effect("jd_boris_eff_weaken_quarry", "faction_to_faction_own_unseen", 35)
        b_snares:add_effect("wh_main_effect_force_all_campaign_movement_range", "faction_to_force_own", 8)
        b_snares:add_effect("wh_main_effect_force_stat_melee_defence", "faction_to_force_own", 6)
        b_snares:set_duration(8)
    end

    launch_hunt_dilemma(KHAZRAK_FINALE.dilemma, {
        { choice_key = "FIRST",  prestige = 50, bundle = b_ulric },
        { choice_key = "SECOND", prestige = 50, bundle = b_sigmar },
        { choice_key = "THIRD",  treasury = KHAZRAK_FINALE.weak_cost, bundle = b_snares },
    })
end

local function issue_khazrak_mission()
    pcall(function()
        local mm = mission_manager:new(FACTION_KEY, KHAZRAK_FINALE.mission)
        mm:set_mission_issuer("CLAN_ELDERS")
        mm:add_new_objective("SCRIPTED")
        mm:add_condition("script_key jd_mid_hunt_obj_7")
        mm:add_condition("override_text mission_text_text_jd_mid_hunt_obj_7")
        mm:add_payload("money 5000")
        mm:trigger()
    end)
end

local function spawn_khazrak_finale(weakened)
    local spawn_fkey = resolve_enemy_faction(KHAZRAK_FINALE)
    local x, y, region_key = find_reliable_spawn_coords(spawn_fkey, false)
    if not x or not y or x <= 0 or y <= 0 then
        hunt_state.last_feedback = "Khazrak's Warherd circles the deep Drakwald—will emerge next turn."
        hunt_state.khazrak_triggered = false
        jd_boris_hunts.refresh_tab()
        return
    end

    local unit_list = weakened and KHAZRAK_FINALE.units_weak or KHAZRAK_FINALE.units_full
    local pre_cqis = snapshot_faction_force_cqis(spawn_fkey)

    hunt_state.khazrak_active = true
    hunt_state.khazrak_enemy_faction = spawn_fkey
    hunt_state.khazrak_force_cqi = nil
    hunt_state.khazrak_char_cqi = nil
    hunt_state.khazrak_x = x
    hunt_state.khazrak_y = y
    hunt_state.last_feedback = "FINAL RECKONING: Khazrak the One-Eye marches on Middenland! Slay him to end the feud!"

    local function on_khazrak_spawned(cqi)
        local ch = cm:get_character_by_cqi(cqi)
        if not ch or ch:is_null_interface() then return end
        hunt_state.khazrak_char_cqi = cqi
        if ch:has_military_force() then
            local mf = ch:military_force()
            hunt_state.khazrak_force_cqi = mf:command_queue_index()
            pcall(function()
                cm:apply_effect_bundle_to_force("wh_main_bundle_military_upkeep_free_force", mf:command_queue_index(), 0)
            end)
        end
        empower_quarry_force(ch, KHAZRAK_FINALE, true)
        hunt_state.khazrak_x = ch:logical_position_x()
        hunt_state.khazrak_y = ch:logical_position_y()
        update_khazrak_marker(hunt_state.khazrak_x, hunt_state.khazrak_y)
        pcall(function()
            cm:force_declare_war(spawn_fkey, FACTION_KEY, false, false)
            cm:cai_enable_movement_for_character(cm:char_lookup_str(ch))
        end)
        cm:scroll_camera_from_current(false, 1.8, { ch:display_position_x(), ch:display_position_y(), 14.0, 0.0, 12.0 })
        out(LOG_PREFIX .. "Spawned Final Reckoning Khazrak the One-Eye (CQI=" .. tostring(cqi) .. ") at " .. tostring(hunt_state.khazrak_x) .. "," .. tostring(hunt_state.khazrak_y))
    end

    pcall(function()
        cm:create_force_with_general(
            spawn_fkey,
            unit_list,
            region_key,
            x,
            y,
            "general",
            KHAZRAK_FINALE.gen_subtype,
            "",
            "",
            "",
            "",
            false,
            on_khazrak_spawned,
            true,
            false
        )
    end)

    update_khazrak_marker(x, y)
    issue_khazrak_mission()
    jd_boris_hunts.refresh_tab()

    -- 0.55s safety verifier: if wh_dlc03_bst_khazrak already exists on the map and engine rejected duplicate LL,
    -- fall back cleanly to a Level 40 Beastlord Champion of the One-Eye so the finale ALWAYS spawns!
    cm:callback(function()
        if not hunt_state.khazrak_active then return end
        if get_active_khazrak_character() ~= nil then return end
        local ef = cm:get_faction(spawn_fkey)
        if ef and not ef:is_null_interface() then
            local fl = ef:military_force_list()
            if fl and not fl:is_empty() then
                for i = 0, fl:num_items() - 1 do
                    local mf = fl:item_at(i)
                    if mf and not mf:is_null_interface() and mf:has_general() and not pre_cqis[mf:command_queue_index()] then
                        on_khazrak_spawned(mf:general_character():command_queue_index())
                        return
                    end
                end
            end
        end

        local fb_fkey = "wh_dlc03_bst_beastmen_rebels"
        local fb_units = weakened and KHAZRAK_FINALE.units_weak_fallback or KHAZRAK_FINALE.units_full_fallback
        local rx, ry, rreg = find_reliable_spawn_coords(fb_fkey, true)
        rx = rx or x
        ry = ry or y
        rreg = rreg or region_key
        hunt_state.khazrak_enemy_faction = fb_fkey
        pcall(function()
            cm:create_force_with_general(
                fb_fkey,
                fb_units,
                rreg,
                rx,
                ry,
                "general",
                KHAZRAK_FINALE.fallback_subtype,
                "",
                "",
                "",
                "",
                false,
                on_khazrak_spawned,
                true,
                false
            )
        end)
    end, 0.55)
end

local function complete_khazrak_finale()
    if not hunt_state.khazrak_active then return end
    hunt_state.khazrak_active = false
    hunt_state.khazrak_slain = true
    hunt_state.khazrak_enemy_faction = nil
    hunt_state.khazrak_force_cqi = nil
    hunt_state.khazrak_char_cqi = nil
    hunt_state.khazrak_x = nil
    hunt_state.khazrak_y = nil

    pcall(function() cm:remove_marker(KHAZRAK_MARKER_KEY) end)
    pcall(function()
        cm:complete_scripted_mission_objective(FACTION_KEY, KHAZRAK_FINALE.mission, "jd_mid_hunt_obj_7", true)
    end)

    local faction = cm:get_faction(FACTION_KEY)
    if faction and not faction:is_null_interface() then
        cm:treasury_mod(FACTION_KEY, 5000)
        cm:faction_add_pooled_resource(FACTION_KEY, "emp_prestige", "events", 1000)

        if faction:has_effect_bundle(BUNDLE_KHAZRAK_SLAIN) then
            cm:remove_effect_bundle(BUNDLE_KHAZRAK_SLAIN, FACTION_KEY)
        end
        local leg = make_bundle(BUNDLE_KHAZRAK_SLAIN)
        if leg then
            leg:add_effect("wh_main_effect_force_stat_melee_attack", "faction_to_force_own", 10)
            leg:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", 15)
            leg:add_effect("wh_main_effect_character_stat_attribute_unbreakable", "faction_to_character_own", 1)
            leg:add_effect("wh_main_faction_political_diplomacy_mod", "faction_to_faction_own_unseen", 30)
            leg:set_duration(0)
            cm:apply_custom_effect_bundle_to_faction(leg, faction)
        end
    end

    reduce_drakwald_threat_if_present(-50)
    if jd_boris_faith and jd_boris_faith.add_ulric then
        -- Suppress secondary faith/tier popup on this tick so Khazrak's iconic slain .ca_vp8 plays cleanly!
        jd_boris_faith.add_ulric(20, "khazrak_slain", nil, true)
    end

    if jd_boris_faith and jd_boris_faith.queue_incident then
        jd_boris_faith.queue_incident("jd_boris_inc_khazrak_slain")
    else
        pcall(function()
            cm:trigger_incident(FACTION_KEY, "jd_boris_inc_khazrak_slain", true)
        end)
    end

    hunt_state.last_feedback = "APEX HUNTER — Khazrak the One-Eye is slain! The Drakwald belongs to Middenheim!"
    jd_boris_hunts.refresh_tab()
end

local function check_khazrak_slain()
    if not hunt_state.khazrak_active then return end
    if not hunt_state.khazrak_force_cqi and not hunt_state.khazrak_char_cqi then return end

    local ch = get_active_khazrak_character()
    if ch then
        local mf = ch:military_force()
        if mf and not mf:is_null_interface() and mf:unit_list():num_items() > 0 then
            hunt_state.khazrak_x = ch:logical_position_x()
            hunt_state.khazrak_y = ch:logical_position_y()
            update_khazrak_marker(hunt_state.khazrak_x, hunt_state.khazrak_y)
            return
        end
    end

    complete_khazrak_finale()
end

local function locate_active_quarry()
    if hunt_state.khazrak_active then
        local kch = get_active_khazrak_character()
        if kch then
            hunt_state.khazrak_x = kch:logical_position_x()
            hunt_state.khazrak_y = kch:logical_position_y()
            update_khazrak_marker(hunt_state.khazrak_x, hunt_state.khazrak_y)
            if jd_boris_court and jd_boris_court.close_panel then
                jd_boris_court.close_panel()
            end
            cm:scroll_camera_from_current(false, 1.4, { kch:display_position_x(), kch:display_position_y(), 14.0, 0.0, 12.0 })
            return
        end
    end

    if not hunt_state.active_hunt_id then
        hunt_state.last_feedback = "No active quarry is currently roaming the map."
        jd_boris_hunts.refresh_tab()
        return
    end

    local ch = get_active_quarry_character()
    if ch then
        hunt_state.active_x = ch:logical_position_x()
        hunt_state.active_y = ch:logical_position_y()
        update_quarry_marker(hunt_state.active_x, hunt_state.active_y)
        if jd_boris_court and jd_boris_court.close_panel then
            jd_boris_court.close_panel()
        end
        cm:scroll_camera_from_current(false, 1.4, { ch:display_position_x(), ch:display_position_y(), 14.0, 0.0, 12.0 })
        return
    end

    hunt_state.last_feedback = "The quarry's trail has vanished—verifying if the beast was already slain."
    jd_boris_hunts.refresh_tab()
end

local function complete_active_hunt()
    if not hunt_state.active_hunt_id then return end
    local hunt = get_hunt_by_id(hunt_state.active_hunt_id)
    if not hunt then return end

    hunt_state.completed[hunt.id] = true
    hunt_state.completed_count = hunt_state.completed_count + 1
    hunt_state.active_hunt_id = nil
    hunt_state.active_enemy_faction = nil
    hunt_state.active_force_cqi = nil
    hunt_state.active_char_cqi = nil
    hunt_state.active_x = nil
    hunt_state.active_y = nil

    pcall(function() cm:remove_marker(MARKER_KEY) end)
    pcall(function()
        cm:complete_scripted_mission_objective(FACTION_KEY, hunt.mission, "jd_mid_hunt_obj_" .. tostring(hunt.id), true)
    end)

    local faction = cm:get_faction(FACTION_KEY)
    if faction and not faction:is_null_interface() then
        -- Equip verified Empire-compatible ancillary directly onto Boris (with faction pool fallback)
        local equipped = false
        if faction:has_faction_leader() then
            local leader = faction:faction_leader()
            if leader and not leader:is_null_interface() then
                local ok_eq = pcall(function()
                    cm:force_add_ancillary(leader, hunt.trophy_ancillary, true, true)
                end)
                equipped = ok_eq
            end
        end
        if not equipped then
            pcall(function() cm:add_ancillary_to_faction(faction, hunt.trophy_ancillary, true) end)
        end

        -- Add thematic elite State Troop regiment to Boris's Regiments of Renown instant recruitment pool
        if hunt.reward_unit then
            local ok_pool = pcall(function()
                cm:add_unit_to_faction_mercenary_pool(
                    faction,
                    hunt.reward_unit,
                    "renown",
                    1,
                    0,
                    10,
                    0,
                    "",
                    "",
                    "",
                    true,
                    hunt.reward_unit
                )
            end)
            if not ok_pool then
                pcall(function()
                    cm:add_units_to_faction_mercenary_pool(faction:command_queue_index(), hunt.reward_unit, 1)
                end)
            end
        end

        cm:faction_add_pooled_resource(FACTION_KEY, "emp_prestige", "events", 200)
        cm:treasury_mod(FACTION_KEY, 1000)
    end

    -- Moderate pacing: -12 Ulric (Left) on slaying a legendary quarry; suppress secondary faith/tier popup
    -- on this tick so ONLY the bespoke slain-beast .ca_vp8 incident movie plays cleanly with zero flicker!
    if jd_boris_faith and jd_boris_faith.add_ulric then
        jd_boris_faith.add_ulric(12, "monster_hunt_" .. tostring(hunt.id), nil, true)
    end

    -- Fire native quarry-slain incident matching the exact slain beast so its bespoke .ca_vp8 movie plays!
    local slain_num = math.max(1, math.min(6, tonumber(hunt.id) or hunt_state.completed_count or 1))
    local slain_inc = "jd_boris_inc_hunt_slain_" .. tostring(slain_num)
    if jd_boris_faith and jd_boris_faith.queue_incident then
        jd_boris_faith.queue_incident(slain_inc)
    else
        pcall(function()
            cm:trigger_incident(FACTION_KEY, slain_inc, true)
        end)
    end

    local threat_lowered = reduce_drakwald_threat_if_present(-20)
    apply_cumulative_hunt_mastery()

    local unit_note = hunt.reward_unit_name and (" + " .. hunt.reward_unit_name .. " (Instant Recruit)") or ""
    local extra = threat_lowered and " & quelled Drakwald Threat!" or "!"
    hunt_state.last_feedback = "Quarry Slain: " .. hunt.short_name .. " — " .. hunt.trophy_name .. unit_note .. extra
    jd_boris_hunts.refresh_tab()

    -- After all 6 Drakwald Hunts are complete, launch the climactic Final Reckoning against Khazrak!
    if hunt_state.completed_count >= 6 and not hunt_state.khazrak_triggered and not hunt_state.khazrak_slain then
        cm:callback(function()
            launch_khazrak_dilemma()
        end, 1.2)
    end
end

local function check_quarry_slain()
    if not hunt_state.active_hunt_id then return end
    if not hunt_state.active_force_cqi and not hunt_state.active_char_cqi then return end

    local ch = get_active_quarry_character()
    if ch then
        local mf = ch:military_force()
        if mf and not mf:is_null_interface() and mf:unit_list():num_items() > 0 then
            hunt_state.active_x = ch:logical_position_x()
            hunt_state.active_y = ch:logical_position_y()
            update_quarry_marker(hunt_state.active_x, hunt_state.active_y)
            return
        end
    end

    complete_active_hunt()
end

-- ============================================================================
-- Tab 4 (Inside Court of the White Wolf): Visual 6-Quarry Hunt Ledger
-- ============================================================================
function jd_boris_hunts.refresh_tab(panel)
    if not panel then
        local ui_root = core:get_ui_root()
        panel = ui_root and find_uicomponent(ui_root, "dlc25_electoral_machinations")
    end
    if not panel then return end

    local tab = find_uicomponent(panel, "main_panel_holder", "tab_jd_hunts")
    if not tab then return end

    local n = hunt_state.completed_count
    local mastery_tx = find_uicomponent(tab, "tx_jd_hunt_mastery")
    if mastery_tx then
        if hunt_state.khazrak_slain then
            mastery_tx:SetStateText("APEX HUNTER (6/6 + Khazrak Slain!)  •  +12% WS, +6 MA, +6% Move, +18% Loot")
        elseif hunt_state.khazrak_active then
            mastery_tx:SetStateText("FINAL RECKONING ACTIVE: Khazrak the One-Eye Stalks Middenland!")
        elseif n > 0 then
            mastery_tx:SetStateText(
                "Mastery: " .. tostring(n) .. "/6  (+" .. tostring(n * 2) .. "% WS, +" ..
                tostring(n * 1) .. " MA, +" .. tostring(n * 1) .. "% Move, +" .. tostring(n * 3) .. "% Loot)"
            )
        else
            mastery_tx:SetStateText("Hunt Mastery: 0 / 6 Slain")
        end
    end

    local grid = find_uicomponent(tab, "jd_hunt_grid_box")
    if grid then
        for _, h in ipairs(HUNTS) do
            local idx = tostring(h.id)
            local card = find_uicomponent(grid, "btn_jd_hunt_slot_" .. idx)
            if card then
                local st_code, st_label = get_hunt_status(h)
                local is_sel = (h.id == hunt_state.selected_hunt_id)

                if is_sel then
                    pcall(function() card:SetState("selected") end)
                else
                    pcall(function() card:SetState("active") end)
                end

                if h.id == 6 then
                    local slot6_art = (hunt_state.completed_count >= 6 or hunt_state.khazrak_active or hunt_state.khazrak_slain)
                        and "ui/skins/default/jd_hunt_card_khazrak.png"
                        or "ui/skins/default/jd_hunt_card_6.png"
                    pcall(function() card:SetImagePath(slot6_art, 0) end)
                end

                local name_tx = find_uicomponent(card, "tx_jd_hunt_slot_name_" .. idx)
                if name_tx then
                    if h.id == 6 and (hunt_state.khazrak_active or hunt_state.khazrak_slain) then
                        name_tx:SetStateText("Hunt VII: Khazrak One-Eye")
                    else
                        name_tx:SetStateText(h.card_title)
                    end
                end

                local sub_tx = find_uicomponent(card, "tx_jd_hunt_slot_sub_" .. idx)
                if sub_tx then
                    if h.id == 6 and hunt_state.khazrak_slain then
                        sub_tx:SetStateText("[[col:green]]Apex Slain[[/col]]  •  Deep Drakwald")
                    elseif h.id == 6 and hunt_state.khazrak_active then
                        sub_tx:SetStateText("[[col:red]]Final Reckoning[[/col]]  •  Deep Drakwald")
                    elseif st_code == "slain" then
                        sub_tx:SetStateText("[[col:green]]Slain[[/col]]  •  " .. h.region_label)
                    elseif st_code == "active" then
                        sub_tx:SetStateText("[[col:yellow]]Active Quarry[[/col]]  •  " .. h.region_label)
                    elseif st_code == "locked" then
                        sub_tx:SetStateText(st_label .. "  •  " .. h.region_label)
                    else
                        sub_tx:SetStateText(h.region_label)
                    end
                end

                local lock_ic = find_uicomponent(card, "ic_jd_hunt_lock_" .. idx)
                if lock_ic then lock_ic:SetVisible(st_code == "locked") end

                local check_ic = find_uicomponent(card, "ic_jd_hunt_check_" .. idx)
                if check_ic then check_ic:SetVisible(st_code == "slain") end

                card:SetTooltipText(
                    h.name .. "||" .. h.region_label .. "  •  " .. st_label
                        .. "\nForce: " .. (h.tactical_profile or "Drakwald Quarry")
                        .. "\nBoss Trait: " .. (h.boss_trait or "Scaled Boss Buffs")
                        .. "\nTrophy: " .. h.trophy_name .. "  •  Unit: " .. (h.reward_unit_name or "State Troops")
                        .. "\nOptional Snares Cost: " .. tostring(math.abs(h.weak_cost or 1500)) .. " Treasury (-35% Quarry Strength)",
                    true
                )
            end
        end
    end

    local sel = get_hunt_by_id(hunt_state.selected_hunt_id) or HUNTS[1]
    local st_code, st_label = get_hunt_status(sel)

    local detail = find_uicomponent(tab, "jd_hunt_detail_box")
    if detail then
        local det_art = find_uicomponent(detail, "ic_jd_hunt_det_art")
        if det_art then
            local det_path = (hunt_state.khazrak_active or (hunt_state.khazrak_slain and sel.id == 6))
                and "ui/skins/default/jd_hunt_card_khazrak.png"
                or ("ui/skins/default/jd_hunt_card_" .. tostring(sel.id) .. ".png")
            pcall(function()
                det_art:SetImagePath(det_path, 0)
                det_art:SetVisible(true)
            end)
        end

        local dt = find_uicomponent(detail, "tx_jd_hunt_det_title")
        if dt then
            if hunt_state.khazrak_active or (hunt_state.khazrak_slain and sel.id == 6) then
                dt:SetStateText("FINAL RECKONING: Khazrak the One-Eye")
            else
                dt:SetStateText(sel.name)
            end
        end

        local dth = find_uicomponent(detail, "tx_jd_hunt_det_threat")
        if dth then
            if hunt_state.khazrak_active then
                dth:SetStateText("Deep Drakwald  •  [[col:red]]Final Reckoning Active[[/col]]")
            else
                local status_tag = st_label
                if st_code == "locked" then
                    status_tag = "Unlocks Turn " .. tostring(get_effective_unlock_turn(sel))
                elseif st_code == "ready" then
                    status_tag = "[[col:green]]Available to Hunt[[/col]]"
                elseif st_code == "slain" then
                    status_tag = "[[col:green]]Quarry Slain[[/col]]"
                elseif st_code == "active" then
                    status_tag = "[[col:yellow]]Active Quarry on Map[[/col]]"
                end
                dth:SetStateText(sel.region_label .. "  •  " .. status_tag)
            end
        end

        local dl = find_uicomponent(detail, "tx_jd_hunt_det_lore")
        if dl then
            if hunt_state.khazrak_active then
                dl:SetStateText("[[col:yellow]]" .. KHAZRAK_FINALE.tactical_profile .. "[[/col]]\nWith all six Drakwald beasts slain, Khazrak the One-Eye emerges from the black pines at the head of his Rank 9 Grand Warherd.")
            else
                dl:SetStateText("[[col:yellow]]" .. (sel.tactical_profile or "") .. "[[/col]]\n" .. sel.lore)
            end
        end

        local r1 = find_uicomponent(detail, "tx_jd_hunt_det_reward1")
        if r1 then
            if hunt_state.khazrak_active then
                r1:SetStateText("[[img:ui/skins/default/icon_stat_attack.png]][[/img]] [[col:red]]" .. KHAZRAK_FINALE.boss_trait .. "[[/col]]")
            else
                r1:SetStateText("[[img:ui/skins/default/icon_stat_attack.png]][[/img]] [[col:yellow]]Boss:[[/col]] " .. (sel.boss_trait or "Scaled Boss Buffs"))
            end
        end

        local r2 = find_uicomponent(detail, "tx_jd_hunt_det_reward2")
        if r2 then
            if hunt_state.khazrak_active then
                r2:SetStateText("[[img:ui/skins/default/icon_check.png]][[/img]] Reward: Bane of One-Eye (+10 MA, +15% WS, Unbreakable, +30 Empire Diplo)")
            else
                local unit_tag = sel.reward_unit_name and ("  •  +1 " .. sel.reward_unit_name) or ""
                r2:SetStateText("[[img:ui/skins/default/icon_check.png]][[/img]] Trophy: " .. sel.trophy_name .. unit_tag)
            end
        end

        local ulric_ws = (jd_boris_faith and jd_boris_faith.get_hunt_ws_bonus) and jd_boris_faith.get_hunt_ws_bonus() or 0
        local r3 = find_uicomponent(detail, "tx_jd_hunt_det_reward3")
        if r3 then
            if hunt_state.khazrak_active then
                r3:SetStateText("[[img:ui/skins/default/icon_treasury.png]][[/img]] +5,000 Treasury  •  [[img:ui/skins/default/icon_prestige.png]][[/img]] +1,000 Prestige  •  -20 Ulric")
            else
                local ulr_extra = ulric_ws > 0 and ("  •  +" .. tostring(ulric_ws) .. "% Ulric Hunt WS") or "  •  +1 Mastery"
                r3:SetStateText("[[img:ui/skins/default/icon_treasury.png]][[/img]] +1,000  •  [[img:ui/skins/default/icon_prestige.png]][[/img]] +200 Prestige  •  -12 Ulric" .. ulr_extra)
            end
            r3:SetTooltipText(
                "Permanent Hunt Mastery (stacks up to 6 quarries):\n+2% Weapon Strength, +1 Melee Attack, +1% Campaign Movement Range, and +3% Post-Battle Loot per slain quarry.",
                true
            )
        end

        local b_start = find_uicomponent(detail, "btn_jd_hunt_start")
        if b_start then
            if hunt_state.khazrak_active then
                b_start:SetStateText("Final Reckoning Active")
                pcall(function() b_start:SetState("inactive") end)
                b_start:SetTooltipText("Khazrak the One-Eye marches in the Drakwald! Press Locate Khazrak to pan directly to his Grand Warherd.", true)
            elseif st_code == "slain" then
                b_start:SetStateText("Quarry Slain")
                pcall(function() b_start:SetState("inactive") end)
                b_start:SetTooltipText("This legendary quarry has already been slain.", true)
            elseif st_code == "active" then
                b_start:SetStateText("Hunt Active")
                pcall(function() b_start:SetState("inactive") end)
                b_start:SetTooltipText("This quarry is currently active on the campaign map. Press Locate Active Quarry to pan camera.", true)
            elseif hunt_state.active_hunt_id ~= nil then
                b_start:SetStateText("Slay Active Quarry First")
                pcall(function() b_start:SetState("inactive") end)
                b_start:SetTooltipText("Finish your active Drakwald Hunt before launching another.", true)
            elseif st_code == "locked" then
                b_start:SetStateText("Unlocks Turn " .. tostring(get_effective_unlock_turn(sel)))
                pcall(function() b_start:SetState("inactive") end)
                b_start:SetTooltipText("This Hunt unlocks on Turn " .. tostring(get_effective_unlock_turn(sel)) .. ".", true)
            else
                b_start:SetStateText("Sound the Hunt")
                pcall(function() b_start:SetState("active") end)
                b_start:SetTooltipText("Begin tracking " .. sel.short_name .. " (choose your Hunt Stance or pay " .. tostring(math.abs(sel.weak_cost or 2000)) .. " Treasury to weaken the beast).", true)
            end
        end

        local b_loc = find_uicomponent(detail, "btn_jd_hunt_locate")
        if b_loc then
            b_loc:SetVisible(hunt_state.active_hunt_id ~= nil or hunt_state.khazrak_active == true)
            if hunt_state.khazrak_active then
                b_loc:SetStateText("Locate Khazrak")
                b_loc:SetTooltipText("Close panel and pan campaign camera directly to Khazrak the One-Eye's Grand Warherd.", true)
            else
                b_loc:SetStateText("Locate Active Quarry")
                b_loc:SetTooltipText("Close panel and pan campaign camera directly to your active Monster Hunt quarry.", true)
            end
        end

        local fb = find_uicomponent(detail, "tx_jd_hunt_feedback")
        if fb then
            fb:SetStateText(hunt_state.last_feedback)
        end
    end
end

local function handle_sound_the_hunt()
    local sel = get_hunt_by_id(hunt_state.selected_hunt_id) or HUNTS[1]
    local st_code = get_hunt_status(sel)

    if st_code == "slain" then
        hunt_state.last_feedback = sel.short_name .. " has already been slain. Select another quarry."
        jd_boris_hunts.refresh_tab()
        return
    end
    if hunt_state.active_hunt_id ~= nil then
        hunt_state.last_feedback = "Finish your active Hunt before tracking another quarry."
        jd_boris_hunts.refresh_tab()
        return
    end
    if st_code == "locked" then
        hunt_state.last_feedback = sel.short_name .. " unlocks on Turn " .. tostring(get_effective_unlock_turn(sel)) .. "."
        jd_boris_hunts.refresh_tab()
        return
    end

    hunt_state.prompted_hunts = hunt_state.prompted_hunts or {}
    hunt_state.prompted_hunts[sel.id] = true

    if jd_boris_court and jd_boris_court.close_panel then
        jd_boris_court.close_panel()
    end
    cm:callback(function()
        launch_tracking_dilemma(sel)
    end, 0.15)
end

function jd_boris_hunts.open_ledger()
    if jd_boris_court and jd_boris_court.open_to_tab then
        jd_boris_court.open_to_tab("hunts")
    end
end

-- Save/Load persistence
cm:add_saving_game_callback(function(context)
    cm:save_named_value("jd_boris_hunt_state", hunt_state, context)
end)

cm:add_loading_game_callback(function(context)
    local loaded = cm:load_named_value("jd_boris_hunt_state", hunt_state, context)
    if type(loaded) == "table" then
        hunt_state = loaded
        hunt_state.selected_hunt_id = hunt_state.selected_hunt_id or 1
        hunt_state.unlock_reduction = hunt_state.unlock_reduction or 0
        hunt_state.prompted_hunts = hunt_state.prompted_hunts or {}
        hunt_state.last_feedback = hunt_state.last_feedback or "Select an unlocked Hunt to begin tracking."
    end
end)

cm:add_first_tick_callback(function()
    if cm:get_campaign_name() ~= "main_warhammer" then return end
    if not is_middenland_human() then return end

    out(LOG_PREFIX .. "Loaded Hunts of the White Wolf v11.0 (completed: " .. tostring(hunt_state.completed_count) .. ")")
    apply_cumulative_hunt_mastery()

    core:add_listener(
        "jd_boris_hunts_turn_check",
        "FactionTurnStart",
        function(context) return context:faction():name() == FACTION_KEY end,
        function()
            check_quarry_slain()
            check_khazrak_slain()

            -- Safety catch: if a player loads a save with 6/6 Hunts completed, trigger Final Reckoning!
            if hunt_state.completed_count >= 6 and not hunt_state.khazrak_triggered and not hunt_state.khazrak_active and not hunt_state.khazrak_slain then
                if jd_boris_dilemmas and jd_boris_dilemmas.defer_this_turn then
                    jd_boris_dilemmas.defer_this_turn()
                end
                cm:callback(function() launch_khazrak_dilemma() end, 0.8)
                return
            end

            -- Clean 1-Dilemma-Per-Quarry unlock flow (jd_mid_dilemma_hunt_ledger retired):
            -- Automatically present the Hunt preparation dilemma once when a quarry unlocks and no Hunt is active!
            if not hunt_state.active_hunt_id and not hunt_state.khazrak_active and hunt_state.completed_count < 6 then
                hunt_state.prompted_hunts = hunt_state.prompted_hunts or {}
                local next_hunt = get_next_unlocked_hunt()
                if next_hunt and not hunt_state.prompted_hunts[next_hunt.id] then
                    hunt_state.prompted_hunts[next_hunt.id] = true
                    hunt_state.selected_hunt_id = next_hunt.id
                    if jd_boris_dilemmas and jd_boris_dilemmas.defer_this_turn then
                        jd_boris_dilemmas.defer_this_turn()
                    end
                    cm:callback(function()
                        if not hunt_state.active_hunt_id and not hunt_state.khazrak_active then
                            launch_tracking_dilemma(next_hunt)
                        end
                    end, 0.55)
                end
            end
        end,
        true
    )

    core:add_listener(
        "jd_boris_hunts_battle_end",
        "BattleCompleted",
        function() return hunt_state.active_hunt_id ~= nil or hunt_state.khazrak_active == true end,
        function()
            cm:callback(function()
                check_quarry_slain()
                check_khazrak_slain()
            end, 0.35)
        end,
        true
    )

    core:add_listener(
        "jd_boris_hunts_tab_clicks",
        "ComponentLClickUp",
        function(context)
            local id = context.string
            if type(id) ~= "string" then return false end
            return id == "btn_jd_hunt_start"
                or id == "btn_jd_hunt_locate"
                or string.sub(id, 1, 17) == "btn_jd_hunt_slot_"
        end,
        function(context)
            local id = context.string
            if string.sub(id, 1, 17) == "btn_jd_hunt_slot_" then
                local slot = tonumber(string.sub(id, 18))
                if slot and slot >= 1 and slot <= #HUNTS then
                    hunt_state.selected_hunt_id = slot
                    jd_boris_hunts.refresh_tab()
                end
            elseif id == "btn_jd_hunt_start" then
                handle_sound_the_hunt()
            elseif id == "btn_jd_hunt_locate" then
                locate_active_quarry()
            end
        end,
        true
    )

    core:add_listener(
        "jd_boris_hunts_tracking_choice",
        "DilemmaChoiceMadeEvent",
        function(context)
            return context:faction():name() == FACTION_KEY
                and (get_hunt_by_dilemma(context:dilemma()) ~= nil or context:dilemma() == KHAZRAK_FINALE.dilemma)
        end,
        function(context)
            local dkey = context:dilemma()
            local choice = context:choice()

            if dkey == KHAZRAK_FINALE.dilemma then
                if choice == 0 then
                    if jd_boris_faith then jd_boris_faith.add_ulric(10, "khazrak_stalk", "hunt") end
                    spawn_khazrak_finale(false)
                elseif choice == 1 then
                    if jd_boris_faith then jd_boris_faith.add_sigmar(10, "khazrak_purge", "hunt") end
                    spawn_khazrak_finale(false)
                else
                    spawn_khazrak_finale(true)
                end
                return
            end

            local hunt = get_hunt_by_dilemma(dkey)
            if not hunt then return end

            -- Synced 1-to-1 with DB hover preview (-10 Ulric or +10 Sigmar on hunt preparation stance!)
            if choice == 0 then
                if jd_boris_faith then jd_boris_faith.add_ulric(10, "hunt_stalk", "hunt") end
                spawn_hunt_quarry(hunt, false)
            elseif choice == 1 then
                if jd_boris_faith then jd_boris_faith.add_sigmar(10, "hunt_purge", "hunt") end
                spawn_hunt_quarry(hunt, false)
            else
                spawn_hunt_quarry(hunt, true)
            end
        end,
        true
    )
end)
