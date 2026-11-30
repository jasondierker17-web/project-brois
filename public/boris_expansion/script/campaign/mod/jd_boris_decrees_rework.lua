-- ============================================================================
-- JD Boris Middenland Expansion v11.0: Court of the White Wolf Hub Controller
--   - Clean Colleges of Magic isolation (Balthasar Gelt / scur submod 100% safe!)
--   - Per-Tab Grimdark Backdrops + Uniform 4 Circular CA Bronze Tab Medallions
--     (Boris-only; Karl Franz wh_main_emp_empire stays 100% vanilla!)
--   - Strict Whitelist Event & Dilemma Art Engine across all 16 soft-vignetted
--     576x324 Middenland paintings (never overwrites vanilla Old Wolf popups!)
--   - Tab 1: ALL 12 Middenland Decrees 100% Native in DB (500 -> 2500 Prestige,
--     concise <=42-char effect lines, unclipped 52px header ribbons)
--   - Tab 2: Diplomatic Talks with widened faction names, clean Envoy layout & tooltips
-- ============================================================================

local FACTION_KEY = "wh_main_emp_middenland"
local LOG_PREFIX = "[JD Boris Court] "

local DECREE_BUNDLE_BALANCED = "jd_boris_bundle_decree"
local DECREE_BUNDLE_ULRIC = "jd_boris_bundle_decree_ulric"
local DECREE_BUNDLE_SIGMAR = "jd_boris_bundle_decree_sigmar"
local DECREE_FALLBACK_KEY = "wh3_main_ksl_ice_court_support"

local BORIS_NATIVE_DECREES = {
    "jd_boris_decree_01_stride",
    "jd_boris_decree_02_favour",
    "jd_boris_decree_03_watch",
    "jd_boris_decree_04_charter",
    "jd_boris_decree_05_levy",
    "jd_boris_decree_06_judgement",
    "jd_boris_decree_07_aid",
    "jd_boris_decree_08_requisition",
    "jd_boris_decree_09_pact",
    "jd_boris_decree_10_halt",
    "jd_boris_decree_11_claim",
    "jd_boris_decree_12_kneel",
    "jd_boris_decree_13_wolfhost",
    "jd_boris_decree_14_bulwark",
    "jd_boris_decree_15_coffers",
}

local VANILLA_EMPEROR_DECREES = {
    "wh3_dlc25_emperors_decrees_call_to_arms",
    "wh3_dlc25_emperors_decrees_call_to_arms_upgraded",
    "wh3_dlc25_emperors_decrees_imperial_commendation",
    "wh3_dlc25_emperors_decrees_imperial_commendation_upgraded",
    "wh3_dlc25_emperors_decrees_open_the_gates",
    "wh3_dlc25_emperors_decrees_open_the_gates_upgraded",
    "wh3_dlc25_emperors_decrees_inquisition",
    "wh3_dlc25_emperors_decrees_inquisition_upgraded",
    "wh3_dlc25_emperors_decrees_conscription",
    "wh3_dlc25_emperors_decrees_conscription_upgraded",
    "wh3_dlc25_emperors_decrees_send_aid",
    "wh3_dlc25_emperors_decrees_send_aid_upgraded",
    "wh3_dlc25_emperors_decrees_requisition",
    "wh3_dlc25_emperors_decrees_casus_belli",
    "wh3_dlc25_emperors_decrees_unify",
    "wh3_dlc25_emperors_decrees_unify_upgraded",
}

jd_boris_court = jd_boris_court or {}

local DIPLO_PAGE_SIZE = 8

local TAB_BACKGROUNDS = {
    decrees   = "ui/skins/default/jd_middenland_court_bg.png",
    diplomacy = "ui/skins/default/jd_middenland_bg_diplomacy.png",
    faith     = "ui/skins/default/jd_middenland_bg_faith.png",
    hunts     = "ui/skins/default/jd_middenland_bg_hunts.png",
}

local court_state = {
    active_tab = "decrees",
    diplo_page = 1,
    selected_faction_key = nil,
    diplo_cooldowns = {},
    diplo_feedback = "Select a faction to dispatch Middenland envoys.",
    turn1_brief_shown = false,
    temp_wolfhosts = {},
    queued_buildings = {},
    region_rush_credits = {},
    coffers_anc_granted = {},
}

-- Complete 12-Decree Native Middenland Overhaul (v9.0):
--   All 12 Decrees live natively in DB (strictly ascending Prestige: 500 -> 2500),
--   rendering natively in CA's listview_effects & turns_remaining!
--   Every effect key is verified against live WH3 DB tables.
local DECREE_CONFIG = {
    ["jd_boris_decree_01_stride"] = {
        name = "Stride of the White Wolf",
        martial = true,
        bundle_key = DECREE_BUNDLE_ULRIC,
        ulric = 6, sigmar = 0, duration = 4,
        effects = {
            { "wh_main_effect_force_all_campaign_movement_range", "faction_to_force_own", 10 },
        },
    },
    ["jd_boris_decree_02_favour"] = {
        name = "Favour of the Fauschlag",
        martial = false,
        bundle_key = DECREE_BUNDLE_BALANCED,
        ulric = 5, sigmar = 5, duration = 4,
        effects = {
            { "wh_main_effect_force_all_campaign_replenishment_rate", "faction_to_force_own", 8 },
        },
    },
    ["jd_boris_decree_03_watch"] = {
        name = "Drakwald Watch",
        martial = false,
        bundle_key = DECREE_BUNDLE_BALANCED,
        ulric = 5, sigmar = 5, duration = 4,
        effects = {
            { "wh_main_effect_force_army_campaign_ambush_attack_success_chance", "faction_to_force_own", 15 },
        },
    },
    ["jd_boris_decree_04_charter"] = {
        name = "Imperial Charter",
        martial = false,
        bundle_key = DECREE_BUNDLE_SIGMAR,
        ulric = 0, sigmar = 10, duration = 5,
        effects = {
            { "wh_main_effect_building_construction_cost_mod", "faction_to_province_own", -15 },
        },
    },
    ["jd_boris_decree_05_levy"] = {
        name = "Levy of Middenheim",
        martial = true,
        bundle_key = DECREE_BUNDLE_ULRIC,
        ulric = 8, sigmar = 0, duration = 4,
        effects = {
            { "wh_main_effect_force_all_campaign_recruitment_cost_all", "faction_to_province_own", -15 },
        },
    },
    ["jd_boris_decree_06_judgement"] = {
        name = "Judgement of Ulric",
        martial = true,
        bundle_key = DECREE_BUNDLE_ULRIC,
        ulric = 10, sigmar = 0, duration = 5,
        effects = {
            { "wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", 10 },
        },
    },
    ["jd_boris_decree_07_aid"] = {
        name = "Aid of the White Wolf",
        martial = false,
        bundle_key = DECREE_BUNDLE_SIGMAR,
        ulric = 0, sigmar = 10, duration = 5,
        effects = {
            { "wh_main_effect_force_stat_leadership", "faction_to_force_own", 6 },
        },
    },
    ["jd_boris_decree_08_requisition"] = {
        name = "Middenland Requisition",
        martial = false,
        bundle_key = DECREE_BUNDLE_SIGMAR,
        ulric = 0, sigmar = 12, duration = 5,
        effects = {
            { "wh_main_effect_economy_gdp_mod_all", "faction_to_province_own", 12 },
        },
    },
    ["jd_boris_decree_09_pact"] = {
        name = "Break the Pact",
        martial = true,
        bundle_key = DECREE_BUNDLE_ULRIC,
        ulric = 14, sigmar = 0, duration = 5,
        effects = {
            { "wh_main_effect_force_stat_charge_bonus_pct", "faction_to_force_own", 12 },
            { "wh_main_effect_force_stat_melee_attack", "faction_to_force_own", 8 },
        },
    },
    ["jd_boris_decree_10_halt"] = {
        name = "Halt the March",
        martial = true,
        bundle_key = DECREE_BUNDLE_ULRIC,
        ulric = 12, sigmar = 0, duration = 5,
        effects = {
            { "wh_main_effect_force_stat_melee_defence", "faction_to_force_own", 8 },
        },
    },
    ["jd_boris_decree_11_claim"] = {
        name = "Claim of the Fauschlag",
        martial = false,
        bundle_key = DECREE_BUNDLE_SIGMAR,
        ulric = 0, sigmar = 14, duration = 6,
        effects = {
            { "wh_main_effect_public_order_events", "faction_to_province_own", 4 },
        },
    },
    ["jd_boris_decree_12_kneel"] = {
        name = "Kneel Before the Fauschlag",
        martial = false,
        bundle_key = DECREE_BUNDLE_BALANCED,
        ulric = 8, sigmar = 8, duration = 6,
        effects = {
            { "wh_main_effect_force_all_campaign_upkeep", "faction_to_force_own", -15 },
        },
    },
    ["jd_boris_decree_13_wolfhost"] = {
        name = "Host of the White Wolf",
        martial = true,
        bundle_key = DECREE_BUNDLE_ULRIC,
        ulric = 14, sigmar = 0, duration = 6,
        effects = {
            { "wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", 15 },
        },
    },
    ["jd_boris_decree_14_bulwark"] = {
        name = "Masons of the Ulricsberg",
        martial = false,
        bundle_key = DECREE_BUNDLE_SIGMAR,
        ulric = 0, sigmar = 14, duration = 6,
        effects = {
            { "wh_main_effect_building_construction_cost_mod", "faction_to_province_own", -20 },
        },
    },
    ["jd_boris_decree_15_coffers"] = {
        name = "Hoard of the Fauschlag",
        martial = false,
        bundle_key = DECREE_BUNDLE_BALANCED,
        ulric = 8, sigmar = 8, duration = 6,
        effects = {
            { "wh_main_effect_economy_gdp_mod_all", "faction_to_province_own", 15 },
        },
    },
}

-- Backward-compatible aliases for pre-v9 saves
DECREE_CONFIG["wh3_dlc25_emperors_decrees_call_to_arms"] = DECREE_CONFIG["jd_boris_decree_01_stride"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_call_to_arms_upgraded"] = DECREE_CONFIG["jd_boris_decree_01_stride"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_imperial_commendation"] = DECREE_CONFIG["jd_boris_decree_02_favour"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_imperial_commendation_upgraded"] = DECREE_CONFIG["jd_boris_decree_02_favour"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_open_the_gates"] = DECREE_CONFIG["jd_boris_decree_03_watch"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_open_the_gates_upgraded"] = DECREE_CONFIG["jd_boris_decree_03_watch"]
DECREE_CONFIG["jd_boris_decree_imperial_charter"] = DECREE_CONFIG["jd_boris_decree_04_charter"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_conscription"] = DECREE_CONFIG["jd_boris_decree_05_levy"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_conscription_upgraded"] = DECREE_CONFIG["jd_boris_decree_05_levy"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_inquisition"] = DECREE_CONFIG["jd_boris_decree_06_judgement"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_inquisition_upgraded"] = DECREE_CONFIG["jd_boris_decree_06_judgement"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_send_aid"] = DECREE_CONFIG["jd_boris_decree_07_aid"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_send_aid_upgraded"] = DECREE_CONFIG["jd_boris_decree_07_aid"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_requisition"] = DECREE_CONFIG["jd_boris_decree_08_requisition"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_casus_belli"] = DECREE_CONFIG["jd_boris_decree_09_pact"]
DECREE_CONFIG["jd_boris_decree_winter_crusade"] = DECREE_CONFIG["jd_boris_decree_10_halt"]
DECREE_CONFIG["jd_boris_decree_drakwald_patrol"] = DECREE_CONFIG["jd_boris_decree_11_claim"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_unify"] = DECREE_CONFIG["jd_boris_decree_12_kneel"]
DECREE_CONFIG["wh3_dlc25_emperors_decrees_unify_upgraded"] = DECREE_CONFIG["jd_boris_decree_12_kneel"]

local function is_middenland_human()
    local f = cm:get_faction(FACTION_KEY)
    return f and not f:is_null_interface() and f:is_human()
end

local function get_panel()
    local ui_root = core:get_ui_root()
    if not ui_root then return nil end
    return find_uicomponent(ui_root, "dlc25_electoral_machinations")
end

-- Recursive UI child finder (works with 2-row mechanics HUD mods!)
local function find_descendant_by_id(root, target_id, depth)
    if not root or depth > 12 then return nil end
    if root:Id() == target_id then return root end
    local ok_c, count = pcall(function() return root:ChildCount() end)
    if not ok_c or not count then return nil end
    for i = 0, count - 1 do
        local child = UIComponent(root:Find(i))
        if child then
            if child:Id() == target_id then return child end
            local found = find_descendant_by_id(child, target_id, depth + 1)
            if found then return found end
        end
    end
    return nil
end

-- Cleanly distinguishes Boris's Electoral Machinations Court from Gelt's Colleges of Magic!
-- NOTE: Never check tx_header for "Colleges of Magic" because CA's static XML default text on
-- tx_header is {{tr:dlc25_college_of_magic_title}} ("Colleges of Magic") for every faction
-- except wh_main_emp_empire! Instead, check the Lore category tabs (8 in Colleges vs 1 in Decrees)
-- and dy_category_text ("Lore of ..." in Colleges vs "Emperor's Decrees" / "Decrees of the White Wolf").
local function is_electoral_machinations_mode(panel)
    if not panel then return false end

    -- Colleges of Magic spawns 8 vanilla category_button lore tabs; Electoral Machinations has 1!
    local cat_list = find_uicomponent(panel, "main_panel_holder", "category_group_parent", "category_group_holder", "category_group_list")
    if cat_list then
        local cat_btn_count = 0
        local count = cat_list:ChildCount()
        for i = 0, count - 1 do
            local child = UIComponent(cat_list:Find(i))
            if child and child:Visible() then
                local cid = child:Id()
                if cid == "category_button" or find_uicomponent(child, "category_button") then
                    cat_btn_count = cat_btn_count + 1
                end
            end
        end
        if cat_btn_count >= 3 then
            return false
        end
    end

    local cat_txt_uic = find_uicomponent(panel, "main_panel_holder", "tab_college_of_magic", "dy_category_text")
    if cat_txt_uic then
        local ok_c, ctxt = pcall(function() return cat_txt_uic:GetStateText() end)
        if ok_c and type(ctxt) == "string" and string.find(ctxt, "Lore of") then
            return false
        end
    end

    return true
end

local function is_court_panel_open()
    local ok, res = pcall(function()
        local p = get_panel()
        return p and p:Visible() and is_electoral_machinations_mode(p)
    end)
    return ok and res == true
end

-- Restore 100% vanilla Colleges of Magic layout whenever Gelt's panel opens
local function restore_colleges_of_magic_vanilla(panel)
    if not panel then return end
    local smoke_t = find_uicomponent(panel, "panel_smoke_t")
    if smoke_t then smoke_t:SetVisible(true) end

    local frost_bg = find_uicomponent(panel, "jd_middenland_frost_bg")
    if frost_bg then frost_bg:SetVisible(false) end
    local snow_mov = find_uicomponent(panel, "jd_middenland_snow_movie")
    if snow_mov then snow_mov:SetVisible(false) end

    local cat_list = find_uicomponent(panel, "main_panel_holder", "category_group_parent", "category_group_holder", "category_group_list")
    if cat_list then
        local b_dip = find_uicomponent(cat_list, "btn_jd_tab_diplomacy")
        local b_fth = find_uicomponent(cat_list, "btn_jd_tab_faith")
        local b_hnt = find_uicomponent(cat_list, "btn_jd_tab_hunts")
        if b_dip then b_dip:SetVisible(false) end
        if b_fth then b_fth:SetVisible(false) end
        if b_hnt then b_hnt:SetVisible(false) end
    end

    local mph = find_uicomponent(panel, "main_panel_holder")
    if mph then
        local t_dip = find_uicomponent(mph, "tab_jd_diplomacy")
        local t_fth = find_uicomponent(mph, "tab_jd_faith")
        local t_hnt = find_uicomponent(mph, "tab_jd_hunts")
        if t_dip then t_dip:SetVisible(false) end
        if t_fth then t_fth:SetVisible(false) end
        if t_hnt then t_hnt:SetVisible(false) end

        local t_dec = find_uicomponent(mph, "tab_college_of_magic")
        if t_dec then
            t_dec:SetVisible(true)
        end
    end
end

local function sanitize_grimoire_string(s)
    if type(s) ~= "string" or s == "" then return s, false end
    if not string.find(s, "Grimoire") and not string.find(s, "grimoire") then return s, false end
    s = string.gsub(s, "%[%[img:[^%]]*grimoire[^%]]*%]%]%[%[/img%]%]%s*", "[[img:ui/skins/default/icon_prestige.png]][[/img]] ")
    s = string.gsub(s, "Grimoires", "Prestige")
    s = string.gsub(s, "Grimoire", "Prestige")
    return s, true
end

local function sanitize_grimoire_tooltip(uic)
    if not uic then return end
    local ok, tt = pcall(function() return uic:GetTooltipText() end)
    if ok and type(tt) == "string" and tt ~= "" then
        local fixed, changed = sanitize_grimoire_string(tt)
        if changed then
            uic:SetTooltipText(fixed, true)
        end
    end
end

local function sanitize_live_tooltip_overlay()
    pcall(function()
        local ui_root = core:get_ui_root()
        if not ui_root then return end
        local function walk(node, depth)
            if not node or depth > 6 then return end
            local ok_s, txt = pcall(function() return node:GetStateText() end)
            if ok_s and type(txt) == "string" and txt ~= "" then
                local fixed, changed = sanitize_grimoire_string(txt)
                if changed then node:SetStateText(fixed) end
            end
            local ok_c, cnt = pcall(function() return node:ChildCount() end)
            if not ok_c or not cnt then return end
            for i = 0, cnt - 1 do
                local ch = UIComponent(node:Find(i))
                if ch and ch:Visible() then walk(ch, depth + 1) end
            end
        end
        for _, tname in ipairs({ "tooltip", "Tooltip", "tooltip_text", "tooltip_campaign_ritual" }) do
            local tt_uic = find_uicomponent(ui_root, tname)
            if tt_uic and tt_uic:Visible() then walk(tt_uic, 0) end
        end
    end)
end

local function effective_decree_duration(cfg)
    local bonus = 0
    if cfg.martial and jd_boris_faith and jd_boris_faith.get_martial_decree_bonus_turns then
        bonus = jd_boris_faith.get_martial_decree_bonus_turns()
    end
    return cfg.duration + bonus, bonus
end

-- ============================================================================
-- Tab 1: Refresh Boris's 12 Decrees & Transparent Native WH3 Effect Rows
-- ============================================================================
local function get_boris_prestige_fast()
    local f = cm:get_faction(FACTION_KEY)
    if not f or f:is_null_interface() then return 0 end
    local ok, val = pcall(function()
        local pr = f:pooled_resource_manager():resource("emp_prestige")
        if pr and not pr:is_null_interface() then return pr:value() end
        return 0
    end)
    return ok and (val or 0) or 0
end

local function get_boris_anchor_xy()
    local f = cm:get_faction(FACTION_KEY)
    if not f or f:is_null_interface() then return 480, 560 end
    if f:has_home_region() and not f:home_region():is_null_interface() then
        local s = f:home_region():settlement()
        if s and not s:is_null_interface() then
            return s:logical_position_x(), s:logical_position_y()
        end
    end
    if f:has_faction_leader() then
        local l = f:faction_leader()
        if l and not l:is_null_interface() then
            return l:logical_position_x(), l:logical_position_y()
        end
    end
    return 480, 560
end

local function get_loc_region_name(rkey)
    local ok, loc = pcall(function()
        return common.get_localised_string("regions_onscreen_" .. rkey)
    end)
    if ok and type(loc) == "string" and loc ~= "" then return loc end
    return rkey
end

local function get_loc_faction_name(fkey)
    local ok, loc = pcall(function()
        return common.get_localised_string("factions_screen_name_" .. fkey)
    end)
    if ok and type(loc) == "string" and loc ~= "" then return loc end
    return fkey
end

local function find_nearest_hostile_enemy_force()
    local boris = cm:get_faction(FACTION_KEY)
    if not boris or boris:is_null_interface() then return nil end
    local ax, ay = get_boris_anchor_xy()
    local best = nil
    local best_d2 = 99999999

    pcall(function()
        local enemies = boris:factions_at_war_with()
        if not enemies or enemies:is_empty() then return end
        for i = 0, enemies:num_items() - 1 do
            local ef = enemies:item_at(i)
            if ef and not ef:is_null_interface() and not ef:is_dead() then
                local fl = ef:military_force_list()
                if fl and not fl:is_empty() then
                    for j = 0, fl:num_items() - 1 do
                        local mf = fl:item_at(j)
                        if mf and not mf:is_null_interface() and not mf:is_armed_citizenry() and mf:has_general() then
                            local gen = mf:general_character()
                            if gen and not gen:is_null_interface() and not gen:is_wounded() then
                                local gx, gy = gen:logical_position_x(), gen:logical_position_y()
                                if gx and gy and gx > 0 and gy > 0 then
                                    local dx, dy = gx - ax, gy - ay
                                    local d2 = dx * dx + dy * dy
                                    if d2 < best_d2 then
                                        best_d2 = d2
                                        best = {
                                            mf = mf,
                                            mf_cqi = mf:command_queue_index(),
                                            gen = gen,
                                            gen_cqi = gen:command_queue_index(),
                                            faction_key = ef:name(),
                                            faction_name = get_loc_faction_name(ef:name()),
                                        }
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)

    return best
end

local function find_claimable_elector_region()
    local boris = cm:get_faction(FACTION_KEY)
    if not boris or boris:is_null_interface() then return nil end
    local ax, ay = get_boris_anchor_xy()
    local best = nil
    local best_d2 = 99999999

    pcall(function()
        local factions = cm:model():world():faction_list()
        for i = 0, factions:num_items() - 1 do
            local ef = factions:item_at(i)
            if ef and not ef:is_null_interface() and not ef:is_dead()
                and ef:name() ~= FACTION_KEY
                and ef:subculture() == "wh_main_sc_emp_empire"
                and not boris:at_war_with(ef)
            then
                local standing = 0
                pcall(function() standing = boris:diplomatic_standing_with(ef:name()) end)
                local rlist = ef:region_list()
                if standing >= 40 and rlist and rlist:num_items() >= 2 then
                    local home_key = (ef:has_home_region() and not ef:home_region():is_null_interface()) and ef:home_region():name() or ""
                    for j = 0, rlist:num_items() - 1 do
                        local reg = rlist:item_at(j)
                        if reg and not reg:is_null_interface() and reg:name() ~= home_key and not reg:is_province_capital() then
                            local s = reg:settlement()
                            if s and not s:is_null_interface() then
                                local dx = s:logical_position_x() - ax
                                local dy = s:logical_position_y() - ay
                                local d2 = dx * dx + dy * dy
                                if d2 < best_d2 then
                                    best_d2 = d2
                                    best = {
                                        region_key = reg:name(),
                                        region_name = get_loc_region_name(reg:name()),
                                        owner_key = ef:name(),
                                        owner_name = get_loc_faction_name(ef:name()),
                                        standing = math.floor(standing),
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
    end)

    return best
end

-- ============================================================================
-- Tab 1: Refresh Boris's 12 Native DB Decrees (CA Native listview_effects!)
-- ============================================================================
local function refresh_decrees_tab(panel)
    if not is_electoral_machinations_mode(panel) then return end

    local decrees_tab = find_uicomponent(panel, "main_panel_holder", "tab_college_of_magic")
    if not decrees_tab then return end

    local cat_text = find_uicomponent(decrees_tab, "dy_category_text")
    if cat_text then
        cat_text:SetStateText("Decrees of the White Wolf")
    end

    local mch = find_uicomponent(decrees_tab, "main_content_holder")
    if not mch then return end

    local rlist = find_uicomponent(mch, "rituals_holder", "repeatable_rituals_list")
    if rlist then
        local count = rlist:ChildCount()
        for i = 0, count - 1 do
            local child = UIComponent(rlist:Find(i))
            if child then
                local entry = find_uicomponent(child, "entry")
                if entry then
                    sanitize_grimoire_tooltip(entry)
                    local smoke = find_uicomponent(entry, "panel_smoke")
                    if smoke then smoke:SetVisible(false) end
                end
            end
        end
    end

    local perf_holder = find_uicomponent(mch, "perform_target_holder")
    if not perf_holder then return end

    local perf_btn = find_uicomponent(perf_holder, "button_perform")
    if perf_btn then sanitize_grimoire_tooltip(perf_btn) end

    local ritual_info = find_uicomponent(perf_holder, "ritual_info")
    if ritual_info then
        -- Keep CA's native DB effect list & duration visible for all 12 native decrees!
        local vanilla_effects = find_uicomponent(ritual_info, "listview_effects")
        if vanilla_effects then vanilla_effects:SetVisible(true) end
        local vanilla_dur = find_uicomponent(ritual_info, "turns_remaining")
        if vanilla_dur then vanilla_dur:SetVisible(true) end
    end
end

-- ============================================================================
-- Tab 2: Diplomatic Talks — Visual 2x4 Heraldic Crest Roster + Sigmar Discounts
-- ============================================================================
local function get_faction_display_name(fkey)
    local ok, loc = pcall(function()
        return common.get_localised_string("factions_screen_name_" .. fkey)
    end)
    if ok and type(loc) == "string" and loc ~= "" then
        return loc
    end
    return fkey
end

local function get_attitude_icon(standing, at_war)
    if at_war then return "ui/skins/default/icon_at_war.png" end
    if standing >= 50 then return "ui/skins/default/icon_status_attitude_large_4.png"
    elseif standing >= 15 then return "ui/skins/default/icon_status_attitude_large_3.png"
    elseif standing >= -15 then return "ui/skins/default/icon_status_attitude_large_2.png"
    elseif standing >= -50 then return "ui/skins/default/icon_status_attitude_large_1.png"
    else return "ui/skins/default/icon_status_attitude_large_0.png"
    end
end

local function is_eligible_diplo_faction(f)
    if not f or f:is_null_interface() or f:is_dead() then return false end
    local name = f:name()
    if name == FACTION_KEY then return false end
    if string.find(name, "rebels") or string.find(name, "separatists") then return false end

    local subculture = f:subculture()
    return subculture == "wh_main_sc_emp_empire"
        or subculture == "wh3_main_sc_ksl_kislev"
        or subculture == "wh_main_sc_dwf_dwarfs"
        or subculture == "wh_main_sc_brt_bretonnia"
end

local function build_diplo_roster()
    local boris = cm:get_faction(FACTION_KEY)
    if not boris or boris:is_null_interface() then return {} end

    local empire_list = {}
    local order_list = {}

    local met_lookup = {}
    pcall(function()
        local met_list = boris:factions_met()
        if met_list and not met_list:is_empty() then
            for i = 0, met_list:num_items() - 1 do
                local mf = met_list:item_at(i)
                if mf and not mf:is_null_interface() then
                    met_lookup[mf:name()] = true
                end
            end
        end
    end)

    local factions = cm:model():world():faction_list()
    for i = 0, factions:num_items() - 1 do
        local f = factions:item_at(i)
        if is_eligible_diplo_faction(f) then
            local fkey = f:name()
            local met = (met_lookup[fkey] == true)
            if met or f:subculture() == "wh_main_sc_emp_empire" then
                local standing = 0
                pcall(function() standing = boris:diplomatic_standing_with(fkey) end)
                local at_war = false
                pcall(function() at_war = boris:at_war_with(f) end)
                local entry = {
                    key = fkey,
                    name = get_faction_display_name(fkey),
                    standing = math.floor(standing or 0),
                    at_war = at_war,
                    is_empire = (f:subculture() == "wh_main_sc_emp_empire"),
                }
                if entry.is_empire then
                    table.insert(empire_list, entry)
                else
                    table.insert(order_list, entry)
                end
            end
        end
    end

    table.sort(empire_list, function(a, b) return a.name < b.name end)
    table.sort(order_list, function(a, b) return a.name < b.name end)

    local combined = {}
    for _, e in ipairs(empire_list) do table.insert(combined, e) end
    for _, e in ipairs(order_list) do table.insert(combined, e) end
    return combined
end

local function get_boris_prestige()
    local f = cm:get_faction(FACTION_KEY)
    if not f or f:is_null_interface() then return 0 end
    local ok, val = pcall(function()
        local pr = f:pooled_resource_manager():resource("emp_prestige")
        if pr and not pr:is_null_interface() then return pr:value() end
        return 0
    end)
    return ok and (val or 0) or 0
end

local function get_diplo_costs()
    local disc = (jd_boris_faith and jd_boris_faith.get_diplo_discount and jd_boris_faith.get_diplo_discount()) or 0
    local mult = 1 - disc
    return {
        discount_pct = math.floor(disc * 100 + 0.5),
        improve = math.max(80, math.floor(200 * mult + 0.5)),
        denounce = math.max(80, math.floor(200 * mult + 0.5)),
        accord_prestige = math.max(120, math.floor(350 * mult + 0.5)),
        accord_gold = 800,
    }
end

local function set_faction_crest(img_uic, fkey)
    if not img_uic then return end
    local ok = pcall(function()
        img_uic:SetImagePath("ui/flags/" .. fkey .. "/mon_64.png", 0)
    end)
    if not ok then
        pcall(function()
            img_uic:SetImagePath("ui/flags/wh_main_emp_empire/mon_64.png", 0)
        end)
    end
end

local function refresh_diplomacy_tab(panel)
    local tab = find_uicomponent(panel, "main_panel_holder", "tab_jd_diplomacy")
    if not tab then return end

    local roster = build_diplo_roster()
    local total_pages = math.max(1, math.ceil(#roster / DIPLO_PAGE_SIZE))
    if court_state.diplo_page > total_pages then court_state.diplo_page = total_pages end
    if court_state.diplo_page < 1 then court_state.diplo_page = 1 end

    local selected = nil
    for _, entry in ipairs(roster) do
        if entry.key == court_state.selected_faction_key then
            selected = entry
            break
        end
    end
    if not selected and #roster > 0 then
        selected = roster[1]
        court_state.selected_faction_key = selected.key
    end

    local prestige = get_boris_prestige()
    local costs = get_diplo_costs()
    local pres_tx = find_uicomponent(tab, "tx_jd_diplo_prestige")
    if pres_tx then
        local disc_str = costs.discount_pct > 0 and ("  •  Sigmar Discount: -" .. tostring(costs.discount_pct) .. "%") or ""
        pres_tx:SetStateText("[[img:ui/skins/default/icon_prestige.png]][[/img]] Prestige: " .. tostring(prestige) .. disc_str)
    end

    local list_box = find_uicomponent(tab, "jd_diplo_list_box")
    if list_box then
        local start_idx = (court_state.diplo_page - 1) * DIPLO_PAGE_SIZE + 1
        for slot = 1, DIPLO_PAGE_SIZE do
            local card = find_uicomponent(list_box, "btn_jd_diplo_slot_" .. tostring(slot))
            local entry = roster[start_idx + slot - 1]
            if card then
                if entry then
                    card:SetVisible(true)
                    local is_sel = (selected and entry.key == selected.key)
                    card:SetState(is_sel and "selected" or "active")

                    local crest = find_uicomponent(card, "ic_jd_diplo_crest_" .. tostring(slot))
                    set_faction_crest(crest, entry.key)

                    local n_tx = find_uicomponent(card, "tx_jd_diplo_name_" .. tostring(slot))
                    if n_tx then
                        local short_name = entry.name
                        if #short_name > 34 then short_name = string.sub(short_name, 1, 32) .. ".." end
                        n_tx:SetStateText(short_name)
                    end

                    local a_ic = find_uicomponent(card, "ic_jd_diplo_att_" .. tostring(slot))
                    if a_ic then
                        pcall(function() a_ic:SetImagePath(get_attitude_icon(entry.standing, entry.at_war), 0) end)
                    end

                    local a_tx = find_uicomponent(card, "tx_jd_diplo_att_" .. tostring(slot))
                    if a_tx then
                        local sign = entry.standing > 0 and ("+" .. tostring(entry.standing)) or tostring(entry.standing)
                        if entry.at_war then
                            a_tx:SetStateText("[[col:red]]AT WAR (" .. sign .. ")[[/col]]")
                        elseif entry.standing >= 15 then
                            a_tx:SetStateText("[[col:green]]Attitude: " .. sign .. "[[/col]]")
                        elseif entry.standing <= -15 then
                            a_tx:SetStateText("[[col:red]]Attitude: " .. sign .. "[[/col]]")
                        else
                            a_tx:SetStateText("Attitude: " .. sign)
                        end
                    end
                    card:SetTooltipText(entry.name .. " — Diplomatic Attitude: " .. tostring(entry.standing), true)
                else
                    card:SetVisible(false)
                end
            end
        end

        local pg_tx = find_uicomponent(list_box, "tx_jd_diplo_page")
        if pg_tx then pg_tx:SetStateText("Page " .. tostring(court_state.diplo_page) .. " / " .. tostring(total_pages)) end
        local prev_btn = find_uicomponent(list_box, "btn_jd_diplo_prev")
        if prev_btn then prev_btn:SetState(court_state.diplo_page > 1 and "active" or "inactive") end
        local next_btn = find_uicomponent(list_box, "btn_jd_diplo_next")
        if next_btn then next_btn:SetState(court_state.diplo_page < total_pages and "active" or "inactive") end
    end

    local action_box = find_uicomponent(tab, "jd_diplo_action_box")
    if action_box then
        local s_crest = find_uicomponent(action_box, "ic_jd_diplo_sel_crest")
        local s_name = find_uicomponent(action_box, "tx_jd_diplo_sel_name")
        local s_status = find_uicomponent(action_box, "tx_jd_diplo_sel_status")
        local fb_tx = find_uicomponent(action_box, "tx_jd_diplo_feedback")

        local cd = (selected and court_state.diplo_cooldowns[selected.key]) or 0
        local ready = (selected ~= nil and cd <= 0)
        local boris = cm:get_faction(FACTION_KEY)
        local treasury = (boris and not boris:is_null_interface()) and boris:treasury() or 0

        local treaty_label = "Neutral"
        if selected then
            set_faction_crest(s_crest, selected.key)
            if s_name then s_name:SetStateText(selected.name) end
            if selected.at_war then
                treaty_label = "[[col:red]]AT WAR[[/col]]"
            else
                pcall(function()
                    local tf = cm:get_faction(selected.key)
                    if boris and tf and not tf:is_null_interface() then
                        if boris:is_ally_vassal_or_client_state_of(tf) then
                            treaty_label = "[[col:green]]Allied[[/col]]"
                        elseif boris:trade_agreement_with(tf) then
                            treaty_label = "[[col:green]]Trade Partner[[/col]]"
                        elseif boris:non_aggression_pact_with(tf) then
                            treaty_label = "Non-Aggression"
                        end
                    end
                end)
            end
            if s_status then
                local sign = selected.standing > 0 and ("+" .. tostring(selected.standing)) or tostring(selected.standing)
                local cd_txt = cd > 0 and ("[[col:red]]Cooldown: " .. tostring(cd) .. "t[[/col]]") or "[[col:green]]Envoy Ready[[/col]]"
                s_status:SetStateText("Attitude: " .. sign .. "  •  " .. treaty_label .. "  •  " .. cd_txt)
            end
        else
            if s_name then s_name:SetStateText("No Eligible Factions Discovered") end
            if s_status then s_status:SetStateText("Discover Empire, Kislev, Dwarf, or Bretonnian factions.") end
        end

        local disc_tt = costs.discount_pct > 0
            and ("Sigmar Tier Discount: -" .. tostring(costs.discount_pct) .. "% Prestige Cost.")
            or "Sigmar Tiers (+26/+76/+126) reduce Envoy Prestige costs by up to -25%."

        local sel_label = selected and selected.name or "the selected faction"
        local card_specs = {
            {
                key = "improve",
                cost = "[[img:ui/skins/default/icon_prestige.png]][[/img]] " .. tostring(costs.improve) .. " Prestige  •  6t Cooldown",
                e1 = "[[col:green]]+20 Diplomatic Relations[[/col]]",
                e2 = "[[col:yellow]]+6 Sigmar[[/col]]",
                can = ready and prestige >= costs.improve,
                tt = "Send Middenland Envoys||Dispatch heralds to " .. sel_label .. ".\n" .. disc_tt,
            },
            {
                key = "denounce",
                cost = "[[img:ui/skins/default/icon_prestige.png]][[/img]] " .. tostring(costs.denounce) .. " Prestige  •  6t Cooldown",
                e1 = "[[col:red]]-20 Diplomatic Relations[[/col]]",
                e2 = "[[col:magic]]-7 Ulric[[/col]]",
                can = ready and prestige >= costs.denounce,
                tt = "Denounce Before the Estates||Publicly rebuke " .. sel_label .. ".\n" .. disc_tt,
            },
            {
                key = "accord",
                cost = "[[img:ui/skins/default/icon_prestige.png]][[/img]] " .. tostring(costs.accord_prestige) .. " Prestige  •  [[img:ui/skins/default/icon_treasury.png]][[/img]] 800 Gold  •  6t",
                e1 = "[[col:green]]+30 Diplomatic Relations[[/col]]",
                e2 = "[[col:yellow]]Steadies Faith toward 0[[/col]]",
                can = ready and prestige >= costs.accord_prestige and treasury >= costs.accord_gold,
                tt = "Seal Northern Compact||Ratify a grand treaty with " .. sel_label .. ".\n" .. disc_tt,
            },
        }

        for _, sp in ipairs(card_specs) do
            local card = find_uicomponent(action_box, "jd_diplo_card_" .. sp.key)
            if card then
                card:SetTooltipText(sp.tt, true)
                local c_tx = find_uicomponent(card, "tx_jd_diplo_" .. sp.key .. "_cost")
                local e1 = find_uicomponent(card, "tx_jd_diplo_" .. sp.key .. "_eff1")
                local e2 = find_uicomponent(card, "tx_jd_diplo_" .. sp.key .. "_eff2")
                local btn = find_uicomponent(card, "btn_jd_diplo_" .. sp.key)
                if c_tx then c_tx:SetStateText(sp.cost) end
                if e1 then e1:SetStateText(sp.e1) end
                if e2 then e2:SetStateText(sp.e2) end
                if btn then
                    btn:SetState(sp.can and "active" or "inactive")
                    btn:SetTooltipText(sp.tt, true)
                end
            end
        end

        if fb_tx then fb_tx:SetStateText(court_state.diplo_feedback) end
    end
end

local function execute_diplo_action(action_type)
    local fkey = court_state.selected_faction_key
    if not fkey then return end

    local tf = cm:get_faction(fkey)
    if not tf or tf:is_null_interface() or tf:is_dead() then
        court_state.diplo_feedback = "That faction no longer exists."
        local p = get_panel()
        if p then refresh_diplomacy_tab(p) end
        return
    end

    local cd = court_state.diplo_cooldowns[fkey] or 0
    if cd > 0 then
        court_state.diplo_feedback = "Envoys already visited " .. get_faction_display_name(fkey) .. " (" .. tostring(cd) .. " turns remaining)."
        local p = get_panel()
        if p then refresh_diplomacy_tab(p) end
        return
    end

    local prestige = get_boris_prestige()
    local boris = cm:get_faction(FACTION_KEY)
    local treasury = (boris and not boris:is_null_interface()) and boris:treasury() or 0
    local fname = get_faction_display_name(fkey)
    local costs = get_diplo_costs()

    if action_type == "improve" then
        if prestige < costs.improve then
            court_state.diplo_feedback = "Requires " .. tostring(costs.improve) .. " Prestige."
        else
            cm:faction_add_pooled_resource(FACTION_KEY, "emp_prestige", "events", -costs.improve)
            pcall(function() cm:apply_dilemma_diplomatic_bonus(FACTION_KEY, fkey, 2) end)
            pcall(function() cm:apply_dilemma_diplomatic_bonus(fkey, FACTION_KEY, 2) end)
            court_state.diplo_cooldowns[fkey] = 6
            if jd_boris_faith then jd_boris_faith.add_sigmar(6, "diplo_envoy", "envoy") end
            court_state.diplo_feedback = "Dispatched Middenland envoys to " .. fname .. " (+20 Relations, +6 Sigmar)."
        end
    elseif action_type == "denounce" then
        if prestige < costs.denounce then
            court_state.diplo_feedback = "Requires " .. tostring(costs.denounce) .. " Prestige."
        else
            cm:faction_add_pooled_resource(FACTION_KEY, "emp_prestige", "events", -costs.denounce)
            pcall(function() cm:apply_dilemma_diplomatic_bonus(FACTION_KEY, fkey, -2) end)
            pcall(function() cm:apply_dilemma_diplomatic_bonus(fkey, FACTION_KEY, -2) end)
            court_state.diplo_cooldowns[fkey] = 6
            if jd_boris_faith then jd_boris_faith.add_ulric(7, "diplo_denounce", "envoy") end
            court_state.diplo_feedback = "Denounced " .. fname .. " before the northern estates (-20 Relations, -7 Ulric)."
        end
    elseif action_type == "accord" then
        if prestige < costs.accord_prestige or treasury < costs.accord_gold then
            court_state.diplo_feedback = "Requires " .. tostring(costs.accord_prestige) .. " Prestige and 800 Treasury."
        else
            cm:faction_add_pooled_resource(FACTION_KEY, "emp_prestige", "events", -costs.accord_prestige)
            cm:treasury_mod(FACTION_KEY, -costs.accord_gold)
            pcall(function() cm:apply_dilemma_diplomatic_bonus(FACTION_KEY, fkey, 3) end)
            pcall(function() cm:apply_dilemma_diplomatic_bonus(fkey, FACTION_KEY, 3) end)
            court_state.diplo_cooldowns[fkey] = 6
            if jd_boris_faith then
                if jd_boris_faith.add_both then
                    jd_boris_faith.add_both(4, 4, "diplo_accord", "envoy")
                else
                    jd_boris_faith.add_ulric(4, "diplo_accord", "envoy")
                    jd_boris_faith.add_sigmar(4, "diplo_accord")
                end
            end
            court_state.diplo_feedback = "Sealed a Northern Compact with " .. fname .. " (+30 Relations, Faith steadied)."
        end
    end

    local p = get_panel()
    if p then refresh_diplomacy_tab(p) end
end

-- ============================================================================
-- Unified 4-Tab Hub Controller + Pixel-Identical 56x56 Golden <frame> Ring
-- ============================================================================
local function set_tab_and_frame_state(btn, is_selected)
    if not btn then return end
    local target_state = is_selected and "selected" or "active"
    pcall(function() btn:SetState(target_state) end)
    local frm = find_uicomponent(btn, "frame")
    if frm then
        pcall(function() frm:SetState(target_state) end)
    end
end

local function sync_tab_ring(panel, active_tab)
    local cat_list = find_uicomponent(panel, "main_panel_holder", "category_group_parent", "category_group_holder", "category_group_list")
    if not cat_list then return end

    local count = cat_list:ChildCount()
    for i = 0, count - 1 do
        local child = UIComponent(cat_list:Find(i))
        if child then
            local cid = child:Id()
            if cid ~= "btn_jd_tab_diplomacy" and cid ~= "btn_jd_tab_faith" and cid ~= "btn_jd_tab_hunts" and cid ~= "button_electoral_machinations" then
                local cbtn = (cid == "category_button") and child or find_uicomponent(child, "category_button")
                if cbtn then
                    cbtn:SetTooltipText("Decrees of the White Wolf — Issue fifteen Middenland Decrees", true)
                    pcall(function() cbtn:SetImagePath("ui/skins/default/jd_tab_icon_decrees.png", 0) end)
                    set_tab_and_frame_state(cbtn, active_tab == "decrees")
                end
            end
        end
    end

    set_tab_and_frame_state(find_uicomponent(cat_list, "btn_jd_tab_diplomacy"), active_tab == "diplomacy")
    set_tab_and_frame_state(find_uicomponent(cat_list, "btn_jd_tab_faith"), active_tab == "faith")
    set_tab_and_frame_state(find_uicomponent(cat_list, "btn_jd_tab_hunts"), active_tab == "hunts")
end

local function configure_boris_theme_and_tabs(panel)
    if not panel then return end

    local smoke_t = find_uicomponent(panel, "panel_smoke_t")
    if smoke_t then smoke_t:SetVisible(false) end

    local frost_bg = find_uicomponent(panel, "jd_middenland_frost_bg")
    if frost_bg then
        local bg_path = TAB_BACKGROUNDS[court_state.active_tab] or TAB_BACKGROUNDS.decrees
        pcall(function() frost_bg:SetImagePath(bg_path, 0) end)
        frost_bg:SetVisible(true)
    end
    local snow_mov = find_uicomponent(panel, "jd_middenland_snow_movie")
    if snow_mov then snow_mov:SetVisible(true) end

    -- Direct child tx_header inside dlc25_electoral_machinations!
    local tx_hdr = find_uicomponent(panel, "tx_header")
        or find_uicomponent(panel, "main_panel_holder", "panel_title", "tx_header")
    if tx_hdr then tx_hdr:SetStateText("Court of the White Wolf") end

    -- Boris-only tooltip on the top-right ? Help Pages button
    local info_btn = find_uicomponent(panel, "button_info")
        or find_descendant_by_id(panel, "button_info", 0)
    if info_btn then
        pcall(function() info_btn:SetTooltipText("Help Pages — Court of the White Wolf", true) end)
    end

    local cat_parent = find_uicomponent(panel, "main_panel_holder", "category_group_parent")
    local cat_holder = cat_parent and find_uicomponent(cat_parent, "category_group_holder")
    local cat_list = cat_holder and find_uicomponent(cat_holder, "category_group_list")
    if cat_list then
        local vanilla_diplo = find_uicomponent(cat_list, "button_electoral_machinations")
        if vanilla_diplo then vanilla_diplo:SetVisible(false) end

        local b_dip = find_uicomponent(cat_list, "btn_jd_tab_diplomacy")
        local b_fth = find_uicomponent(cat_list, "btn_jd_tab_faith")
        local b_hnt = find_uicomponent(cat_list, "btn_jd_tab_hunts")
        if b_dip then b_dip:SetVisible(true) end
        if b_fth then b_fth:SetVisible(true) end
        if b_hnt then b_hnt:SetVisible(true) end

        -- Swap Tab 1 (Decrees) icon to our uniform CA antique-bronze medallion for Boris ONLY (Karl Franz stays vanilla!)
        local cc_cat = cat_list:ChildCount()
        for i = 0, cc_cat - 1 do
            local ch = UIComponent(cat_list:Find(i))
            if ch then
                local cid = ch:Id()
                if cid ~= "btn_jd_tab_diplomacy" and cid ~= "btn_jd_tab_faith" and cid ~= "btn_jd_tab_hunts" and cid ~= "button_electoral_machinations" then
                    local cbtn = (cid == "category_button") and ch or find_uicomponent(ch, "category_button")
                    if cbtn then
                        pcall(function() cbtn:SetImagePath("ui/skins/default/jd_tab_icon_decrees.png", 0) end)
                    end
                end
            end
        end

        pcall(function() cat_list:Layout() end)
        if cat_holder then pcall(function() cat_holder:Layout() end) end
        if cat_parent then pcall(function() cat_parent:Layout() end) end
    end
end

function jd_boris_court.switch_tab(tab_id, panel)
    if not is_middenland_human() then return end
    panel = panel or get_panel()
    if not panel then return end

    -- Never touch Balthasar Gelt's Colleges of Magic!
    if not is_electoral_machinations_mode(panel) then
        restore_colleges_of_magic_vanilla(panel)
        return
    end

    court_state.active_tab = tab_id or "decrees"
    configure_boris_theme_and_tabs(panel)

    local mph = find_uicomponent(panel, "main_panel_holder")
    if not mph then return end

    local t_dec = find_uicomponent(mph, "tab_college_of_magic")
    local t_vdp = find_uicomponent(mph, "tab_electoral_machinations")
    local t_dip = find_uicomponent(mph, "tab_jd_diplomacy")
    local t_fth = find_uicomponent(mph, "tab_jd_faith")
    local t_hnt = find_uicomponent(mph, "tab_jd_hunts")

    if t_vdp then t_vdp:SetVisible(false) end
    if t_dec then t_dec:SetVisible(court_state.active_tab == "decrees") end
    if t_dip then t_dip:SetVisible(court_state.active_tab == "diplomacy") end
    if t_fth then t_fth:SetVisible(court_state.active_tab == "faith") end
    if t_hnt then t_hnt:SetVisible(court_state.active_tab == "hunts") end

    sync_tab_ring(panel, court_state.active_tab)
    cm:callback(function()
        local p = get_panel()
        if p and p:Visible() and is_electoral_machinations_mode(p) then
            sync_tab_ring(p, court_state.active_tab)
        end
    end, 0.05)

    if court_state.active_tab == "decrees" then
        refresh_decrees_tab(panel)
    elseif court_state.active_tab == "diplomacy" then
        refresh_diplomacy_tab(panel)
    elseif court_state.active_tab == "faith" then
        if jd_boris_faith and jd_boris_faith.refresh_tab then
            jd_boris_faith.refresh_tab(panel)
        end
    elseif court_state.active_tab == "hunts" then
        if jd_boris_hunts and jd_boris_hunts.refresh_tab then
            jd_boris_hunts.refresh_tab(panel)
        end
    end
end

function jd_boris_court.close_panel()
    local panel = get_panel()
    if not panel then return end
    local ok_btn = find_uicomponent(panel, "button_ok_frame", "button_ok")
    if ok_btn then
        ok_btn:SimulateLClick()
    else
        panel:SetVisible(false)
    end
end

function jd_boris_court.open_to_tab(tab_id)
    if not is_middenland_human() then return end
    court_state.active_tab = tab_id or "decrees"

    local panel = get_panel()
    if panel and panel:Visible() and is_electoral_machinations_mode(panel) then
        jd_boris_court.switch_tab(court_state.active_tab, panel)
        return
    end

    local ui_root = core:get_ui_root()
    if not ui_root then return end
    local hud = find_uicomponent(ui_root, "hud_campaign")
    local open_btn = (hud and find_descendant_by_id(hud, "button_electoral_machinations", 0))
        or find_uicomponent(ui_root, "button_electoral_machinations")

    if open_btn then
        open_btn:SimulateLClick()
        cm:callback(function()
            jd_boris_court.switch_tab(court_state.active_tab)
        end, 0.12)
        cm:callback(function()
            jd_boris_court.switch_tab(court_state.active_tab)
        end, 0.30)
    end
end

-- ============================================================================
-- Execute Real Immediate Lua Action for Boris's Reworked & Row-4 Decrees
-- ============================================================================
local function resolve_ritual_target_character(ritual, faction)
    local target_char = nil
    if ritual and not ritual:is_null_interface() then
        pcall(function()
            local rt = ritual:ritual_target()
            if rt and not rt:is_null_interface() then
                if rt:is_military_force() then
                    local mf = rt:get_target_force()
                    if mf and not mf:is_null_interface() and mf:has_general() then
                        target_char = mf:general_character()
                    end
                elseif rt:is_character() then
                    target_char = rt:get_target_character()
                end
            end
        end)
    end
    if (not target_char or target_char:is_null_interface()) and faction and faction:has_faction_leader() then
        target_char = faction:faction_leader()
    end
    return target_char
end

local function resolve_ritual_target_region(ritual, faction)
    local target_reg = nil
    if ritual and not ritual:is_null_interface() then
        pcall(function()
            local rt = ritual:ritual_target()
            if rt and not rt:is_null_interface() and rt:is_region() then
                target_reg = rt:get_target_region()
            end
        end)
    end
    if (not target_reg or target_reg:is_null_interface()) and faction and faction:has_home_region() then
        target_reg = faction:home_region()
    end
    return target_reg
end

local function resolve_ritual_target_faction(ritual)
    local target_fac = nil
    if ritual and not ritual:is_null_interface() then
        pcall(function()
            local rt = ritual:ritual_target()
            if rt and not rt:is_null_interface() then
                if rt:is_faction() then
                    target_fac = rt:get_target_faction()
                elseif rt:is_region() then
                    local reg = rt:get_target_region()
                    if reg and not reg:is_null_interface() then
                        target_fac = reg:owning_faction()
                    end
                end
            end
        end)
    end
    return target_fac
end

local function heal_force_units_by(mf, bonus_unary)
    if not mf or mf:is_null_interface() then return end
    local ulist = mf:unit_list()
    if not ulist or ulist:is_empty() then return end
    for i = 0, ulist:num_items() - 1 do
        local u = ulist:item_at(i)
        if u and not u:is_null_interface() then
            pcall(function()
                local raw = u:percentage_proportion_of_full_strength()
                if type(raw) == "number" then
                    local pct = (raw > 1.0) and (raw / 100.0) or raw
                    if pct < 0.999 then
                        local new_hp = math.min(1.0, math.max(0.05, pct + bonus_unary))
                        cm:set_unit_hp_to_unary_of_maximum(u, new_hp)
                    end
                end
            end)
        end
    end
end

local function add_guaranteed_levy_unit(faction, ukey, pool_name)
    local src = (pool_name and pool_name ~= "" and pool_name ~= "imperial_supply") and pool_name or "renown"
    local ok_add = pcall(function()
        cm:add_unit_to_faction_mercenary_pool(faction, ukey, src, 1, 0, 10, 0, "", "", "", true, ukey)
    end)
    if not ok_add then
        pcall(function()
            cm:add_units_to_faction_mercenary_pool(faction:command_queue_index(), ukey, 1)
        end)
    end
end

local TOP_TIER_ANCILLARIES = {
    "wh_main_anc_talisman_talisman_of_preservation",
    "wh_main_anc_armour_armour_of_destiny",
    "wh_main_anc_weapon_ogre_blade",
    "wh_main_anc_weapon_obsidian_blade",
    "wh_main_anc_weapon_giant_blade",
    "wh_main_anc_armour_tricksters_helm",
    "wh_main_anc_armour_armour_of_fortune",
    "wh_main_anc_enchanted_item_crown_of_command",
}

local function pick_top_tier_ancillary()
    court_state.coffers_anc_granted = court_state.coffers_anc_granted or {}
    local unowned = {}
    for _, anc in ipairs(TOP_TIER_ANCILLARIES) do
        if not court_state.coffers_anc_granted[anc] then
            table.insert(unowned, anc)
        end
    end
    if #unowned == 0 then
        court_state.coffers_anc_granted = {}
        for _, anc in ipairs(TOP_TIER_ANCILLARIES) do
            table.insert(unowned, anc)
        end
    end
    local idx = cm:random_number(#unowned, 1)
    local chosen = unowned[idx] or TOP_TIER_ANCILLARIES[1]
    court_state.coffers_anc_granted[chosen] = true
    return chosen
end

local function tick_temp_wolfhosts()
    court_state.temp_wolfhosts = court_state.temp_wolfhosts or {}
    local surviving = {}
    for _, entry in ipairs(court_state.temp_wolfhosts) do
        local alive_gen = nil
        if entry.mf_cqi then
            local ok_mf, mf = pcall(function() return cm:get_military_force_by_cqi(entry.mf_cqi) end)
            if ok_mf and mf and not mf:is_null_interface() and mf:has_general() then
                local g = mf:general_character()
                if g and not g:is_null_interface() and not g:is_wounded() then
                    alive_gen = g
                end
            end
        end
        if not alive_gen and entry.char_cqi then
            local ok_ch, ch = pcall(function() return cm:get_character_by_cqi(entry.char_cqi) end)
            if ok_ch and ch and not ch:is_null_interface() and ch:has_military_force() then
                alive_gen = ch
            end
        end
        if alive_gen then
            entry.turns_left = (entry.turns_left or 1) - 1
            if entry.turns_left <= 0 then
                pcall(function()
                    cm:kill_character(cm:char_lookup_str(alive_gen), true)
                end)
                out(LOG_PREFIX .. "Temporary Wolf-Host oath expired; disbanded supporting army cleanly.")
            else
                table.insert(surviving, entry)
            end
        end
    end
    court_state.temp_wolfhosts = surviving
end

local function get_slot_construction_turns(reg_cqi, slot_idx)
    local cco_id = "CcoCampaignRegion:" .. tostring(reg_cqi)
    local paths = {
        "SettlementContext.SlotList.At(" .. tostring(slot_idx) .. ").BuildingConstructionTurnsRemaining",
        "SettlementContext.SlotList.At(" .. tostring(slot_idx) .. ").ConstructionTurnsRemaining",
    }
    for _, expr in ipairs(paths) do
        local ok, val = pcall(function() return common.get_context_value(cco_id, expr) end)
        local n = ok and tonumber(val) or nil
        if n and n > 0 then
            return n
        end
    end
    return nil
end

local function get_slot_construction_bkey(reg_cqi, slot_idx)
    local cco_id = "CcoCampaignRegion:" .. tostring(reg_cqi)
    local paths = {
        "SettlementContext.SlotList.At(" .. tostring(slot_idx) .. ").BuildingInProgressContext.Key",
        "SettlementContext.SlotList.At(" .. tostring(slot_idx) .. ").QueuedBuildingContext.Key",
    }
    for _, expr in ipairs(paths) do
        local ok, val = pcall(function() return common.get_context_value(cco_id, expr) end)
        if ok and type(val) == "string" and val ~= "" then
            return val
        end
    end
    return nil
end

local function record_slot_building_queued(region_key, slot_idx, bkey)
    if not region_key or not slot_idx or not bkey then return end
    court_state.queued_buildings = court_state.queued_buildings or {}
    court_state.queued_buildings[region_key] = court_state.queued_buildings[region_key] or {}
    court_state.queued_buildings[region_key][slot_idx] = bkey
end

local function clear_slot_building_queued(region_key, slot_idx)
    if not region_key or not slot_idx then return end
    if court_state.queued_buildings and court_state.queued_buildings[region_key] then
        court_state.queued_buildings[region_key][slot_idx] = nil
    end
    if court_state.region_rush_credits and court_state.region_rush_credits[region_key] then
        court_state.region_rush_credits[region_key][slot_idx] = nil
    end
end

local function tick_region_rush_credits()
    court_state.region_rush_credits = court_state.region_rush_credits or {}
    for rkey, slots in pairs(court_state.region_rush_credits) do
        local reg = cm:get_region(rkey)
        if not reg or reg:is_null_interface() or reg:is_abandoned() or reg:owning_faction():name() ~= FACTION_KEY then
            court_state.region_rush_credits[rkey] = nil
        else
            local slist = reg:settlement():slot_list()
            local reg_cqi = reg:cqi()
            local any_left = false
            for sidx, rec in pairs(slots) do
                if type(rec) == "table" and rec.bkey then
                    local live_turns = get_slot_construction_turns(reg_cqi, sidx)
                    rec.turns_left = live_turns or ((rec.turns_left or 1) - 1)
                    if rec.turns_left <= 1 then
                        if slist and sidx >= 0 and sidx < slist:num_items() then
                            local slot = slist:item_at(sidx)
                            if slot and not slot:is_null_interface() then
                                pcall(function() cm:region_slot_instantly_upgrade_building(slot, rec.bkey) end)
                                out(LOG_PREFIX .. "Masons of the Ulricsberg finished " .. tostring(rec.bkey) .. " 1 turn early in " .. tostring(rkey))
                            end
                        end
                        slots[sidx] = nil
                        if court_state.queued_buildings and court_state.queued_buildings[rkey] then
                            court_state.queued_buildings[rkey][sidx] = nil
                        end
                    else
                        any_left = true
                    end
                else
                    slots[sidx] = nil
                end
            end
            if not any_left then
                court_state.region_rush_credits[rkey] = nil
            end
        end
    end
end

local function execute_decree_immediate_action(ritual_key, faction, ritual)
    if not faction or faction:is_null_interface() then return end

    -- 1. Stride of the White Wolf (500): Restores Target Army Campaign Movement
    if ritual_key == "jd_boris_decree_01_stride"
        or ritual_key == "wh3_dlc25_emperors_decrees_call_to_arms"
        or ritual_key == "wh3_dlc25_emperors_decrees_call_to_arms_upgraded" then
        pcall(function()
            local target_char = resolve_ritual_target_character(ritual, faction)
            if target_char and not target_char:is_null_interface() then
                local lookup = cm:char_lookup_str(target_char)
                cm:replenish_action_points(lookup)
                cm:callback(function()
                    pcall(function() cm:replenish_action_points(lookup) end)
                end, 0.12)
            end
        end)
        out(LOG_PREFIX .. "Executed Stride of the White Wolf (restored target army movement).")

    -- 2. Favour of the Fauschlag (500): +3,000 Lord XP & verified +25% HP heal across target army
    elseif ritual_key == "jd_boris_decree_02_favour"
        or ritual_key == "wh3_dlc25_emperors_decrees_imperial_commendation"
        or ritual_key == "wh3_dlc25_emperors_decrees_imperial_commendation_upgraded" then
        pcall(function()
            local target_char = resolve_ritual_target_character(ritual, faction)
            if target_char and not target_char:is_null_interface() then
                cm:add_agent_experience(cm:char_lookup_str(target_char), 3000)
                if target_char:has_military_force() then
                    local mf = target_char:military_force()
                    local mf_cqi = mf:command_queue_index()
                    heal_force_units_by(mf, 0.25)
                    cm:callback(function()
                        pcall(function()
                            local fresh_mf = cm:get_military_force_by_cqi(mf_cqi)
                            if fresh_mf and not fresh_mf:is_null_interface() then
                                local ul = fresh_mf:unit_list()
                                if ul and not ul:is_empty() then
                                    for i = 0, ul:num_items() - 1 do
                                        local u = ul:item_at(i)
                                        if u and not u:is_null_interface() then
                                            local raw = u:percentage_proportion_of_full_strength()
                                            local pct = (raw > 1.0) and (raw / 100.0) or raw
                                            if pct < 0.25 then
                                                cm:set_unit_hp_to_unary_of_maximum(u, math.min(1.0, pct + 0.25))
                                            end
                                        end
                                    end
                                end
                            end
                        end)
                    end, 0.20)
                end
            end
        end)
        out(LOG_PREFIX .. "Executed Favour of the Fauschlag (+3,000 XP & +25% target army HP heal).")

    -- 3. Drakwald Watch (500): -20 Drakwald Threat, +8 Control & Shroud Reveal
    elseif ritual_key == "jd_boris_decree_03_watch"
        or ritual_key == "wh3_dlc25_emperors_decrees_open_the_gates"
        or ritual_key == "wh3_dlc25_emperors_decrees_open_the_gates_upgraded" then
        pcall(function()
            local prm = faction:pooled_resource_manager()
            if prm and not prm:is_null_interface() then
                local rlist = prm:resources()
                if rlist and not rlist:is_empty() then
                    for i = 0, rlist:num_items() - 1 do
                        local res = rlist:item_at(i)
                        if res and not res:is_null_interface() then
                            local rkey = string.lower(res:key())
                            if string.find(rkey, "drakwald") or string.find(rkey, "threat") then
                                cm:faction_add_pooled_resource(FACTION_KEY, res:key(), "events", -20)
                            end
                        end
                    end
                end
            end
            local reg = resolve_ritual_target_region(ritual, faction)
            if reg and not reg:is_null_interface() then
                local rname = reg:name()
                local cur_po = reg:public_order() or 0
                cm:set_public_order_of_province_for_region(rname, math.min(100, cur_po + 8))
                pcall(function() cm:make_region_visible_in_shroud(FACTION_KEY, rname) end)
                pcall(function()
                    local adj = reg:adjacent_region_list()
                    if adj and not adj:is_empty() then
                        for i = 0, adj:num_items() - 1 do
                            local ar = adj:item_at(i)
                            if ar and not ar:is_null_interface() then
                                cm:make_region_visible_in_shroud(FACTION_KEY, ar:name())
                            end
                        end
                    end
                end)
            end
        end)
        out(LOG_PREFIX .. "Executed Drakwald Watch (-20 Threat, +8 Control & shroud reveal).")

    -- 4. Imperial Charter (750): Grants +1 Population Surplus to targeted Middenland region (or Middenheim)
    elseif ritual_key == "jd_boris_decree_04_charter"
        or ritual_key == "jd_boris_decree_imperial_charter" then
        pcall(function()
            local reg = resolve_ritual_target_region(ritual, faction)
            local target_reg = (reg and not reg:is_null_interface()) and reg:name() or nil
            if not target_reg then
                local mid = cm:get_region("wh3_main_combi_region_middenheim")
                if mid and not mid:is_null_interface() and mid:owning_faction():name() == FACTION_KEY then
                    target_reg = mid:name()
                elseif faction:has_home_region() and not faction:home_region():is_null_interface() then
                    target_reg = faction:home_region():name()
                end
            end
            if target_reg then
                cm:add_development_points_to_region(target_reg, 1)
                out(LOG_PREFIX .. "Executed Imperial Charter (+1 Population Surplus in " .. tostring(target_reg) .. ").")
            end
        end)

    -- 5. Levy of Middenheim (1000): Adds guaranteed State Troops to Regiments of Renown instant recruit pool
    elseif ritual_key == "jd_boris_decree_05_levy"
        or ritual_key == "wh3_dlc25_emperors_decrees_conscription"
        or ritual_key == "wh3_dlc25_emperors_decrees_conscription_upgraded" then
        add_guaranteed_levy_unit(faction, "wh_main_emp_inf_greatswords", "renown")
        add_guaranteed_levy_unit(faction, "wh_main_emp_inf_halberdiers", "renown")
        add_guaranteed_levy_unit(faction, "wh2_dlc13_emp_inf_greatswords_ror_0", "renown")
        out(LOG_PREFIX .. "Executed Levy of Middenheim (+Greatswords, +Halberdiers & Carroburg levy in RoR pool).")

    -- 6. Judgement of Ulric (1000): Purges -20 corruption & deals 15% winter attrition to enemies in target province
    elseif ritual_key == "jd_boris_decree_06_judgement"
        or ritual_key == "wh3_dlc25_emperors_decrees_inquisition"
        or ritual_key == "wh3_dlc25_emperors_decrees_inquisition_upgraded" then
        pcall(function()
            local seen_provs = {}
            local corr_types = {
                "wh3_main_corruption_chaos",
                "wh3_main_corruption_khorne",
                "wh3_main_corruption_nurgle",
                "wh3_main_corruption_slaanesh",
                "wh3_main_corruption_tzeentch",
                "wh3_main_corruption_vampiric",
                "wh3_main_corruption_skaven",
            }
            local target_reg = resolve_ritual_target_region(ritual, faction)
            local target_prov = (target_reg and not target_reg:is_null_interface()) and target_reg:province_name() or nil
            if target_prov then
                seen_provs[target_prov] = true
                for _, ckey in ipairs(corr_types) do
                    pcall(function() cm:change_corruption_in_province_by(target_prov, ckey, -20, "events") end)
                end
            end
            local rlist = faction:region_list()
            if rlist and not rlist:is_empty() then
                for i = 0, rlist:num_items() - 1 do
                    local reg = rlist:item_at(i)
                    if reg and not reg:is_null_interface() then
                        local pname = reg:province_name()
                        if pname and not seen_provs[pname] then
                            seen_provs[pname] = true
                            for _, ckey in ipairs(corr_types) do
                                pcall(function() cm:change_corruption_in_province_by(pname, ckey, -20, "events") end)
                            end
                        end
                    end
                end
            end
            if target_prov then
                local enemies = faction:factions_at_war_with()
                if enemies and not enemies:is_empty() then
                    for i = 0, enemies:num_items() - 1 do
                        local ef = enemies:item_at(i)
                        if ef and not ef:is_null_interface() and not ef:is_dead() then
                            local fl = ef:military_force_list()
                            if fl and not fl:is_empty() then
                                for j = 0, fl:num_items() - 1 do
                                    local mf = fl:item_at(j)
                                    if mf and not mf:is_null_interface() and not mf:is_armed_citizenry() and mf:has_general() then
                                        local g = mf:general_character()
                                        if g and not g:is_null_interface() and g:has_region() and g:region():province_name() == target_prov then
                                            local ul = mf:unit_list()
                                            for k = 0, ul:num_items() - 1 do
                                                local u = ul:item_at(k)
                                                if u and not u:is_null_interface() then
                                                    local raw = u:percentage_proportion_of_full_strength()
                                                    local pct = (raw > 1.0) and (raw / 100.0) or raw
                                                    cm:set_unit_hp_to_unary_of_maximum(u, math.max(0.15, pct - 0.15))
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)
        out(LOG_PREFIX .. "Executed Judgement of Ulric (-20 corruption & 15% enemy winter attrition).")

    -- 7. Aid of the White Wolf (1000): Spawns Ulrican Relief Force for Elector + grants +1 Fealty
    elseif ritual_key == "jd_boris_decree_07_aid"
        or ritual_key == "wh3_dlc25_emperors_decrees_send_aid"
        or ritual_key == "wh3_dlc25_emperors_decrees_send_aid_upgraded" then
        pcall(function()
            local reg = resolve_ritual_target_region(ritual, faction)
            if reg and not reg:is_null_interface() then
                local owner = reg:owning_faction()
                if owner and not owner:is_null_interface() and owner:name() ~= FACTION_KEY and not owner:is_dead() then
                    local okey = owner:name()
                    local rkey = reg:name()
                    local sx, sy = cm:find_valid_spawn_location_for_character_from_settlement(okey, rkey, false, true, 5)
                    if sx and sy and sx > 0 and sy > 0 then
                        local relief_units = table.concat({
                            "wh_main_emp_inf_greatswords",
                            "wh_main_emp_inf_halberdiers",
                            "wh_main_emp_inf_halberdiers",
                            "wh2_dlc13_emp_inf_huntsmen_0",
                            "wh_main_emp_cav_empire_knights",
                            "wh_dlc04_emp_inf_free_company_militia_0",
                        }, ",")
                        cm:create_force_with_general(
                            okey,
                            relief_units,
                            rkey,
                            sx,
                            sy,
                            "general",
                            "wh_main_emp_lord",
                            "",
                            "",
                            "",
                            "",
                            false,
                            function(cqi)
                                pcall(function()
                                    local ch = cm:get_character_by_cqi(cqi)
                                    if ch and not ch:is_null_interface() and ch:has_military_force() then
                                        cm:apply_effect_bundle_to_force("wh_main_bundle_military_upkeep_free_force", ch:military_force():command_queue_index(), 10)
                                        cm:add_experience_to_units_commanded_by_character(cm:char_lookup_str(cqi), 3)
                                    end
                                end)
                            end,
                            true,
                            false
                        )
                    end
                    pcall(function() cm:apply_dilemma_diplomatic_bonus(FACTION_KEY, okey, 2) end)
                    pcall(function() cm:apply_dilemma_diplomatic_bonus(okey, FACTION_KEY, 2) end)
                    local fealty_delta = (ritual_key == "jd_boris_decree_07_aid") and 1 or -1
                    pcall(function()
                        cm:faction_add_pooled_resource(okey, "emp_loyalty", "events", fealty_delta)
                    end)
                end
            end
        end)
        out(LOG_PREFIX .. "Executed Aid of the White Wolf (spawned Ulrican Relief Force & +1 Fealty).")

    -- 8. Middenland Requisition (1250): Adds 2 Elector State Troops to Regiments of Renown instant pool + levies +2,500 Treasury
    elseif ritual_key == "jd_boris_decree_08_requisition"
        or ritual_key == "wh3_dlc25_emperors_decrees_requisition" then
        add_guaranteed_levy_unit(faction, "wh2_dlc13_emp_inf_swordsmen_ror_0", "renown")
        add_guaranteed_levy_unit(faction, "wh2_dlc13_emp_inf_handgunners_ror_0", "renown")
        cm:treasury_mod(FACTION_KEY, 2500)
        out(LOG_PREFIX .. "Executed Middenland Requisition (+2 Elector State Troops in RoR pool & +2,500 Treasury).")

    -- 9. Break the Pact (1500): Breaks target Elector's alliances & vassalage + declares sanctioned war
    elseif ritual_key == "jd_boris_decree_09_pact"
        or ritual_key == "wh3_dlc25_emperors_decrees_casus_belli" then
        pcall(function()
            local tf = resolve_ritual_target_faction(ritual)
            if tf and not tf:is_null_interface() and not tf:is_dead() and tf:name() ~= FACTION_KEY then
                local tkey = tf:name()
                if tf:is_vassal() then
                    pcall(function() cm:force_break_vassalage(tkey) end)
                end
                local allies = tf:factions_allied_with()
                if allies and not allies:is_empty() then
                    for i = 0, allies:num_items() - 1 do
                        local af = allies:item_at(i)
                        if af and not af:is_null_interface() and af:name() ~= FACTION_KEY then
                            local akey = af:name()
                            pcall(function() cm:force_break_alliance(tkey, akey) end)
                            pcall(function() cm:force_break_non_aggression_pact(tkey, akey, true) end)
                            pcall(function() cm:force_break_military_access(tkey, akey, true, true) end)
                            pcall(function() cm:apply_dilemma_diplomatic_bonus(tkey, akey, -3) end)
                            pcall(function() cm:apply_dilemma_diplomatic_bonus(akey, tkey, -3) end)
                        end
                    end
                end
                if ritual_key == "jd_boris_decree_09_pact" and not faction:at_war_with(tf) then
                    pcall(function() cm:force_declare_war(FACTION_KEY, tkey, false, false) end)
                end
                out(LOG_PREFIX .. "Executed Break the Pact (undermined pacts & declared sanctioned war on " .. tostring(tkey) .. ").")
            end
        end)

    -- 10. Halt the March (1750): Freezes target hostile army to 0% movement (1t) + 10% winter frostbite attrition!
    elseif ritual_key == "jd_boris_decree_10_halt"
        or ritual_key == "jd_boris_decree_winter_crusade" then
        pcall(function()
            local target_mf = nil
            local target_gen = nil
            if ritual and not ritual:is_null_interface() then
                pcall(function()
                    local rt = ritual:ritual_target()
                    if rt and not rt:is_null_interface() and rt:is_military_force() then
                        local mf = rt:get_target_force()
                        if mf and not mf:is_null_interface() then
                            target_mf = mf
                            if mf:has_general() then
                                target_gen = mf:general_character()
                            end
                        end
                    end
                end)
            end
            if not target_mf then
                local fallback = find_nearest_hostile_enemy_force()
                if fallback then
                    target_mf = fallback.mf
                    target_gen = fallback.gen
                end
            end
            if target_gen and not target_gen:is_null_interface() then
                cm:zero_action_points(cm:char_lookup_str(target_gen))
                cm:scroll_camera_from_current(false, 1.3, { target_gen:display_position_x(), target_gen:display_position_y(), 14.0, 0.0, 12.0 })
            end
            if target_mf and not target_mf:is_null_interface() then
                local halt_b = jd_boris_faith and jd_boris_faith.create_clean_bundle
                    and jd_boris_faith.create_clean_bundle("jd_boris_bundle_halt_enemy", DECREE_FALLBACK_KEY)
                if halt_b then
                    halt_b:add_effect("wh_main_effect_force_all_campaign_movement_range", "force_to_force_own", -100)
                    halt_b:set_duration(1)
                    cm:apply_custom_effect_bundle_to_force(halt_b, target_mf)
                end
                local ul = target_mf:unit_list()
                if ul and not ul:is_empty() then
                    for i = 0, ul:num_items() - 1 do
                        local u = ul:item_at(i)
                        if u and not u:is_null_interface() then
                            local raw = u:percentage_proportion_of_full_strength()
                            local pct = (raw > 1.0) and (raw / 100.0) or raw
                            cm:set_unit_hp_to_unary_of_maximum(u, math.max(0.15, pct - 0.10))
                        end
                    end
                end
                out(LOG_PREFIX .. "Executed Halt the March (froze hostile force & dealt 10% frostbite attrition).")
            end
        end)

    -- 11. Claim of the Fauschlag (2000): Transfers targeted friendly Elector settlement to Middenland!
    elseif ritual_key == "jd_boris_decree_11_claim"
        or ritual_key == "jd_boris_decree_drakwald_patrol" then
        pcall(function()
            local rkey = nil
            local okey = nil
            if ritual and not ritual:is_null_interface() then
                pcall(function()
                    local rt = ritual:ritual_target()
                    if rt and not rt:is_null_interface() and rt:is_region() then
                        local reg = rt:get_target_region()
                        if reg and not reg:is_null_interface() and not reg:is_abandoned() then
                            local owner = reg:owning_faction()
                            if owner and not owner:is_null_interface() and owner:name() ~= FACTION_KEY then
                                rkey = reg:name()
                                okey = owner:name()
                            end
                        end
                    end
                end)
            end
            if not rkey then
                local fallback = find_claimable_elector_region()
                if fallback then
                    rkey = fallback.region_key
                    okey = fallback.owner_key
                end
            end
            if rkey then
                cm:transfer_region_to_faction(rkey, FACTION_KEY)
                if okey and okey ~= FACTION_KEY then
                    pcall(function() cm:apply_dilemma_diplomatic_bonus(FACTION_KEY, okey, -1) end)
                    pcall(function() cm:apply_dilemma_diplomatic_bonus(okey, FACTION_KEY, -1) end)
                end
                local reg = cm:get_region(rkey)
                if reg and not reg:is_null_interface() then
                    local s = reg:settlement()
                    if s and not s:is_null_interface() then
                        cm:scroll_camera_from_current(false, 1.4, { s:display_position_x(), s:display_position_y(), 14.0, 0.0, 12.0 })
                    end
                end
                out(LOG_PREFIX .. "Executed Claim of the Fauschlag (transferred " .. tostring(rkey) .. " to Middenland).")
            end
        end)

    -- 12. Kneel Before the Fauschlag (2500): Confederates targeted Fealty-10 Elector Count!
    elseif ritual_key == "jd_boris_decree_12_kneel" then
        pcall(function()
            local tf = resolve_ritual_target_faction(ritual)
            if tf and not tf:is_null_interface() and not tf:is_dead() and tf:name() ~= FACTION_KEY then
                local tkey = tf:name()
                cm:force_confederation(FACTION_KEY, tkey)
                out(LOG_PREFIX .. "Executed Kneel Before the Fauschlag (confederated " .. tostring(tkey) .. ").")
            end
        end)

    -- 13. Host of the White Wolf (3000): Spawns an 8-turn upkeep-free supporting Ulrican Wolf-Host!
    elseif ritual_key == "jd_boris_decree_13_wolfhost" then
        pcall(function()
            local target_char = resolve_ritual_target_character(ritual, faction)
            local sx, sy, spawn_region = nil, nil, nil
            if target_char and not target_char:is_null_interface() then
                if target_char:has_region() and not target_char:region():is_null_interface() then
                    spawn_region = target_char:region():name()
                end
                local ok_s, fx, fy = pcall(function()
                    return cm:find_valid_spawn_location_for_character_from_character(
                        FACTION_KEY,
                        cm:char_lookup_str(target_char),
                        true,
                        4
                    )
                end)
                if ok_s and fx and fy and fx > 0 and fy > 0 then
                    sx, sy = fx, fy
                end
            end
            if not spawn_region then
                if faction:has_home_region() and not faction:home_region():is_null_interface() then
                    spawn_region = faction:home_region():name()
                else
                    spawn_region = "wh3_main_combi_region_middenheim"
                end
            end
            if not sx or not sy then
                local ok_s2, fx2, fy2 = pcall(function()
                    return cm:find_valid_spawn_location_for_character_from_settlement(FACTION_KEY, spawn_region, false, true, 5)
                end)
                if ok_s2 and fx2 and fy2 and fx2 > 0 and fy2 > 0 then
                    sx, sy = fx2, fy2
                end
            end
            if sx and sy and sx > 0 and sy > 0 then
                local wolfhost_units = table.concat({
                    "wh_main_emp_inf_greatswords",
                    "wh_main_emp_inf_greatswords",
                    "wh_main_emp_inf_halberdiers",
                    "wh_main_emp_inf_halberdiers",
                    "wh2_dlc13_emp_inf_huntsmen_0",
                    "wh2_dlc13_emp_inf_huntsmen_0",
                    "wh_main_emp_cav_reiksguard",
                    "wh_main_emp_cav_reiksguard",
                    "wh_main_emp_cav_outriders_0",
                    "wh_main_emp_art_great_cannon",
                }, ",")
                cm:create_force_with_general(
                    FACTION_KEY,
                    wolfhost_units,
                    spawn_region,
                    sx,
                    sy,
                    "general",
                    "wh_main_emp_lord",
                    "",
                    "",
                    "",
                    "",
                    false,
                    function(cqi)
                        pcall(function()
                            local ch = cm:get_character_by_cqi(cqi)
                            if ch and not ch:is_null_interface() and ch:has_military_force() then
                                local mf_cqi = ch:military_force():command_queue_index()
                                local lookup = cm:char_lookup_str(cqi)
                                cm:apply_effect_bundle_to_force("wh_main_bundle_military_upkeep_free_force", mf_cqi, 8)
                                cm:add_experience_to_units_commanded_by_character(lookup, 4)
                                cm:add_agent_experience(lookup, 4500)
                                cm:replenish_action_points(lookup)
                                court_state.temp_wolfhosts = court_state.temp_wolfhosts or {}
                                table.insert(court_state.temp_wolfhosts, {
                                    char_cqi = cqi,
                                    mf_cqi = mf_cqi,
                                    turns_left = 8,
                                })
                                cm:scroll_camera_from_current(false, 1.2, { ch:display_position_x(), ch:display_position_y(), 14.0, 0.0, 12.0 })
                            end
                        end)
                    end,
                    true,
                    false
                )
                out(LOG_PREFIX .. "Executed Host of the White Wolf (spawned 8-turn upkeep-free supporting army).")
            end
        end)

    -- 14. Masons of the Ulricsberg (3000): Advances construction by 1 turn in targeted own region!
    elseif ritual_key == "jd_boris_decree_14_bulwark" then
        pcall(function()
            local reg = resolve_ritual_target_region(ritual, faction)
            if reg and not reg:is_null_interface() and not reg:is_abandoned() then
                local rkey = reg:name()
                local reg_cqi = reg:cqi()
                local slist = reg:settlement():slot_list()
                local qmap = (court_state.queued_buildings and court_state.queued_buildings[rkey]) or {}
                local rushed = 0

                if slist and not slist:is_empty() then
                    for i = 0, slist:num_items() - 1 do
                        local slot = slist:item_at(i)
                        if slot and not slot:is_null_interface() then
                            pcall(function() cm:region_slot_instantly_repair_building(slot) end)
                            local live_bkey = get_slot_construction_bkey(reg_cqi, i)
                            local bkey = live_bkey or qmap[i]
                            local turns_rem = get_slot_construction_turns(reg_cqi, i)
                            if bkey and bkey ~= "" then
                                if not turns_rem or turns_rem <= 1 then
                                    local ok_up = pcall(function() cm:region_slot_instantly_upgrade_building(slot, bkey) end)
                                    if ok_up then
                                        rushed = rushed + 1
                                        clear_slot_building_queued(rkey, i)
                                    end
                                else
                                    court_state.region_rush_credits = court_state.region_rush_credits or {}
                                    court_state.region_rush_credits[rkey] = court_state.region_rush_credits[rkey] or {}
                                    court_state.region_rush_credits[rkey][i] = {
                                        bkey = bkey,
                                        turns_left = turns_rem,
                                    }
                                    rushed = rushed + 1
                                end
                            end
                        end
                    end
                end

                local reg_b = jd_boris_faith and jd_boris_faith.create_clean_bundle
                    and jd_boris_faith.create_clean_bundle(DECREE_BUNDLE_SIGMAR, DECREE_FALLBACK_KEY)
                if reg_b then
                    reg_b:add_effect("wh_main_effect_building_construction_time_mod", "region_to_region_own", -1)
                    reg_b:set_duration(2)
                    pcall(function() cm:apply_custom_effect_bundle_to_region(reg_b, reg) end)
                end

                local s = reg:settlement()
                if s and not s:is_null_interface() then
                    cm:scroll_camera_from_current(false, 1.2, { s:display_position_x(), s:display_position_y(), 14.0, 0.0, 12.0 })
                end
                out(LOG_PREFIX .. "Executed Masons of the Ulricsberg (advanced " .. tostring(rushed) .. " slot(s) & -1 build time in " .. tostring(rkey) .. ").")
            end
        end)

    -- 15. Hoard of the Fauschlag (3500): +10,000 Treasury & Top-Quality Rare Ancillary!
    elseif ritual_key == "jd_boris_decree_15_coffers" then
        cm:treasury_mod(FACTION_KEY, 10000)
        local chosen_anc = pick_top_tier_ancillary()
        local ok_anc = pcall(function()
            cm:add_ancillary_to_faction(faction, chosen_anc, true)
        end)
        if not ok_anc then
            pcall(function()
                cm:add_ancillary_to_faction(faction, "wh_main_anc_talisman_talisman_of_preservation", true)
            end)
        end
        out(LOG_PREFIX .. "Executed Hoard of the Fauschlag (+10,000 Treasury & Rare ancillary: " .. tostring(chosen_anc) .. ").")
    end
end

-- ============================================================================
-- Apply Boris's Real Reworked Decree Bundle + Action + Major Faith Shift
--   Immediately strips the DB display dummy bundle (ritual_key .. "_disp") so
--   ONLY the real Lua timed effect bundle appears on the campaign top bar.
-- ============================================================================
local function strip_display_bundle(disp_key, ritual)
    pcall(function()
        local f = cm:get_faction(FACTION_KEY)
        if f and not f:is_null_interface() and f:has_effect_bundle(disp_key) then
            cm:remove_effect_bundle(disp_key, FACTION_KEY)
        end
    end)
    if ritual and not ritual:is_null_interface() then
        pcall(function()
            local rt = ritual:ritual_target()
            if rt and not rt:is_null_interface() then
                if rt:is_faction() then
                    local tf = rt:get_target_faction()
                    if tf and not tf:is_null_interface() and tf:has_effect_bundle(disp_key) then
                        cm:remove_effect_bundle(disp_key, tf:name())
                    end
                elseif rt:is_region() then
                    local reg = rt:get_target_region()
                    if reg and not reg:is_null_interface() then
                        pcall(function() cm:remove_effect_bundle_from_region(disp_key, reg:name()) end)
                        local of = reg:owning_faction()
                        if of and not of:is_null_interface() and of:has_effect_bundle(disp_key) then
                            cm:remove_effect_bundle(disp_key, of:name())
                        end
                    end
                elseif rt:is_military_force() then
                    local mf = rt:get_target_force()
                    if mf and not mf:is_null_interface() then
                        pcall(function() cm:remove_effect_bundle_from_force(disp_key, mf:command_queue_index()) end)
                    end
                end
            end
        end)
    end
end

local function apply_boris_decree_effects(ritual_key, ritual)
    local cfg = DECREE_CONFIG[ritual_key]
    if not cfg then return end

    local faction = cm:get_faction(FACTION_KEY)
    if not faction or faction:is_null_interface() then return end

    local disp_key = ritual_key .. "_disp"
    strip_display_bundle(disp_key, ritual)
    cm:callback(function() strip_display_bundle(disp_key, ritual) end, 0.10)

    execute_decree_immediate_action(ritual_key, faction, ritual)

    local all_decree_bundles = { DECREE_BUNDLE_BALANCED, DECREE_BUNDLE_ULRIC, DECREE_BUNDLE_SIGMAR }
    for _, bkey in ipairs(all_decree_bundles) do
        if faction:has_effect_bundle(bkey) then
            cm:remove_effect_bundle(bkey, FACTION_KEY)
        end
    end

    local primary_bkey = cfg.bundle_key or DECREE_BUNDLE_BALANCED
    local bundle = jd_boris_faith and jd_boris_faith.create_clean_bundle
        and jd_boris_faith.create_clean_bundle(primary_bkey, DECREE_FALLBACK_KEY)
    if bundle then
        for _, ef in ipairs(cfg.effects) do
            bundle:add_effect(ef[1], ef[2], ef[3])
        end
        local dur = effective_decree_duration(cfg)
        bundle:set_duration(dur)
        cm:apply_custom_effect_bundle_to_faction(bundle, faction)
    end

    if jd_boris_faith then
        if (cfg.ulric or 0) > 0 and (cfg.sigmar or 0) > 0 then
            if jd_boris_faith.add_both then
                jd_boris_faith.add_both(cfg.ulric, cfg.sigmar, "decree_" .. ritual_key, "decree")
            else
                jd_boris_faith.add_ulric(cfg.ulric, "decree_" .. ritual_key, "decree")
                jd_boris_faith.add_sigmar(cfg.sigmar, "decree_" .. ritual_key)
            end
        elseif (cfg.ulric or 0) > 0 then
            jd_boris_faith.add_ulric(cfg.ulric, "decree_" .. ritual_key, "decree")
        elseif (cfg.sigmar or 0) > 0 then
            jd_boris_faith.add_sigmar(cfg.sigmar, "decree_" .. ritual_key, "decree")
        end
    end
end

-- ============================================================================
-- Native WH3 Event Movies (v11.7)
--   All 28 custom Dilemmas (dilemmas_tables) and 28 custom Incidents
--   (incidents_tables) now play their native .ca_vp8 movies directly from
--   movies/eventpics/emp/ via DB ui_image keys (with static fallbacks in
--   ui/eventpics/emp/). Static PNG SetImagePath overrides and movie_uic hiding
--   have been retired so native 3.5s sepia-to-color CAMV playback runs cleanly.
-- ============================================================================
function jd_boris_court.sync_middenland_event_art()
    -- No-op retained for backward compatibility; native .ca_vp8 playback is DB-driven.
end

-- ============================================================================
-- Boris-Only Help Page Rework: "Court of the White Wolf" (v11.12)
--   Replaces Karl Franz's vanilla "Electoral Machinations" help page text
--   STRICTLY for Middenland (wh_main_emp_middenland) without editing vanilla
--   help_pages DB tables, so Karl Franz stays 100% untouched.
-- ============================================================================
local BORIS_HELP_TITLE = "Court of the White Wolf"
local BORIS_HELP_PARAGRAPHS = {
    "Graf Boris Todbringer, Elector Count of Middenland and chosen champion of Ulric, governs the north from the impregnable summit of the Fauschlag. Through the [[col:yellow]]Court of the White Wolf[[/col]], he enacts Middenland decrees, directs Elector diplomacy, balances the Twin Cults, and hunts the terrors of the Drakwald.",
    "The Court of the White Wolf allows you to spend [[img:ui/skins/default/icon_prestige.png]][[/img]]Prestige across four pillars of northern rule: [[col:yellow]]Decrees of the White Wolf[[/col]], [[col:yellow]]Diplomatic Talks[[/col]], [[col:yellow]]Cults of Ulric & Sigmar[[/col]], and [[col:yellow]]Hunts of the White Wolf[[/col]].",
    "[[col:yellow]]Decrees of the White Wolf[[/col]] invoke fifteen Middenland edicts—strengthening armies and fortifying provinces, summoning temporary Wolf-Hosts, claiming rival Elector territories, or compelling loyal Elector Counts to kneel.",
    "[[col:yellow]]Diplomatic Talks[[/col]] dispatch envoys to improve or denounce relations and seal Northern Compacts. [[col:yellow]]Cults of Ulric & Sigmar[[/col]] balances Ulrican fervour against Sigmarite order via Prestige Boons, while [[col:yellow]]Hunts of the White Wolf[[/col]] tracks six legendary beasts to unlock the reckoning with Khazrak the One-Eye.",
    "[[img:ui/skins/default/icon_prestige.png]][[/img]]Prestige is required for all Decrees, Diplomatic Envoys, and Cult Boons, and is earned from victories in battle, Middenland landmarks, Elector dilemmas, and slain quarry across the northern marches.",
}
local BORIS_HELP_COMBINED = table.concat(BORIS_HELP_PARAGRAPHS, "\n\n")

local function find_open_help_panel_root()
    local ui_root = core:get_ui_root()
    if not ui_root then return nil end

    for _, cand in ipairs({ "help_panel", "help_pages", "help_page_panel", "help_panel_parent", "advisor_help_panel" }) do
        local u = find_uicomponent(ui_root, cand)
        if u and u:Visible() then
            return u
        end
    end

    -- Fallback: locate any visible top-level drawer containing "help" in its ID
    local ok_c, cnt = pcall(function() return ui_root:ChildCount() end)
    if ok_c and cnt then
        for i = 0, cnt - 1 do
            local ch = UIComponent(ui_root:Find(i))
            if ch and ch:Visible() then
                local ok_id, cid = pcall(function() return string.lower(ch:Id() or "") end)
                if ok_id and type(cid) == "string" and string.find(cid, "help") then
                    return ch
                end
            end
        end
    end

    return nil
end

local function rewrite_boris_help_panel()
    if not is_middenland_human() then return false end

    local changed_any = false
    pcall(function()
        local root = find_open_help_panel_root()
        if not root then return end

        local parents_to_layout = {}

        local function mark_parent_layout(node)
            local cur = node
            for _ = 1, 4 do
                local ok_p, p = pcall(function() return UIComponent(cur:Parent()) end)
                if not ok_p or not p then break end
                table.insert(parents_to_layout, p)
                cur = p
            end
        end

        local function walk_help(node, depth)
            if not node or depth > 12 then return end

            local ok_t, txt = pcall(function() return node:GetStateText() end)
            if ok_t and type(txt) == "string" and txt ~= "" then
                local new_txt = nil
                local trimmed = string.gsub(txt, "^%s*(.-)%s*$", "%1")

                if trimmed == "Electoral Machinations" then
                    new_txt = BORIS_HELP_TITLE
                elseif string.find(txt, "Karl Franz") and string.find(txt, "Diplomatic Talks allow you to") then
                    new_txt = BORIS_HELP_COMBINED
                elseif string.find(txt, "Karl Franz") and string.find(txt, "greatest statesman") then
                    new_txt = BORIS_HELP_PARAGRAPHS[1]
                elseif string.find(txt, "Electoral Machinations panel allows you to spend") then
                    new_txt = BORIS_HELP_PARAGRAPHS[2]
                elseif string.find(txt, "Decrees can boost your") and string.find(txt, "Elector Counts") then
                    new_txt = BORIS_HELP_PARAGRAPHS[3]
                elseif string.find(txt, "Diplomatic Talks allow you to") then
                    new_txt = BORIS_HELP_PARAGRAPHS[4]
                elseif string.find(txt, "Prestige is required for all") and string.find(txt, "Fealty") then
                    new_txt = BORIS_HELP_PARAGRAPHS[5]
                end

                if new_txt and new_txt ~= txt then
                    node:SetStateText(new_txt)
                    mark_parent_layout(node)
                    changed_any = true
                end
            end

            local ok_tt, tt = pcall(function() return node:GetTooltipText() end)
            if ok_tt and type(tt) == "string" and string.find(tt, "Electoral Machinations") then
                local fixed_tt = string.gsub(tt, "Electoral Machinations", BORIS_HELP_TITLE)
                if fixed_tt ~= tt then
                    node:SetTooltipText(fixed_tt, true)
                end
            end

            local ok_c, cnt = pcall(function() return node:ChildCount() end)
            if not ok_c or not cnt then return end
            for i = 0, cnt - 1 do
                local ch = UIComponent(node:Find(i))
                if ch and ch:Visible() then
                    walk_help(ch, depth + 1)
                end
            end
        end

        walk_help(root, 0)

        if changed_any then
            for _, anc in ipairs(parents_to_layout) do
                pcall(function() anc:Layout() end)
            end
            pcall(function() root:Layout() end)
        end
    end)

    return changed_any
end

local function schedule_boris_help_panel_rewrite()
    if not is_middenland_human() then return end
    rewrite_boris_help_panel()
    cm:callback(function() rewrite_boris_help_panel() end, 0.03)
    cm:callback(function() rewrite_boris_help_panel() end, 0.12)
    cm:callback(function() rewrite_boris_help_panel() end, 0.30)
end

-- Save/Load persistence
cm:add_saving_game_callback(function(context)
    cm:save_named_value("jd_boris_court_state", court_state, context)
end)

cm:add_loading_game_callback(function(context)
    local loaded = cm:load_named_value("jd_boris_court_state", court_state, context)
    if type(loaded) == "table" then
        court_state = loaded
        court_state.active_tab = "decrees"
        court_state.diplo_page = court_state.diplo_page or 1
        court_state.diplo_cooldowns = court_state.diplo_cooldowns or {}
        court_state.diplo_feedback = court_state.diplo_feedback or "Select a faction to dispatch Middenland envoys."
        court_state.temp_wolfhosts = court_state.temp_wolfhosts or {}
        court_state.queued_buildings = court_state.queued_buildings or {}
        court_state.region_rush_credits = court_state.region_rush_credits or {}
        court_state.coffers_anc_granted = court_state.coffers_anc_granted or {}
    end
end)

cm:add_first_tick_callback(function()
    if cm:get_campaign_name() ~= "main_warhammer" then return end
    if not is_middenland_human() then return end

    -- Hide all 16 vanilla Emperor's Decrees for Boris ONLY (Karl Franz is 100% untouched!)
    -- and ensure all 12 native Middenland Decrees are unlocked in strictly ascending Prestige order!
    for _, vkey in ipairs(VANILLA_EMPEROR_DECREES) do
        pcall(function() cm:lock_ritual(FACTION_KEY, vkey) end)
    end
    for _, bkey in ipairs(BORIS_NATIVE_DECREES) do
        pcall(function() cm:unlock_ritual(FACTION_KEY, bkey, 0) end)
    end

    out(LOG_PREFIX .. "Initialized Court of the White Wolf v11.13 (Fixed Requisition/Levy RoR Pool, Aid/Wolfhost Lords, Break Pact, 1-Boss Veteran Hunts, Proportional Faith Bars & Staggered .ca_vp8 Events).")

    -- Guaranteed Turn 1 Middenland Campaign Brief via native WH3 incident (plays jd_middenland_ev_cathedral.ca_vp8)
    if cm:turn_number() == 1 and not court_state.turn1_brief_shown then
        cm:callback(function()
            if court_state.turn1_brief_shown then return end
            local ok_ev = pcall(function()
                cm:trigger_incident(FACTION_KEY, "jd_boris_inc_turn1_brief", true)
            end)
            if ok_ev then
                court_state.turn1_brief_shown = true
                out(LOG_PREFIX .. "Fired Turn 1 Rule of the Fauschlag native incident (jd_boris_inc_turn1_brief).")
            end
        end, 2.2)
    end

    -- Track Middenland queued constructions so Masons of the Ulricsberg can advance any slot cleanly
    core:add_listener(
        "jd_boris_track_building_queued",
        "BuildingConstructionIssuedByPlayer",
        function(context)
            local reg = context:garrison_residence():region()
            return reg and not reg:is_null_interface() and reg:owning_faction():name() == FACTION_KEY
        end,
        function(context)
            pcall(function()
                local reg = context:garrison_residence():region()
                local rkey = reg:name()
                local bkey = context:building()
                local slist = reg:settlement():slot_list()
                if slist and not slist:is_empty() then
                    local matched = false
                    for i = 0, slist:num_items() - 1 do
                        local live_b = get_slot_construction_bkey(reg:cqi(), i)
                        if live_b == bkey then
                            record_slot_building_queued(rkey, i, bkey)
                            matched = true
                            break
                        end
                    end
                    if not matched then
                        for i = 0, slist:num_items() - 1 do
                            local s = slist:item_at(i)
                            if s and not s:is_null_interface() and (not s:has_building() or (court_state.queued_buildings[rkey] and court_state.queued_buildings[rkey][i] == nil)) then
                                record_slot_building_queued(rkey, i, bkey)
                                break
                            end
                        end
                    end
                end
            end)
        end,
        true
    )

    core:add_listener(
        "jd_boris_track_building_completed",
        "BuildingCompleted",
        function(context)
            local reg = context:building():region()
            return reg and not reg:is_null_interface() and reg:owning_faction():name() == FACTION_KEY
        end,
        function(context)
            pcall(function()
                local b = context:building()
                local reg = b:region()
                local rkey = reg:name()
                local bname = b:name()
                if court_state.queued_buildings and court_state.queued_buildings[rkey] then
                    for sidx, qname in pairs(court_state.queued_buildings[rkey]) do
                        if qname == bname then
                            clear_slot_building_queued(rkey, sidx)
                        end
                    end
                end
            end)
        end,
        true
    )

    -- Tick Diplomatic Talks cooldowns, temporary Wolf-Hosts & construction rush credits each turn
    core:add_listener(
        "jd_boris_court_turn_start",
        "FactionTurnStart",
        function(context) return context:faction():name() == FACTION_KEY end,
        function()
            for fkey, turns in pairs(court_state.diplo_cooldowns) do
                if turns > 1 then
                    court_state.diplo_cooldowns[fkey] = turns - 1
                else
                    court_state.diplo_cooldowns[fkey] = nil
                end
            end
            tick_temp_wolfhosts()
            tick_region_rush_credits()
        end,
        true
    )

    -- Ritual completed -> apply reworked Boris Middenland decree bundle + immediate action + Faith shift
    core:add_listener(
        "jd_boris_decrees_ritual_completed",
        "RitualCompletedEvent",
        function(context)
            local f = context:performing_faction()
            return f and not f:is_null_interface() and f:name() == FACTION_KEY
        end,
        function(context)
            local ritual = context:ritual()
            if ritual and not ritual:is_null_interface() then
                apply_boris_decree_effects(ritual:ritual_key(), ritual)
            end
        end,
        true
    )

    -- Panel opened -> isolate Colleges of Magic OR apply Boris Court theme immediately
    core:add_listener(
        "jd_boris_court_panel_opened",
        "PanelOpenedCampaign",
        function(context) return context.string == "dlc25_electoral_machinations" end,
        function()
            local tab_to_open = court_state.active_tab or "decrees"
            jd_boris_court.switch_tab(tab_to_open)
            cm:callback(function() jd_boris_court.switch_tab(tab_to_open) end, 0.05)
            cm:callback(function() jd_boris_court.switch_tab(tab_to_open) end, 0.20)
            schedule_boris_help_panel_rewrite()
        end,
        true
    )

    -- Rewrite native Help Pages panel strictly for Boris ("Electoral Machinations" -> "Court of the White Wolf")
    core:add_listener(
        "jd_boris_help_panel_opened",
        "PanelOpenedCampaign",
        function(context)
            return type(context.string) == "string" and string.find(string.lower(context.string), "help") ~= nil
        end,
        function()
            schedule_boris_help_panel_rewrite()
        end,
        true
    )

    core:add_listener(
        "jd_boris_help_panel_nav_clicks",
        "ComponentLClickUp",
        function(context)
            local id = context.string
            if id == "button_info" or id == "button_help_panel" or id == "button_encyclopedia" then
                return true
            end
            return find_open_help_panel_root() ~= nil
        end,
        function()
            schedule_boris_help_panel_rewrite()
        end,
        true
    )

    -- Sanitize any "Grimoires" hover tooltips on Perform / Decree cards + live tooltip overlay
    core:add_listener(
        "jd_boris_grimoire_hover_fix",
        "ComponentMouseOn",
        function(context)
            local id = context.string
            if id ~= "button_perform" and id ~= "entry" and id ~= "button_txt" then return false end
            return is_court_panel_open()
        end,
        function(context)
            local ok_u, uic = pcall(function() return UIComponent(context.component) end)
            if ok_u and uic then sanitize_grimoire_tooltip(uic) end
            sanitize_live_tooltip_overlay()
            cm:callback(function()
                if ok_u and uic then sanitize_grimoire_tooltip(uic) end
                sanitize_live_tooltip_overlay()
            end, 0.02)
        end,
        true
    )

    -- Native .ca_vp8 event movies play directly from movies/eventpics/emp/ via DB ui_image;
    -- no real_timer polling or static PNG popup hooks needed.

    -- Reset default tab back to decrees when hub closes manually
    core:add_listener(
        "jd_boris_court_panel_closed",
        "PanelClosedCampaign",
        function(context) return context.string == "dlc25_electoral_machinations" end,
        function()
            court_state.active_tab = "decrees"
        end,
        true
    )

    -- Handle all tab switches, native decree clicks, and Tab 2 Diplomatic Talks
    core:add_listener(
        "jd_boris_court_ui_clicks",
        "ComponentLClickUp",
        function()
            return is_court_panel_open()
        end,
        function(context)
            local id = context.string
            if type(id) ~= "string" then return end
            local panel = get_panel()
            if not panel then return end

            if id == "btn_jd_tab_diplomacy" then
                jd_boris_court.switch_tab("diplomacy", panel)
            elseif id == "btn_jd_tab_faith" then
                jd_boris_court.switch_tab("faith", panel)
            elseif id == "btn_jd_tab_hunts" then
                jd_boris_court.switch_tab("hunts", panel)
            elseif id == "category_button" then
                jd_boris_court.switch_tab("decrees", panel)
            elseif id == "btn_jd_diplo_prev" then
                court_state.diplo_page = math.max(1, court_state.diplo_page - 1)
                refresh_diplomacy_tab(panel)
            elseif id == "btn_jd_diplo_next" then
                court_state.diplo_page = court_state.diplo_page + 1
                refresh_diplomacy_tab(panel)
            elseif string.sub(id, 1, 18) == "btn_jd_diplo_slot_" then
                local slot = tonumber(string.sub(id, 19))
                if slot then
                    local roster = build_diplo_roster()
                    local entry = roster[(court_state.diplo_page - 1) * DIPLO_PAGE_SIZE + slot]
                    if entry then
                        court_state.selected_faction_key = entry.key
                        court_state.diplo_feedback = "Selected " .. entry.name .. " — choose an Envoy action."
                        refresh_diplomacy_tab(panel)
                    end
                end
            elseif id == "btn_jd_diplo_improve" then
                execute_diplo_action("improve")
            elseif id == "btn_jd_diplo_denounce" then
                execute_diplo_action("denounce")
            elseif id == "btn_jd_diplo_accord" then
                execute_diplo_action("accord")
            elseif court_state.active_tab == "decrees" then
                cm:callback(function()
                    local p = get_panel()
                    if p and p:Visible() and is_electoral_machinations_mode(p) and court_state.active_tab == "decrees" then
                        refresh_decrees_tab(p)
                    end
                end, 0.05)
            end
        end,
        true
    )
end)
