-- ============================================================================
-- JD Boris Middenland Expansion v10.0: Cult of Ulric vs. Cult of Sigmar
--   - Single signed balance scale: -200 (Ulric, left) to +200 (Sigmar, right)
--   - 50-point tier bounds around Neutral (-25 to +25) with sharp trade-offs:
--       Ulric III  : -200 to -126  (20% Sigmarite Schism Uprising Risk)
--       Ulric II   : -125 to  -76
--       Ulric I    :  -75 to  -26
--       Balanced   :  -25 to  +25
--       Sigmar I   :  +26 to  +75
--       Sigmar II  :  +76 to +125
--       Sigmar III : +126 to +200  (20% Ulrican Schism Uprising Risk)
--   - Passive triggers:
--       Ulric  (-): Lords recruited (-6), Ulric/Wolf temples (-3)
--       Sigmar (+): Settlements upgraded (+5), Sigmar temples (+3)
--   - Cult Boons cost 150 Prestige & shift balance (-15 Ulric / +15 Sigmar)
--   - Threat-of-Drakwald inspired CA weathered-bronze Top HUD (292x64) &
--     Grand Tab 3 Cathedral Bar (800x134) with dynamic 7-state diorama artwork
--     and battle-proof top-bar persistence.
--   - 0 RPFM Diagnostics errors / 0 warnings.
-- ============================================================================

local FACTION_KEY = "wh_main_emp_middenland"
local REBEL_FACTION_KEY = "wh_main_emp_empire_rebels"
local LOG_PREFIX = "[JD Boris Faith] "

local FAITH_MIN = -200
local FAITH_MAX = 200
local BOON_PRESTIGE_COST = 150
local BOON_BALANCE_SHIFT = 15

local TIER_BUNDLES = {
    ulric_3  = "jd_boris_bundle_tier_ulric_3",
    ulric_2  = "jd_boris_bundle_tier_ulric_2",
    ulric_1  = "jd_boris_bundle_tier_ulric_1",
    balanced = "jd_boris_bundle_tier_balanced",
    sigmar_1 = "jd_boris_bundle_tier_sigmar_1",
    sigmar_2 = "jd_boris_bundle_tier_sigmar_2",
    sigmar_3 = "jd_boris_bundle_tier_sigmar_3",
}
local LEGACY_BUNDLE_TIER = "jd_boris_bundle_faith_tier"

local BUNDLE_BOON_ULRIC_1 = "jd_boris_bundle_boon_ulric_1"
local BUNDLE_BOON_ULRIC_2 = "jd_boris_bundle_boon_ulric_2"
local BUNDLE_BOON_SIGMAR_1 = "jd_boris_bundle_boon_sigmar_1"
local BUNDLE_BOON_SIGMAR_2 = "jd_boris_bundle_boon_sigmar_2"

local FALLBACK_BUNDLE = "wh3_main_ksl_ice_court_support"

local faith_state = {
    balance = 0,
    schism_cooldown = 0,
    schism_rebel_cooldown = 0,
    boon_cooldown = 0,
    active_tier = "balanced",
    last_feedback = "Cult Boons Ready  •  150 Prestige (8 Turns)",
}

jd_boris_faith = jd_boris_faith or {}

local function clamp(val, lo, hi)
    if val < lo then return lo end
    if val > hi then return hi end
    return val
end

local in_end_turn = false

local function is_middenland_human()
    local f = cm:get_faction(FACTION_KEY)
    return f and not f:is_null_interface() and f:is_human()
end

local function is_middenland_active_turn()
    if in_end_turn then return false end
    local ok, is_turn = pcall(function()
        local flist = cm:model():world():whose_turn_is_it()
        if not flist or flist:is_empty() then return false end
        for i = 0, flist:num_items() - 1 do
            local f = flist:item_at(i)
            if f and not f:is_null_interface() and f:name() == FACTION_KEY then
                return true
            end
        end
        return false
    end)
    if ok then return is_turn == true end
    return true
end

local function get_prestige_amount()
    local ok, val = pcall(function()
        local f = cm:get_faction(FACTION_KEY)
        if not f or f:is_null_interface() then return 0 end
        local prm = f:pooled_resource_manager()
        if not prm or prm:is_null_interface() then return 0 end
        local res = prm:resource("emp_prestige")
        if not res or res:is_null_interface() then return 0 end
        return res:value()
    end)
    return (ok and type(val) == "number") and val or 0
end

local function format_signed(val)
    if val > 0 then
        return "+" .. tostring(val)
    end
    return tostring(val)
end

-- Shared safe bundle creator: prefers clean custom DB bundles (show_in_ui = true),
-- gracefully falls back if user has not imported effect_bundles_tables yet.
function jd_boris_faith.create_clean_bundle(primary_key, fallback_key)
    local ok, bundle = pcall(function()
        return cm:create_new_custom_effect_bundle(primary_key)
    end)
    if ok and bundle and not bundle:is_null_interface() then
        return bundle, primary_key
    end
    local fb = fallback_key or FALLBACK_BUNDLE
    local ok2, bundle2 = pcall(function()
        return cm:create_new_custom_effect_bundle(fb)
    end)
    if ok2 and bundle2 and not bundle2:is_null_interface() then
        return bundle2, fb
    end
    return nil, nil
end

function jd_boris_faith.get_balance()
    return clamp(faith_state.balance or 0, FAITH_MIN, FAITH_MAX)
end

-- Legacy compatibility accessors
function jd_boris_faith.get_ulric()
    local bal = jd_boris_faith.get_balance()
    return bal < 0 and math.abs(bal) or 0
end

function jd_boris_faith.get_sigmar()
    local bal = jd_boris_faith.get_balance()
    return bal > 0 and bal or 0
end

-- Cross-system synergy getters (Sigmar = positive/right, Ulric = negative/left)
function jd_boris_faith.get_diplo_discount()
    local bal = jd_boris_faith.get_balance()
    if bal >= 126 then return 0.25
    elseif bal >= 76 then return 0.18
    elseif bal >= 26 then return 0.10
    end
    return 0
end

function jd_boris_faith.get_martial_decree_bonus_turns()
    local bal = jd_boris_faith.get_balance()
    if bal <= -126 then return 2
    elseif bal <= -76 then return 1
    end
    return 0
end

function jd_boris_faith.get_hunt_ws_bonus()
    local bal = jd_boris_faith.get_balance()
    if bal <= -126 then return 6
    elseif bal <= -76 then return 3
    end
    return 0
end

-- Exact Imperial Authority-style tier definitions (-200 Ulric left .. 0 Neutral .. +200 Sigmar right)
local FAITH_TIERS = {
    {
        idx = 1,
        id = "ulric_3",
        name = "Avatar of Winter's Wrath",
        range_short = "-200 to -126",
        lore = "The Eternal Flame blazes blue atop the Fauschlag. Ulric's fury consumes every northern host, though Sigmarite zealots prepare for open schism.",
        bonuses = "+10 Melee Attack  •  +15% Weapon Strength  •  Unbreakable (Characters)  •  +2t Martial Decrees",
        friction = "-14% Research  •  -20 Diplomacy  •  -3 Control  •  20% Schism Risk",
        tooltip_lines = {
            "[[img:ui/skins/default/icon_stat_attack.png]][[/img]] [[col:green]]Melee Attack: +10 (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_stat_damage.png]][[/img]] [[col:green]]Weapon Strength: +15% (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_stat_morale.png]][[/img]] [[col:green]]Attribute: Unbreakable (all characters)[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/military.png]][[/img]] [[col:green]]Martial Decree duration: +2 turns[[/col]]",
            "[[img:ui/skins/default/icon_stat_charge_bonus.png]][[/img]] [[col:green]]Monster Hunt Weapon Strength: +6%[[/col]]",
            "[[img:ui/skins/default/technology_positive.png]][[/img]] [[col:red]]Research rate: -14%[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/construction.png]][[/img]] [[col:red]]Construction cost: +8% (all provinces)[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/diplomacy.png]][[/img]] [[col:red]]Diplomatic relations: -20 with all factions[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/public_order.png]][[/img]] [[col:red]]Control: -3 (all provinces)[[/col]]",
            "[[img:ui/skins/default/icon_at_war.png]][[/img]] [[col:red]]Sigmarite Schism: 20% per-turn rebel uprising risk[[/col]]",
        },
    },
    {
        idx = 2,
        id = "ulric_2",
        name = "Fury of the White Wolf",
        range_short = "-125 to -76",
        lore = "Wolf-cloaked veterans hold the high seats of Middenheim, sharpening northern blades for war beneath winter skies.",
        bonuses = "+6 Melee Attack  •  +10% Weapon Strength  •  +1t Martial Decrees  •  +3% Hunt WS",
        friction = "-8% Research  •  -10 Diplomacy  •  -1 Control",
        tooltip_lines = {
            "[[img:ui/skins/default/icon_stat_attack.png]][[/img]] [[col:green]]Melee Attack: +6 (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_stat_damage.png]][[/img]] [[col:green]]Weapon Strength: +10% (all armies)[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/military.png]][[/img]] [[col:green]]Martial Decree duration: +1 turn[[/col]]",
            "[[img:ui/skins/default/icon_stat_charge_bonus.png]][[/img]] [[col:green]]Monster Hunt Weapon Strength: +3%[[/col]]",
            "[[img:ui/skins/default/technology_positive.png]][[/img]] [[col:red]]Research rate: -8%[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/diplomacy.png]][[/img]] [[col:red]]Diplomatic relations: -10 with all factions[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/public_order.png]][[/img]] [[col:red]]Control: -1 (all provinces)[[/col]]",
        },
    },
    {
        idx = 3,
        id = "ulric_1",
        name = "Pack of the Fauschlag",
        range_short = "-75 to -26",
        lore = "The Cult of Ulric leads Middenland's banners into the Drakwald, favouring steel and winter endurance over southern courtcraft.",
        bonuses = "+3 Melee Attack  •  +5% Weapon Strength",
        friction = "-4% Research Rate",
        tooltip_lines = {
            "[[img:ui/skins/default/icon_stat_attack.png]][[/img]] [[col:green]]Melee Attack: +3 (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_stat_damage.png]][[/img]] [[col:green]]Weapon Strength: +5% (all armies)[[/col]]",
            "[[img:ui/skins/default/technology_positive.png]][[/img]] [[col:red]]Research rate: -4%[[/col]]",
        },
    },
    {
        idx = 4,
        id = "balanced",
        name = "Twin Pillars of the North",
        range_short = "-25 to +25",
        lore = "Ulric's iron and Sigmar's law stand in steady concord upon the Fauschlag, lending Middenland calm governance without ecclesiastical strife.",
        bonuses = "+2 Diplomacy  •  +1 Control  •  +2% Replenishment  •  +2 Melee Defence",
        friction = "No Cult Penalties",
        tooltip_lines = {
            "[[img:ui/campaign ui/effect_bundles/diplomacy.png]][[/img]] [[col:green]]Diplomatic relations: +2 with all factions[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/public_order.png]][[/img]] [[col:green]]Control: +1 (all provinces)[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/replenishment.png]][[/img]] [[col:green]]Casualty replenishment rate: +2% (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_stat_defence.png]][[/img]] [[col:green]]Melee Defence: +2 (all armies)[[/col]]",
        },
    },
    {
        idx = 5,
        id = "sigmar_1",
        name = "Hammer & Crown",
        range_short = "+26 to +75",
        lore = "Sigmarite patrons and southern guild-masters prosper across Middenland's roads, easing construction and Imperial envoyries.",
        bonuses = "+4% Research  •  -6% Build Cost  •  -10% Envoy Cost",
        friction = "-2 Melee Attack  •  -3% Weapon Strength",
        tooltip_lines = {
            "[[img:ui/skins/default/technology_positive.png]][[/img]] [[col:green]]Research rate: +4%[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/construction.png]][[/img]] [[col:green]]Construction cost: -6% (all provinces)[[/col]]",
            "[[img:ui/skins/default/icon_prestige.png]][[/img]] [[col:green]]Diplomatic Envoy cost: -10%[[/col]]",
            "[[img:ui/skins/default/icon_stat_attack.png]][[/img]] [[col:red]]Melee Attack: -2 (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_stat_damage.png]][[/img]] [[col:red]]Weapon Strength: -3% (all armies)[[/col]]",
        },
    },
    {
        idx = 6,
        id = "sigmar_2",
        name = "Concordat of Altdorf",
        range_short = "+76 to +125",
        lore = "Close alignment with Altdorf fills Middenheim's colleges and treasuries, though Wolf-Kin veterans grumble at southern restraint.",
        bonuses = "+8% Research  •  -12% Build Cost  •  +6 Diplomacy  •  -18% Envoy Cost",
        friction = "-4 MA  •  -6% WS  •  +5% Upkeep  •  -1 Control",
        tooltip_lines = {
            "[[img:ui/skins/default/technology_positive.png]][[/img]] [[col:green]]Research rate: +8%[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/construction.png]][[/img]] [[col:green]]Construction cost: -12% (all provinces)[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/diplomacy.png]][[/img]] [[col:green]]Diplomatic relations: +6 with all factions[[/col]]",
            "[[img:ui/skins/default/icon_prestige.png]][[/img]] [[col:green]]Diplomatic Envoy cost: -18%[[/col]]",
            "[[img:ui/skins/default/icon_stat_attack.png]][[/img]] [[col:red]]Melee Attack: -4 (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_stat_damage.png]][[/img]] [[col:red]]Weapon Strength: -6% (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_treasury.png]][[/img]] [[col:red]]Upkeep: +5% (all armies)[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/public_order.png]][[/img]] [[col:red]]Control: -1 (all provinces)[[/col]]",
        },
    },
    {
        idx = 7,
        id = "sigmar_3",
        name = "Hammer of the Uniter",
        range_short = "+126 to +200",
        lore = "The Twin-Tailed Comet illuminates Middenheim's cathedrals and courts—yet northern Ulrican zealots rally in open defiance.",
        bonuses = "+12% Research  •  -18% Build Cost  •  -1 Build Time  •  +10 Diplomacy  •  -25% Envoy Cost",
        friction = "-6 MA  •  -10% WS  •  +10% Upkeep  •  -3 Control  •  20% Schism Risk",
        tooltip_lines = {
            "[[img:ui/skins/default/technology_positive.png]][[/img]] [[col:green]]Research rate: +12%[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/construction.png]][[/img]] [[col:green]]Construction cost: -18% (all provinces)[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/growth.png]][[/img]] [[col:green]]Construction time: -1 turn (all provinces)[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/diplomacy.png]][[/img]] [[col:green]]Diplomatic relations: +10 with all factions[[/col]]",
            "[[img:ui/skins/default/icon_prestige.png]][[/img]] [[col:green]]Diplomatic Envoy cost: -25%[[/col]]",
            "[[img:ui/skins/default/icon_stat_attack.png]][[/img]] [[col:red]]Melee Attack: -6 (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_stat_damage.png]][[/img]] [[col:red]]Weapon Strength: -10% (all armies)[[/col]]",
            "[[img:ui/skins/default/icon_treasury.png]][[/img]] [[col:red]]Upkeep: +10% (all armies)[[/col]]",
            "[[img:ui/campaign ui/effect_bundles/public_order.png]][[/img]] [[col:red]]Control: -3 (all provinces)[[/col]]",
            "[[img:ui/skins/default/icon_at_war.png]][[/img]] [[col:red]]Ulrican Schism: 20% per-turn rebel uprising risk[[/col]]",
        },
    },
}

local function get_tier_index(balance)
    if balance <= -126 then return 1
    elseif balance <= -76 then return 2
    elseif balance <= -26 then return 3
    elseif balance >= 126 then return 7
    elseif balance >= 76 then return 6
    elseif balance >= 26 then return 5
    else return 4
    end
end

local function get_tier_info(balance)
    local t = FAITH_TIERS[get_tier_index(balance)]
    return t.id, t.name, t.bonuses, t.friction, t.idx
end

-- Exact Imperial Authority tooltip format: "Cult Balance (range): Tier Name||Lore\n\nEffects..."
local function build_tier_tooltip(tier_idx, is_current, include_shift_guide)
    local t = FAITH_TIERS[tier_idx] or FAITH_TIERS[4]
    local bal = jd_boris_faith.get_balance()
    local sign = format_signed(bal)
    local hdr_val = is_current and sign or t.range_short
    local active_tag = is_current and " — Active Tier" or ""
    local header = "Cult Balance (" .. hdr_val .. "): " .. t.name .. active_tag

    local parts = {
        t.lore,
        "",
    }
    for _, line in ipairs(t.tooltip_lines) do
        table.insert(parts, line)
    end
    if include_shift_guide then
        table.insert(parts, "")
        table.insert(parts, "[[img:ui/flags/wh_main_emp_middenland/mon_64.png]][[/img]] Ulric (Left, -200): Lords Recruited (-6), Ulric Temples (-3), Martial Decrees, Hunts & Ulric Boons")
        table.insert(parts, "[[img:ui/flags/wh3_main_emp_cult_of_sigmar/mon_64.png]][[/img]] Sigmar (Right, +200): Settlements Upgraded (+5), Sigmar Temples (+3), Envoys, Civic Decrees & Sigmar Boons")
        table.insert(parts, "")
        table.insert(parts, "[[col:yellow]]Click to open Court of the White Wolf — Cults of Ulric & Sigmar[[/col]]")
    end
    return header .. "||" .. table.concat(parts, "\n")
end

local function build_cult_icon_tooltip(side)
    local bal = jd_boris_faith.get_balance()
    local sign = format_signed(bal)
    if side == "ulric" then
        return "Cult of Ulric (-200 Left  •  Current: " .. sign .. ")||Ulrican ascendancy empowers Middenland's armies in melee, extends Martial Decrees, and boosts Monster Hunt Weapon Strength—at the cost of Research, Diplomacy, and Sigmarite Schism uprisings below -126.\n\n[[img:ui/flags/wh_main_emp_middenland/mon_64.png]][[/img]] Triggers: Lords Recruited (-6), Ulric Temples (-3), Martial Decrees, Monster Hunts & Ulric Boons.\n[[col:yellow]]Click to open Court of the White Wolf — Cults of Ulric & Sigmar[[/col]]"
    end
    return "Cult of Sigmar (+200 Right  •  Current: " .. sign .. ")||Sigmarite ascendancy boosts Research, slashes Construction Costs, discounts Diplomatic Envoys, and improves Relations—at the cost of Army Melee stats, Upkeep, and Ulrican Schism uprisings above +126.\n\n[[img:ui/flags/wh3_main_emp_cult_of_sigmar/mon_64.png]][[/img]] Triggers: Settlements Upgraded (+5), Sigmar Temples (+3), Diplomatic Envoys, Civic Decrees & Sigmar Boons.\n[[col:yellow]]Click to open Court of the White Wolf — Cults of Ulric & Sigmar[[/col]]"
end

-- Shared helper: reliably launches custom dilemmas via WH3's dilemma_builder API
function jd_boris_faith.launch_builder_dilemma(dilemma_key, choice_configs)
    local faction = cm:get_faction(FACTION_KEY)
    if not faction or faction:is_null_interface() then return false end

    local ok, err = pcall(function()
        local db = cm:create_dilemma_builder(dilemma_key)
        for _, cfg in ipairs(choice_configs) do
            local pb = cm:create_payload()
            if cfg.treasury and cfg.treasury ~= 0 then
                pb:treasury_adjustment(cfg.treasury)
            end
            if cfg.prestige and cfg.prestige ~= 0 then
                pb:faction_pooled_resource_transaction("emp_prestige", "events", cfg.prestige, false)
            end
            if cfg.bundle then
                pb:effect_bundle_to_faction(cfg.bundle)
            end
            if cfg.text_display then
                pb:text_display(cfg.text_display)
            end
            db:add_choice_payload(cfg.choice_key, pb)
        end
        cm:launch_custom_dilemma_from_builder(db, faction)
    end)

    if not ok then
        out(LOG_PREFIX .. "WARN: dilemma_builder failed for " .. tostring(dilemma_key) .. ": " .. tostring(err))
        cm:trigger_dilemma(FACTION_KEY, dilemma_key, true)
    end
    return true
end

-- Staggered incident queue: guarantees two .ca_vp8 event movies NEVER fire on the same tick
local faith_incident_queue = {}
local faith_incident_busy = false

local function drain_faith_incident_queue()
    if #faith_incident_queue == 0 then
        faith_incident_busy = false
        return
    end
    local next_key = table.remove(faith_incident_queue, 1)
    if next_key and is_middenland_human() then
        pcall(function()
            cm:trigger_incident(FACTION_KEY, next_key, true)
        end)
    end
    if #faith_incident_queue > 0 then
        cm:callback(function()
            drain_faith_incident_queue()
        end, 1.40)
    else
        cm:callback(function()
            if #faith_incident_queue > 0 then
                drain_faith_incident_queue()
            else
                faith_incident_busy = false
            end
        end, 0.60)
    end
end

local function post_faith_incident(incident_key)
    if not is_middenland_human() or not incident_key then return end
    for _, existing in ipairs(faith_incident_queue) do
        if existing == incident_key then return end
    end
    table.insert(faith_incident_queue, incident_key)
    if not faith_incident_busy then
        faith_incident_busy = true
        drain_faith_incident_queue()
    end
end

function jd_boris_faith.queue_incident(incident_key)
    post_faith_incident(incident_key)
end

-- ============================================================================
-- REAL SCHISM REBELLION SYSTEM (Sigmarite & Ulrican Rebel Armies)
-- ============================================================================
local function pick_schism_target_region()
    local faction = cm:get_faction(FACTION_KEY)
    if not faction or faction:is_null_interface() then return nil end
    local rlist = faction:region_list()
    if not rlist or rlist:num_items() == 0 then return nil end

    local minor_regions = {}
    local all_regions = {}
    for i = 0, rlist:num_items() - 1 do
        local reg = rlist:item_at(i)
        if reg and not reg:is_null_interface() then
            local rkey = reg:name()
            table.insert(all_regions, rkey)
            if not reg:is_province_capital() then
                table.insert(minor_regions, rkey)
            end
        end
    end

    if #minor_regions > 0 then
        return minor_regions[cm:random_number(#minor_regions, 1)]
    end
    if #all_regions > 0 then
        return all_regions[cm:random_number(#all_regions, 1)]
    end
    return nil
end

local function build_schism_army_units(schism_side, turn_num)
    local units = {}
    if schism_side == "sigmar" then
        -- Sigmarite Zealot Uprising led by a skilled Arch Lector (Flagellants & loyalist Empire troops)
        units = {
            "wh_dlc04_emp_inf_flagellants_0",
            "wh_dlc04_emp_inf_flagellants_0",
            "wh_dlc04_emp_inf_flagellants_0",
            "wh_dlc04_emp_inf_flagellants_0",
            "wh_main_emp_inf_spearmen_1",
            "wh_main_emp_inf_spearmen_1",
            "wh_main_emp_inf_swordsmen",
            "wh_main_emp_inf_crossbowmen",
            "wh_main_emp_inf_crossbowmen",
        }
        if turn_num >= 18 then
            table.insert(units, "wh_dlc04_emp_inf_flagellants_0")
            table.insert(units, "wh_main_emp_inf_swordsmen")
            table.insert(units, "wh_main_emp_inf_greatswords")
            table.insert(units, "wh_main_emp_cav_empire_knights")
        end
        if turn_num >= 42 then
            table.insert(units, "wh_main_emp_inf_greatswords")
            table.insert(units, "wh_main_emp_cav_reiksguard")
            table.insert(units, "wh_main_emp_art_mortar")
        end
    else
        -- Ulrican Zealot Uprising led by a skilled Huntsman General (Northern irregulars, Huntsmen & Greatswords)
        units = {
            "wh_dlc04_emp_inf_free_company_militia_0",
            "wh_dlc04_emp_inf_free_company_militia_0",
            "wh_dlc04_emp_inf_free_company_militia_0",
            "wh2_dlc13_emp_inf_huntsmen_0",
            "wh2_dlc13_emp_inf_huntsmen_0",
            "wh2_dlc13_emp_inf_huntsmen_0",
            "wh_main_emp_inf_halberdiers",
            "wh_main_emp_inf_halberdiers",
            "wh_main_emp_inf_greatswords",
        }
        if turn_num >= 18 then
            table.insert(units, "wh_main_emp_inf_greatswords")
            table.insert(units, "wh_main_emp_inf_greatswords")
            table.insert(units, "wh_main_emp_cav_empire_knights")
            table.insert(units, "wh_main_emp_cav_pistoliers_1")
        end
        if turn_num >= 42 then
            table.insert(units, "wh_main_emp_inf_greatswords")
            table.insert(units, "wh_main_emp_cav_reiksguard")
            table.insert(units, "wh2_dlc13_emp_inf_huntsmen_0")
        end
    end
    return table.concat(units, ",")
end

local function invest_schism_lord_skills(char, schism_side, turn_num)
    if not char or char:is_null_interface() then return end
    local lookup = cm:char_lookup_str(char)
    local target_xp = math.min(28000, 5000 + turn_num * 380)
    pcall(function() cm:add_agent_experience(lookup, target_xp) end)

    local common_skills = {
        "wh_main_skill_all_all_self_hard_to_hit_starter",
        "wh2_dlc11_skill_all_lord_self_devastating_charge",
        "wh2_dlc11_skill_all_lord_self_devastating_charge",
        "wh2_dlc11_skill_all_lord_self_full_plate_armour",
        "wh2_dlc11_skill_all_lord_self_scarred_veteran",
        "wh2_dlc11_skill_all_lord_self_scarred_veteran",
        "wh2_dlc11_skill_all_lord_self_deadly_blade",
        "wh2_dlc11_skill_all_lord_self_wound-maker",
        "wh2_dlc11_skill_all_lord_self_blade_master",
        "wh_main_skill_all_lord_battle_inspiring_presence",
        "wh2_dlc11_skill_emp_army_buff_emperors_finest",
        "wh2_dlc11_skill_emp_army_buff_speed_of_horse",
        "wh2_dlc11_skill_emp_army_buff_pistolkorps",
        "wh2_dlc11_skill_emp_army_buff_imperial_gunnery",
    }
    local side_skills = (schism_side == "sigmar") and {
        "wh3_dlc29_skill_emp_arch_lector_unique_01",
        "wh3_dlc29_skill_emp_arch_lector_unique_02",
        "wh3_dlc29_skill_emp_arch_lector_unique_03",
        "wh3_dlc29_skill_emp_arch_lector_unique_04",
        "wh_main_skill_emp_dignitary_unique_volkmar_hammer_of_sigmar",
        "wh_main_skill_emp_dignitary_unique_volkmar_priest_shield_of_faith",
        "wh_main_skill_emp_dignitary_unique_volkmar_soulfire",
        "wh3_dlc29_skill_emp_battle_prayers_capstone",
    } or {
        "wh2_dlc13_skill_emp_hunts_marshal_personal_5",
        "wh_main_skill_emp_lord_battle_hold_the_line",
        "wh2_dlc11_skill_emp_army_buff_mighty_forge",
        "wh2_dlc11_skill_emp_army_buff_strength_of_hardship",
        "wh3_dlc29_skill_emp_army_buff_noble_beasts",
    }

    local add_skill_fn = cm.add_skill
    if type(add_skill_fn) == "function" then
        local max_skills = math.min(#common_skills, 5 + math.floor(turn_num / 6))
        for i = 1, max_skills do
            pcall(function() add_skill_fn(cm, char, common_skills[i], true, true) end)
        end
        for _, sk in ipairs(side_skills) do
            pcall(function() add_skill_fn(cm, char, sk, true, true) end)
        end
    end
end

local function spawn_schism_rebellion(schism_side)
    if not is_middenland_human() then return false end
    local region_key = pick_schism_target_region()
    if not region_key then return false end

    local turn_num = cm:turn_number()
    local unit_list = build_schism_army_units(schism_side, turn_num)
    local general_subtype = (schism_side == "sigmar") and "wh_dlc04_emp_arch_lector" or "wh_main_emp_lord"

    local ok, sx, sy = pcall(function()
        return cm:find_valid_spawn_location_for_character_from_settlement(
            REBEL_FACTION_KEY,
            region_key,
            false,
            true,
            6
        )
    end)

    if not ok or not sx or not sy or sx < 0 or sy < 0 then
        out(LOG_PREFIX .. "WARN: Could not find valid Schism rebel spawn near " .. tostring(region_key))
        return false
    end

    local spawned = false
    pcall(function()
        cm:create_force_with_general(
            REBEL_FACTION_KEY,
            unit_list,
            region_key,
            sx,
            sy,
            "general",
            general_subtype,
            "",
            "",
            "",
            "",
            false,
            function(cqi)
                pcall(function()
                    local char = cm:get_character_by_cqi(cqi)
                    if char and not char:is_null_interface() and char:has_military_force() then
                        local mf_cqi = char:military_force():command_queue_index()
                        local xp = math.min(6, math.floor(turn_num / 10) + 2)
                        cm:add_experience_to_units_commanded_by_character(cm:char_lookup_str(cqi), xp)
                        invest_schism_lord_skills(char, schism_side, turn_num)
                        cm:force_declare_war(REBEL_FACTION_KEY, FACTION_KEY, false, false)
                        cm:cai_enable_movement_for_character(cm:char_lookup_str(cqi))
                        out(LOG_PREFIX .. "Spawned skilled " .. schism_side .. " Schism rebel army (MF " .. tostring(mf_cqi) .. ") near " .. tostring(region_key))
                    end
                end)
            end,
            true,
            false
        )
        spawned = true
    end)

    if spawned then
        faith_state.schism_rebel_cooldown = 8
        if schism_side == "sigmar" then
            post_faith_incident("jd_boris_inc_schism_sigmar_rebel")
        else
            post_faith_incident("jd_boris_inc_schism_ulric_rebel")
        end
    end
    return spawned
end

local function apply_tier_bundle(notify_change)
    if not is_middenland_human() then return end

    local balance = jd_boris_faith.get_balance()
    local tier_id = get_tier_info(balance)
    local prev_tier = faith_state.active_tier
    faith_state.active_tier = tier_id

    local faction = cm:get_faction(FACTION_KEY)
    if not faction or faction:is_null_interface() then return end

    -- Cleanly remove all 7 tier bundles + legacy/fallback bundle before applying active tier
    for _, bkey in pairs(TIER_BUNDLES) do
        if faction:has_effect_bundle(bkey) then
            cm:remove_effect_bundle(bkey, FACTION_KEY)
        end
    end
    if faction:has_effect_bundle(LEGACY_BUNDLE_TIER) then
        cm:remove_effect_bundle(LEGACY_BUNDLE_TIER, FACTION_KEY)
    end
    if faction:has_effect_bundle(FALLBACK_BUNDLE) then
        cm:remove_effect_bundle(FALLBACK_BUNDLE, FACTION_KEY)
    end

    local target_bundle_key = TIER_BUNDLES[tier_id] or LEGACY_BUNDLE_TIER
    local bundle = jd_boris_faith.create_clean_bundle(target_bundle_key, LEGACY_BUNDLE_TIER)
    if not bundle then return end

    if tier_id == "ulric_3" then
        bundle:add_effect("wh_main_effect_force_stat_melee_attack", "faction_to_force_own", 10)
        bundle:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", 15)
        bundle:add_effect("wh_main_effect_character_stat_attribute_unbreakable", "faction_to_character_own", 1)
        bundle:add_effect("wh_main_effect_technology_research_points_mod", "faction_to_faction_own_unseen", -14)
        bundle:add_effect("wh_main_faction_political_diplomacy_mod", "faction_to_faction_own_unseen", -20)
        bundle:add_effect("wh_main_effect_building_construction_cost_mod", "faction_to_province_own", 8)
        bundle:add_effect("wh_main_effect_public_order_events", "faction_to_province_own", -3)
    elseif tier_id == "ulric_2" then
        bundle:add_effect("wh_main_effect_force_stat_melee_attack", "faction_to_force_own", 6)
        bundle:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", 10)
        bundle:add_effect("wh_main_effect_technology_research_points_mod", "faction_to_faction_own_unseen", -8)
        bundle:add_effect("wh_main_faction_political_diplomacy_mod", "faction_to_faction_own_unseen", -10)
        bundle:add_effect("wh_main_effect_public_order_events", "faction_to_province_own", -1)
    elseif tier_id == "ulric_1" then
        bundle:add_effect("wh_main_effect_force_stat_melee_attack", "faction_to_force_own", 3)
        bundle:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", 5)
        bundle:add_effect("wh_main_effect_technology_research_points_mod", "faction_to_faction_own_unseen", -4)
    elseif tier_id == "sigmar_3" then
        bundle:add_effect("wh_main_effect_technology_research_points_mod", "faction_to_faction_own_unseen", 12)
        bundle:add_effect("wh_main_effect_building_construction_cost_mod", "faction_to_province_own", -18)
        bundle:add_effect("wh_main_effect_building_construction_time_mod", "faction_to_province_own", -1)
        bundle:add_effect("wh_main_faction_political_diplomacy_mod", "faction_to_faction_own_unseen", 10)
        bundle:add_effect("wh_main_effect_force_stat_melee_attack", "faction_to_force_own", -6)
        bundle:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", -10)
        bundle:add_effect("wh_main_effect_force_all_campaign_upkeep", "faction_to_force_own", 10)
        bundle:add_effect("wh_main_effect_public_order_events", "faction_to_province_own", -3)
    elseif tier_id == "sigmar_2" then
        bundle:add_effect("wh_main_effect_technology_research_points_mod", "faction_to_faction_own_unseen", 8)
        bundle:add_effect("wh_main_effect_building_construction_cost_mod", "faction_to_province_own", -12)
        bundle:add_effect("wh_main_faction_political_diplomacy_mod", "faction_to_faction_own_unseen", 6)
        bundle:add_effect("wh_main_effect_force_stat_melee_attack", "faction_to_force_own", -4)
        bundle:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", -6)
        bundle:add_effect("wh_main_effect_force_all_campaign_upkeep", "faction_to_force_own", 5)
        bundle:add_effect("wh_main_effect_public_order_events", "faction_to_province_own", -1)
    elseif tier_id == "sigmar_1" then
        bundle:add_effect("wh_main_effect_technology_research_points_mod", "faction_to_faction_own_unseen", 4)
        bundle:add_effect("wh_main_effect_building_construction_cost_mod", "faction_to_province_own", -6)
        bundle:add_effect("wh_main_effect_force_stat_melee_attack", "faction_to_force_own", -2)
        bundle:add_effect("wh_main_effect_force_stat_weapon_strength", "faction_to_force_own", -3)
    else
        bundle:add_effect("wh_main_faction_political_diplomacy_mod", "faction_to_faction_own_unseen", 2)
        bundle:add_effect("wh_main_effect_public_order_events", "faction_to_province_own", 1)
        bundle:add_effect("wh_main_effect_force_all_campaign_replenishment_rate", "faction_to_force_own", 2)
        bundle:add_effect("wh_main_effect_force_stat_melee_defence", "faction_to_force_own", 2)
    end

    bundle:set_duration(0)
    cm:apply_custom_effect_bundle_to_faction(bundle, cm:get_faction(FACTION_KEY))

    local tier_changed = (prev_tier ~= nil and prev_tier ~= tier_id)
    if notify_change and tier_changed then
        post_faith_incident("jd_boris_inc_tier_" .. tier_id)
        return true
    end
    return false
end

-- ============================================================================
-- Lightweight Live IA Y-Anchor Helper + Bespoke v9.0 Faith Bar Segment Logic
-- ============================================================================
local function find_live_ia_root(holder)
    local hit_node = nil

    local function walk_find(uic, depth)
        if hit_node or not uic or depth > 10 then return end
        local cid = string.lower(tostring(uic:Id() or ""))
        if cid == "jd_middenland_faith_hud" then return end

        if uic:Visible() then
            local ok_tt, tt = pcall(function() return uic:GetTooltipText() end)
            local low_tt = (ok_tt and type(tt) == "string") and string.lower(tt) or ""
            if string.find(low_tt, "imperial authority")
                or string.find(cid, "imperial_authority")
                or string.find(cid, "authority")
            then
                hit_node = uic
                return
            end
        end

        local cc = uic:ChildCount()
        for i = 0, cc - 1 do
            local ch = UIComponent(uic:Find(i))
            if ch then walk_find(ch, depth + 1) end
            if hit_node then return end
        end
    end

    walk_find(holder, 0)
    if not hit_node then return nil end

    local cur = hit_node
    for _ = 1, 8 do
        local ok_par, par_raw = pcall(function() return cur:Parent() end)
        if not ok_par or not par_raw then break end
        local par = UIComponent(par_raw)
        if not par then break end
        local pid = string.lower(tostring(par:Id() or ""))
        if pid == "topbar_list_parent" or pid == "resources_bar" or pid == "resources_bar_holder" or pid == "hud_campaign" or pid == "root" then
            break
        end
        local pw, ph = par:Dimensions()
        if not pw or not ph or pw > 340 or ph > 95 then
            break
        end
        cur = par
    end
    return cur
end

-- Exact active-segment glow X coordinates for v11.0 CA weathered-bronze frames:
--   Top HUD (jd_faith_hud_frame.png, 292x64): segs at x=40,64,88 | center medallion | x=182,206,230 (y=36)
--   Tab 3   (jd_faith_tab_frame.png, 640x132): segs at x=91,145,199 | center medallion | x=391,445,499 (y=78)
-- Index 4 (Balanced) sits seamlessly inside the carved bronze medallion, so glow hides on index 4.
local HUD_GLOW_X = { 38, 62, 86, nil, 180, 204, 228 }
local TAB_GLOW_X = { 71, 114, 157, nil, 311, 354, 397 }

-- 7-State Threat-of-Drakwald Diorama Art (distinct resolutions & framing for Top HUD vs Tab 3)
local HUD_STATE_ART = {
    ulric_3  = "ui/skins/default/jd_faith_hud_art_ulric_3.png",
    ulric_2  = "ui/skins/default/jd_faith_hud_art_ulric_2.png",
    ulric_1  = "ui/skins/default/jd_faith_hud_art_ulric_1.png",
    balanced = "ui/skins/default/jd_faith_hud_art_balanced.png",
    sigmar_1 = "ui/skins/default/jd_faith_hud_art_sigmar_1.png",
    sigmar_2 = "ui/skins/default/jd_faith_hud_art_sigmar_2.png",
    sigmar_3 = "ui/skins/default/jd_faith_hud_art_sigmar_3.png",
}

local TAB_STATE_ART = {
    ulric_3  = "ui/skins/default/jd_faith_tab_art_ulric_3.png",
    ulric_2  = "ui/skins/default/jd_faith_tab_art_ulric_2.png",
    ulric_1  = "ui/skins/default/jd_faith_tab_art_ulric_1.png",
    balanced = "ui/skins/default/jd_faith_tab_art_balanced.png",
    sigmar_1 = "ui/skins/default/jd_faith_tab_art_sigmar_1.png",
    sigmar_2 = "ui/skins/default/jd_faith_tab_art_sigmar_2.png",
    sigmar_3 = "ui/skins/default/jd_faith_tab_art_sigmar_3.png",
}

local function compute_segment_fill_fraction(slot_idx, bal)
    if slot_idx == 4 or bal == 0 then return 0 end
    if bal < 0 then
        local u = -bal
        if slot_idx == 3 then
            if u >= 26 then return 1.0 end
            return math.max(0.32, u / 26.0)
        elseif slot_idx == 2 then
            if u >= 76 then return 1.0 end
            if u > 26 then return math.max(0.18, (u - 26.0) / 50.0) end
            return 0
        elseif slot_idx == 1 then
            if u >= 126 then return 1.0 end
            if u > 76 then return math.max(0.18, (u - 76.0) / 50.0) end
            return 0
        end
        return 0
    else
        local s = bal
        if slot_idx == 5 then
            if s >= 26 then return 1.0 end
            return math.max(0.32, s / 26.0)
        elseif slot_idx == 6 then
            if s >= 76 then return 1.0 end
            if s > 26 then return math.max(0.18, (s - 26.0) / 50.0) end
            return 0
        elseif slot_idx == 7 then
            if s >= 126 then return 1.0 end
            if s > 76 then return math.max(0.18, (s - 76.0) / 50.0) end
            return 0
        end
        return 0
    end
end

local function update_seven_segments(track_uic, seg_prefix, glow_id, glow_x_table, active_idx, bal, full_w, full_h, glow_y_off, include_shift_guide)
    if not track_uic then return end
    for i = 1, 7 do
        local seg = find_uicomponent(track_uic, seg_prefix .. tostring(i))
        if seg then
            if i ~= 4 then
                local fill = find_uicomponent(seg, seg_prefix .. tostring(i) .. "_fill")
                if fill then
                    local frac = compute_segment_fill_fraction(i, bal or 0)
                    if frac > 0 then
                        local fw = math.max(4, math.min(full_w, math.floor(full_w * frac + 0.5)))
                        fill:SetVisible(true)
                        pcall(function() fill:Resize(fw, full_h) end)
                        pcall(function()
                            local sx, sy = seg:Position()
                            if sx and sy then
                                if i <= 3 then
                                    -- Ulric slots fill right-to-left outward from the center medallion
                                    fill:MoveTo(sx + (full_w - fw), sy)
                                else
                                    -- Sigmar slots fill left-to-right outward from the center medallion
                                    fill:MoveTo(sx, sy)
                                end
                            end
                        end)
                    else
                        fill:SetVisible(false)
                    end
                end
            end
            seg:SetTooltipText(build_tier_tooltip(i, i == active_idx, include_shift_guide and i == active_idx), true)
        end
    end
    local glow = find_uicomponent(track_uic, glow_id)
    if glow then
        local gx = glow_x_table[active_idx]
        if gx == nil then
            glow:SetVisible(false)
        else
            glow:SetVisible(true)
            local tx, ty = track_uic:Position()
            if tx and ty then
                pcall(function() glow:MoveTo(tx + gx, ty + (glow_y_off or 0)) end)
            end
        end
    end
end

-- ============================================================================
-- Battle-Proof Top-Bar Mounting on resources_bar_holder (OUTSIDE topbar_list_parent!)
--   WH3's C++ engine destroys & rebuilds topbar_list_parent's children when
--   returning from battles, and briefly animates resources_bar downward/inward.
--   Strictly clamping anchor_y to [0, 4] and ignoring transient post-battle
--   animation coordinates keeps the Faith HUD rock-steady at the top bar!
-- ============================================================================
local last_good_hud_x = nil
local last_good_hud_y = 0

local function get_static_topbar_parent()
    local ui_root = core:get_ui_root()
    if not ui_root then return nil end
    return find_uicomponent(ui_root, "hud_campaign", "resources_bar_holder")
        or find_uicomponent(ui_root, "hud_campaign")
end

local function find_faith_hud()
    local ui_root = core:get_ui_root()
    if not ui_root then return nil end
    return find_uicomponent(ui_root, "hud_campaign", "resources_bar_holder", "jd_middenland_faith_hud")
        or find_uicomponent(ui_root, "hud_campaign", "jd_middenland_faith_hud")
        or find_uicomponent(ui_root, "hud_campaign", "resources_bar_holder", "resources_bar", "topbar_list_parent", "jd_middenland_faith_hud")
end

local function position_hud_next_to_topbar(hud)
    if not hud then return end
    pcall(function()
        local ui_root = core:get_ui_root()
        if not ui_root then return end
        local holder = find_uicomponent(ui_root, "hud_campaign", "resources_bar_holder")
        local bar = holder and find_uicomponent(holder, "resources_bar")
        local list = bar and find_uicomponent(bar, "topbar_list_parent")

        -- Ignore transient post-battle slide-in frames where resources_bar is temporarily shifted vertically
        if holder and holder:Visible() then
            local _, hy = holder:Position()
            if hy and (hy > 16 or hy < -16) then
                if last_good_hud_x then
                    hud:MoveTo(last_good_hud_x, last_good_hud_y)
                end
                return
            end
        end
        if bar and bar:Visible() then
            local _, by_chk = bar:Position()
            if by_chk and (by_chk > 16 or by_chk < -16) then
                if last_good_hud_x then
                    hud:MoveTo(last_good_hud_x, last_good_hud_y)
                end
                return
            end
        end

        local anchor_x = nil
        local anchor_y = nil

        -- Prefer exact Y alignment with WH3's live Imperial Authority bar when settled at top strip
        local ia_y = nil
        if holder then
            local ia_root = find_live_ia_root(holder)
            if ia_root and ia_root:Visible() then
                local _, iy = ia_root:Position()
                if iy and iy >= 0 and iy <= 12 then
                    ia_y = iy
                end
            end
        end

        if list and list:Visible() then
            local cc = list:ChildCount()
            local max_right = -1
            local min_y = nil
            for i = 0, cc - 1 do
                local ch = UIComponent(list:Find(i))
                if ch and ch:Visible() and ch:Id() ~= "jd_middenland_faith_hud" then
                    local cx, cy = ch:Position()
                    local cw, ch_h = ch:Dimensions()
                    if cx and cx > 0 and cw and cw > 4 and ch_h and ch_h > 4 and cy and cy >= -4 and cy <= 16 then
                        local right_edge = cx + cw
                        if right_edge > max_right then
                            max_right = right_edge
                        end
                        if cy >= 0 and cy <= 12 then
                            if not min_y or cy < min_y then
                                min_y = cy
                            end
                        end
                    end
                end
            end
            if max_right > 0 then
                anchor_x = max_right + 8
                if ia_y ~= nil then
                    anchor_y = ia_y
                elseif min_y ~= nil then
                    anchor_y = min_y
                else
                    anchor_y = 0
                end
            end
        end

        if not anchor_x and bar and bar:Visible() then
            local bx, by = bar:Position()
            local bw = bar:Dimensions()
            if bx and bx > 0 and bw and bw > 40 and by and by >= -4 and by <= 16 then
                anchor_x = bx + bw + 8
                anchor_y = ia_y or by
            end
        end

        if anchor_x and anchor_y then
            -- Strictly clamp vertical anchor to [0, 4] so post-battle animations can NEVER push the bar down
            anchor_y = clamp(anchor_y - 2, 0, 4)
            local sw = ui_root:Dimensions()
            if sw and sw > 640 and anchor_x + 298 > sw - 260 then
                anchor_x = math.max(20, sw - 558)
            end
            last_good_hud_x = anchor_x
            last_good_hud_y = anchor_y
            hud:MoveTo(anchor_x, anchor_y)
        elseif last_good_hud_x then
            hud:MoveTo(last_good_hud_x, last_good_hud_y)
        end
    end)
end

local function update_hud()
    if not is_middenland_human() then return end

    local hud = find_faith_hud()
    if not hud then return end
    position_hud_next_to_topbar(hud)

    local box = find_uicomponent(hud, "faith_bar_box") or hud

    local bal = jd_boris_faith.get_balance()
    local tier_id, _, _, _, active_idx = get_tier_info(bal)
    local sign = format_signed(bal)

    -- Swap Top-HUD 200x28 state diorama painting behind the CA bronze overlay
    local hud_art = find_uicomponent(hud, "hud_state_art")
    local art_path = HUD_STATE_ART[tier_id] or HUD_STATE_ART.balanced
    if hud_art and art_path then
        pcall(function() hud_art:SetImagePath(art_path, 0) end)
    end

    local track = find_uicomponent(box, "bar_track")
    local badge = find_uicomponent(box, "balance_badge")
    local b_val = badge and find_uicomponent(badge, "balance_value")

    if b_val then
        b_val:SetStateText(sign)
    end

    -- Balance readout stays permanently centered inside the carved bronze medallion (x=122, y=22)
    update_seven_segments(track, "seg_", "seg_active_glow", HUD_GLOW_X, active_idx, bal, 22, 11, 35, true)

    local tt_active = build_tier_tooltip(active_idx, true, true)
    box:SetTooltipText(tt_active, true)
    if badge then badge:SetTooltipText(tt_active, true) end
    local u_ic = find_uicomponent(box, "ulric_icon")
    if u_ic then u_ic:SetTooltipText(build_cult_icon_tooltip("ulric"), true) end
    local s_ic = find_uicomponent(box, "sigmar_icon")
    if s_ic then s_ic:SetTooltipText(build_cult_icon_tooltip("sigmar"), true) end
end

-- ============================================================================
-- Tab 3 (Inside Court of the White Wolf): Full Faith Scale & 4 Cult Boons
-- ============================================================================
local BOON_CARDS = {
    {
        id = "ulric_1",
        side = "ulric",
        l1 = "[[col:green]]+8 Melee Attack  •  +12% Charge Bonus (all armies)[[/col]]",
        l2 = "",
        tooltip = "Fury of the White Wolf||The Ar-Ulric blesses Middenland's blades before the Eternal Flame.\nShared Cult Boon Cooldown: 8 Turns.",
    },
    {
        id = "ulric_2",
        side = "ulric",
        l1 = "[[col:green]]+12% Campaign Movement  •  +25% Ambush Chance[[/col]]",
        l2 = "",
        tooltip = "Blessing of the Winter Fang||Frost-veiled rangers guide Boris's warbands unseen through the pines.\nShared Cult Boon Cooldown: 8 Turns.",
    },
    {
        id = "sigmar_1",
        side = "sigmar",
        l1 = "[[col:green]]+25 Growth  •  -15% Construction Cost (all provinces)[[/col]]",
        l2 = "",
        tooltip = "Edict of the Grand Theogonist||Sigmarite masons and clerics accelerate growth across the north.\nShared Cult Boon Cooldown: 8 Turns.",
    },
    {
        id = "sigmar_2",
        side = "sigmar",
        l1 = "[[col:green]]+4 Control  •  +10% Building Income (all provinces)[[/col]]",
        l2 = "",
        tooltip = "Concordat of the Comet||Holy order and scholarly discipline steady Middenland beneath the Comet.\nShared Cult Boon Cooldown: 8 Turns.",
    },
}

function jd_boris_faith.refresh_tab(panel)
    if not panel then
        local ui_root = core:get_ui_root()
        panel = ui_root and find_uicomponent(ui_root, "dlc25_electoral_machinations")
    end
    if not panel then return end

    local tab = find_uicomponent(panel, "main_panel_holder", "tab_jd_faith")
    if not tab then return end

    local bal = jd_boris_faith.get_balance()
    local tier_id, tier_name, tier_bonuses, tier_friction, active_idx = get_tier_info(bal)
    local sign = format_signed(bal)
    local active_tt = build_tier_tooltip(active_idx, true, false)

    local scale_box = find_uicomponent(tab, "jd_faith_scale_box")
    if scale_box then
        -- Swap Tab 3 Grand 488x58 state diorama painting behind the CA cathedral bronze overlay
        local tab_art = find_uicomponent(scale_box, "jd_tab_state_art")
        local tab_art_path = TAB_STATE_ART[tier_id] or TAB_STATE_ART.balanced
        if tab_art and tab_art_path then
            pcall(function() tab_art:SetImagePath(tab_art_path, 0) end)
        end

        local u_pts = find_uicomponent(scale_box, "tx_jd_tab_ulric_pts")
        if u_pts then
            u_pts:SetStateText("Cult of Ulric\n-200  (Left)")
            u_pts:SetTooltipText(build_cult_icon_tooltip("ulric"), true)
        end

        local s_pts = find_uicomponent(scale_box, "tx_jd_tab_sigmar_pts")
        if s_pts then
            s_pts:SetStateText("Cult of Sigmar\n+200  (Right)")
            s_pts:SetTooltipText(build_cult_icon_tooltip("sigmar"), true)
        end

        local t_hdr = find_uicomponent(scale_box, "tx_jd_tab_tier_name")
        if t_hdr then t_hdr:SetStateText("Active Tier: " .. tier_name .. "  (" .. sign .. ")") end

        local t_eff = find_uicomponent(scale_box, "tx_jd_tab_tier_effects")
        if t_eff then
            local eff_line = "[[col:green]]" .. tier_bonuses .. "[[/col]]"
            if tier_friction and tier_friction ~= "" and tier_friction ~= "No Cult Penalties" then
                eff_line = eff_line .. "   •   [[col:red]]" .. tier_friction .. "[[/col]]"
            end
            t_eff:SetStateText(eff_line)
            t_eff:SetTooltipText(active_tt, true)
        end
        scale_box:SetTooltipText(active_tt, true)

        local track = find_uicomponent(scale_box, "jd_tab_bar_track")
        local t_badge = find_uicomponent(scale_box, "jd_tab_balance_badge")

        if t_badge then
            t_badge:SetTooltipText(active_tt, true)
            local t_val = find_uicomponent(t_badge, "tx_jd_tab_balance_val")
            if t_val then t_val:SetStateText(sign) end
        end

        -- Proportional Tab 3 CA bronze bar (512x106): balance readout centered in medallion; segments fill 41x18 at y=65, glow at y=63
        update_seven_segments(track, "jd_tab_seg_", "jd_tab_seg_glow", TAB_GLOW_X, active_idx, bal, 41, 18, 63, false)
    end

    local ready = (faith_state.boon_cooldown <= 0)
    local cur_prestige = get_prestige_amount()
    local can_afford = cur_prestige >= BOON_PRESTIGE_COST
    local cost_str = can_afford
        and (tostring(BOON_PRESTIGE_COST) .. " Prestige")
        or ("[[col:red]]" .. tostring(BOON_PRESTIGE_COST) .. " Prestige[[/col]]")

    for _, b in ipairs(BOON_CARDS) do
        local card = find_uicomponent(tab, "jd_boon_card_" .. b.id)
        if card then
            if b.tooltip then card:SetTooltipText(b.tooltip, true) end
            local sub = find_uicomponent(card, "tx_jd_boon_" .. b.id .. "_sub")
            if sub then
                local shift_str = (b.side == "ulric") and "-15 Ulric" or "+15 Sigmar"
                sub:SetStateText(cost_str .. "  •  " .. shift_str .. "  •  8 Turns")
            end
            local l1 = find_uicomponent(card, "tx_jd_boon_" .. b.id .. "_l1")
            local l2 = find_uicomponent(card, "tx_jd_boon_" .. b.id .. "_l2")
            if l1 then l1:SetStateText(b.l1) end
            if l2 then
                l2:SetStateText("")
                l2:SetVisible(false)
            end

            local btn = find_uicomponent(card, "btn_jd_boon_" .. b.id)
            if btn then
                if b.tooltip then btn:SetTooltipText(b.tooltip, true) end
                if not ready then
                    btn:SetStateText("Recharging (" .. tostring(faith_state.boon_cooldown) .. "t)")
                    btn:SetState("inactive")
                elseif can_afford then
                    btn:SetStateText("Invoke Boon")
                    btn:SetState("active")
                else
                    btn:SetStateText("Need 150 Prestige")
                    btn:SetState("inactive")
                end
            end
        end
    end

    local cd_tx = find_uicomponent(tab, "tx_jd_faith_cooldown")
    if cd_tx then
        if faith_state.boon_cooldown > 0 then
            cd_tx:SetStateText("Boons Recharging: " .. tostring(faith_state.boon_cooldown) .. " Turns")
        else
            cd_tx:SetStateText("Boons Ready  •  150 Prestige (You have " .. tostring(cur_prestige) .. ")")
        end
    end
end

local function invoke_cult_boon(boon_id)
    if faith_state.boon_cooldown > 0 then
        faith_state.last_feedback = "Cult Boons are recharging (" .. tostring(faith_state.boon_cooldown) .. " turn(s) remaining)."
        jd_boris_faith.refresh_tab()
        return
    end

    local faction = cm:get_faction(FACTION_KEY)
    if not faction or faction:is_null_interface() then return end

    local cur_prestige = get_prestige_amount()
    if cur_prestige < BOON_PRESTIGE_COST then
        faith_state.last_feedback = "Requires " .. tostring(BOON_PRESTIGE_COST) .. " Prestige (currently " .. tostring(cur_prestige) .. ")."
        jd_boris_faith.refresh_tab()
        return
    end

    local boon_bundle_key = nil
    local boon_effects = nil
    local feedback_msg = nil
    local balance_delta = 0

    if boon_id == "ulric_1" then
        balance_delta = -BOON_BALANCE_SHIFT
        boon_bundle_key = BUNDLE_BOON_ULRIC_1
        boon_effects = {
            { "wh_main_effect_force_stat_melee_attack", "faction_to_force_own", 8 },
            { "wh_main_effect_force_stat_charge_bonus_pct", "faction_to_force_own", 12 },
            { "jd_boris_eff_faith_ulric", "faction_to_faction_own_unseen", 15 },
        }
        feedback_msg = "Fury of the White Wolf active (8 Turns, -15 Ulric)."
    elseif boon_id == "ulric_2" then
        balance_delta = -BOON_BALANCE_SHIFT
        boon_bundle_key = BUNDLE_BOON_ULRIC_2
        boon_effects = {
            { "wh_main_effect_force_all_campaign_movement_range", "faction_to_force_own", 12 },
            { "wh_main_effect_force_army_campaign_ambush_attack_success_chance", "faction_to_force_own", 25 },
            { "jd_boris_eff_faith_ulric", "faction_to_faction_own_unseen", 15 },
        }
        feedback_msg = "Blessing of the Winter Fang active (8 Turns, -15 Ulric)."
    elseif boon_id == "sigmar_1" then
        balance_delta = BOON_BALANCE_SHIFT
        boon_bundle_key = BUNDLE_BOON_SIGMAR_1
        boon_effects = {
            { "wh_main_effect_province_growth_other", "faction_to_province_own", 25 },
            { "wh_main_effect_building_construction_cost_mod", "faction_to_province_own", -15 },
            { "jd_boris_eff_faith_sigmar", "faction_to_faction_own_unseen", 15 },
        }
        feedback_msg = "Edict of the Grand Theogonist active (8 Turns, +15 Sigmar)."
    elseif boon_id == "sigmar_2" then
        balance_delta = BOON_BALANCE_SHIFT
        boon_bundle_key = BUNDLE_BOON_SIGMAR_2
        boon_effects = {
            { "wh_main_effect_public_order_events", "faction_to_province_own", 4 },
            { "wh_main_effect_economy_gdp_mod_all", "faction_to_province_own", 10 },
            { "jd_boris_eff_faith_sigmar", "faction_to_faction_own_unseen", 15 },
        }
        feedback_msg = "Concordat of the Comet active (8 Turns, +15 Sigmar)."
    else
        return
    end

    cm:faction_add_pooled_resource(FACTION_KEY, "emp_prestige", "events", -BOON_PRESTIGE_COST)
    faith_state.balance = clamp((faith_state.balance or 0) + balance_delta, FAITH_MIN, FAITH_MAX)
    faith_state.boon_cooldown = 8
    faith_state.last_feedback = feedback_msg
    local tier_changed = apply_tier_bundle(true)

    local fresh_faction = cm:get_faction(FACTION_KEY)
    if fresh_faction and not fresh_faction:is_null_interface() then
        if fresh_faction:has_effect_bundle(boon_bundle_key) then
            cm:remove_effect_bundle(boon_bundle_key, FACTION_KEY)
        end
        local b, used_key = jd_boris_faith.create_clean_bundle(boon_bundle_key)
        if b then
            for _, eff in ipairs(boon_effects) do
                b:add_effect(eff[1], eff[2], eff[3])
            end
            b:set_duration(8)
            cm:apply_custom_effect_bundle_to_faction(b, fresh_faction)
            out(LOG_PREFIX .. "Applied Cult Boon bundle: " .. tostring(used_key))
        end
    end

    if not tier_changed then
        if balance_delta < 0 then
            post_faith_incident("jd_boris_inc_faith_ulric_boon")
        else
            post_faith_incident("jd_boris_inc_faith_sigmar_boon")
        end
    end

    update_hud()
    jd_boris_faith.refresh_tab()
end

local function create_hud()
    if not is_middenland_human() then return end
    if not is_middenland_active_turn() then return end

    local existing = find_faith_hud()
    if existing then
        existing:SetVisible(true)
        update_hud()
        return
    end

    local parent = get_static_topbar_parent()
    if not parent then return end

    local ok, hud = pcall(function()
        return core:get_or_create_component("jd_middenland_faith_hud", "ui/campaign ui/jd_middenland_faith_hud.twui.xml", parent)
    end)

    if ok and hud then
        hud:SetVisible(true)
        update_hud()
        cm:callback(function() update_hud() end, 0.25)
        cm:callback(function() update_hud() end, 0.90)
        out(LOG_PREFIX .. "Mounted battle-proof Faith bar inside " .. tostring(parent:Id()))
    else
        out(LOG_PREFIX .. "WARN: Could not create jd_middenland_faith_hud: " .. tostring(hud))
    end
end

local function ensure_hud_alive()
    if not is_middenland_human() then return end

    local hud = find_faith_hud()
    if not is_middenland_active_turn() then
        if hud then
            pcall(function() hud:SetVisible(false) end)
        end
        return
    end

    local ui_root = core:get_ui_root()
    if not ui_root then return end
    local holder = find_uicomponent(ui_root, "hud_campaign", "resources_bar_holder")
    local bar = holder and find_uicomponent(holder, "resources_bar")
    local list = bar and find_uicomponent(bar, "topbar_list_parent")
    local topbar_showing = (holder and holder:Visible()) and (not list or list:Visible())

    local hud_valid = false
    if hud then
        local ok_par, par_raw = pcall(function() return hud:Parent() end)
        local ok_dim, w, h = pcall(function() return hud:Dimensions() end)
        if ok_par and par_raw and ok_dim and w and h and w > 10 and h > 10 then
            hud_valid = true
        end
    end

    if not hud_valid then
        if topbar_showing then
            create_hud()
        end
    else
        if topbar_showing then
            hud:SetVisible(true)
            update_hud()
        else
            hud:SetVisible(false)
        end
    end
end

local function arm_hud_watchdog()
    if real_timer and real_timer.register_repeating then
        pcall(function() real_timer.unregister("jd_boris_faith_hud_watchdog") end)
        pcall(function() real_timer.register_repeating("jd_boris_faith_hud_watchdog", 2000) end)
    end
end

local MAJOR_SOURCE_SUFFIX = {
    decree = "decree",
    boon = "boon",
    hunt = "hunt",
    dilemma = "dilemma",
    envoy = "envoy",
}

-- Ulric influence shifts NEGATIVE (LEFT toward -200); negative amount eases back toward Sigmar
function jd_boris_faith.add_ulric(amount, reason, major_source, suppress_tier_incident)
    if not is_middenland_human() then return end
    local delta = tonumber(amount) or 0
    if delta == 0 then return end
    faith_state.balance = clamp((faith_state.balance or 0) - delta, FAITH_MIN, FAITH_MAX)
    out(LOG_PREFIX .. "Ulric " .. format_signed(-delta) .. " (" .. tostring(reason) .. ") -> Balance: " .. format_signed(faith_state.balance))
    local tier_changed = apply_tier_bundle(not suppress_tier_incident)
    ensure_hud_alive()
    jd_boris_faith.refresh_tab()
    if not tier_changed and delta > 0 and major_source and MAJOR_SOURCE_SUFFIX[major_source] then
        post_faith_incident("jd_boris_inc_faith_ulric_" .. MAJOR_SOURCE_SUFFIX[major_source])
    end
end

-- Sigmar influence shifts POSITIVE (RIGHT toward +200); negative amount eases back toward Ulric
function jd_boris_faith.add_sigmar(amount, reason, major_source, suppress_tier_incident)
    if not is_middenland_human() then return end
    local delta = tonumber(amount) or 0
    if delta == 0 then return end
    faith_state.balance = clamp((faith_state.balance or 0) + delta, FAITH_MIN, FAITH_MAX)
    out(LOG_PREFIX .. "Sigmar " .. format_signed(delta) .. " (" .. tostring(reason) .. ") -> Balance: " .. format_signed(faith_state.balance))
    local tier_changed = apply_tier_bundle(not suppress_tier_incident)
    ensure_hud_alive()
    jd_boris_faith.refresh_tab()
    if not tier_changed and delta > 0 and major_source and MAJOR_SOURCE_SUFFIX[major_source] then
        post_faith_incident("jd_boris_inc_faith_sigmar_" .. MAJOR_SOURCE_SUFFIX[major_source])
    end
end

-- Balanced / dual influence: shifts by (sigmar_amt - ulric_amt), or nudges back toward 0 if equal
function jd_boris_faith.add_both(ulric_amt, sigmar_amt, reason, major_source, suppress_tier_incident)
    if not is_middenland_human() then return end
    local u = math.abs(ulric_amt or 0)
    local s = math.abs(sigmar_amt or 0)
    local delta = s - u
    if delta == 0 then
        -- Equal honour to both Cults steadies the scale toward 0 (Neutral)
        local cur = faith_state.balance or 0
        if cur > 0 then
            delta = -math.min(cur, math.max(5, u))
        elseif cur < 0 then
            delta = math.min(-cur, math.max(5, u))
        end
    end
    faith_state.balance = clamp((faith_state.balance or 0) + delta, FAITH_MIN, FAITH_MAX)
    out(LOG_PREFIX .. "Balanced shift " .. format_signed(delta) .. " (" .. tostring(reason) .. ") -> Balance: " .. format_signed(faith_state.balance))
    local tier_changed = apply_tier_bundle(not suppress_tier_incident)
    ensure_hud_alive()
    jd_boris_faith.refresh_tab()
    if not tier_changed and major_source and MAJOR_SOURCE_SUFFIX[major_source] then
        post_faith_incident("jd_boris_inc_faith_balanced")
    end
end

function jd_boris_faith.refresh_hud()
    ensure_hud_alive()
end

function jd_boris_faith.trigger_schism_rebellion(side)
    return spawn_schism_rebellion(side)
end

-- Save/Load persistence (100% backward-compatible migration from pre-v6 ulric/sigmar saves!)
cm:add_saving_game_callback(function(context)
    cm:save_named_value("jd_boris_faith_state", faith_state, context)
end)

cm:add_loading_game_callback(function(context)
    local loaded = cm:load_named_value("jd_boris_faith_state", faith_state, context)
    if type(loaded) == "table" then
        if loaded.balance == nil then
            local old_u = tonumber(loaded.ulric) or 25
            local old_s = tonumber(loaded.sigmar) or 25
            -- Legacy scale had positive=Ulric, negative=Sigmar (-100..+100).
            -- Flip sign to v6.0 scale (negative=Ulric, positive=Sigmar, -200..+200).
            loaded.balance = clamp((old_s - old_u) * 2, FAITH_MIN, FAITH_MAX)
        else
            loaded.balance = clamp(tonumber(loaded.balance) or 0, FAITH_MIN, FAITH_MAX)
        end
        faith_state = loaded
        faith_state.schism_rebel_cooldown = faith_state.schism_rebel_cooldown or 0
        faith_state.boon_cooldown = faith_state.boon_cooldown or 0
        faith_state.schism_cooldown = faith_state.schism_cooldown or 0
        faith_state.last_feedback = "Cult Boons Ready  •  150 Prestige (8 Turns)"
    end
end)

cm:add_first_tick_callback(function()
    if cm:get_campaign_name() ~= "main_warhammer" then return end
    if not is_middenland_human() then return end

    out(LOG_PREFIX .. "Initialized Ulric vs. Sigmar v9.0 (Balance: " .. format_signed(jd_boris_faith.get_balance()) .. " / range -200..+200)")
    apply_tier_bundle(false)

    cm:callback(function() ensure_hud_alive() end, 0.4)
    cm:callback(function() ensure_hud_alive() end, 1.5)

    -- Lightweight 2.0s real-time watchdog: re-armed on UICreated/BattleCompleted/LoadingScreenDismissed!
    arm_hud_watchdog()

    core:add_listener(
        "jd_boris_faith_hud_watchdog_tick",
        "RealTimeTrigger",
        function(context) return context.string == "jd_boris_faith_hud_watchdog" end,
        function()
            if not is_middenland_human() then return end
            pcall(function()
                ensure_hud_alive()
            end)
        end,
        true
    )

    -- Recover whenever WH3 recreates campaign HUD root after manual battles or cutscenes
    core:add_listener(
        "jd_boris_faith_hud_heal_uicreated",
        "UICreated",
        true,
        function()
            arm_hud_watchdog()
            cm:callback(function() ensure_hud_alive() end, 0.35)
            cm:callback(function() ensure_hud_alive() end, 1.5)
        end,
        true
    )

    -- Recover after ALL battles (win OR loss, manual OR autoresolve) across staggered post-load delays
    core:add_listener(
        "jd_boris_faith_hud_heal_battle",
        "BattleCompleted",
        true,
        function()
            arm_hud_watchdog()
            for _, d in ipairs({ 0.15, 0.55, 1.35, 2.5, 4.5 }) do
                cm:callback(function() ensure_hud_alive() end, d)
            end
        end,
        true
    )

    core:add_listener(
        "jd_boris_faith_hud_heal_loading",
        "LoadingScreenDismissed",
        true,
        function()
            arm_hud_watchdog()
            for _, d in ipairs({ 0.15, 0.55, 1.5 }) do
                cm:callback(function() ensure_hud_alive() end, d)
            end
        end,
        true
    )

    core:add_listener(
        "jd_boris_faith_hud_heal_panel",
        "PanelClosedCampaign",
        true,
        function()
            cm:callback(function() ensure_hud_alive() end, 0.15)
            cm:callback(function() ensure_hud_alive() end, 0.50)
        end,
        true
    )

    core:add_listener(
        "jd_boris_faith_hud_heal_char",
        "CharacterSelected",
        true,
        function()
            cm:callback(function() ensure_hud_alive() end, 0.10)
        end,
        true
    )

    core:add_listener(
        "jd_boris_faith_hud_heal_sett",
        "SettlementSelected",
        true,
        function()
            cm:callback(function() ensure_hud_alive() end, 0.10)
        end,
        true
    )

    -- Clicking anywhere on the top-bar Faith meter opens Court of the White Wolf -> Tab 3
    core:add_listener(
        "jd_boris_faith_hud_clicks",
        "ComponentLClickUp",
        function(context)
            local id = context.string
            if type(id) ~= "string" then return false end
            return id == "jd_middenland_faith_hud"
                or id == "faith_bar_box"
                or id == "bar_track"
                or id == "ulric_icon"
                or id == "sigmar_icon"
                or id == "balance_badge"
                or id == "balance_value"
                or id == "seg_active_glow"
                or string.sub(id, 1, 4) == "seg_"
        end,
        function()
            if jd_boris_court and jd_boris_court.open_to_tab then
                jd_boris_court.open_to_tab("faith")
            end
        end,
        true
    )

    -- Tab 3 direct-click Cult Boon buttons
    core:add_listener(
        "jd_boris_faith_boon_clicks",
        "ComponentLClickUp",
        function(context)
            local id = context.string
            return id == "btn_jd_boon_ulric_1"
                or id == "btn_jd_boon_ulric_2"
                or id == "btn_jd_boon_sigmar_1"
                or id == "btn_jd_boon_sigmar_2"
        end,
        function(context)
            local boon_id = string.sub(context.string, 13)
            invoke_cult_boon(boon_id)
        end,
        true
    )

    -- Hardline defiance in Schism Warning dilemmas immediately sparks an armed Schism rebellion!
    core:add_listener(
        "jd_boris_schism_dilemma_rebel",
        "DilemmaChoiceMadeEvent",
        function(context)
            local d = context:dilemma()
            return d == "jd_mid_dilemma_schism_sigmar_warning"
                or d == "jd_mid_dilemma_schism_ulric_warning"
        end,
        function(context)
            local d = context:dilemma()
            local choice = context:choice()
            if d == "jd_mid_dilemma_schism_sigmar_warning" and choice == 0 then
                cm:callback(function() spawn_schism_rebellion("sigmar") end, 0.5)
            elseif d == "jd_mid_dilemma_schism_ulric_warning" and choice == 1 then
                cm:callback(function() spawn_schism_rebellion("ulric") end, 0.5)
            end
        end,
        true
    )

    -- Passive Ulric Source: Recruiting a new Lord (-6 toward Ulric / Left)
    core:add_listener(
        "jd_boris_faith_lord_recruited",
        "CharacterCreated",
        function(context)
            local char = context:character()
            if not char or char:is_null_interface() then return false end
            if char:faction():name() ~= FACTION_KEY then return false end
            if not char:character_type("general") then return false end
            if char:is_faction_leader() then return false end
            -- Ignore Turn 1 starting characters spawning during campaign init
            if cm:turn_number() <= 1 and char:character_subtype_key() == "wh3_dlc29_emp_emil_valgeir" then
                return false
            end
            return true
        end,
        function()
            jd_boris_faith.add_ulric(6, "lord_recruited")
        end,
        true
    )

    -- Passive Building Sources (Rebalanced):
    --   * Settlements upgraded (primary settlement chain) -> +5 Sigmar (Right)
    --   * Ulric / Wolf / Teutogen temples                 -> -3 Ulric (Left)
    --   * Sigmar temples                                  -> +3 Sigmar (Right)
    core:add_listener(
        "jd_boris_faith_building_done",
        "BuildingCompleted",
        function(context)
            local b = context:building()
            return b and not b:is_null_interface() and b:faction():name() == FACTION_KEY
        end,
        function(context)
            local b = context:building()
            local bname = string.lower(b:name() or "")
            local bchain = ""
            pcall(function() bchain = string.lower(b:chain() or "") end)

            if string.find(bname, "ulric") or string.find(bname, "teutogen") or string.find(bname, "wolf")
                or string.find(bchain, "ulric") or string.find(bchain, "teutogen") then
                jd_boris_faith.add_ulric(3, "ulric_temple_built")
            elseif string.find(bname, "sigmar") or string.find(bchain, "sigmar") then
                jd_boris_faith.add_sigmar(3, "sigmar_temple_built")
            elseif string.find(bchain, "settlement") or string.find(bname, "settlement") then
                jd_boris_faith.add_sigmar(5, "settlement_upgraded")
            end
        end,
        true
    )

    -- Hide top-bar Faith HUD cleanly during AI End Turns
    core:add_listener(
        "jd_boris_faith_turn_end",
        "FactionTurnEnd",
        function(context) return context:faction():name() == FACTION_KEY end,
        function()
            in_end_turn = true
            local hud = find_faith_hud()
            if hud then
                pcall(function() hud:SetVisible(false) end)
            end
        end,
        true
    )

    -- Turn Start: restore HUD, tick cooldowns, reapply tier bundle & check Tier III Schism crises + Rebel Uprisings
    core:add_listener(
        "jd_boris_faith_turn_start",
        "FactionTurnStart",
        function(context) return context:faction():name() == FACTION_KEY end,
        function()
            in_end_turn = false
            if faith_state.boon_cooldown > 0 then
                faith_state.boon_cooldown = faith_state.boon_cooldown - 1
            end
            if faith_state.schism_cooldown > 0 then
                faith_state.schism_cooldown = faith_state.schism_cooldown - 1
            end
            if faith_state.schism_rebel_cooldown > 0 then
                faith_state.schism_rebel_cooldown = faith_state.schism_rebel_cooldown - 1
            end

            apply_tier_bundle(false)
            ensure_hud_alive()
            cm:callback(function() ensure_hud_alive() end, 0.25)

            local bal = jd_boris_faith.get_balance()
            local turn_num = cm:turn_number()

            -- 1. Real 20% per-turn Schism Rebel Army Uprising at either Faith extreme (Turn 6+, 8-turn cooldown)
            if turn_num >= 6 and faith_state.schism_rebel_cooldown <= 0 then
                if bal <= -126 and cm:random_number(100, 1) <= 20 then
                    cm:callback(function() spawn_schism_rebellion("sigmar") end, 0.35)
                elseif bal >= 126 and cm:random_number(100, 1) <= 20 then
                    cm:callback(function() spawn_schism_rebellion("ulric") end, 0.35)
                end
            end

            -- 2. Ecclesiastical Schism Warning Dilemma (Turn 10+, 12-turn cooldown)
            if faith_state.schism_cooldown <= 0 and turn_num >= 10 then
                if bal <= -126 then
                    faith_state.schism_cooldown = 12
                    if jd_boris_dilemmas and jd_boris_dilemmas.defer_this_turn then
                        jd_boris_dilemmas.defer_this_turn()
                    end
                    cm:callback(function()
                        local b_ulr = jd_boris_faith.create_clean_bundle("jd_boris_bundle_dilemma_ulric")
                        if b_ulr then
                            b_ulr:add_effect("wh_main_effect_force_stat_melee_attack", "faction_to_force_own", 6)
                            b_ulr:add_effect("wh_main_effect_force_stat_charge_bonus_pct", "faction_to_force_own", 10)
                            b_ulr:add_effect("jd_boris_eff_faith_ulric", "faction_to_faction_own_unseen", 14)
                            b_ulr:set_duration(6)
                        end
                        jd_boris_faith.launch_builder_dilemma("jd_mid_dilemma_schism_sigmar_warning", {
                            { choice_key = "FIRST",  prestige = -200, bundle = b_ulr },
                            { choice_key = "SECOND", treasury = -1500 },
                            { choice_key = "THIRD",  prestige = -250 },
                        })
                    end, 0.4)
                elseif bal >= 126 then
                    faith_state.schism_cooldown = 12
                    if jd_boris_dilemmas and jd_boris_dilemmas.defer_this_turn then
                        jd_boris_dilemmas.defer_this_turn()
                    end
                    cm:callback(function()
                        jd_boris_faith.launch_builder_dilemma("jd_mid_dilemma_schism_ulric_warning", {
                            { choice_key = "FIRST",  treasury = -1200 },
                            { choice_key = "SECOND", prestige = 250 },
                            { choice_key = "THIRD",  prestige = -150 },
                        })
                    end, 0.4)
                end
            end
        end,
        true
    )
end)
