-- =============================================================================
-- Court of the White Wolf: Middenland Overhaul (v6.0)
-- Frontend Character Select: Boris Todbringer Lore Blurb Only
--
-- Faction Effects (Court of the White Wolf, Ulric vs. Sigmar, Hunts of the
-- White Wolf) are now registered 100% natively in the DB tables:
--   * db/effects_tables/jd_boris_expansion
--   * db/effect_bundles_to_effects_junctions_tables/jd_boris_expansion
--     (bound to wh3_dlc29_lord_trait_emp_boris)
-- so they fade in alongside Boris's vanilla DLC29 effects with native green
-- formatting, icons, hover tooltips, and zero Lord Effects overlap.
-- =============================================================================

local BORIS_LORE =
	"From atop the windswept crag of the Fauschlag, Graf Boris Todbringer holds " ..
	"the frozen northern marches against Beastmen, Norscan raiders, and the " ..
	"creeping dark of the Drakwald\226\128\148unyielding in his devotion to Ulric " ..
	"and the survival of the Empire."

local function is_boris_selected(root)
	if not root then return false end
	local ok, result = pcall(function()
		local function scan(parent, depth)
			if not parent or depth > 9 then return false end
			local count = parent:ChildCount()
			for i = 0, count - 1 do
				local child = UIComponent(parent:Find(i))
				if child and child:Visible() then
					local id = child:Id() or ""
					local txt = child:GetStateText() or ""
					if txt ~= "" and (id == "dy_name" or id == "lord_name" or id == "faction_name"
						or id == "tx_lord_name" or id == "tx_faction_name" or id == "label_lord_name"
						or id == "dy_faction_name" or id == "selected_lord_name"
						or string.find(id, "name")
						or string.find(id, "title")) then
						local low = string.lower(txt)
						if string.find(low, "todbringer")
							or string.find(low, "grand duchy of middenland") then
							return true
						end
					end
					if scan(child, depth + 1) then return true end
				end
			end
			return false
		end
		return scan(root, 0)
	end)
	return ok and result == true
end

local function apply_boris_lore(root)
	if not root then return end
	if not is_boris_selected(root) then return end

	pcall(function()
		local function find_desc(parent, depth)
			if not parent or depth > 10 then return nil end
			local count = parent:ChildCount()
			for i = 0, count - 1 do
				local child = UIComponent(parent:Find(i))
				if child and child:Visible() then
					local id = child:Id() or ""
					if id == "dy_description" or id == "lord_description" or id == "tx_description"
						or id == "description_text" or id == "dy_flavour" or id == "flavour_text"
						or id == "dy_lord_description" then
						local txt = child:GetStateText() or ""
						if txt ~= "" or id == "dy_description" or id == "lord_description" then
							return child
						end
					end
					local found = find_desc(child, depth + 1)
					if found then return found end
				end
			end
			return nil
		end

		local desc = find_desc(root, 0)
		if desc then
			local cur = desc:GetStateText() or ""
			if cur ~= BORIS_LORE then
				desc:SetStateText(BORIS_LORE)
			end
		end
	end)
end

local function schedule_lore_sync()
	local root = core:get_ui_root()
	apply_boris_lore(root)
	if real_timer and real_timer.register_singleshot then
		real_timer.register_singleshot("jd_boris_fe_lore_sync_1", 150)
		real_timer.register_singleshot("jd_boris_fe_lore_sync_2", 450)
	end
end

core:add_listener(
	"jd_boris_fe_ui_created",
	"FrontendScreenTransition",
	true,
	function()
		schedule_lore_sync()
	end,
	true
)

core:add_listener(
	"jd_boris_fe_click",
	"ComponentLClickUp",
	true,
	function()
		schedule_lore_sync()
	end,
	true
)

core:add_listener(
	"jd_boris_fe_timer",
	"RealTimeTrigger",
	function(context)
		local s = context.string
		return s == "jd_boris_fe_lore_sync_1" or s == "jd_boris_fe_lore_sync_2"
	end,
	function()
		apply_boris_lore(core:get_ui_root())
	end,
	true
)
