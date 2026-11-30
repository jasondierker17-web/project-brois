================================================================================
  THE NORTHERN EMPEROR — COURT OF THE WHITE WOLF (v11.12 DECREE ICONS & HELP)
  Target Pack: 00_jd_boris_elector_counts.pack  (RPFM v5)
  Complete 115-file build: 92 Step-1 Pack Assets + 20 Step-2 DB Tables + Ref TSV
================================================================================

YOUR movies/eventpics/emp/*.ca_vp8 FILES ARE 100% PRESERVED!
  "01_DRAG_INTO_PACK_ROOT" ONLY contains ui/, script/, and text/.
  Using RPFM "Add -> Add Folder..." NEVER deletes or overwrites your pack's
  movies/eventpics/emp/*.ca_vp8 folder.

--------------------------------------------------------------------------------
QUICK PATCH IF YOU ALREADY IMPORTED v11.11 (12 NEW ICONS + HELP PAGE + 1 TSV)
--------------------------------------------------------------------------------
1. Right-click pack root -> Add -> Add Folder... -> select "01_DRAG_INTO_PACK_ROOT":
     - Adds 12 new uniform 64x64 antique bronze-parchment Decree icons in
       ui/skins/default/jd_decree_icon_{stride,favour,watch,charter,levy,
       judgement,aid,requisition,pact,halt,claim,kneel}.png matching Row 5.
     - Updates script/campaign/mod/jd_boris_decrees_rework.lua with the reworked
       Boris-only "Court of the White Wolf" Help Page drawer (Karl Franz's
       "Electoral Machinations" Help Page stays 100% vanilla).
2. Press Ctrl+Shift+I -> import ONLY:
     - 02_IMPORT_TSV_IN_RPFM/db/rituals_tables/jd_boris_decrees.tsv
       (points Decrees 1-12 to the 12 new bespoke icons).
3. Save (Ctrl+S) -> RPFM Diagnostics reports 0 Errors, 0 Warnings!


================================================================================
  FULL 2-STEP RPFM v5 IMPORT GUIDE (FRESH INSTALL OR FULL UPDATE)
================================================================================

STEP 1 — ADD FOLDER (83 PNG32 Textures + 2 UI XMLs + 6 Lua Scripts + Binary .loc)
  1. Open 00_jd_boris_elector_counts.pack in RPFM v5 (keeping your movies/ folder).
  2. Delete these retired legacy files from your pack if still present:
       - script/campaign/mod/jd_boris_machinations_ui.lua
       - ui/frontend ui/jd_boris_fe_mechanics.twui.xml
       - ui/campaign ui/jd_boris_khazrak_speaker.twui.xml
       - ui/skins/default/jd_tooltip_eye.png
  3. Right-click pack root -> Add -> Add Folder...
  4. Select the extracted "01_DRAG_INTO_PACK_ROOT" folder and accept overwrite.
     This installs/updates all 92 pack files automatically (never touches movies/):
       - 67 bespoke PNG32 UI textures in ui/skins/default/jd_*.png
         (2 forged-iron & brass Faith frames, 14 Faith state dioramas, 4 segment
          fills, 1 badge plaque, 4 sculpted CA antique-gold tab relief icons,
          15 uniform antique bronze-parchment Decree icons, 7 muted Hunt cards,
          4 Tab backdrops, 16 Tab-4 dossier & full-color event illustrations)
       - 16 sepia-graded post-movie stills in ui/eventpics/emp/jd_middenland_ev_*.png
         (matches the browned 1.06x .ca_vp8 end-frame so events never snap back
          to full color & guarantees 0 RPFM FileNotFound warnings)
       - ui/campaign ui/dlc25_electoral_machinations.twui.xml
       - ui/campaign ui/jd_middenland_faith_hud.twui.xml
       - script/frontend/mod/jd_boris_frontend_ui.lua
       - script/campaign/mod/jd_boris_elector_counts.lua
       - script/campaign/mod/jd_boris_decrees_rework.lua
       - script/campaign/mod/jd_boris_ulric_vs_sigmar.lua
       - script/campaign/mod/jd_boris_monster_hunts.lua
       - script/campaign/mod/jd_boris_dilemmas.lua
       - text/db/!!_jd_boris_expansion__.loc  (1,121 entries, UTF-16LE binary)

STEP 2 — IMPORT THE 20 DB TABLES IN RPFM (ALIGNED TO EXACT PACK SUBTABLE NAMES)
  Import via Ctrl+Shift+I from "02_IMPORT_TSV_IN_RPFM/db/...":

  --- EMPIRE POLITICS + BORIS DECREES MEMBERSHIP (BOTH ROWS PRESERVED!) ---
     1. db/campaign_group_members_tables/jd_boris_elector_counts.tsv                  (2 rows)
     2. db/campaign_group_member_criteria_factions_tables/jd_boris_elector_counts.tsv (2 rows)

  --- NATIVE TOOLTIPS & 15-DECREE DB TABLES (5x3 GRID) ---
     3. db/effects_additional_tooltip_details_tables/jd_boris_decrees.tsv             (3 rows)
     4. db/campaign_groups_tables/jd_boris_decrees.tsv                                (1 row)
     5. db/campaign_group_rituals_tables/jd_boris_decrees.tsv                         (15 rows)
     6. db/resource_costs_tables/jd_boris_decrees.tsv                                 (10 rows)
     7. db/resource_cost_pooled_resource_junctions_tables/jd_boris_decrees.tsv        (10 rows)
     8. db/ritual_payloads_tables/jd_boris_decrees.tsv                                (15 rows)
     9. db/ritual_payload_effect_bundles_tables/jd_boris_decrees.tsv                  (15 rows)
    10. db/rituals_tables/jd_boris_decrees.tsv                                        (15 rows)

  --- EXPANDED EFFECT BUNDLES, EFFECTS & JUNCTIONS ---
    11. db/effect_bundles_tables/jd_boris_expansion.tsv                               (52 rows)
    12. db/effects_tables/jd_boris_expansion.tsv                                      (47 rows)
    13. db/effect_bundles_to_effects_junctions_tables/jd_boris_expansion.tsv          (109 rows)

  --- MISSIONS, 28 DILEMMAS & 28 NATIVE MOVIE INCIDENTS ---
    14. db/missions_tables/jd_boris_expansion.tsv                                     (7 rows)
    15. db/dilemmas_tables/jd_boris_expansion.tsv                                     (28 rows)
    16. db/cdir_events_dilemma_option_junctions_tables/jd_boris_expansion.tsv         (56 rows)
    17. db/cdir_events_dilemma_choice_details_tables/jd_boris_expansion.tsv           (85 rows)
    18. db/cdir_events_dilemma_payloads_tables/jd_boris_expansion.tsv                 (116 rows)
    19. db/incidents_tables/jd_boris_expansion.tsv                                    (28 rows — NEW v11.7)
    20. db/cdir_events_incident_option_junctions_tables/jd_boris_expansion.tsv        (56 rows — NEW v11.7)

  Save the pack (Ctrl+S) and run RPFM Diagnostics -> 0 Errors, 0 Warnings!
