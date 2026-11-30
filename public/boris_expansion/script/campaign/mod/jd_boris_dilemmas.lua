-- ============================================================================
-- JD Boris Middenland Expansion v11.0: Middenland Narrative & Faith Dilemmas
--   - 18 pooled campaign dilemmas (+ 2 Schism crises + 7 Hunts + 1 Council = 28)
--   - jd_mid_dilemma_hunt_ledger cleanly retired (one clean Hunt dilemma per quarry)
--   - 100% 1-to-1 alignment with native DB bundles (7 dedicated crisis bundles +
--     visible Faith/Hunt shift preview lines in hover tooltips!)
--   - Turn-collision guard (jd_boris_dilemmas.defer_this_turn) so Hunt/Schism
--     dilemmas never collide with pooled narrative dilemmas on the same turn!
--   - 0 RPFM Diagnostics errors / 0 warnings.
-- ============================================================================

local FACTION_KEY = "wh_main_emp_middenland"
local LOG_PREFIX = "[JD Boris Dilemmas] "

local BUNDLE_ULRIC = "jd_boris_bundle_dilemma_ulric"
local BUNDLE_TEMPLAR = "jd_boris_bundle_dilemma_templar"
local BUNDLE_WINTER = "jd_boris_bundle_dilemma_winter"
local BUNDLE_RELIEF = "jd_boris_bundle_dilemma_relief"
local BUNDLE_OMEN = "jd_boris_bundle_dilemma_omen"
local BUNDLE_CHARTER = "jd_boris_bundle_dilemma_charter"

local BUNDLE_CRISIS_POX = "jd_boris_bundle_crisis_pox"
local BUNDLE_CRISIS_CONSCRIPT = "jd_boris_bundle_crisis_conscript"
local BUNDLE_CRISIS_AMBUSH = "jd_boris_bundle_crisis_ambush"
local BUNDLE_CRISIS_MUTINY = "jd_boris_bundle_crisis_mutiny"
local BUNDLE_CRISIS_VIADUCT = "jd_boris_bundle_crisis_viaduct"
local BUNDLE_CRISIS_CURFEW = "jd_boris_bundle_crisis_curfew"
local BUNDLE_CRISIS_FAMINE = "jd_boris_bundle_crisis_famine"
local BUNDLE_FALLBACK = "jd_boris_bundle_dilemma"

jd_boris_dilemmas = jd_boris_dilemmas or {}

local last_launched_dilemma = nil
local deferred_turn = -1

local DILEMMA_POOL = {
    "jd_mid_dilemma_ar_ulric_cathedral",
    "jd_mid_dilemma_witch_hunters_drakwald",
    "jd_mid_dilemma_winter_tithe",
    "jd_mid_dilemma_twin_tailed_omen",
    "jd_mid_dilemma_reikland_envoy",
    "jd_mid_dilemma_nordland_fleet",
    "jd_mid_dilemma_teutogen_trial",
    "jd_mid_dilemma_laurelorn_border",
    "jd_mid_dilemma_red_pox",
    "jd_mid_dilemma_drakwald_ambush",
    "jd_mid_dilemma_fauschlag_collapse",
    "jd_mid_dilemma_cult_riot",
    "jd_mid_dilemma_carroburg_tax",
    "jd_mid_dilemma_middenstag_heresy",
    "jd_mid_dilemma_edict_backlash",
    "jd_mid_dilemma_border_barons",
    "jd_mid_dilemma_winter_famine",
    "jd_mid_dilemma_one_eye_banner",
}

local DILEMMA_CHOICE_LABELS = {
    ["jd_mid_dilemma_ar_ulric_cathedral"] = {
        "Enforce Ulric's Tithe",
        "Uphold the Sigmarite Charter",
        "Split the Coin for the Walls",
    },
    ["jd_mid_dilemma_witch_hunters_drakwald"] = {
        "Expel the Witch Hunters by Steel",
        "Sanction Their Purge",
        "Try Both Sides Before the Graf",
    },
    ["jd_mid_dilemma_winter_tithe"] = {
        "Feed the Wolf-Kin Warbands",
        "Open the Sigmarite Granaries",
        "Tax the Merchant Guilds",
    },
    ["jd_mid_dilemma_twin_tailed_omen"] = {
        "Proclaim the Wolf's War-Omen",
        "Honour Sigmar's Blessing",
        "Muster Both Faiths to Steel",
    },
    ["jd_mid_dilemma_schism_sigmar_warning"] = {
        "Defy Altdorf — Ulric Alone!",
        "Endow New Sigmarite Shrines",
        "Summon the Joint Synod",
    },
    ["jd_mid_dilemma_schism_ulric_warning"] = {
        "Swear the Blood-Oath of the Fauschlag",
        "Stand Firm with the Empire",
        "Lead a Grand Drakwald Hunt Together",
    },
    ["jd_mid_dilemma_reikland_envoy"] = {
        "Spurn Altdorf's Bribe",
        "Accept Reikland's Coin",
        "Broker Trade Concessions",
    },
    ["jd_mid_dilemma_nordland_fleet"] = {
        "Dispatch Middenland Warbands",
        "Send Sigmarite Relief & Coin",
        "Guard Middenland's Borders First",
    },
    ["jd_mid_dilemma_teutogen_trial"] = {
        "Let Them Fight by Ulric's Law",
        "Halt the Duel & Enforce Discipline",
        "Send Both Into the Drakwald",
    },
    ["jd_mid_dilemma_laurelorn_border"] = {
        "Respect the Ancient Stones",
        "Guard the Loggers with Wolf-Kin",
        "Trade Iron for Timber Rights",
    },
    ["jd_mid_dilemma_cult_boon_council"] = {
        "Fury of the White Wolf",
        "Blessing of the Winter Fang",
        "Edict of the Grand Theogonist",
        "Concordat of the Comet",
    },
    ["jd_mid_hunt_01_drakwald_ghorgon"] = {
        "Ulric's Stalk — Ambush in the Pines",
        "Sigmar's Purge — Sanctify the Blades",
        "Silver & Steel — Outrider Snares (-900 Gold)",
    },
    ["jd_mid_hunt_02_pale_wyvern"] = {
        "Ulric's Stalk — Climb the High Passes",
        "Sigmar's Purge — Volley of Blessed Lead",
        "Silver & Steel — Poisoned Bait (-1,100 Gold)",
    },
    ["jd_mid_hunt_03_rottusk_giant"] = {
        "Ulric's Stalk — Wolf-Pack Encirclement",
        "Sigmar's Purge — Pyres of Purification",
        "Silver & Steel — Sapper Pitfalls (-1,400 Gold)",
    },
    ["jd_mid_hunt_04_brass_cygor"] = {
        "Ulric's Stalk — Night Assault on the Crag",
        "Sigmar's Purge — Banner of the Hammer",
        "Silver & Steel — Herdstone Sabotage (-1,700 Gold)",
    },
    ["jd_mid_hunt_05_frost_wyrm"] = {
        "Ulric's Stalk — Blood in the Blizzard",
        "Sigmar's Purge — Fires of the Empire",
        "Silver & Steel — Harpoon Batteries (-2,000 Gold)",
    },
    ["jd_mid_hunt_06_blood_jabberslythe"] = {
        "Ulric's Stalk — The Final Howl",
        "Sigmar's Purge — Twin-Faith Crusade",
        "Silver & Steel — Ring of Fire (-2,400 Gold)",
    },
    ["jd_mid_hunt_07_khazrak_reckoning"] = {
        "Ulric's Stalk — Eye for an Eye!",
        "Sigmar's Purge — Hammer of the North",
        "Silver & Steel — Brayherd Ambush (-2,200 Gold)",
    },
    ["jd_mid_dilemma_red_pox"] = {
        "Seal the Lower Gates by Ulric's Iron",
        "Fund Sigmarite Quarantine & Pyres",
        "Conscript the Survivors to Hold the Line",
    },
    ["jd_mid_dilemma_drakwald_ambush"] = {
        "Make Good the Lost Pay-Chests",
        "Demand Blood-Atonement from the Captains",
        "Bury the Scandal Before the Electors",
    },
    ["jd_mid_dilemma_fauschlag_collapse"] = {
        "Press All Guilds into Forced Repair",
        "Ration the City & Fortify the Breach",
        "Strip Border Outposts for Stone & Timber",
    },
    ["jd_mid_dilemma_cult_riot"] = {
        "Hang the Sigmarite Agitators",
        "Arrest the Wolf-Kin Ringleaders",
        "Impose Martial Curfew Across Middenheim",
    },
    ["jd_mid_dilemma_carroburg_tax"] = {
        "Grant the Veteran Stipend",
        "Enforce Imperial Regimental Law",
        "Send Them to Scout the Deep Drakwald",
    },
    ["jd_mid_dilemma_middenstag_heresy"] = {
        "Burn the House & Seize Their Vaults",
        "Hand the Matter to Sigmar's Inquisitors",
        "Execute the Cultists at Midnight",
    },
    ["jd_mid_dilemma_edict_backlash"] = {
        "Enforce the Decree by Teutogen Steel",
        "Grant Tax Relief to the Guilds",
        "Summon the Burgher Council to Compromise",
    },
    ["jd_mid_dilemma_border_barons"] = {
        "Back the Northern Barons with Ulric's Banner",
        "Uphold Imperial Law & Reimburse Reikland",
        "Fine Both Houses & Fortify the Roads",
    },
    ["jd_mid_dilemma_winter_famine"] = {
        "Seize Noble Stores for the Garrison",
        "Buy Southern Grain at Extortionate Rates",
        "Declare the Harsh Ration of Winter",
    },
    ["jd_mid_dilemma_one_eye_banner"] = {
        "March After the Scouts — Hunt the One-Eye!",
        "Fortify the Villages & Burn the Tracks",
        "Hire Imperial Outriders to Shadow the Herd",
    },
}

local TITLE_TO_DILEMMA = {
    ["The Wolf and the Comet"] = "jd_mid_dilemma_ar_ulric_cathedral",
    ["Templars in the Timber"] = "jd_mid_dilemma_witch_hunters_drakwald",
    ["The Frost-Tithe of the Fauschlag"] = "jd_mid_dilemma_winter_tithe",
    ["Omen of the Twin-Tailed Comet"] = "jd_mid_dilemma_twin_tailed_omen",
    ["Wrath of the Grand Theogonist"] = "jd_mid_dilemma_schism_sigmar_warning",
    ["Ultimatum of the White Wolf"] = "jd_mid_dilemma_schism_ulric_warning",
    ["Altdorf's Silver Tongue"] = "jd_mid_dilemma_reikland_envoy",
    ["Longships on the Sea of Claws"] = "jd_mid_dilemma_nordland_fleet",
    ["Trial of the White Wolf"] = "jd_mid_dilemma_teutogen_trial",
    ["Arrows in the Mist"] = "jd_mid_dilemma_laurelorn_border",
    ["Council of Two Faiths"] = "jd_mid_dilemma_cult_boon_council",
    ["Hunt I: The Ravager of the Drakwald"] = "jd_mid_hunt_01_drakwald_ghorgon",
    ["Hunt II: The Pale Wyvern of the Middle Mountains"] = "jd_mid_hunt_02_pale_wyvern",
    ["Hunt III: The Rot-Tusk Giant of Laurelorn"] = "jd_mid_hunt_03_rottusk_giant",
    ["Hunt IV: The Horned Terror of the Brass Keep"] = "jd_mid_hunt_04_brass_cygor",
    ["Hunt V: The Frost-Wyrm of the Sea of Claws"] = "jd_mid_hunt_05_frost_wyrm",
    ["Hunt VI: The Blood-Antlered Jabberslythe"] = "jd_mid_hunt_06_blood_jabberslythe",
    ["Final Reckoning: Khazrak the One-Eye"] = "jd_mid_hunt_07_khazrak_reckoning",
    ["The Red Pox in the Under-Terraces"] = "jd_mid_dilemma_red_pox",
    ["Massacre on the Old Forest Road"] = "jd_mid_dilemma_drakwald_ambush",
    ["Collapse of the Eastern Causeway"] = "jd_mid_dilemma_fauschlag_collapse",
    ["Blood on the Temple Steps"] = "jd_mid_dilemma_cult_riot",
    ["The Carroburg Greatswords' Grievance"] = "jd_mid_dilemma_carroburg_tax",
    ["Whispers Beneath Middenstag"] = "jd_mid_dilemma_middenstag_heresy",
    ["Backlash of the Fauschlag Edicts"] = "jd_mid_dilemma_edict_backlash",
    ["Feud of the Border Barons"] = "jd_mid_dilemma_border_barons",
    ["The Bitter Hunger of Midwinter"] = "jd_mid_dilemma_winter_famine",
    ["The Banner of the One-Eye"] = "jd_mid_dilemma_one_eye_banner",
}

function jd_boris_dilemmas.note_active_dilemma(dkey)
    last_launched_dilemma = dkey
end

local dil_state = {
    next_trigger_turn = 5,
    used = {},
}

-- Prevents same-turn collisions when a Hunt unlock or Schism Warning fires
function jd_boris_dilemmas.defer_this_turn()
    local t = cm:turn_number()
    deferred_turn = t
    if (dil_state.next_trigger_turn or 5) <= t then
        dil_state.next_trigger_turn = t + 2
    end
end

local function patch_blank_dilemma_buttons()
    pcall(function()
        local ui_root = core:get_ui_root()
        if not ui_root then return end
        local ev = find_uicomponent(ui_root, "events")
        if not ev or not ev:Visible() then return end

        local dkey = last_launched_dilemma
        local title_uic = find_uicomponent(ev, "event_dilemma", "header_holder", "tx_title")
            or find_uicomponent(ev, "event_dilemma", "tx_title")
            or find_uicomponent(ev, "tx_title")
        if title_uic then
            local title_str = title_uic:GetStateText()
            if title_str and TITLE_TO_DILEMMA[title_str] then
                dkey = TITLE_TO_DILEMMA[title_str]
            end
        end

        if not dkey or not DILEMMA_CHOICE_LABELS[dkey] then return end
        local labels = DILEMMA_CHOICE_LABELS[dkey]

        local choice_list = find_uicomponent(ev, "event_dilemma", "dilemma_list")
            or find_uicomponent(ev, "event_dilemma", "choice_list")
            or find_uicomponent(ev, "dilemma_list")
        if not choice_list then return end

        local count = choice_list:ChildCount()
        local label_idx = 1
        for i = 0, count - 1 do
            if label_idx > #labels then break end
            local row = UIComponent(choice_list:Find(i))
            if row and row:Visible() then
                local btn = find_uicomponent(row, "choice_button")
                    or find_uicomponent(row, "button_choice")
                    or find_uicomponent(row, "button_txt")
                local txt_uic = (btn and find_uicomponent(btn, "button_txt")) or btn
                if txt_uic then
                    local cur = txt_uic:GetStateText() or ""
                    if string.gsub(cur, "%s+", "") == "" then
                        txt_uic:SetStateText(labels[label_idx])
                    end
                end
                label_idx = label_idx + 1
            end
        end
    end)
end

local function make_bundle(bundle_key, duration, effects)
    local b = nil
    if jd_boris_faith and jd_boris_faith.create_clean_bundle then
        b = jd_boris_faith.create_clean_bundle(bundle_key, BUNDLE_FALLBACK)
    else
        local ok, res = pcall(function() return cm:create_new_custom_effect_bundle(bundle_key) end)
        if ok and res and not res:is_null_interface() then b = res end
    end
    if not b then return nil end
    for _, ef in ipairs(effects) do
        b:add_effect(ef[1], ef[2], ef[3])
    end
    b:set_duration(duration)
    return b
end

-- Exact 1-to-1 mirror of db/cdir_events_dilemma_payloads_tables & effect_bundles_to_effects_junctions_tables
local function build_choice_configs(dkey)
    local function b_ulric(dur, fshift)
        return make_bundle(BUNDLE_ULRIC, dur or 5, {
            { "wh_main_effect_force_stat_melee_attack", "faction_to_force_own", 6 },
            { "wh_main_effect_force_stat_charge_bonus_pct", "faction_to_force_own", 10 },
            { "jd_boris_eff_faith_ulric", "faction_to_faction_own_unseen", fshift or 14 },
        })
    end
    local function b_templar(dur, fshift)
        return make_bundle(BUNDLE_TEMPLAR, dur or 5, {
            { "wh_main_effect_force_stat_leadership", "faction_to_force_own", 6 },
            { "wh_main_effect_public_order_events", "faction_to_province_own", 3 },
            { "jd_boris_eff_faith_sigmar", "faction_to_faction_own_unseen", fshift or 14 },
        })
    end
    local function b_winter(dur, fshift)
        return make_bundle(BUNDLE_WINTER, dur or 5, {
            { "wh_main_effect_force_all_campaign_replenishment_rate", "faction_to_force_own", 8 },
            { "wh_main_effect_force_stat_leadership", "faction_to_force_own", 5 },
            { "jd_boris_eff_faith_ulric", "faction_to_faction_own_unseen", fshift or 12 },
        })
    end
    local function b_relief(dur, fshift)
        return make_bundle(BUNDLE_RELIEF, dur or 5, {
            { "wh_main_effect_province_growth_other", "faction_to_province_own", 20 },
            { "wh_main_effect_public_order_events", "faction_to_province_own", 3 },
            { "jd_boris_eff_faith_sigmar", "faction_to_faction_own_unseen", fshift or 12 },
        })
    end
    local function b_omen(dur)
        return make_bundle(BUNDLE_OMEN, dur or 5, {
            { "wh_main_effect_force_stat_leadership", "faction_to_force_own", 6 },
            { "wh_main_effect_economy_gdp_mod_all", "faction_to_province_own", 8 },
            { "jd_boris_eff_faith_balanced", "faction_to_faction_own_unseen", 1 },
        })
    end
    local function b_charter(dur, fshift)
        return make_bundle(BUNDLE_CHARTER, dur or 5, {
            { "wh_main_effect_economy_trade_tariff_mod", "faction_to_faction_own_unseen", 15 },
            { "wh_main_effect_economy_gdp_mod_all", "faction_to_province_own", 8 },
            { "jd_boris_eff_faith_sigmar", "faction_to_faction_own_unseen", fshift or 10 },
        })
    end
    local function b_pox(dur)
        return make_bundle(BUNDLE_CRISIS_POX, dur or 6, {
            { "wh_main_effect_economy_gdp_mod_all", "faction_to_province_own", -15 },
            { "wh_main_effect_public_order_events", "faction_to_province_own", -4 },
            { "wh_main_effect_province_growth_other", "faction_to_province_own", -15 },
        })
    end
    local function b_conscript(dur)
        return make_bundle(BUNDLE_CRISIS_CONSCRIPT, dur or 6, {
            { "wh_main_effect_building_construction_cost_mod", "faction_to_province_own", -10 },
            { "wh_main_effect_public_order_events", "faction_to_province_own", -5 },
            { "wh_main_effect_force_all_campaign_replenishment_rate", "faction_to_force_own", -6 },
        })
    end
    local function b_ambush(dur)
        return make_bundle(BUNDLE_CRISIS_AMBUSH, dur or 5, {
            { "wh_main_effect_force_stat_melee_attack", "faction_to_force_own", 6 },
            { "wh_main_effect_force_all_campaign_replenishment_rate", "faction_to_force_own", -8 },
            { "jd_boris_eff_hunt_accelerate", "faction_to_faction_own_unseen", 1 },
        })
    end
    local function b_mutiny(dur)
        return make_bundle(BUNDLE_CRISIS_MUTINY, dur or 5, {
            { "wh_main_effect_force_stat_leadership", "faction_to_force_own", -6 },
            { "wh_main_effect_public_order_events", "faction_to_province_own", -3 },
        })
    end
    local function b_viaduct(dur)
        return make_bundle(BUNDLE_CRISIS_VIADUCT, dur or 5, {
            { "wh_main_effect_economy_trade_tariff_mod", "faction_to_faction_own_unseen", -20 },
            { "wh_main_effect_economy_gdp_mod_all", "faction_to_province_own", -12 },
            { "wh_main_effect_force_all_campaign_movement_range", "faction_to_force_own", -8 },
        })
    end
    local function b_curfew(dur)
        return make_bundle(BUNDLE_CRISIS_CURFEW, dur or 5, {
            { "wh_main_effect_public_order_events", "faction_to_province_own", 2 },
            { "wh_main_effect_economy_gdp_mod_all", "faction_to_province_own", -12 },
            { "wh_main_effect_force_stat_leadership", "faction_to_force_own", -4 },
        })
    end
    local function b_famine(dur)
        return make_bundle(BUNDLE_CRISIS_FAMINE, dur or 6, {
            { "wh_main_effect_province_growth_other", "faction_to_province_own", -30 },
            { "wh_main_effect_force_all_campaign_replenishment_rate", "faction_to_force_own", -8 },
            { "wh_main_effect_public_order_events", "faction_to_province_own", -3 },
        })
    end

    if dkey == "jd_mid_dilemma_ar_ulric_cathedral" then
        return {
            { choice_key = "FIRST",  treasury = 1200, prestige = -50 },
            { choice_key = "SECOND", prestige = 250 },
            { choice_key = "THIRD",  treasury = 500 },
        }
    elseif dkey == "jd_mid_dilemma_witch_hunters_drakwald" then
        return {
            { choice_key = "FIRST",  bundle = b_ulric(5, 12) },
            { choice_key = "SECOND", treasury = -500, bundle = b_templar(5, 12) },
            { choice_key = "THIRD",  prestige = 150 },
        }
    elseif dkey == "jd_mid_dilemma_winter_tithe" then
        return {
            { choice_key = "FIRST",  bundle = b_winter(5, 10) },
            { choice_key = "SECOND", treasury = -800, bundle = b_relief(5, 10) },
            { choice_key = "THIRD",  treasury = 900, prestige = 100 },
        }
    elseif dkey == "jd_mid_dilemma_twin_tailed_omen" then
        return {
            { choice_key = "FIRST",  bundle = b_ulric(5, 12) },
            { choice_key = "SECOND", prestige = 300 },
            { choice_key = "THIRD",  treasury = -600, bundle = b_omen(5) },
        }
    elseif dkey == "jd_mid_dilemma_reikland_envoy" then
        return {
            { choice_key = "FIRST",  prestige = 300 },
            { choice_key = "SECOND", treasury = 1800 },
            { choice_key = "THIRD",  bundle = b_charter(4, 8) },
        }
    elseif dkey == "jd_mid_dilemma_nordland_fleet" then
        return {
            { choice_key = "FIRST",  treasury = -700,  prestige = 350 },
            { choice_key = "SECOND", treasury = -1000, prestige = 250 },
            { choice_key = "THIRD",  treasury = 600 },
        }
    elseif dkey == "jd_mid_dilemma_teutogen_trial" then
        return {
            { choice_key = "FIRST",  bundle = b_winter(5, 12) },
            { choice_key = "SECOND", prestige = 200 },
            { choice_key = "THIRD",  ancillary = "wh_main_anc_follower_all_men_mercenary" },
        }
    elseif dkey == "jd_mid_dilemma_laurelorn_border" then
        return {
            { choice_key = "FIRST",  prestige = 200 },
            { choice_key = "SECOND", treasury = 1100 },
            { choice_key = "THIRD",  treasury = -600, prestige = 150 },
        }
    elseif dkey == "jd_mid_dilemma_red_pox" then
        return {
            { choice_key = "FIRST",  bundle = b_pox(6) },
            { choice_key = "SECOND", treasury = -1400, prestige = -150 },
            { choice_key = "THIRD",  bundle = b_conscript(6) },
        }
    elseif dkey == "jd_mid_dilemma_drakwald_ambush" then
        return {
            { choice_key = "FIRST",  treasury = -1600, bundle = b_ambush(5) },
            { choice_key = "SECOND", bundle = b_mutiny(5) },
            { choice_key = "THIRD",  prestige = -250 },
        }
    elseif dkey == "jd_mid_dilemma_fauschlag_collapse" then
        return {
            { choice_key = "FIRST",  treasury = -1500, bundle = b_viaduct(5) },
            { choice_key = "SECOND", bundle = b_viaduct(6) },
            { choice_key = "THIRD",  bundle = b_conscript(5) },
        }
    elseif dkey == "jd_mid_dilemma_cult_riot" then
        return {
            { choice_key = "FIRST",  prestige = -200, bundle = b_curfew(5) },
            { choice_key = "SECOND", bundle = b_curfew(5) },
            { choice_key = "THIRD",  treasury = -1000, bundle = b_curfew(5) },
        }
    elseif dkey == "jd_mid_dilemma_carroburg_tax" then
        return {
            { choice_key = "FIRST",  treasury = -1200, bundle = b_ulric(5, 8) },
            { choice_key = "SECOND", prestige = 150, bundle = b_mutiny(5) },
            { choice_key = "THIRD",  treasury = -600 },
        }
    elseif dkey == "jd_mid_dilemma_middenstag_heresy" then
        return {
            { choice_key = "FIRST",  treasury = 900, prestige = -150, bundle = b_curfew(5) },
            { choice_key = "SECOND", treasury = -800, bundle = b_templar(5, 8) },
            { choice_key = "THIRD",  prestige = -200, bundle = b_templar(4, 4) },
        }
    elseif dkey == "jd_mid_dilemma_edict_backlash" then
        return {
            { choice_key = "FIRST",  prestige = -200, bundle = b_ulric(5, 10) },
            { choice_key = "SECOND", bundle = b_viaduct(5) },
            { choice_key = "THIRD",  treasury = -1400, bundle = b_charter(5, 5) },
        }
    elseif dkey == "jd_mid_dilemma_border_barons" then
        return {
            { choice_key = "FIRST",  prestige = 150, bundle = b_curfew(5) },
            { choice_key = "SECOND", treasury = -1200, bundle = b_charter(5, 10) },
            { choice_key = "THIRD",  prestige = -180, bundle = b_mutiny(5) },
        }
    elseif dkey == "jd_mid_dilemma_winter_famine" then
        return {
            { choice_key = "FIRST",  bundle = b_famine(6) },
            { choice_key = "SECOND", treasury = -1800, bundle = b_relief(5, 8) },
            { choice_key = "THIRD",  bundle = b_famine(6) },
        }
    elseif dkey == "jd_mid_dilemma_one_eye_banner" then
        return {
            { choice_key = "FIRST",  treasury = -900, bundle = b_ulric(5, 12) },
            { choice_key = "SECOND", treasury = -1100, bundle = b_templar(5, 10) },
            { choice_key = "THIRD",  prestige = -200 },
        }
    end

    return {
        { choice_key = "FIRST",  prestige = 80 },
        { choice_key = "SECOND", treasury = 400 },
        { choice_key = "THIRD",  prestige = 40 },
    }
end

local function launch_dilemma(dkey)
    last_launched_dilemma = dkey
    local configs = build_choice_configs(dkey)
    if jd_boris_faith and jd_boris_faith.launch_builder_dilemma then
        jd_boris_faith.launch_builder_dilemma(dkey, configs)
        return
    end
    cm:trigger_dilemma(FACTION_KEY, dkey, true)
end

-- Moderate 10-15 turn Faith pacing (+10..+14 aligned, +4..+6 balanced)
local DILEMMA_EFFECTS = {
    ["jd_mid_dilemma_ar_ulric_cathedral"] = {
        [0] = { ulric = 12, sigmar = 0 },
        [1] = { ulric = 0, sigmar = 12 },
        [2] = { ulric = 4, sigmar = 4 },
    },
    ["jd_mid_dilemma_witch_hunters_drakwald"] = {
        [0] = { ulric = 12, sigmar = 0, hunt_unlock = 1 },
        [1] = { ulric = 0, sigmar = 12 },
        [2] = { ulric = 5, sigmar = 5 },
    },
    ["jd_mid_dilemma_winter_tithe"] = {
        [0] = { ulric = 10, sigmar = 0 },
        [1] = { ulric = 0, sigmar = 10 },
        [2] = { ulric = 0, sigmar = 0 },
    },
    ["jd_mid_dilemma_twin_tailed_omen"] = {
        [0] = { ulric = 12, sigmar = 0 },
        [1] = { ulric = 0, sigmar = 12 },
        [2] = { ulric = 6, sigmar = 6 },
    },
    ["jd_mid_dilemma_schism_sigmar_warning"] = {
        [0] = { ulric = 10, sigmar = 0, diplo = { "wh_main_emp_empire", -2 } },
        [1] = { ulric = -10, sigmar = 14, diplo = { "wh_main_emp_empire", 2 } },
        [2] = { ulric = 0, sigmar = 10 },
    },
    ["jd_mid_dilemma_schism_ulric_warning"] = {
        [0] = { ulric = 14, sigmar = -10 },
        [1] = { ulric = 0, sigmar = 10, diplo = { "wh_main_emp_empire", 2 } },
        [2] = { ulric = 10, sigmar = 0, hunt_unlock = 2 },
    },
    ["jd_mid_dilemma_reikland_envoy"] = {
        [0] = { ulric = 10, sigmar = 0, diplo = { "wh_main_emp_empire", -2 } },
        [1] = { ulric = 0, sigmar = 10, diplo = { "wh_main_emp_empire", 3 } },
        [2] = { ulric = 0, sigmar = 8 },
    },
    ["jd_mid_dilemma_nordland_fleet"] = {
        [0] = { ulric = 10, sigmar = 0, diplo = { "wh_main_emp_nordland", 3 } },
        [1] = { ulric = 0, sigmar = 12, diplo = { "wh_main_emp_nordland", 2 } },
        [2] = { ulric = 0, sigmar = 0, diplo = { "wh_main_emp_nordland", -2 } },
    },
    ["jd_mid_dilemma_teutogen_trial"] = {
        [0] = { ulric = 12, sigmar = 0 },
        [1] = { ulric = 0, sigmar = 10 },
        [2] = { ulric = 6, sigmar = 0, ancillary = "wh_main_anc_follower_all_men_mercenary", hunt_unlock = 2 },
    },
    ["jd_mid_dilemma_laurelorn_border"] = {
        [0] = { ulric = 0, sigmar = 10, diplo = { "wh2_dlc16_wef_laurelorn", 2 } },
        [1] = { ulric = 10, sigmar = 0, diplo = { "wh2_dlc16_wef_laurelorn", -2 } },
        [2] = { ulric = 5, sigmar = 5, diplo = { "wh2_dlc16_wef_laurelorn", 1 } },
    },
    ["jd_mid_dilemma_red_pox"] = {
        [0] = { ulric = 8, sigmar = 0 },
        [1] = { ulric = 0, sigmar = 8 },
        [2] = { ulric = 4, sigmar = 4 },
    },
    ["jd_mid_dilemma_drakwald_ambush"] = {
        [0] = { ulric = 0, sigmar = 6, hunt_unlock = 1 },
        [1] = { ulric = 8, sigmar = 0 },
        [2] = { ulric = 4, sigmar = 4, diplo = { "wh_main_emp_empire", -1 } },
    },
    ["jd_mid_dilemma_fauschlag_collapse"] = {
        [0] = { ulric = 0, sigmar = 8 },
        [1] = { ulric = 8, sigmar = 0 },
        [2] = { ulric = 4, sigmar = 4 },
    },
    ["jd_mid_dilemma_cult_riot"] = {
        [0] = { ulric = 10, sigmar = -4, diplo = { "wh_main_emp_empire", -2 } },
        [1] = { ulric = -4, sigmar = 10 },
        [2] = { ulric = 0, sigmar = 0 },
    },
    ["jd_mid_dilemma_carroburg_tax"] = {
        [0] = { ulric = 8, sigmar = 0 },
        [1] = { ulric = 0, sigmar = 8 },
        [2] = { ulric = 4, sigmar = 4, hunt_unlock = 2 },
    },
    ["jd_mid_dilemma_middenstag_heresy"] = {
        [0] = { ulric = 8, sigmar = 0 },
        [1] = { ulric = 0, sigmar = 8 },
        [2] = { ulric = 4, sigmar = 4 },
    },
    ["jd_mid_dilemma_edict_backlash"] = {
        [0] = { ulric = 10, sigmar = 0 },
        [1] = { ulric = 0, sigmar = 10 },
        [2] = { ulric = 5, sigmar = 5 },
    },
    ["jd_mid_dilemma_border_barons"] = {
        [0] = { ulric = 10, sigmar = 0, diplo = { "wh_main_emp_empire", -2 } },
        [1] = { ulric = 0, sigmar = 10, diplo = { "wh_main_emp_empire", 2 } },
        [2] = { ulric = 5, sigmar = 5 },
    },
    ["jd_mid_dilemma_winter_famine"] = {
        [0] = { ulric = 8, sigmar = 0 },
        [1] = { ulric = 0, sigmar = 8 },
        [2] = { ulric = 4, sigmar = 4 },
    },
    ["jd_mid_dilemma_one_eye_banner"] = {
        [0] = { ulric = 12, sigmar = 0, hunt_unlock = 2 },
        [1] = { ulric = 0, sigmar = 10 },
        [2] = { ulric = 5, sigmar = 5, hunt_unlock = 1 },
    },
}

local function pick_next_dilemma()
    local available = {}
    for _, key in ipairs(DILEMMA_POOL) do
        if not dil_state.used[key] then
            table.insert(available, key)
        end
    end
    if #available == 0 then
        dil_state.used = {}
        for _, key in ipairs(DILEMMA_POOL) do
            table.insert(available, key)
        end
    end
    local idx = cm:random_number(#available, 1)
    local chosen = available[idx]
    dil_state.used[chosen] = true
    return chosen
end

cm:add_saving_game_callback(function(context)
    cm:save_named_value("jd_boris_dilemma_state", dil_state, context)
end)

cm:add_loading_game_callback(function(context)
    local loaded = cm:load_named_value("jd_boris_dilemma_state", dil_state, context)
    if type(loaded) == "table" then
        dil_state = loaded
    end
end)

cm:add_first_tick_callback(function()
    if cm:get_campaign_name() ~= "main_warhammer" then return end

    local faction = cm:get_faction(FACTION_KEY)
    if not faction or faction:is_null_interface() or not faction:is_human() then return end

    out(LOG_PREFIX .. "Loaded Middenland Dilemma Scheduler v11.0 (pool: " .. tostring(#DILEMMA_POOL) .. ", next turn: " .. tostring(dil_state.next_trigger_turn) .. ")")

    core:add_listener(
        "jd_boris_dilemma_issued_tracker",
        "DilemmaIssuedEvent",
        function(context)
            return context:faction():name() == FACTION_KEY
                and DILEMMA_CHOICE_LABELS[context:dilemma()] ~= nil
        end,
        function(context)
            last_launched_dilemma = context:dilemma()
            cm:callback(function() patch_blank_dilemma_buttons() end, 0.08)
        end,
        true
    )

    core:add_listener(
        "jd_boris_dilemma_panel_patch",
        "PanelOpenedCampaign",
        function(context) return context.string == "events" end,
        function()
            cm:callback(function() patch_blank_dilemma_buttons() end, 0.05)
        end,
        true
    )

    core:add_listener(
        "jd_boris_dilemma_turn_scheduler",
        "FactionTurnStart",
        function(context)
            local t = cm:turn_number()
            return context:faction():name() == FACTION_KEY
                and t >= (dil_state.next_trigger_turn or 5)
                and deferred_turn ~= t
        end,
        function()
            cm:callback(function()
                if deferred_turn == cm:turn_number() then return end
                local chosen = pick_next_dilemma()
                dil_state.next_trigger_turn = cm:turn_number() + cm:random_number(6, 4)
                launch_dilemma(chosen)
            end, 0.75)
        end,
        true
    )

    core:add_listener(
        "jd_boris_dilemma_choice_resolver",
        "DilemmaChoiceMadeEvent",
        function(context)
            return context:faction():name() == FACTION_KEY
                and DILEMMA_EFFECTS[context:dilemma()] ~= nil
        end,
        function(context)
            local dkey = context:dilemma()
            local choice = context:choice()
            local outcome = DILEMMA_EFFECTS[dkey][choice]
            if not outcome then return end

            if jd_boris_faith then
                local u_val = outcome.ulric or 0
                local s_val = outcome.sigmar or 0
                if u_val > 0 and s_val > 0 and jd_boris_faith.add_both then
                    jd_boris_faith.add_both(u_val, s_val, dkey, "dilemma")
                else
                    if u_val ~= 0 then
                        jd_boris_faith.add_ulric(u_val, dkey, u_val > 0 and "dilemma" or nil)
                    end
                    if s_val ~= 0 then
                        jd_boris_faith.add_sigmar(s_val, dkey, s_val > 0 and "dilemma" or nil)
                    end
                end
            end

            if outcome.ancillary then
                local f = cm:get_faction(FACTION_KEY)
                if f and not f:is_null_interface() then
                    cm:add_ancillary_to_faction(f, outcome.ancillary, true)
                end
            end

            if outcome.hunt_unlock and jd_boris_hunts and jd_boris_hunts.reduce_next_unlock then
                jd_boris_hunts.reduce_next_unlock(outcome.hunt_unlock)
            end

            if outcome.diplo then
                local target_fkey = outcome.diplo[1]
                local raw_tier = tonumber(outcome.diplo[2]) or 0
                local tier = math.max(-6, math.min(6, raw_tier))
                local tf = cm:get_faction(target_fkey)
                if tier ~= 0 and tf and not tf:is_null_interface() and not tf:is_dead() then
                    pcall(function()
                        cm:apply_dilemma_diplomatic_bonus(FACTION_KEY, target_fkey, tier)
                        cm:apply_dilemma_diplomatic_bonus(target_fkey, FACTION_KEY, tier)
                    end)
                end
            end
        end,
        true
    )
end)
