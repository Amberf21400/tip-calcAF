' Tip Tool Calculator setup - run once on each computer (double-click this file from the shared folder).
' Copies the launcher to this PC, remembers where the shared folder is, and puts a shortcut on the desktop.
Option Explicit

Dim sh, fso, net, here, localDir, lnk, Q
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

' This PC's settings file. A new one gets the share path plus every setting set to auto.
' If one already exists, only its path= line is updated and everything else is kept.
Sub WriteLocalIni(sharePath)
  Dim lp, f, txt, ln, found
  lp = localDir & "\local.ini"
  If fso.FileExists(lp) Then
    txt = ""
    found = False
    Set f = fso.OpenTextFile(lp, 1, False)
    Do While Not f.AtEndOfStream
      ln = f.ReadLine
      If LCase(Left(Trim(ln), 5)) = "path=" Then
        txt = txt & "path=" & sharePath & vbCrLf
        found = True
      Else
        txt = txt & ln & vbCrLf
      End If
    Loop
    f.Close
    If Not found Then txt = "path=" & sharePath & vbCrLf & txt
    Set f = fso.CreateTextFile(lp, True)
    f.Write txt
    f.Close
  Else
    Set f = fso.CreateTextFile(lp, True)
    f.WriteLine "; Settings for THIS PC only. This file is never overwritten by updates."
    f.WriteLine "; Where the master copy of the calculator lives. If the shared folder moves, change this line"
    f.WriteLine "; (or run Setup.vbs again from the new location)."
    f.WriteLine "path=" & sharePath
    f.WriteLine ""
    f.WriteLine "; A number below wins over the shared settings.ini."
    f.WriteLine "; auto = use the shared setting. Replace auto with a value to override it on this PC."
    f.WriteLine "width=auto"
    f.WriteLine "height=auto"
    f.WriteLine "scale=auto"
    f.WriteLine "classic_width=auto"
    f.WriteLine "classic_height=auto"
    f.WriteLine "version=auto"
    f.Close
  End If
End Sub

WriteLocalIni here
If fso.FileExists(localDir & "\config.ini") Then fso.DeleteFile localDir & "\config.ini", True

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
