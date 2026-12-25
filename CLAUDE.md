# Defilade Hotfixes

A mod for the Steam game Defilade that collects hotfixes for faults of the game itself. It's an overall hotfix mod that grows: never present it as a mod for a single fix. Single fixes belong in the list.

**This repository is public.** Never commit any of these, or put them in an issue or pull request:

- Anything from inside the game's files: code, data, or descriptions of how it works inside. The only names from the game allowed here are those the mod itself has to use. A comment says what our code does, not how the game does it.
- The made-up game for tests, the checks for the real game, and their raw results. They are kept private.
- Names of players, logs from matches, or anybody's private email address. Commit with a noreply address.

A release, a tag, a download, or a page anywhere else needs the user's yes each time.

## Layout

- `defilade_hotfixes/`: the mod, exactly as players copy it into `mods`. The folder's name has to match the `id` in `mod.json`, and DefiladeSE keeps the player's settings under it, so don't change it.
  - `main.gd`: runs the fixes. Its top says how to write one.
  - `fixes/`: one file for each fix, with its own switch under F9.
  - `war_file.gd`: what the fixes for the saved war share.
- `README-players.txt`: becomes `README.txt` in the zip. `pack.py` makes the zip in `build/`, which isn't committed.
- `CHANGELOG.md`: what players notice, newest first.

## Rules

- Change nothing about how a battle plays, and nothing for other players in a match. Leave the game's online checks alone.
- List every name a fix needs in `NEEDS`, so that it stays off and says so if an update removed one. A fix has to do no harm once the game has repaired the fault itself.
- `"battle_process": "works"` in `mod.json` is a promise: after a change to the mod's code, repeat the tries in the real game with DefiladeSE 1.2.1 and 1.3.0.
- Say only what was tried, and where. The texts here, in `README-players.txt` and on the mod's page have to agree.
- No `class_name` and no `preload`: DefiladeSE loads the scripts from text.
- Version: the smallest step each time (0.1.1, then 0.1.2). The middle and first number go up only when the user says so.
- Licence: GPL 3.0 only. `defilade_hotfixes/LICENSE` is a copy of `LICENSE`. Don't add code from others unless its licence allows it here.
