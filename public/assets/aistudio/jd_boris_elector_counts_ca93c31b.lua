local faction_key = "wh_main_emp_middenland"
local log_prefix = "[JD Boris Elector Counts] "

out(log_prefix .. "Script loaded")

cm:add_first_tick_callback(function()
    if cm:get_campaign_name() ~= "main_warhammer" then
        return
    end

    local faction = cm:get_faction(faction_key)
    if not faction or faction:is_null_interface() or not faction:is_human() then
        return
    end

    if type(empire_politics_events) ~= "table" then
        out(log_prefix .. "ERROR: empire_politics_events is unavailable")
        return
    end

    if not empire_politics_events[faction_key] then
        empire_politics_events[faction_key] = {
            {
                key = "politics",
                turns_to_trigger = 7,
                turn_restriction = 5,
                cooldown = 2
            },
            {
                key = "invasion",
                turns_to_trigger = 20,
                turn_restriction = 10,
                cooldown = 5
            },
            {
                key = "civil_war",
                turns_to_trigger = 30,
                turn_restriction = 15,
                cooldown = 10
            }
        }
        out(log_prefix .. "Middenland event schedule added")
    end

    if type(empire_prestige) == "table"
        and type(empire_prestige.factions) == "table" then

        local already_present = false
        for _, key in ipairs(empire_prestige.factions) do
            if key == faction_key then
                already_present = true
                break
            end
        end

        if not already_present then
            table.insert(empire_prestige.factions, faction_key)
        end
    end

    out(log_prefix .. "Politics feature available: "
        .. tostring(cm:faction_has_campaign_feature(faction_key, "politics")))
end)