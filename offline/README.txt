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
   Setup records this folder's network path on the PC in  %APPDATA%\TipCalc\local.ini  (path= line at the top).
   If this folder ever moves, edit that line (or run Setup.vbs again from the new location; it updates only
   the path line and keeps your other settings in that file).

UPDATING
Replace modern.html and/or classic.hta in this folder. Each PC updates the next time someone starts the calculator.
Give normal users read-only access to this folder, and keep write access to one or two people:
anything saved here runs on every PC that launches it.

DIFFERENT SETTINGS ON ONE PC (screen size, scale)
settings.ini on this share holds the defaults for every PC. To change something on just one PC, open
%APPDATA%\TipCalc\local.ini on that PC (Setup creates it with every option set to auto), and replace
auto with a value. auto means "use the shared setting". A value in local.ini wins over settings.ini,
and local.ini is never overwritten by updates. Options:
  width, height                  window size of the modern version, in pixels
  scale                          modern version only: 1 = full size, 0.75 = three quarters
  classic_width, classic_height  window size of the classic version
  version                        auto, modern or classic

IF WINDOWS BLOCKS THE FILES
Files that came from the internet or an email can be blocked. Right-click the file (or the zip), choose
Properties, and tick Unblock before extracting.
