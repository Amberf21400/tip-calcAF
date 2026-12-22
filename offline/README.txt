TIP TOOL CALCULATOR - SHARED FOLDER

WHAT THIS FOLDER IS
This is the master copy. Every PC keeps its own local copy and refreshes it from here each time the
calculator is started. If the PC can't reach this folder, it just uses the copy it already has.

FILES
  modern.html    the full version (Windows 7 and newer, needs Edge or Chrome)
  classic.hta    the plain version for Windows XP and any PC without Edge or Chrome
  settings.ini   window sizes and which version to use (edit it here; PCs pick it up on next launch)
  Launcher.vbs   what the desktop shortcut runs
  Setup.vbs      run once on each PC
  icon.ico       the shortcut icon

SETTING UP A PC
1. Open this shared folder on that PC (do not run anything from inside a zip).
2. Double-click Setup.vbs. A "Tool Tip Calculator" shortcut appears on that user's desktop.
   Setup records this folder's network path on the PC in  %APPDATA%\TipCalc\config.ini
   If this folder ever moves, edit the path= line in that file (or run Setup.vbs again from the new location).

UPDATING
Replace modern.html and/or classic.hta in this folder. Each PC updates the next time someone starts the calculator.
Give normal users read-only access to this folder, and keep write access to one or two people:
anything saved here runs on every PC that launches it.

IF WINDOWS BLOCKS THE FILES
Files that came from the internet or an email can be blocked. Right-click the file (or the zip), choose
Properties, and tick Unblock before extracting.
