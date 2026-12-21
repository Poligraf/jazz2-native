JAZZ² RESURRECTION for the Pandory DX  (test build)
===================================================
A reimplementation of Jazz Jackrabbit 2 (https://github.com/deathkiller/jazz2-native, built from commit
fe5dc4ef7613495b0c87f8f234d7c58c857ab531). It needs the game files of the original Jazz Jackrabbit 2 (they are not included).

GAME FILES
  Copy the contents of your original Jazz Jackrabbit 2 folder into   <card>/pandory/jazz2/Source/
  (the files LEVEL*.J2L, ANIMS.J2A, *.J2T, MAINMENU.J2L ... of the full game, Holiday Hare '98, Christmas Chronicles or the
  Shareware Demo). Without them the game shows a message.
  The first start converts the data (this can take a while on the device); keep the card free of other work meanwhile.

CONTROLS (the cabinet)
  Player 1: arrows, button 1 (A) = fire, button 2 (B) = jump, button 3 (C) = run, button 4 (D) = change weapon, 1 = Start/menu
  Player 2: PageUp/PageDown/Home/End, K = fire, L = jump, M = run, N = change weapon, 2 = menu
  Menus: arrows move, button 1 (A) chooses, Start (1) goes back / opens the pause menu; "Quit" is the last entry of the main menu.
  Down + jump in the air is the butt stomp. The controls can be changed in the game's options.

FILES
  jazz2.log      log of the launcher and the game's output (create an empty file "nolog" here to stop it)
  Jazz2.log      the game's own log, and Jazz2.config its settings, are under .config/Jazz² Resurrection/ here

This test build draws with OpenGL ES 2.0 on the Mali-400. If the screen stays black or the game ends at start,
send jazz2.log. Licence: GNU GPL v3 (LICENSE.txt, licenses/).
