# Defilade Hotfixes

A growing collection of hotfixes for faults in the Steam game Defilade itself. Each fix has its own switch under F9, and more will be added as we find and repair them. An unofficial community project.

**[Download it from Nexus Mods](https://www.nexusmods.com/defilade/mods/270)**

It doesn't change how a battle plays, and it never changes the game's own files. Nobody else in a match needs it.

## Fixes so far

| Fix | Without it | Tried |
|---|---|---|
| Long battles don't lose their connection | A big battle that you host can freeze after hours and end with "The host stopped answering", although nothing crashed. The cause is a fault in the network part of Godot 4.7.1, the engine under the game | In the real game (0.1.277), in matches between two copies on one Windows PC, with DefiladeSE 1.3.2. To bring the fault out in minutes, the host's window was slowed down and got extra made-up messages. Without the fix it went silent within four minutes and the match was lost. With it the match ran its nine minutes to the end. Not tried yet: a match of several hours, or one over the internet |
| The build wheel has its colours | The wheel for building (key B in battles without supplies) can be a black disc with black words on it | In the real game (0.1.277) on one Windows PC with DefiladeSE 1.3.2. Without the fix the wheel was black. With it all colours were there, in two short solo skirmishes and one mission of The Scenario Box |

The first one is for whoever hosts, with Defilade 0.1.275 and newer. The second only changes colours on your own screen.

Two more are for older versions. **With Defilade 0.1.275 (25 December 2026) or newer you don't need them:** the game now does both by itself. The mod notices that and does nothing there. Tried in the real game (0.1.275) on one Windows PC with DefiladeSE 1.3.2: the saved war stayed the same after three short Defend battles without the mod, and just so with it. That joining a match is repaired too, we only read in how the game works.

| Fix | Without it | Tried |
|---|---|---|
| Defend battles leave your saved war alone | Leaving a Defend battle replaces your saved Frontlines war with that battle | In the real game (0.1.261) on one Windows PC, with DefiladeSE 1.2.1 and 1.3.0. The war was overwritten without the mod, and stayed the same with it after four short battles and when the window was closed in one |
| Matches you join leave your saved war alone | Leaving somebody else's Frontlines match, or closing the game in it, replaces your war with theirs | Not between two players yet. It has only passed in a small imitation of the game |

- It can't bring back a war that is already overwritten, and it doesn't make backups.
- A Frontlines match that you host still becomes your saved war, as without the mod.
- If an update of Defilade changes something a fix needs, that fix stays off and tells you.

## Installing

You need Defilade on Steam and [Defilade Script Extender (DefiladeSE)](https://www.nexusmods.com/defilade/mods/3), which loads mods.

**With [Defilade Mod Management](https://www.nexusmods.com/defilade/mods/208):** download the zip and don't unpack it. Choose **Add mods**, pick the zip, make sure the mod is turned on, and choose **Play with mods**.

**By hand:** unpack the zip and put the folder `defilade_hotfixes` into the folder `mods` in Defilade's folder.

Press F9 in the game to turn a fix off or on.

## Found another fault?

Open an issue. Say what you did, what happened, and which versions of Defilade and DefiladeSE you have. Leave other players' names out of logs.

## Adding a fix

Each file in `defilade_hotfixes/fixes` is one fix. The top of [`main.gd`](defilade_hotfixes/main.gd) says what it needs. `python3 pack.py` makes the zip in `build/`.

## Licence

[GPL 3.0 only](LICENSE). Made with the help of generative AI.
