Defilade Hotfixes
=================

A collection of hotfixes for faults in Defilade itself. More will be added as we find and repair them. It doesn't
change how a battle plays, and it never changes the game's own files.


Fixes so far
------------
Long battles don't lose their connection: a big battle that you host can freeze after hours and end with "The host
stopped answering", although nothing crashed. The cause is a fault in the network part of Godot 4.7.1, the engine
under the game. With this mod the battle's messages are sent in a way that doesn't set it off. Only the host needs
it. For Defilade 0.1.275 and newer.

The build wheel has its colours: the wheel for building (key B in battles without supplies) can be a black disc
with black words on it. This gives it its colours back, on your own screen only.

Two more are for older versions. Defilade keeps one saved Frontlines war. Two things can replace it with a battle that isn't yours to keep:

- Defend battles: when you leave a Defend battle, the game writes that battle over your saved war. With this
  mod your war stays as it was.
- Matches you join: when you leave somebody else's Frontlines match, or close the game in it, their war
  replaces yours. With this mod it goes into a file of its own instead.

With Defilade 0.1.275 (25 December 2026) or newer you don't need those two, because the game now does both
by itself. The mod notices that and does nothing there.

Each fix has its own switch under F9. Nobody else in a match needs the mod.


What was tried
--------------
- Long battles: in the real game (0.1.277), in matches between two copies on one Windows PC, with DefiladeSE 1.3.2.
  To bring the fault out in minutes, the host's window was slowed down and got extra made-up messages. Without the
  fix it went silent within four minutes and the match was lost. With it the match ran its nine minutes to the end.
  Not tried yet: a match of several hours, or one over the internet.
- The build wheel: in the real game (0.1.277) on one Windows PC with DefiladeSE 1.3.2. Without the fix the wheel
  was black. With it all colours were there, in two short solo skirmishes and one mission of The Scenario Box.
- Defend battles, in the real game (0.1.261) on one Windows PC, with DefiladeSE 1.2.1 and 1.3.0. Without the mod
  the saved war was overwritten both times. With it the war stayed the same after four short battles, and when
  the window was closed in the middle of one.
- Matches you join: not tried between two players yet. We found this one by reading how the game works, and
  the fix has only passed in a small imitation of the game.
- Defilade 0.1.275, in the real game on one Windows PC, with DefiladeSE 1.3.2: the saved war stayed the same after
  three short Defend battles without the mod, and just so with it. The mod stood aside, and new Frontlines wars
  were saved as usual. That joining a match is repaired too, we only read in how the game works.


Installing
----------
1. Install DefiladeSE: https://www.nexusmods.com/defilade/mods/3
2. Put the folder "defilade_hotfixes" into the game's "mods" folder.
3. Press F9 in the game to turn fixes off or on.

To remove it, delete the folder.


Good to know
------------
- It can't bring back a war that is already overwritten.
- It doesn't back up your war. It only keeps these two things from replacing it.
- A Frontlines match that you host still becomes your saved war, as without the mod.
- If a game update changes something a fix needs, that fix stays off and tells you. If the game repairs a
  fault itself, you don't need that fix any more, and it isn't meant to get in the way.
- Made for Defilade 0.1.261 and newer. From 0.1.275 on, only the fixes for long battles and for
  the build wheel have something to do.
- Free software under the GNU GPL, version 3 only. The text is in LICENSE. Made with the help of
  generative AI.
