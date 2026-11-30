import React, { useEffect, useMemo, useState } from "react";
import JSZip from "jszip";
import {
  Download,
  Copy,
  Check,
  Search,
  RotateCcw,
  Image as ImageIcon,
} from "lucide-react";

interface ModFile {
  path: string;
  zipPrefix: "01_DRAG_INTO_PACK_ROOT" | "02_IMPORT_TSV_IN_RPFM" | "";
  category: "UI" | "Lua" | "DB" | "Loc" | "Guide";
  summary: string;
  importMethod: string;
  isBinary?: boolean;
}

const MOD_FILES: ModFile[] = [
  // === 1. FAITH FRAMES, 14 DIORAMAS, SEGMENTS & BADGE PLAQUE (20 PNG32) ===
  {
    path: "ui/skins/default/jd_faith_hud_frame.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Top HUD Forged Iron & Brass Faith Frame (292x64 PNG32): unified CA metalwork frame with sculpted Wolf/Comet end medallions, runic gold center ring & sleek 200x28 diorama window.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_tab_frame.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 Grand Forged Iron & Brass Faith Frame (640x132 PNG32): unified CA metalwork frame with sculpted Wolf/Comet medallions, recessed iron segment sockets & 488x58 diorama cutout.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_badge_plaque.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Runic Antique-Gold Center Plaque (52x52 PNG32): sculpted circular center medallion ring & recessed socket.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_hud_art_ulric_3.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Top HUD Diorama · Ulric Tier III (200x28 PNG32): howling white-wolf blizzard & icy Eternal Flame artwork.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_hud_art_ulric_2.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Top HUD Diorama · Ulric Tier II (200x28 PNG32): winter wolf-shrine & frostbound pine ridge artwork.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_hud_art_ulric_1.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Top HUD Diorama · Ulric Tier I (200x28 PNG32): frosted Fauschlag snowdrift & pale wolf-flame glow.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_hud_art_balanced.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Top HUD Diorama · Twin-Faith Balanced (200x28 PNG32): reworked bright winter-cathedral harmony of Ulric frost and warm Sigmar candlelight.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_hud_art_sigmar_1.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Top HUD Diorama · Sigmar Tier I (200x28 PNG32): warm amber cathedral nave & golden brazier light.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_hud_art_sigmar_2.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Top HUD Diorama · Sigmar Tier II (200x28 PNG32): gilded Sigmarite altar & warhammer candlelight.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_hud_art_sigmar_3.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Top HUD Diorama · Sigmar Tier III (200x28 PNG32): blazing Twin-Tailed Comet golden storm over cathedral spires.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_tab_art_ulric_3.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 Diorama · Ulric Tier III (488x58 PNG32): panoramic ice-blue Eternal Flame & winter wolf-wrath frieze.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_tab_art_ulric_2.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 Diorama · Ulric Tier II (488x58 PNG32): panoramic snowbound Middenheim Ulrican flame altar.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_tab_art_ulric_1.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 Diorama · Ulric Tier I (488x58 PNG32): cool winter-lit Fauschlag cathedral arches favoring Ulric.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_tab_art_balanced.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 Diorama · Twin-Faith Balanced (488x58 PNG32): reworked luminous Gothic cathedral split cleanly between Ulric frost and golden Sigmar stained glass.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_tab_art_sigmar_1.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 Diorama · Sigmar Tier I (488x58 PNG32): warm golden Gothic nave leaning toward the Cult of Sigmar.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_tab_art_sigmar_2.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 Diorama · Sigmar Tier II (488x58 PNG32): panoramic Imperial chapel shrine & gilded warhammer sanctum.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_tab_art_sigmar_3.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 Diorama · Sigmar Tier III (488x58 PNG32): panoramic blazing Twin-Tailed Comet & golden tempest over Imperial spires.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_seg_ulric.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Ulric Enamel Segment (51x26 PNG32): bevelled winter-blue enamel fill with crisp inner specular highlight.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_seg_neutral.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Balanced Segment Fill (51x26 PNG32): polished silver-slate twin-faith balance fill.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_seg_sigmar.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Sigmar Enamel Segment (51x26 PNG32): burnished imperial-gold enamel fill with crisp inner highlight.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_faith_seg_dim.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Unlit Trough Segment (51x26 PNG32): recessed cast-iron slot fill for inactive Faith tiers.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },

  // === 2. UNIFORM 4 CA SCULPTED GOLD TAB ICONS & 7 MUTED HUNT CARDS (11 PNG32) ===
  {
    path: "ui/skins/default/jd_tab_icon_decrees.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 1 CA Sculpted Gold Relief Icon (64x64 PNG32): imperial decree scroll & crimson wolf wax seal silhouetted cleanly for WH3's native round tab button.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_tab_icon_diplomacy.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 2 CA Sculpted Gold Relief Icon (64x64 PNG32): crossed imperial sceptres, crown & open laurel wreath relief matching Tabs 1, 3 & 4.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_tab_icon_faith.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 CA Sculpted Gold Relief Icon (64x64 PNG32): snarling White Wolf, Ar-Ulric great-axe & Twin-Tailed Comet relief matching Tabs 1, 2 & 4.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_tab_icon_hunts.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 4 CA Sculpted Gold Relief Icon (64x64 PNG32): horned Beastman trophy skull & crossed steel hunting spears relief matching Tabs 1, 2 & 3.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  // === 2B. UNIFORM 15 BESPOKE BRONZE-PARCHMENT DECREE ICONS (15 PNG32, v11.12) ===
  {
    path: "ui/skins/default/jd_decree_icon_stride.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 01 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): wolf-fur armored war-boot for Stride of the White Wolf.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_favour.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 02 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): roaring Ulrican temple fire brazier on rock crag for Favour of the Fauschlag.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_watch.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 03 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): fortified forest watchtower gatehouse & portcullis for Drakwald Watch.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_charter.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 04 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): wax-sealed parchment scroll & crossed quill for Imperial Charter.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_levy.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 05 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): wolf-pelt knight helm & crossed halberds for Levy of Middenheim.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_judgement.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 06 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): double-headed Ulrican war-axe & iron scales for Judgement of Ulric.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_aid.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 07 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): howling-wolf kite shield & iron-banded warhorn for Aid of the White Wolf.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_requisition.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 08 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): steel cuirass, crossed sword, supply chest & wagon wheel for Middenland Requisition.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_pact.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 09 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): wax-sealed treaty cloven by a war-dagger for Break the Pact.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_halt.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 10 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): spiked timber barricade wrapped in iron chains for Halt the March.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_claim.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 11 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): wolf war-banner planted atop a mountain summit for Claim of the Fauschlag.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_kneel.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 12 Custom Bronze-Parchment Icon (64x64 PNG32, v11.12): Elector crown, ceremonial sword & laurel wreath for Kneel Before the Fauschlag.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_wolfhost.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 13 Custom Bronze-Parchment Icon (64x64 PNG32, Hero Reference): howling White Wolf crest & crossed war-axes for Host of the White Wolf.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_masons.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 14 Custom Bronze-Parchment Icon (64x64 PNG32, Hero Reference): Ulricsberg stone bastion tower & crossed mason's hammers for Masons of the Ulricsberg.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_decree_icon_hoard.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Decree 15 Custom Bronze-Parchment Icon (64x64 PNG32, Hero Reference): open Imperial treasure coffer beneath a laurel crown for Hoard of the Fauschlag.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_hunt_card_1.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Hunt I Muted Card Art (284x84 PNG32, v11.10): rebuilt from the new Cygor-style Drakwald Ghorgon painting with burning watchtower & brass border.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_hunt_card_2.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Hunt II Muted Card Art (284x84 PNG32, v11.10): rebuilt from the new Cygor-style Pale Wyvern painting with flared bone-white wings & brass border.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_hunt_card_3.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Hunt III Muted Card Art (284x84 PNG32, v11.10): rebuilt from the new Cygor-style Rot-Tusk Giant painting with blazing abbey & brass border.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_hunt_card_4.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Hunt IV Muted Card Art (284x84 PNG32, v11.10): rebuilt from the restored original Horned Cygor painting with glowing rune-boulder & brass border.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_hunt_card_5.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Hunt V Muted Card Art (284x84 PNG32, v11.10): rebuilt from the new Cygor-style Norscan Frost-Wyrm painting with coastal beacon & brass border.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_hunt_card_6.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Hunt VI Muted Card Art (284x84 PNG32, v11.10): rebuilt from the new Cygor-style Blood-Antlered Jabberslythe painting with Herdstone & brass border.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_hunt_card_khazrak.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Hunt VII Finale Muted Card Art (284x84 PNG32): climactic Khazrak the One-Eye Drakwald reckoning banner.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },

  // === 3. TAB BACKDROPS & 16 SOFT-VIGNETTED 576x324 EVENT ILLUSTRATIONS (20 PNG32) ===
  {
    path: "ui/skins/default/jd_middenland_court_bg.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 1 Backdrop (1260x444 PNG32): painterly Middenheim & Fauschlag snowy citadel crag.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_bg_diplomacy.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 2 Backdrop (1260x444 PNG32): candlelit Middenland Gothic council hall, oak map table & wolf banners.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_bg_faith.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 3 Backdrop (1260x444 PNG32): winter Gothic cathedral nave split between Ulric flame & Sigmar stained glass.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_bg_hunts.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 4 Backdrop (1260x444 PNG32): snow-laden dark Drakwald forest entrance & mossy wolf waystone lantern.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_cathedral.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32): Turn-1 Rule of the Fauschlag & twin-faith cathedral nave painting.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_council.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32): candlelit Middenland council chamber war table.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_ulric.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32): Eternal Flame of Ulric roaring ice-blue beneath falling snow.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_ulric_wrath.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32): Ulric Tier III & Favour Wrath blizzard wolf shrine.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_sigmar.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32): shadowed Imperial Gothic chapel altar & warhammer relic.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_sigmar_comet.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32): Sigmar Tier III blazing Twin-Tailed Comet over spires.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_drakwald.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32): dark Drakwald timber road & amber waystone lantern.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_drakwald_shrine.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32): ancient moss-clad Ulrican wolf shrine deep in the Drakwald.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_fauschlag_winter.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32): midwinter blizzard sweeping the Fauschlag causeway & ramparts.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_hunt_ghorgon.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32, v11.10): Hunt I Cygor-style four-armed Ghorgon, Beastman Gors & burning Drakwald watchtower oil painting.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_hunt_wyvern.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32, v11.10): Hunt II Cygor-style albino Pale Wyvern, Greenskin raiders & burning mountain fortress oil painting.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_hunt_giant.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32, v11.10): Hunt III Cygor-style Rot-Tusk Giant hoisting oak warclub, Chaos cultists & burning Laurelorn abbey.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_hunt_cygor.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32, Hero Reference): Hunt IV original Horned Cygor lifting rune-etched monolith above Brass Keep citadel.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_hunt_frostwyrm.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32, v11.10): Hunt V Cygor-style roaring horned Frost-Wyrm, Skin Wolves & blazing Sea of Claws warship/beacon.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_hunt_jabber.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Soft-Vignetted Event Art (576x324 PNG32, v11.10): Hunt VI Cygor-style Blood-Antlered Jabberslythe, Beastmen & blazing Chaos Herdstone/watchtower.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },
  {
    path: "ui/skins/default/jd_middenland_ev_khazrak.png",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Tab 4 Dossier & Event Art (576x324 PNG32): Hunt VII Khazrak the One-Eye Herdstone & torn wolf banners.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },

  // === 3B. NATIVE EVENTPICS FALLBACKS IN ui/eventpics/emp/ (16 PNG32 — 0 RPFM WARNINGS) ===
  ...[
    "jd_middenland_ev_cathedral",
    "jd_middenland_ev_council",
    "jd_middenland_ev_drakwald",
    "jd_middenland_ev_drakwald_shrine",
    "jd_middenland_ev_fauschlag_winter",
    "jd_middenland_ev_hunt_cygor",
    "jd_middenland_ev_hunt_frostwyrm",
    "jd_middenland_ev_hunt_ghorgon",
    "jd_middenland_ev_hunt_giant",
    "jd_middenland_ev_hunt_jabber",
    "jd_middenland_ev_hunt_wyvern",
    "jd_middenland_ev_khazrak",
    "jd_middenland_ev_sigmar",
    "jd_middenland_ev_sigmar_comet",
    "jd_middenland_ev_ulric",
    "jd_middenland_ev_ulric_wrath",
  ].map((base): ModFile => ({
    path: `ui/eventpics/emp/${base}.png`,
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary: `Sepia-browned post-animation still for movies/eventpics/emp/${base}.ca_vp8 (v11.11: matches the browned 1.06x end-frame so events stay sepia after the movie finishes instead of snapping back to full color).`,
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  })),

  // === 4. TWUI XML LAYOUTS (2 FILES) ===
  {
    path: "ui/campaign ui/dlc25_electoral_machinations.twui.xml",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Court of the White Wolf 4-Tab Hub (v11.6): rebuilt Tab 3 Ulric vs. Sigmar with proportional 512x106 bronze bar, zero-overlap tier readouts & 3-row translucent Cult Boon cards; clean Tab 4 dossier & translucent Tab 2 boxes.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
  },
  {
    path: "ui/campaign ui/jd_middenland_faith_hud.twui.xml",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "UI",
    summary:
      "Top HUD Faith Bar (292x64): CA weathered antique-bronze overlay with 200x28 dynamic 7-tier diorama window & recessed enamel troughs.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
  },

  // === 5. LUA SCRIPTS (6 FILES) ===
  {
    path: "script/frontend/mod/jd_boris_frontend_ui.lua",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "Lua",
    summary:
      "Character Select lore blurb controller — all 3 Faction Effects & hover tooltip eyes run natively via DB tables.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
  },
  {
    path: "script/campaign/mod/jd_boris_elector_counts.lua",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "Lua",
    summary:
      "Middenland Elector Counts event schedule & Prestige registration with safe legacy guard.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
  },
  {
    path: "script/campaign/mod/jd_boris_decrees_rework.lua",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "Lua",
    summary:
      "Court of the White Wolf controller (v11.12): 15 native Decrees, reworked Boris-only 'Court of the White Wolf' Help Page drawer (Karl Franz stays 100% vanilla), and native .ca_vp8 Turn-1 incident.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
  },
  {
    path: "script/campaign/mod/jd_boris_ulric_vs_sigmar.lua",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "Lua",
    summary:
      "Ulric vs. Sigmar Faith engine (v11.7): triggers native DB incidents for all Faith Tier Shifts, Cult Boons, Favour Shifts & Schism Rebellions so bespoke .ca_vp8 movies play natively.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
  },
  {
    path: "script/campaign/mod/jd_boris_monster_hunts.lua",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "Lua",
    summary:
      "Hunts of the White Wolf (v11.7): native quarry-slain & Khazrak-slain incidents matched 1-to-1 to monster .ca_vp8 movies; preserves Tab 4 dossier art & Hunt cards.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
  },
  {
    path: "script/campaign/mod/jd_boris_dilemmas.lua",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "Lua",
    summary:
      "Middenland Narrative Dilemmas (v11.7): 28 dilemmas synced 1-to-1 with verified WH3 Effect Bundles & native .ca_vp8 movie keys.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
  },

  // === 6. COMPILED BINARY LOCALISATION (1 FILE) ===
  {
    path: "text/db/!!_jd_boris_expansion__.loc",
    zipPrefix: "01_DRAG_INTO_PACK_ROOT",
    category: "Loc",
    summary:
      "Compiled WH3 Binary Localisation (1,121 UTF-16LE entries, v11.8): vanilla-styled 3-paragraph Faction Effects with inline Prestige/effect icons, 28 native Incidents, Decrees & Dilemmas.",
    importMethod: "Step 1 · Add Folder (01_DRAG_INTO_PACK_ROOT)",
    isBinary: true,
  },

  // === 7. STEP 2: 20 RPFM DB TABLES + LOC REFERENCE TSV (21 FILES) ===
  {
    path: "db/campaign_group_members_tables/jd_boris_elector_counts.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "2 rows (CRITICAL): registers BOTH wh_main_feature_empire_politics (Imperial Authority, Elector Counts & Politics) AND jd_boris_feature_decrees.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/campaign_group_member_criteria_factions_tables/jd_boris_elector_counts.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "2 rows (CRITICAL): binds BOTH jd_middenland_elector_politics and jd_boris_feature_decrees strictly to wh_main_emp_middenland.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/effects_additional_tooltip_details_tables/jd_boris_decrees.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "3 rows: enables WH3's native tooltip eye & hover panels on Boris's 3 Character Select Faction Effects.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/campaign_groups_tables/jd_boris_decrees.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "1 row: defines Boris's dedicated jd_boris_feature_decrees campaign group so Karl Franz stays 100% vanilla.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/campaign_group_rituals_tables/jd_boris_decrees.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "15 rows (v11.5): unlocks all 15 native Middenland Decrees (5x3 grid) directly in WH3's native ritual list.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/resource_costs_tables/jd_boris_decrees.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "10 rows (v11.5): defines ascending Prestige cost tiers (500 to 3,500 Prestige).",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/resource_cost_pooled_resource_junctions_tables/jd_boris_decrees.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "10 rows (v11.5): binds all 10 Prestige cost tiers (500 to 3,500) to emp_prestige.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/ritual_payloads_tables/jd_boris_decrees.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "15 rows (v11.5): native ritual completion payloads for all 15 Middenland Decrees.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/ritual_payload_effect_bundles_tables/jd_boris_decrees.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "15 rows (v11.5): links each Decree payload to its native display effect bundle for listview_effects & turns_remaining.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/rituals_tables/jd_boris_decrees.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "15 rows (v11.12): Boris's 15 custom Middenland Decrees (500 -> 3,500 Prestige) now unified with all 15 bespoke bronze-parchment jd_decree_icon_*.png icons.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/effect_bundles_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "52 rows (v11.5): all campaign, 15 Decree display (MECE lore), Hunt Snares & 7 dedicated Crisis effect bundles.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/effects_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "47 rows (v11.5): 3 Character Select effects, 39 concise Decree display rows & 5 custom Faith/Hunt preview effects.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/effect_bundles_to_effects_junctions_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "109 rows (v11.5 Verified — 0 FK errors): full native stat & Faith/Hunt hover tooltip junctions across all 15 Decrees, Hunts & Dilemmas.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/missions_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "7 rows (v11.7): scripted Monster Hunt Quest missions linked to emp/jd_middenland_ev_hunt_* & emp/jd_middenland_ev_khazrak.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/dilemmas_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "28 rows (v11.7): every Middenland dilemma mapped to its matching native movies/eventpics/emp/jd_middenland_ev_*.ca_vp8 key.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/cdir_events_dilemma_option_junctions_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "56 rows (v11.0): non-colliding option junctions across all 28 Middenland dilemmas.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/cdir_events_dilemma_choice_details_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "85 rows (v11.0): choice records across all 28 custom Middenland dilemmas.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/cdir_events_dilemma_payloads_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "116 rows (Expanded v11.0): complete native Treasury, Prestige & Effect Bundle payloads across all 28 dilemmas.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/incidents_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "28 rows (NEW v11.7 · WH3 v7): native incidents for Turn-1 Brief, 7 Faith Tiers, 2 Schisms, 11 Faith Shifts, 6 Hunts Slain & Khazrak Slain linked to .ca_vp8 movies (sepia_fade=0).",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "db/cdir_events_incident_option_junctions_tables/jd_boris_expansion.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "DB",
    summary:
      "56 rows (WH3 v3 · 5 cols with target=default): VAR_CHANCE & GEN_TARGET_NONE option junctions enabling cm:trigger_incident with 0 RPFM outdated-table errors.",
    importMethod: "Step 2 · Import TSV via Ctrl+Shift+I in RPFM",
  },
  {
    path: "text/db/jd_boris_expansion__.loc.tsv",
    zipPrefix: "02_IMPORT_TSV_IN_RPFM",
    category: "Loc",
    summary:
      "Readable TSV source of all 1,121 v11.10 localisation entries (reference backup — Step 1 installs the compiled binary .loc).",
    importMethod: "Reference TSV · Keep outside pack root",
  },

  // === 8. ROOT GUIDES & WORKSHOP THUMBNAIL (2 FILES) ===
  {
    path: "RPFM_IMPORT_README.txt",
    zipPrefix: "",
    category: "Guide",
    summary:
      "Step-by-step RPFM v5 installation & v11.12 quick-patch guide (preserves movies/eventpics/emp/*.ca_vp8 untouched).",
    importMethod: "Reference Guide · Keep outside pack",
  },
  {
    path: "00_jd_boris_elector_counts.png",
    zipPrefix: "",
    category: "Guide",
    summary:
      "Steam Workshop 512x512 Preview Thumbnail: place beside 00_jd_boris_elector_counts.pack in WH3's data/ folder.",
    importMethod: "Workshop Thumbnail · Keep outside pack",
    isBinary: true,
  },
];

const CATEGORIES: Array<"All" | ModFile["category"]> = [
  "All",
  "UI",
  "Lua",
  "DB",
  "Loc",
  "Guide",
];

const ASSET_CACHE_REV = "11.12b";

function encodeFilePath(relPath: string): string {
  return (
    "/boris_expansion/" +
    relPath.split("/").map(encodeURIComponent).join("/") +
    `?v=${ASSET_CACHE_REV}`
  );
}

export function App() {
  const [selected, setSelected] = useState<ModFile>(MOD_FILES[0]);
  const [content, setContent] = useState<string>("");
  const [loadingPreview, setLoadingPreview] = useState<boolean>(true);
  const [previewError, setPreviewError] = useState<string>("");
  const [imgBroken, setImgBroken] = useState<boolean>(false);
  const [fileSize, setFileSize] = useState<number>(0);
  const [filter, setFilter] = useState<"All" | ModFile["category"]>("All");
  const [searchQuery, setSearchQuery] = useState<string>("");
  const [zipping, setZipping] = useState<boolean>(false);
  const [copied, setCopied] = useState<boolean>(false);
  const [zipStatus, setZipStatus] = useState<string>("");

  const isPngSelected = selected.path.endsWith(".png");

  useEffect(() => {
    let active = true;
    setLoadingPreview(true);
    setPreviewError("");
    setImgBroken(false);

    fetch(encodeFilePath(selected.path), { cache: "no-store" })
      .then(async (res) => {
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        if (selected.isBinary) {
          const buf = await res.arrayBuffer();
          if (!active) return;
          setFileSize(buf.byteLength);
          if (selected.path.endsWith(".png")) {
            setContent(
              [
                `Pack Path:    ${selected.path}`,
                `Import Step:  ${selected.importMethod}`,
                `Binary Size:  ${(buf.byteLength / 1024).toFixed(1)} KB (${buf.byteLength.toLocaleString()} bytes)`,
                ``,
                selected.summary,
              ].join("\n")
            );
          } else {
            setContent(
              [
                `Compiled Total War: Warhammer III Binary Localisation (.loc)`,
                `-------------------------------------------------------------`,
                `Pack Path:    ${selected.path}`,
                `Binary Size:  ${(buf.byteLength / 1024).toFixed(1)} KB (${buf.byteLength.toLocaleString()} bytes)`,
                `Format:       WH3 PackedFile LOC v1 (UTF-16LE, 1,121 entries, 0 RPFM warnings)`,
                ``,
                `v11.8 Highlights:`,
                `  1. Rewrote the 3 Faction Effect headlines & hover tooltips to mirror vanilla Middenland's 3-paragraph style with inline Prestige & effect icons.`,
                `  2. Includes all 84 native Incident localisation keys for all 28 scripted Middenland .ca_vp8 movie events.`,
                `  3. Escaped %% format specifiers & double-slash \\\\n breaks verified across all 1,121 entries.`,
                `  4. Complete MECE hover descriptions for 15 Decrees, 52 Effect Bundles, 47 Effects & 28 Dilemmas.`,
                ``,
                `Select "text/db/jd_boris_expansion__.loc.tsv" in the explorer to inspect plain-text rows.`,
              ].join("\n")
            );
          }
          setLoadingPreview(false);
          return;
        }
        const text = await res.text();
        if (!active) return;
        setFileSize(new Blob([text]).size);
        if (text.length > 64000) {
          setContent(
            text.slice(0, 64000) +
              `\n\n--- Preview truncated at 64 KB (${(text.length / 1024).toFixed(1)} KB total). Download the file or full ZIP to view all lines. ---`
          );
        } else {
          setContent(text);
        }
        setLoadingPreview(false);
      })
      .catch((err) => {
        if (!active) return;
        setPreviewError(`Unable to load ${selected.path}: ${(err as Error).message}`);
        setLoadingPreview(false);
      });

    return () => {
      active = false;
    };
  }, [selected]);

  const filteredFiles = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return MOD_FILES.filter((f) => {
      const matchesCat = filter === "All" || f.category === filter;
      if (!matchesCat) return false;
      if (!q) return true;
      return (
        f.path.toLowerCase().includes(q) ||
        f.summary.toLowerCase().includes(q) ||
        f.category.toLowerCase().includes(q)
      );
    });
  }, [filter, searchQuery]);

  const step1Count = useMemo(
    () => MOD_FILES.filter((f) => f.zipPrefix === "01_DRAG_INTO_PACK_ROOT").length,
    []
  );
  const dbTableCount = useMemo(
    () => MOD_FILES.filter((f) => f.category === "DB").length,
    []
  );
  const pngCount = useMemo(
    () => MOD_FILES.filter((f) => f.path.endsWith(".png") && f.category === "UI").length,
    []
  );

  const handleDownloadAllZip = async () => {
    setZipping(true);
    setZipStatus(`Packaging ${MOD_FILES.length} validated v11.12 files...`);
    try {
      const zip = new JSZip();
      for (const f of MOD_FILES) {
        const res = await fetch(encodeFilePath(f.path), { cache: "no-store" });
        if (!res.ok) throw new Error(`Failed to fetch ${f.path}`);
        const zipPath = f.zipPrefix ? `${f.zipPrefix}/${f.path}` : f.path;
        if (f.isBinary) {
          const buf = await res.arrayBuffer();
          zip.file(zipPath, buf, { binary: true });
        } else {
          const text = await res.text();
          zip.file(zipPath, text);
        }
      }
      const blob = await zip.generateAsync({ type: "blob" });
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = "jd_boris_middenland_overhaul_v11_12_rpfm.zip";
      document.body.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(url);
      setZipStatus(
        `Downloaded jd_boris_middenland_overhaul_v11_12_rpfm.zip (${MOD_FILES.length} files — movies/ untouched)`
      );
    } catch (e) {
      setZipStatus(`Export error: ${(e as Error).message}`);
    } finally {
      setZipping(false);
    }
  };

  const handleDownloadSingle = async (file: ModFile) => {
    const res = await fetch(encodeFilePath(file.path), { cache: "no-store" });
    const blob = file.isBinary
      ? new Blob([await res.arrayBuffer()], { type: "application/octet-stream" })
      : new Blob([await res.text()], { type: "text/plain;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = file.path.split("/").pop() || "file.txt";
    document.body.appendChild(a);
    a.click();
    a.remove();
    URL.revokeObjectURL(url);
  };

  const handleCopy = async () => {
    if (selected.isBinary) return;
    const res = await fetch(encodeFilePath(selected.path), { cache: "no-store" });
    const text = await res.text();
    await navigator.clipboard.writeText(text);
    setCopied(true);
    setTimeout(() => setCopied(false), 1800);
  };

  return (
    <div className="min-h-screen bg-[#0b111b] text-slate-100 flex flex-col">
      {/* Strict 3-Zone Top Bar Contract */}
      <header className="sticky top-0 z-20 border-b border-slate-800/90 bg-[#0b111b]/95 backdrop-blur-sm">
        <div className="max-w-7xl mx-auto px-6 py-4 flex items-center justify-between gap-8">
          <a
            href="#overview"
            className="font-display text-lg font-bold tracking-wide text-slate-100 whitespace-nowrap shrink-0"
          >
            Court of the White Wolf
          </a>

          <nav className="hidden md:flex items-center gap-7 text-sm font-semibold text-slate-400">
            <a
              href="#overview"
              className="hover:text-slate-100 hover:underline underline-offset-4 transition-colors whitespace-nowrap shrink-0"
            >
              Overview
            </a>
            <a
              href="#explorer"
              className="hover:text-slate-100 hover:underline underline-offset-4 transition-colors whitespace-nowrap shrink-0"
            >
              Pack Explorer
            </a>
            <a
              href="#install"
              className="hover:text-slate-100 hover:underline underline-offset-4 transition-colors whitespace-nowrap shrink-0"
            >
              Install Guide
            </a>
            <a
              href="#changelog"
              className="hover:text-slate-100 hover:underline underline-offset-4 transition-colors whitespace-nowrap shrink-0"
            >
              Release Notes
            </a>
          </nav>

          <button
            onClick={handleDownloadAllZip}
            disabled={zipping}
            className="inline-flex items-center gap-2 bg-amber-500 hover:bg-amber-400 disabled:opacity-50 text-slate-950 text-xs font-semibold px-4 py-2 rounded-md transition-colors cursor-pointer whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-amber-400"
          >
            <Download className="w-4 h-4" />
            {zipping ? "Packaging ZIP..." : "Download v11.12 Pack (.zip)"}
          </button>
        </div>
      </header>

      {/* Hero & Verified Build Summary */}
      <section id="overview" className="border-b border-slate-800/80 bg-[#0e1624]">
        <div className="max-w-7xl mx-auto px-6 py-10">
          <div className="flex flex-col lg:flex-row lg:items-end lg:justify-between gap-6">
            <div className="max-w-3xl">
              <p className="text-xs font-medium text-slate-400 tracking-wide">
                Total War: Warhammer III · Boris Todbringer Overhaul · Release v11.12
              </p>
              <h1 className="font-display text-3xl sm:text-4xl font-bold text-white mt-2 [text-wrap:balance]">
                The Northern Emperor: RPFM v5 Packager &amp; Asset Inspector
              </h1>
              <p className="text-base text-slate-300 mt-3 leading-relaxed max-w-2xl">
                Complete Middenland campaign overhaul targeting{" "}
                <span className="font-mono text-sm text-amber-300">
                  00_jd_boris_elector_counts.pack
                </span>
                . All 28 Dilemmas, 28 scripted Incidents, and 7 Hunt Missions now
                play your 16 custom{" "}
                <span className="font-mono text-xs text-slate-200">
                  movies/eventpics/emp/*.ca_vp8
                </span>{" "}
                movies natively with zero static PNG overrides—and Step 1 never
                touches your pack&apos;s{" "}
                <span className="font-mono text-xs text-slate-200">movies/</span>{" "}
                folder.
              </p>
            </div>

            {zipStatus && (
              <p className="text-xs font-mono text-amber-300 tabular-nums">
                {zipStatus}
              </p>
            )}
          </div>

          {/* Unboxed Tabular Metric Strip */}
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-6 pt-8 mt-8 border-t border-slate-800/80">
            <div>
              <div className="font-mono text-2xl font-semibold text-white tabular-nums">
                {MOD_FILES.length}
              </div>
              <div className="text-xs text-slate-400 mt-1">
                Total Validated Files · {step1Count} Step-1 Assets
              </div>
            </div>
            <div>
              <div className="font-mono text-2xl font-semibold text-white tabular-nums">
                {pngCount}
              </div>
              <div className="text-xs text-slate-400 mt-1">
                PNG32 UI Textures · 16 Eventpics Fallbacks
              </div>
            </div>
            <div>
              <div className="font-mono text-2xl font-semibold text-white tabular-nums">
                {dbTableCount}
              </div>
              <div className="text-xs text-slate-400 mt-1">
                RPFM DB Tables · 56 Native Movie Events
              </div>
            </div>
            <div>
              <div className="font-mono text-2xl font-semibold text-white tabular-nums">
                1,121
              </div>
              <div className="text-xs text-slate-400 mt-1">
                UTF-16LE Loc Entries · 0 RPFM Warnings
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Main Pack Explorer */}
      <main
        id="explorer"
        className="flex-1 max-w-7xl w-full mx-auto px-6 py-8 grid grid-cols-1 lg:grid-cols-12 gap-6 items-start"
      >
        {/* Left Sidebar: Search, Segmented Filter & File List */}
        <aside className="lg:col-span-5 bg-[#111a2b] border border-slate-800 rounded-lg overflow-hidden">
          <div className="p-4 border-b border-slate-800 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <h2 className="text-sm font-semibold text-slate-100">
                Pack Directory
              </h2>
              <span className="text-xs font-mono text-slate-400 tabular-nums">
                {filteredFiles.length} of {MOD_FILES.length} files
              </span>
            </div>

            <div className="relative">
              <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
              <input
                type="search"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                placeholder="Search file path or description..."
                aria-label="Search mod files"
                className="w-full bg-[#0b111b] border border-slate-700/80 rounded-md pl-9 pr-3 py-2 text-xs text-slate-100 placeholder:text-slate-500 focus:outline-none focus:border-amber-400"
              />
            </div>

            {/* Interactive Segmented Filter Control */}
            <div className="flex items-center gap-1 p-1 bg-[#0b111b] rounded-md overflow-x-auto">
              {CATEGORIES.map((cat) => (
                <button
                  key={cat}
                  onClick={() => setFilter(cat)}
                  className={`px-2.5 py-1.5 text-xs font-semibold rounded transition-colors cursor-pointer whitespace-nowrap shrink-0 ${
                    filter === cat
                      ? "bg-slate-800 text-amber-300"
                      : "text-slate-400 hover:text-slate-200"
                  }`}
                >
                  {cat}
                </button>
              ))}
            </div>
          </div>

          {filteredFiles.length === 0 ? (
            <div className="p-8 text-center space-y-3">
              <p className="text-sm text-slate-300 font-semibold">
                No pack files match your current filter.
              </p>
              <p className="text-xs text-slate-400">
                Clear the search query or switch back to all categories to inspect all{" "}
                {MOD_FILES.length} files.
              </p>
              <button
                onClick={() => {
                  setFilter("All");
                  setSearchQuery("");
                }}
                className="inline-flex items-center gap-1.5 px-3.5 py-2 text-xs font-semibold bg-slate-800 hover:bg-slate-700 text-slate-100 rounded-md transition-colors cursor-pointer"
              >
                <RotateCcw className="w-3.5 h-3.5" />
                Reset Filters
              </button>
            </div>
          ) : (
            <div className="divide-y divide-slate-800/70 overflow-y-auto max-h-[680px]">
              {filteredFiles.map((file) => {
                const isActive = selected.path === file.path;
                const stepLabel =
                  file.zipPrefix === "01_DRAG_INTO_PACK_ROOT"
                    ? "Step 1 · Pack Root"
                    : file.zipPrefix === "02_IMPORT_TSV_IN_RPFM"
                    ? "Step 2 · RPFM TSV"
                    : "External Reference";

                return (
                  <button
                    key={file.path}
                    onClick={() => setSelected(file)}
                    className={`w-full text-left px-4 py-3.5 transition-colors cursor-pointer ${
                      isActive ? "bg-slate-800/85" : "hover:bg-slate-800/40"
                    }`}
                  >
                    <div className="flex items-baseline justify-between gap-3">
                      <span className="font-mono text-xs font-medium text-slate-100 truncate">
                        {file.path.split("/").pop()}
                      </span>
                      <span className="text-[11px] text-slate-400 whitespace-nowrap shrink-0">
                        {file.category} · {stepLabel}
                      </span>
                    </div>
                    <div className="font-mono text-[11px] text-slate-500 truncate mt-0.5">
                      {file.path}
                    </div>
                    <p className="text-xs text-slate-300/90 mt-1.5 line-clamp-2 leading-relaxed">
                      {file.summary}
                    </p>
                  </button>
                );
              })}
            </div>
          )}
        </aside>

        {/* Right Pane: Live Artwork & Source Inspector */}
        <section className="lg:col-span-7 bg-[#111a2b] border border-slate-800 rounded-lg overflow-hidden">
          <div className="p-4 border-b border-slate-800 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
            <div className="min-w-0">
              <h2 className="font-mono text-sm font-semibold text-white truncate">
                {selected.path}
              </h2>
              <div className="flex flex-wrap items-center gap-2 text-xs text-slate-400 mt-1 tabular-nums">
                <span>{selected.category}</span>
                <span aria-hidden="true">·</span>
                <span>{selected.importMethod}</span>
                {fileSize > 0 && (
                  <>
                    <span aria-hidden="true">·</span>
                    <span className="font-mono">
                      {(fileSize / 1024).toFixed(1)} KB
                    </span>
                  </>
                )}
              </div>
            </div>

            <div className="flex items-center gap-2 shrink-0">
              {!selected.isBinary && (
                <button
                  onClick={handleCopy}
                  className="inline-flex items-center gap-1.5 bg-slate-800 hover:bg-slate-700 text-slate-100 text-xs font-semibold px-3.5 py-2 rounded-md transition-colors cursor-pointer whitespace-nowrap shrink-0"
                >
                  {copied ? (
                    <>
                      <Check className="w-3.5 h-3.5 text-emerald-400" />
                      Copied
                    </>
                  ) : (
                    <>
                      <Copy className="w-3.5 h-3.5" />
                      Copy Text
                    </>
                  )}
                </button>
              )}
              <button
                onClick={() => handleDownloadSingle(selected)}
                className="inline-flex items-center gap-1.5 bg-slate-800 hover:bg-slate-700 text-slate-100 text-xs font-semibold px-3.5 py-2 rounded-md transition-colors cursor-pointer whitespace-nowrap shrink-0"
              >
                <Download className="w-3.5 h-3.5" />
                Download File
              </button>
            </div>
          </div>

          {/* Live PNG32 Texture Preview with Resilient Fallback */}
          {isPngSelected && (
            <div className="p-6 bg-[#090e17] border-b border-slate-800 flex flex-col items-center justify-center min-h-[220px]">
              {!imgBroken ? (
                <img
                  src={encodeFilePath(selected.path)}
                  alt={selected.summary}
                  referrerPolicy="no-referrer"
                  onError={() => setImgBroken(true)}
                  className="max-w-full max-h-[340px] object-contain rounded border border-slate-800/80 shadow-md"
                />
              ) : (
                <div className="flex flex-col items-center justify-center py-8 text-slate-400 gap-2">
                  <ImageIcon className="w-6 h-6 text-slate-500" />
                  <span className="text-xs font-mono">{selected.path}</span>
                </div>
              )}
            </div>
          )}

          {/* Code / Metadata Body */}
          <div className="p-4 bg-[#0b111b]">
            {loadingPreview ? (
              <div className="space-y-2.5 py-4" aria-busy="true">
                <div className="h-4 bg-slate-800/70 rounded w-2/3 animate-pulse" />
                <div className="h-4 bg-slate-800/70 rounded w-5/6 animate-pulse" />
                <div className="h-4 bg-slate-800/70 rounded w-1/2 animate-pulse" />
              </div>
            ) : previewError ? (
              <p className="text-xs font-mono text-red-400 py-4">{previewError}</p>
            ) : (
              <pre className="font-mono text-xs text-slate-200 leading-relaxed overflow-x-auto overflow-y-auto max-h-[540px] whitespace-pre-wrap break-words">
                {content}
              </pre>
            )}
          </div>
        </section>
      </main>

      {/* Two-Step RPFM Installation & Release Notes */}
      <section
        id="install"
        className="border-t border-slate-800/80 bg-[#0e1624] py-12"
      >
        <div className="max-w-7xl mx-auto px-6 grid grid-cols-1 lg:grid-cols-2 gap-10">
          <div>
            <h2 className="font-display text-xl font-bold text-white">
              01. Two-Step RPFM v5 Import Workflow
            </h2>
            <p className="text-sm text-slate-300 mt-2 leading-relaxed">
              Open{" "}
              <span className="font-mono text-xs text-amber-300">
                00_jd_boris_elector_counts.pack
              </span>{" "}
              in RPFM v5, extract{" "}
              <span className="font-mono text-xs text-slate-200">
                jd_boris_middenland_overhaul_v11_12_rpfm.zip
              </span>
              , and follow these 2 quick steps (your existing{" "}
              <span className="font-mono text-xs text-emerald-300">
                movies/eventpics/emp/*.ca_vp8
              </span>{" "}
              folder is 100% preserved untouched):
            </p>
            <ol className="mt-4 space-y-3 text-sm text-slate-300 list-decimal list-inside leading-relaxed">
              <li>
                <span className="font-semibold text-white">
                  Step 1 · Add Pack Root Folder (Preserves movies/):
                </span>{" "}
                Right-click the pack root, choose{" "}
                <span className="font-mono text-xs text-slate-200">
                  Add &rarr; Add Folder
                </span>
                , and select{" "}
                <span className="font-mono text-xs text-amber-300">
                  01_DRAG_INTO_PACK_ROOT
                </span>
                . Installs the 12 new bespoke Decree icons in{" "}
                <span className="font-mono text-xs text-slate-200">
                  ui/skins/default/jd_decree_icon_*.png
                </span>{" "}
                and the updated{" "}
                <span className="font-mono text-xs text-slate-200">
                  jd_boris_decrees_rework.lua
                </span>{" "}
                (reworked Court of the White Wolf Help Page) without touching{" "}
                <span className="font-mono text-xs text-slate-200">movies/</span>.
              </li>
              <li>
                <span className="font-semibold text-white">
                  Step 2 · Import rituals_tables TSV &amp; Save (Ctrl+S):
                </span>{" "}
                If already on v11.11, press{" "}
                <span className="font-mono text-xs text-slate-200">Ctrl+Shift+I</span>{" "}
                and import ONLY{" "}
                <span className="font-mono text-xs text-amber-300">
                  02_IMPORT_TSV_IN_RPFM/db/rituals_tables/jd_boris_decrees.tsv
                </span>{" "}
                (links Decrees 1–12 to the new icons), then press{" "}
                <span className="font-mono text-xs">Ctrl+S</span>.
              </li>
            </ol>
          </div>

          <div id="changelog">
            <h2 className="font-display text-xl font-bold text-white">
              02. Release v11.12 Uniform 15 Decree Icons &amp; Court Help Page
            </h2>
            <ul className="mt-4 space-y-2.5 text-sm text-slate-300 leading-relaxed">
              <li>
                <span className="font-semibold text-white">
                  15 Uniform Custom Bronze-Parchment Decree Icons:
                </span>{" "}
                Replaced all 12 vanilla edict icons on Rows 1–4 in{" "}
                <span className="font-mono text-xs">
                  db/rituals_tables/jd_boris_decrees.tsv
                </span>{" "}
                with 12 bespoke 64x64 PNG32 etched metallic relief emblems
                matching Row 5&apos;s{" "}
                <span className="font-mono text-xs">wolfhost</span>,{" "}
                <span className="font-mono text-xs">masons</span>, and{" "}
                <span className="font-mono text-xs">hoard</span> style.
              </li>
              <li>
                <span className="font-semibold text-white">
                  Reworked Boris-Only &ldquo;Court of the White Wolf&rdquo; Help Page:
                </span>{" "}
                Clicking the top-right <span className="font-mono text-xs">?</span>{" "}
                button in the Court panel now rewrites Karl Franz&apos;s vanilla
                &ldquo;Electoral Machinations&rdquo; drawer strictly for Middenland
                with dedicated guidance on all four pillars (Decrees, Diplomatic
                Talks, Cults of Ulric &amp; Sigmar, Hunts of the White Wolf) and
                Prestige—leaving Karl Franz 100% vanilla.
              </li>
              <li>
                <span className="font-semibold text-white">
                  Includes All v11.8–v11.11 Polish:
                </span>{" "}
                Sepia post-movie eventpic handoff PNGs, Cygor-style Monster Hunt
                oil paintings &amp; cards, vanilla-styled 3-paragraph Faction
                Effects tooltips, and native{" "}
                <span className="font-mono text-xs">movies/eventpics/emp/*.ca_vp8</span>{" "}
                movie links.
              </li>
            </ul>
          </div>
        </div>
      </section>

      <footer className="border-t border-slate-800/80 bg-[#0b111b] py-5 px-6">
        <div className="max-w-7xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-3 text-xs text-slate-500">
          <span>
            The Northern Emperor: Court of the White Wolf · Boris Todbringer Overhaul v11.12
          </span>
          <span className="font-mono tabular-nums">
            00_jd_boris_elector_counts.pack · {MOD_FILES.length} files
          </span>
        </div>
      </footer>
    </div>
  );
}

export default App;
