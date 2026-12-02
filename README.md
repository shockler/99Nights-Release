# 99 Nights DEV — 1.0.0-dev.5

Generated runtime payload for Meta Epiphany Universal Launcher; no STABLE release.

Replace the existing `MetaEpiphany_Launcher_v1.lua` in your executor Auto Execute directory with the same-named file here (launcher v1.0.1). Keep only one launcher. The old launcher does not self-update. Select 99 Nights / Dev and optionally enable Auto Execute. Settings filename/schema and other-game channels are preserved.

`99Nights.dev.lua` is the generated module bundle loaded by the Universal Launcher, not a separate launcher; do not add it to Auto Execute.

B/C/Items: improved landing clearance, streaming retry and diagnostics. C still requires manual chest confirmation. R maintains opt-in speed across item changes. FARM: experimental Fast Chop click assist, Chop Aura, Kill Aura and filtered Auto Collect; all OFF by default. Bag capacity is detected or manually entered. Server acceptance, request semantics, and live behavior remain unverified.

KIDS tab: scans loaded candidates from Map.MissingKids and exact named NPCs in Characters, sorted by distance. Manual TP only; unknown names are marked (?). Actual rescue state and live model layout are unverified. FARM unchanged.

DEV.4 adds opt-in Auto Plant of nearby loose Saplings and H hide/show UI. Auto Collect leaves Saplings alone while Auto Plant is enabled. Direct planting acceptance remains experimental.

DEV.5 corrects tree names, trunk distance and mouse/world-tap target recognition. TREE status reports selection, range and server reply. Existing request signature unchanged; faster server-approved chopping is not established.

Validation: Source PR #5 CI passed (46961121591); exact deterministic bundle and SHA-256 verified. Roblox/Delta gameplay remains unverified.

DEV_CURRENT.json records source provenance and exact SHA-256 hashes. No Iron Soul or Silly Seal repository or STABLE release was changed.
