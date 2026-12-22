' Tip Tool Calculator setup - run once on each computer (double-click this file from the shared folder).
' Copies the launcher to this PC, remembers where the shared folder is, and puts a shortcut on the desktop.
Option Explicit

Dim sh, fso, net, here, localDir, ts, lnk, desk, Q
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
Set net = CreateObject("WScript.Network")
Q = Chr(34)

' If this was started from a mapped drive letter, store the full network path instead,
' because drive letters can differ between computers.
Function ToUnc(p)
  Dim drives, i
  ToUnc = p
  If Mid(p, 2, 1) = ":" Then
    On Error Resume Next
    Set drives = net.EnumNetworkDrives
    For i = 0 To drives.Count - 2 Step 2
      If UCase(drives.Item(i)) = UCase(Left(p, 2)) Then
        ToUnc = drives.Item(i + 1) & Mid(p, 3)
        Exit For
      End If
    Next
  End If
End Function

here = ToUnc(fso.GetParentFolderName(WScript.ScriptFullName))
localDir = sh.ExpandEnvironmentStrings("%APPDATA%") & "\TipCalc"

If Not fso.FileExists(here & "\Launcher.vbs") Then
  MsgBox "Launcher.vbs was not found next to Setup.vbs." & vbCrLf & "Extract the whole folder first, then run Setup.vbs again.", 48, "Tool Tip Calculator setup"
  WScript.Quit
End If

If Not fso.FolderExists(localDir) Then fso.CreateFolder localDir
fso.CopyFile here & "\Launcher.vbs", localDir & "\Launcher.vbs", True

Set ts = fso.CreateTextFile(localDir & "\config.ini", True)
ts.WriteLine "; Where the master copy of the calculator lives."
ts.WriteLine "; If the shared folder ever moves, change the path below."
ts.WriteLine "[share]"
ts.WriteLine "path=" & here
ts.Close

' per-PC overrides: created once, never overwritten
If Not fso.FileExists(localDir & "\local.ini") Then
  Set ts = fso.CreateTextFile(localDir & "\local.ini", True)
  ts.WriteLine "; Settings for THIS PC only. A number here wins over the shared settings.ini."
  ts.WriteLine "; auto = use the shared setting. Replace auto with a value to override it on this PC."
  ts.WriteLine "width=auto"
  ts.WriteLine "height=auto"
  ts.WriteLine "scale=auto"
  ts.WriteLine "classic_width=auto"
  ts.WriteLine "classic_height=auto"
  ts.WriteLine "version=auto"
  ts.Close
End If

' first update, so the files are here before the first launch
sh.Run "wscript.exe " & Q & localDir & "\Launcher.vbs" & Q & " sync", 0, True

Set lnk = sh.CreateShortcut(sh.SpecialFolders("Desktop") & "\Tool Tip Calculator.lnk")
lnk.TargetPath = sh.ExpandEnvironmentStrings("%SystemRoot%") & "\System32\wscript.exe"
lnk.Arguments = Q & localDir & "\Launcher.vbs" & Q
lnk.WorkingDirectory = localDir
If fso.FileExists(localDir & "\icon.ico") Then lnk.IconLocation = localDir & "\icon.ico,0"
lnk.Description = "Tool Tip Calculator"
lnk.Save

If fso.FileExists(localDir & "\classic.hta") Then
  MsgBox "Done. Use the " & Q & "Tool Tip Calculator" & Q & " shortcut on your desktop." & vbCrLf & vbCrLf & "Updates are taken from:" & vbCrLf & here, 64, "Tool Tip Calculator setup"
Else
  MsgBox "The shortcut was created, but the calculator files could not be copied from:" & vbCrLf & here & vbCrLf & vbCrLf & "Check that you can open that folder, then run Setup.vbs again.", 48, "Tool Tip Calculator setup"
End If
