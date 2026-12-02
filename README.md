# 99 Nights DEV — 1.0.0-dev.1

Generated runtime payload for Meta Epiphany Universal Launcher; no STABLE release.

Replace the existing `MetaEpiphany_Launcher_v1.lua` in your executor Auto Execute directory with the same-named file here (launcher v1.0.1). Keep only one launcher. The old launcher does not self-update. Select 99 Nights / Dev and optionally enable Auto Execute. Settings filename/schema and other-game channels are preserved.

`99Nights.dev.lua` is the generated module bundle loaded by the Universal Launcher, not a separate launcher; do not add it to Auto Execute.

B: camp. C: nearest loaded unconfirmed chest; open normally and manually confirm in the panel. Items: priority/all filter and teleport buttons. R: enter a speed, then toggle. Chest open state, food healing, chopping cooldown/damage and server acceptance have not been inferred from incomplete logs.

Validation: deterministic source build and Lua 5.4 mocked regression checks passed on source PR #1. Public release CI checks payload checksums and syntax. Roblox/Delta execution, physics and live server behavior remain unverified.

DEV_CURRENT.json records source provenance and exact SHA-256 hashes. No Iron Soul or Silly Seal repository or STABLE release was changed.
