Defilade Hotfixes
=================

A collection of hotfixes for faults in Defilade itself. More will be added as we find and repair them. It doesn't
change how a battle plays, and it never changes the game's own files.


Fixes so far
------------
Defilade keeps one saved Frontlines war. Two things can replace it with a battle that isn't yours to keep:

- Defend battles: when you leave a Defend battle, the game writes that battle over your saved war. With this
  mod your war stays as it was.
- Matches you join: when you leave somebody else's Frontlines match, or close the game in it, their war
  replaces yours. With this mod it goes into a file of its own instead.

With Defilade 0.1.275 (25 December 2026) or newer you don't need these two fixes, because the game now does both
by itself. The mod notices that and does nothing there.

Each fix has its own switch under F9. Nobody else in a match needs the mod.


What was tried
--------------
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
- Made for Defilade 0.1.261. In 0.1.275 and newer the fixes so far have nothing to do.
- Free software under the GNU GPL, version 3 only. The text is in LICENSE. Made with the help of
  generative AI.
