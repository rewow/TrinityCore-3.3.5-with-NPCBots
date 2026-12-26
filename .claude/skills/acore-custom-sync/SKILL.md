---
name: acore-custom-sync
description: Sync the user's own custom commits (author Jonas / ornfelt) from the AzerothCore + NPCBots fork (dev/cpp/AzerothCore-wotlk-with-NPCBots) into this TrinityCore 3.3.5 + NPCBots fork (dev/cpp/TrinityCore-3.3.5-with-NPCBots), adapted to TrinityCore's core logic - arena and battleground changes, wander nodes, playermap, bug fixes. Never syncs upstream AzerothCore or NPCBots commits. Without an argument it takes all pending commits, oldest first, one TrinityCore commit each, and splits them over several runs when they are too big together. Asks, with a recommended option, when a change can't be synced cleanly. Ledger in ACORE_SYNC.md, builds with USE_CUSTOM_CHANGES on and off, commits (no co-author), never pushes. `test` starts the server and checks the synced changes in game.
disable-model-invocation: true
argument-hint: "[empty means all pending commits, or: status, fetch, <commit-id>, skip <commit-id> <reason>, replay <commit-id>, test [<commit-id> / <what>]]"
---

# Sync my AzerothCore custom commits into the TrinityCore fork

I keep two WotLK 3.3.5a servers with NPCBots, and I make my custom changes in the AzerothCore one
first. **This skill brings those changes, and only those, to TrinityCore.** The two cores share a
lot of bot code, but their own logic differs. A commit is therefore never applied as a patch: its
**purpose** is carried over and written the way TrinityCore does things, just as NPCBots itself
exists in both cores with different core code around it.

| | Source (read only) | Target |
| --- | --- | --- |
| Name here | `$AC` | `$TC` |
| Path | `{code_root_dir}/dev/cpp/AzerothCore-wotlk-with-NPCBots` | `{code_root_dir}/dev/cpp/TrinityCore-3.3.5-with-NPCBots` |
| Branch | `npcbots_3.3.5` | `npcbots_3.3.5` |
| `origin` | my fork (`rewow/...`) | my fork (`rewow/...`) |
| `upstream` | `trickerer/...` | `trickerer/...` |

`{code_root_dir}` is an environment variable, on Windows and Linux.

## What this skill never does

- **It never syncs a commit that isn't mine.** Upstream AzerothCore and NPCBots commits reach
  TrinityCore through TrinityCore's own upstream (`fork-upstream-merge`), or not at all. If one of
  my commits needs an upstream AzerothCore change that TrinityCore lacks, ask (see "When to ask").
- It never writes in `$AC`: no commit, checkout, stash or pull there. Read commits with
  `git -C "$AC" show`.
- It never edits the ports that read this fork (`trinitycore-cs`, `trinitycore-rs`). They pick
  changes up with their own skills. Other forks and ports are not read as a source either.
- It never merges upstream, rewrites history or pushes.
- It never refactors. TrinityCore code that a commit doesn't touch stays as it is, and so do custom
  changes that exist only here (for example in `ObjectMgr.cpp`, `Player.h` and
  `BattleGroundHandler.cpp`).

## My commits

```bash
git -C "$AC" log --no-merges --author='rnfelt' --author='^Jonas <' --reverse \
    --date=short --format='%h %ad %an | %s' npcbots_3.3.5
```

That finds every spelling I have used (`Jonas Ornfelt`, with and without the umlaut, `ornfelt`, plain
`Jonas`): 55 commits on 2026-12-26. Take the order from this listing. If it shows an author who isn't
me, leave that commit out and say so.

**My merge commits** can carry a change of their own: a conflict I resolved by adapting a custom
change. For each merge after the baseline, look at
`git -C "$AC" show --remerge-diff --format= <merge> -- . ':(exclude)*.diffx'`. Empty output, or only
conflict markers around code that is upstream's or already mine, means there is nothing to sync and
the merge gets no row. Anything else gets a row like a commit.

### The baseline

On 2026-09-23 TrinityCore commit `2bc66a52c1` ("Align custom changes with the AzerothCore fork")
brought the custom changes of both forks in line. **Everything up to and including AzerothCore
`e738460dd` (2026-09-23) therefore counts as synced** and is one row in the ledger. The walk starts
after it.

One older change looks unsynced but isn't wanted: `64c005c60` replaced upstream's Outland and
Northrend nodes with my own set in `2023_06_09_00_creature_template_npcbot_wander_nodes.sql`.
Upstream's later files overwrite that set again, so my AzerothCore database holds upstream's nodes,
the same ones TrinityCore has.

## The ledger

`$TC/ACORE_SYNC.md` tracks what is synced. Every run reads it first and updates it last. The first
run creates it:

```markdown
# AzerothCore custom sync ledger

Maintained by the `acore-custom-sync` skill. A hint, not the truth: if it disagrees with the code,
the code wins and the ledger is corrected.

Baseline: AzerothCore `e738460dd` (2026-09-23), aligned by TrinityCore `2bc66a52c1`.
AzerothCore HEAD when last checked: `<sha>` (<date>). Pending: <n>.

| # | Date | AC commit | Subject | Status | TC commit | Guard | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |

## Run plan
<only when the pending commits are split over several runs: the groups, in order, and why>

## Open questions
<per `asked` row: the question, the options, the recommended one>

## Unguarded fixes
<upstream bug fixes that are in the code without USE_CUSTOM_CHANGES: file, function, TC commit>

## Flagged for upstream
<fixes of bugs that upstream NPCBots or TrinityCore also has: what, where, my decision on a PR>

## Tests
<per `test` run: date, PC, what was checked, result>
```

- **Statuses:** `applied` (same change), `adapted` (same purpose, other code), `partial` (the notes
  say what was left out), `already there`, `not applicable`, `skipped` (my decision), `asked`,
  `pending`.
- One row per commit after the baseline, oldest first. Rows never move. A new commit gets a
  `pending` row as soon as a run sees it.
- The notes say what was done differently from the AzerothCore commit and why, or why there was
  nothing to do, with the TrinityCore file and function that shows it. "Not applicable" without that
  evidence is not a decision.
- If the ledger is lost, rebuild it: a sync commit names its AzerothCore commit in the body
  (`git -C "$TC" log --grep 'AzerothCore commit'`), and the code shows the rest.

## Modes

- **No argument:** all pending commits. See "A run".
- **`status`:** the pending, asked and split-off commits, one line each with a recommendation.
  Changes nothing.
- **`fetch`:** `git fetch origin` in both repos, then say whether a local branch is behind and which
  of my commits are new. Changes no branch.
- **`<commit-id>`:** just this AzerothCore commit, also one that was skipped before. If it isn't mine,
  say so and stop.
- **`skip <commit-id> <reason>`:** record it as `skipped`, with my reason.
- **`replay <commit-id>`:** check an already synced commit against the current code again, and fix what
  is missing (after an upstream merge broke it, for example).
- **`test [<commit-id> / <what>]`:** start the server and check synced changes. See "Test mode".

## A run

1. **Look at both repos.** `git status --short` and the branch, in both. `$TC` must be on
   `npcbots_3.3.5` without uncommitted changes to tracked files; otherwise stop and ask. Run
   `git fetch origin` in both. If a local branch is behind its origin, ask before pulling
   (`git pull --ff-only`), because another PC may have synced already.
2. **Read the ledger** and add `pending` rows for new commits.
3. **Read every pending commit** in full (`git -C "$AC" show <sha>`), not only its subject, and find
   the matching code in `$TC`. Decide the easy ones: already there, not applicable.
4. **Decide the size.** If the rest fits in one run (about 1500-3000 changed lines, and no change that
   needs an investigation of its own), take all of it. Otherwise split it into groups that make sense
   together, write them under "Run plan", and take the first group. Never split a commit from one it
   depends on.
5. **Ask what needs asking**, all of it together, before writing code. See "When to ask".
6. **Sync them one by one, oldest first**: port, check the guards, build with the flag on, commit. One
   TrinityCore commit per AzerothCore commit. Several commits may share one build when they touch
   different code; if it fails, find out which one broke it before committing any of them.
7. **Final checks** (see "Checks"), including the build with the flag off.
8. **Close the run:** update the ledger, refresh `tcore.diffx`, commit both, and report.

A commit that waits for an answer doesn't block later ones, unless they build on it.

## Porting a commit

1. Say in one sentence what the commit is **for**. That sentence has to be true in TrinityCore
   afterwards.
2. Find out whether TrinityCore has the problem at all. The bot code was ported to both cores
   separately, so a bug in one is often right in the other. Read the function; don't assume.
3. Find where TrinityCore does the same thing. It may be another file, another function or another
   moment in the flow.
4. Write the smallest change that does it, in TrinityCore's style (4 spaces, its own helpers and log
   macros). Keep my comments, corrected where TrinityCore works differently, without an "Ornfelt:"
   prefix.
5. When behaviour can't be the same, get as close as is reasonable, and say in the ledger what
   differs.

Differences that keep coming back (check them, both trees move):

| AzerothCore | TrinityCore |
| --- | --- |
| `LOG_INFO(...)` | `TC_LOG_INFO(...)`; `BOT_LOG_*` is the same in both |
| `CharacterDatabase.Execute(sql, args...)` | `PExecute(sql, args...)`; `DirectExecute` with arguments is `DirectPExecute` |
| `BotScores[bot->GetEntry()]` | `BotScores[bot->GetGUID()]` |
| Teams mostly as `TeamId` | often `uint32` `ALLIANCE` / `HORDE` (`GetBotTeam`), next to `GetBotTeamId` |
| `MapEntry::addon` | `MapEntry::ExpansionID` |
| Map files loaded in `Grids/GridTerrainData.cpp` | `Maps/Map.cpp` |
| Battleground templates and arena choice in `BattlegroundMgr` | same file, other API: `GetRandomBG`, `GetBattlegroundTemplateByTypeId` / `ByMapId`, `BattlegroundTemplate::Weight` |
| `conf/dist/config.cmake`, `src/cmake/showoptions.cmake` | `cmake/options.cmake`, `cmake/showoptions.cmake` |
| `modules/`, `apps/` (installer, scripts, dashboard) | nothing like it |

### Guards

- **A custom change goes behind `USE_CUSTOM_CHANGES`**, with the original code in the `#else` branch,
  exactly as in AzerothCore:

  ```cpp
  #ifdef USE_CUSTOM_CHANGES
      // what it does and why
      my code
  #else
      the original line
  #endif
  ```

- **A fix of an upstream bug stays unguarded** when it is unguarded in AzerothCore (those subjects end
  in "upstream bug"). List it under "Unguarded fixes".
- Bot code outside `AI/NpcBots` also keeps NPCBots' own `//npcbot` ... `//end npcbot` markers.
- CMake options follow the AzerothCore name and meaning. SQL needs no guard.

### SQL

- World SQL goes in `sql/custom/world`, characters in `sql/custom/characters`, auth in
  `sql/custom/auth`. The worldserver's updater applies them at startup, ordered by file name. Keep the
  AzerothCore file name: it must be unique in the whole tree, and files without the `npcbot_` prefix
  are mine.
- TrinityCore's wander node table has the same columns plus `minwaittime`, `maxwaittime` and
  `proximity`, all with defaults. An insert with a column list works unchanged.
- **No hard-coded new ids.** Remove my nodes by name, then add them from the next free id
  (`MAX(id) + 1`), as the AzerothCore files do. That also cleans up nodes I once added by hand from
  `{my_notes_path}/sql/wow`.
- A file that changes existing nodes by id needs a check that the id is the same node here:
  compare name and links with `sql/base/world_npcbots.sql`.
- A file must be safe to run twice, and `CREATE TABLE` uses `IF NOT EXISTS`.
- Never change a synced file later. Add a new one.
- Never run SQL against a database by hand. The updater does it (see "Test mode").

### Not synced

- "update diff files", "diff file", "remove conf" and similar housekeeping. This fork has its own
  `tcore.diffx`.
- Changes to AzerothCore's installer, dashboard and startup scripts, or to things TrinityCore doesn't
  have (module system, headless sessions).
- **The Lua build option and the custom world boss** (`WITH_LUA`, mod-ale, the LUA_ENGINE options, the
  world boss SQL). I decided on 2026-12-26 to leave them out: mod-ale only exists for AzerothCore.
  Record these commits as `skipped`, and later changes to the same files too, without asking again. If
  I ask for it by commit id, the two ways are a C++ script behind its own option (recommended) or
  merging Eluna.

## Commits waiting on 2026-12-26

A first look, made while writing this skill. **These are leads, not decisions**: check each one in the
code, then record it in the ledger. After that the ledger counts and this list is history.

| AC commit | What | Lead |
| --- | --- | --- |
| `9c24937a6` | `USE_MARIADB_FIX`, MariaDB Connector/C on Linux | `MySQLConnection.cpp` and `DatabaseWorkerPool.cpp` already handle MariaDB in places. Only needed if this fork doesn't build with the connector on Linux. Can't be decided on Windows: leave it `pending` for a Linux run. |
| `c6af9ee4c` | `BOT_KILLED_LOG` macro | Synced: `6fbcc50634`. |
| `f913afc72` | No DisplayID log for headless sessions | Not applicable, no headless sessions. |
| `678e8d765` | SQL: `characters_playermap`, nodes for Nagrand, Blade's Edge, blood elf and draenei zones, Northrend link | To sync, nothing of it is here. Nodes 4221 and 4063 are the same ones in both (`db489`, `db331`), with the same broken link. |
| `d9d814a7b` | Stale and blocking playermap writes | Synced: `0912dc4b70`. |
| `1be0c8f1e` | Skirmishes on every arena | To sync, the largest one. `BattlegroundMgr.cpp` still forces Nagrand. `GetRandomBG` already picks a weighted arena, so only the "has bot spawn nodes" choice is missing. Also `bot_ai::OnBotEnterBattleground` (start node, home position) and the node SQL. Ring of Valor: AzerothCore teleports players out of the pits and my change adds the bots; TrinityCore only opens the elevators, so find out how bots get up here. |
| `3557bfa4e` | Bot scores on the arena score board | Probably already there: `Arena::AddBot` stores them by GUID, once. |
| `417f02149` | Map extractor, uninitialised `liquidFlags` | To sync: `src/tools/map_extractor/System.cpp` sets it in only one of two cases. Build the tools for this one. |
| `7d56e815e` | Spirit guide lookup | Probably already right in `Battleground.cpp`. |
| `7ad90de88` | Stale LFG role check | Probably already right: `LFGMgr.cpp` looks it up only inside the branches. |
| `e308f0fbd`, `ead82c981`, `8de48f507` | Lua and the custom world boss | Skipped, see "Not synced". |
| `0759196c9` | Abort on a map file check error | Probably not applicable: `Map.cpp` uses `fopen`, which doesn't throw. |
| `55ef883ce` | Installer and dashboard | Not applicable. |
| `c243b768d` | `Creature::HasSpellCooldown` for non-bots | To sync: it ends in `return false` here too. Check `GetSpellHistory()->HasCooldown` and the vehicle callers in `bot_ai.cpp`. |
| `5623094ca` | Eye of the Storm, no victory check after a bot capture | Probably not needed: `AddPoints` ends the match through `UpdateTeamScore`. |

My merges after the baseline up to 2026-12-20 (`891683aec`) carry no change of their own.

## When to ask

Use `AskUserQuestion`. Put the recommended option first, marked "(Recommended)". Say what the commit
does, why it doesn't fit, and what each option means for the server. Ask when:

- the change only fits with a different design or visibly different behaviour, or not at all for a
  part of it;
- it needs an upstream AzerothCore change that TrinityCore lacks;
- it contradicts a custom change that exists only in this fork;
- it would need a new dependency, a new build option, or a change to TrinityCore's database schema
  outside my own tables;
- it touches a lot of core code that upstream also changes, so that later merges get harder;
- the purpose isn't clear from the commit and its code.

Don't ask about things the code answers, or when one way is clearly best: do that and note it. For a
commit that can't be synced, always name an alternative that serves the same purpose, or say that
leaving it out is the best option.

An unanswered question makes the row `asked`, with the question under "Open questions". If I said the
run is unattended, don't ask at all: record it that way and go on.

## Checks

**1. Guards.** With the flag off, the code must equal upstream, apart from the unguarded fixes. Save
this in the scratchpad and run it in `$TC`:

```python
import difflib, re, subprocess
FLAG = 'USE_CUSTOM_CHANGES'
def git(*a): return subprocess.run(['git', *a], capture_output=True).stdout.decode('utf-8', 'replace').replace('\r\n', '\n')
def strip(text):
    """The source as a build without FLAG sees it."""
    out, stack = [], []  # per open #if: None = not ours, True / False = our branch is live / dead
    for line in text.split('\n'):
        d = re.match(r'\s*#\s*(ifdef|ifndef|if|else|endif)\b(.*)', line)
        kind = d[1] if d else ''
        if kind in ('if', 'ifdef', 'ifndef'):
            ours = kind != 'if' and d[2].split('//')[0].strip() == FLAG
            stack.append(kind == 'ifndef' if ours else None)
            if ours: continue
        elif kind == 'else' and stack[-1] is not None: stack[-1] = not stack[-1]; continue
        elif kind == 'endif' and stack.pop() is not None: continue
        if False not in stack: out.append(line)
    return out
base = git('merge-base', 'upstream/npcbots_3.3.5', 'HEAD').strip()
for f in git('diff', '--name-only', base, '--', 'src').split():
    now = strip(open(f, encoding='utf-8', errors='replace').read())
    for l in difflib.unified_diff(git('show', f'{base}:{f}').split('\n'), now, f, f, lineterm='', n=0): print(l)
```

Harmless differences it showed on 2026-12-26: the `TRINITY_DEBUG` condition in
`DatabaseWorkerPool.h`, the `BOT_KILLED_LOG` macro in `bot_ai.cpp`, and two blank lines in
`botdatamgr.cpp`. Anything else must be under "Unguarded fixes", or it is a mistake.

**2. Build with the flag on**, in the normal `build` dir:

```bash
cmake --build build --config RelWithDebInfo -j <cores>
```

**3. Build with the flag off**, in `build_nocustom` (ignored by git), once at the end of a run that
changed code. Configure it with the generator and `-D` values of `build/CMakeCache.txt`
(`BOOST_ROOT` on Windows, the compilers on Linux), plus:

```bash
cmake -S . -B build_nocustom -DUSE_CUSTOM_CHANGES=0 -DTOOLS=0 <the rest>
cmake --build build_nocustom --config RelWithDebInfo -j <cores>
```

- Run the builds after each other, never at the same time. No new warnings in changed files.
- A build dir takes about 4 GB. If the disk is nearly full, say so before configuring a second one.
- If `build` is missing, configure it as the "trinitycore" entry of
  `{my_notes_path}/scripts/cmake_patterns.json` does. If its cache points to another source dir,
  configure it again.
- A running server locks its exe on Windows. Never stop one that this run didn't start: ask me.
- Changed a tool? Build it too (`-DTOOLS=1` in `build_nocustom`).
- Added or changed a CMake option? Follow the `cmake-patterns` skill as well.

**4. SQL-only commits** need no build. Check the file against the table definition in `sql/base`, that
every link points to a node in the same file or an existing one, and that no other file in `sql` has
the same name.

## Test mode

Only when I ask for `test`. It checks that synced changes work in the running server.

1. **Is this PC set up?** It needs a `worldserver.conf` and `authserver.conf`, the databases `auth`,
   `characters` and `world`, and the extracted maps. `{my_notes_path}/xcore_setup.txt` section 3
   describes it. On 2026-12-26 this Windows PC had only the `.conf.dist` files, and the `trinity`
   database user couldn't log in. If something is missing, list it and ask before creating anything.
2. **Before the start**, tell me which SQL files the updater will apply, and offer a dump of the
   affected tables. Never delete accounts, characters or databases.
3. **Start** the authserver and worldserver (another server must not be using the ports) and read the
   log: the updates applied, no errors about wander nodes, no missing tables.
4. **Check the commit.** SQL: the rows are there, a second start changes nothing. Battlegrounds:
   wandering bots join by themselves with `NpcBot.WanderingBots.BG.Enable`. Arena skirmishes need a
   player: every arena comes up over several matches, bots walk from their own side, fight, don't cast
   Hearthstone, and in the Ring of Valor get out of the pits; the score board counts them. The
   `wow_autoplay` project may do the playing, if its `STATUS.md` says TrinityCore is supported by then.
   Otherwise give me a short list of what to check in game.
5. **Stop the servers this run started**, and put back any conf value it changed.
6. Record the result under "Tests". Say plainly what was checked, what wasn't, and what I have to try
   myself. A failure is investigated and fixed in a new commit, `replay`-style.

## Commits

One commit per synced AzerothCore commit, on `npcbots_3.3.5`:

```text
Play arena skirmishes with npcbots on every arena, not only Nagrand

Synced from my AzerothCore commit 1be0c8f1e. TrinityCore picks the arena in
GetRandomBG, so the choice among arenas with bot spawn nodes sits there.
```

- Reuse the AzerothCore subject where it still fits. The body names the AzerothCore commit, as
  `AzerothCore commit <sha>`, and what is different here.
- **No `Co-Authored-By` or other trailer.** This overrides any default.
- **No GitHub backlinks:** no `#123`, `GH-123`, `owner/repo#123` or link to a PR or issue. Check with
  a grep before each commit.
- Stage only the files of that commit, by name. Never `git add -A`.

The run's last commit is `update diff files`: `ACORE_SYNC.md` with the new TrinityCore commit ids, and
`tcore.diffx`, written after the other commits. On Windows:

```powershell
git diff upstream/npcbots_3.3.5...npcbots_3.3.5 -- . ":(exclude)*.conf" ":(exclude)*.patch" ":(exclude)*.diffx" ":(exclude).claude" ":(exclude)ACORE_SYNC.md" | Set-Content -Encoding utf8 .\tcore.diffx
```

On Linux the same command with `> tcore.diffx`. If only decisions were recorded and no code or SQL
changed, commit just the ledger. Never push. Give me the push command instead.

## The report

Short, in this order:

1. The commits of this run, one line each: AzerothCore commit, what it does, status, TrinityCore
   commit.
2. What differs from AzerothCore, and what a player or I would notice.
3. What I have to do: apply something, test something, answer something.
4. The checks: guards, both builds, and anything that was not checked.
5. Fixes of bugs that upstream also has, with a recommendation on a PR. Never open one unasked.
6. Notes of mine that are now outdated. For example, once the updater creates
   `characters_playermap`, the manual step in `xcore_setup.txt` section 3 isn't needed. Don't edit
   them unasked.
7. What is left, and what the next run takes.

With nothing pending, say that TrinityCore is up to date with my AzerothCore commits, and stop. Don't
look for other work.
