# AzerothCore custom sync ledger

Maintained by the `acore-custom-sync` skill. A hint, not the truth: if it disagrees with the code,
the code wins and the ledger is corrected.

Baseline: AzerothCore `e738460dd` (2026-09-23), aligned by TrinityCore `2bc66a52c1`.
AzerothCore HEAD when last checked: `e7082cdf7` (2026-12-27). Pending: 1 (`9c24937a6`, a Linux run).

| # | Date | AC commit | Subject | Status | TC commit | Guard | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2026-09-27 | `9c24937a6` | Add USE_MARIADB_FIX for building against MariaDB Connector/C on Linux | pending |  |  | Can't be decided on Windows. Only needed if this fork doesn't build with the connector on Linux: `MySQLConnection.cpp` and `DatabaseWorkerPool.cpp` already handle MariaDB in places. |
| 2 | 2026-10-05 | `c6af9ee4c` | compile fix: Replace repeated direct logging calls with a BOT_KILLED_LOG macro   selected by USE_CUSTOM_CHANGES | applied | `6fbcc50634` | USE_CUSTOM_CHANGES | Synced before this ledger. |
| 3 | 2026-10-07 | `f913afc72` | Skip the custom DisplayID log for headless sessions | not applicable |  |  | No headless sessions: nothing named `IsHeadless` in `src/server/game`. |
| 4 | 2026-10-23 | `678e8d765` | Add custom sql for characters_playermap and the extra wander nodes | applied | `66b4f19b63` | sql | Five files unchanged; the Nagrand one was already here (`137e5e8dfc`). Nodes 4221 / 4063 are the same nodes here (`db489`, `db331`) with the same one-way link. |
| 5 | 2026-10-23 | `d9d814a7b` | Fix stale and blocking characters_playermap writes for wandering bots | applied | `0912dc4b70` | USE_CUSTOM_CHANGES | Synced before this ledger. |
| 6 | 2026-11-27 | `1be0c8f1e` | Play arena skirmishes with npcbots on every arena, not only Nagrand | adapted | `f0af9c82d6`, `e8654de5fe`, `28ee932f44` | USE_CUSTOM_CHANGES, sql | `BattlegroundMgr::CreateNewBattleground` chooses over the `MapIDs` of the All Arena template with `BattlegroundTemplate::Weight`. `BattlegroundRV::PostUpdateImpl` lifts the bots, and the players with their pets and totems as AzerothCore's own code does (here the server doesn't move the elevators), with `NearTeleportTo` in place of `TeleportUnitToNewZ`. Only here: `Battleground::AreNpcBotsHeld`, the bots wait without attacking until the elevators are up (`28ee932f44`). TrinityCore's world database disables Dalaran Sewers and the Ring of Valor (`disables`, sourceType 3), AzerothCore's doesn't: enabled by a custom sql file of their own (`e8654de5fe`). |
| 7 | 2026-11-27 | `3557bfa4e` | Count npcbot damage, healing and kills on the arena score board | already there |  |  | `Arena::AddBot` stores `BotScores[bot->GetGUID()]` once. |
| 8 | 2026-12-09 | `417f02149` | fix(Tools/MapExtractor): initialize liquidFlags in the map liquid header | applied | `18ec3d9dcc` | none (upstream bug) | `src/tools/map_extractor/System.cpp`, `ConvertADT`. |
| 9 | 2026-12-13 | `7d56e815e` | Fix npcbot spirit guide lookup in Battleground::_ProcessResurrect (upstream bug from fe4bcf686) | already there |  |  | `Battleground::_ProcessResurrect` looks the guide up by `itr->first`. |
| 10 | 2026-12-13 | `7ad90de88` | Fix stale LFG role check entry for solo joins (upstream bug from fe4bcf686) | already there |  |  | `LFGMgr::JoinLfg` takes `RoleChecksStore[gguid]` only inside the two branches that start a role check. |
| 11 | 2026-12-16 | `e308f0fbd` | Add the custom world boss creatures as custom world sql | skipped |  |  | My decision of 2026-12-26: mod-ale only exists for AzerothCore. |
| 12 | 2026-12-16 | `ead82c981` | Add a WITH_LUA build option: mod-ale and the custom world boss | skipped |  |  | As above. |
| 13 | 2026-12-16 | `8de48f507` | Add LUA_ENGINE_REPOSITORY and LUA_ENGINE_REF for WITH_LUA's mod-ale clone | skipped |  |  | As above. |
| 14 | 2026-12-16 | `0759196c9` | Fix a world server abort on a map file check error (upstream bug) | not applicable |  |  | `Map::ExistMap` and the loader in `Maps/Map.cpp` use `fopen`, which doesn't throw. |
| 15 | 2026-12-17 | `55ef883ce` | Give setup-db its own dashboard short alias (sd, r ran reset), fix the simple-restarter usage | not applicable |  |  | Neither exists here. |
| 16 | 2026-12-20 | `c243b768d` | Fix Creature::HasSpellCooldown for non-bot creatures (upstream bug from fe4bcf6861) | applied | `7ddad811d9` | none (upstream bug) | `GetSpellHistory()->HasCooldown(spell_id)`, plus the `SpellHistory.h` include. |
| 17 | 2026-12-20 | `5623094ca` | Fix missing victory check after a bot flag capture in EotS (upstream bug from fe4bcf6861) | already there |  |  | `EventBotCapturedFlag` -> `AddPoints` -> `UpdateTeamScore`, which calls `EndBattleground` at `BG_EY_MAX_TEAM_SCORE`. |
| 18 | 2026-12-27 | `f4d3f2070` | Fix the npcbot loops of InheritCombatStatesFrom undoing the suppressed ref checks (upstream bug from ed54a8b06) | not applicable |  |  | It brings the bot loops in line with AzerothCore's own `2fa611675`. TrinityCore's own two loops in `CombatManager::InheritCombatStatesFrom` have no such checks, so the bot loops undo nothing here. |
| 19 | 2026-12-27 | `e7082cdf7` | Fix the temporary threat of bots updated on the aura's caster (upstream bug from ed54a8b06) | applied | `c7c9a8e879` | none (upstream bug) | Only the npcbot branch of `AuraEffect::HandleAuraModTotalThreat`; the player branch is TrinityCore's own code and still updates the caster. |

My merge commits after the baseline carry no change of their own.

## Run plan

Nothing is split off. `9c24937a6` waits for a run on Linux.

## Open questions

None.

## Noted in AzerothCore, not changed there

- Ring of Valor: `Battleground::_ProcessJoin` releases the bots when the battle begins there too, 20 s before the lift,
  so they can probably also leave the pits and kill a player down there. Read in the code only, not tested. The fix
  here is `28ee932f44`.

## Unguarded fixes

| File | Function | TC commit | What |
| --- | --- | --- | --- |
| `src/tools/map_extractor/System.cpp` | `ConvertADT` | `18ec3d9dcc` | `liquidFlags` initialized |
| `src/server/game/Entities/Creature/Creature.cpp` | `HasSpellCooldown` | `7ddad811d9` | asks the SpellHistory of a creature that is not a bot |
| `src/server/game/Spells/Auras/SpellAuraEffects.cpp` | `HandleAuraModTotalThreat` | `c7c9a8e879` | npcbot branch: the target's modifiers |
| `src/server/game/Entities/Unit/Unit.cpp` | `SendSpellNonMeleeDamageLog`, `SendPeriodicAuraLog`, `SendAttackStateUpdate` | `8bd999c449` | `.cheat god`: damage sent as absorbed. Not from one of my commits: AzerothCore's own `5aed4dd19` (Petric), added at my request on 2026-12-27 |
| `src/server/game/Instances/InstanceScript.cpp` | `UpdateEncounterState` | `15c8790471` | completed encounters saved when a credit changes them; only in this fork, not from AzerothCore |
| `src/server/game/Server/Protocol/Opcodes.cpp` | `CMSG_REQUEST_VEHICLE_SWITCH_SEAT` | `18c7f0cb6b` | the right handler; the same line as TrinityCore's own `7888fbe6ff`, so it goes away with an upstream merge. Not from AzerothCore |
| `src/server/scripts/Northrend/Nexus/Nexus/boss_keristrasza.cpp` | `CheckContainmentSpheres` | `2c23e76229` | the loop includes Telestra's sphere; not from AzerothCore |

## Flagged for upstream

- `InstanceScript.cpp`: PR open at TrinityCore since 2026-12-27. If it is changed or rejected, follow it here.
- `.cheat god` health bar: kept in this fork only (my decision, 2026-12-27).
- `liquidFlags`: a TrinityCore bug. Sent to TrinityCore and merged there on 2026-12-27 (`f7bd663c44`), so it comes with an upstream merge.
- `HasSpellCooldown`: an NPCBots bug in both of its forks. A PR is worth it after a test of its own (the Oculus drakes).
- `boss_keristrasza.cpp`: a TrinityCore bug, still in its `3.3.5` branch on 2026-12-27. No decision yet; a PR is worth it after a test in the Nexus (frozen after two spheres, freed after the third).
- The bot threat: here the npcbot branch only follows TrinityCore's own player code, so nothing to send for this fork; in the AzerothCore fork it is an NPCBots bug. No in-game case that shows it yet.

## Tests

| Date | PC | What | Result |
| --- | --- | --- | --- |
| 2026-12-27 | jonasus 022e0c446c (Windows) | The arenas, the Ring of Valor pits, the updater's sql and the god mode bar, with wow_autoplay's regression sample on this commit | in `my_wow/c#/wow_autoplay/REGRESSION_STATUS.md` and its `tested_revisions.json` |
