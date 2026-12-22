' Tip Tool Calculator launcher
' Checks the shared folder for a newer copy, updates the local copy, then opens the calculator.
' If the shared folder can't be reached, it just opens the local copy.
Option Explicit

Dim sh, fso, here, shareDir, arg, arg0, settings
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
here = fso.GetParentFolderName(WScript.ScriptFullName)
settings = here & "\settings.ini"
arg0 = ""
If WScript.Arguments.Count > 0 Then arg0 = WScript.Arguments(0)

Function IniGet(path, key, dflt)
  Dim ts, line, p
  IniGet = dflt
  If Not fso.FileExists(path) Then Exit Function
  On Error Resume Next
  Set ts = fso.OpenTextFile(path, 1, False)
  If Err.Number <> 0 Then
    Err.Clear
    Exit Function
  End If
  Do While Not ts.AtEndOfStream
    line = Trim(ts.ReadLine)
    p = InStr(line, "=")
    If p > 1 And Left(line, 1) <> ";" And Left(line, 1) <> "[" Then
      If LCase(Trim(Left(line, p - 1))) = LCase(key) Then IniGet = Trim(Mid(line, p + 1))
    End If
  Loop
  ts.Close
End Function

' A value in local.ini (this PC only) wins over the same value in settings.ini (shared by every PC).
' "auto" (or nothing) in local.ini means: use the shared setting. "auto" in settings.ini means: built-in default.
Function Setting(key, dflt)
  Dim v
  v = IniGet(here & "\local.ini", key, "")
  If v = "" Or LCase(v) = "auto" Then v = IniGet(settings, key, dflt)
  If LCase(v) = "auto" Then v = dflt
  Setting = v
End Function

Sub SyncFile(srcDir, dstDir, name)
  Dim s, d
  s = srcDir & "\" & name
  d = dstDir & "\" & name
  On Error Resume Next
  If Not fso.FileExists(s) Then Exit Sub
  If fso.FileExists(d) Then
    If Abs(DateDiff("s", fso.GetFile(s).DateLastModified, fso.GetFile(d).DateLastModified)) <= 2 And fso.GetFile(s).Size = fso.GetFile(d).Size Then Exit Sub
  End If
  fso.CopyFile s, d, True
End Sub

Function OsMajor()
  Dim v
  OsMajor = 5
  On Error Resume Next
  v = sh.RegRead("HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\CurrentVersion")
  If Err.Number <> 0 Then
    Err.Clear
    Exit Function
  End If
  If InStr(v, ".") > 1 Then OsMajor = CInt(Left(v, InStr(v, ".") - 1))
End Function

Function FindBrowser()
  Dim cands, i, p
  FindBrowser = ""
  cands = Array( _
    "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe", _
    "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe", _
    "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe", _
    "%ProgramFiles%\Google\Chrome\Application\chrome.exe", _
    "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe")
  For i = 0 To UBound(cands)
    p = sh.ExpandEnvironmentStrings(cands(i))
    If InStr(p, "%") = 0 Then
      If fso.FileExists(p) Then
        FindBrowser = p
        Exit Function
      End If
    End If
  Next
End Function

' ---- 1. update from the share (quietly skipped if it isn't reachable) ----
Dim names, i
shareDir = IniGet(here & "\local.ini", "path", "")
If shareDir = "" Then shareDir = IniGet(here & "\config.ini", "path", "")   ' older installs
If shareDir = "" And LCase(arg0) <> "sync" Then
  MsgBox "This PC isn't linked to the shared folder, so it won't get updates." & vbCrLf & "To fix that, open the shared folder and run Setup.vbs.", 48, "Tool Tip Calculator"
End If
If shareDir <> "" Then
  On Error Resume Next
  If fso.FolderExists(shareDir) Then
    names = Array("modern.html", "classic.hta", "settings.ini", "icon.ico")
    For i = 0 To UBound(names)
      SyncFile shareDir, here, names(i)
    Next
  End If
  On Error GoTo 0
End If

arg = LCase(arg0)
If arg = "sync" Then WScript.Quit

' ---- 2. pick which version to open ----
Dim ver, useModern, browser, w, h, scale, Q, url, cmd
Q = Chr(34)
ver = LCase(Setting("version", "auto"))
useModern = False
If ver = "modern" Then useModern = True
If ver = "auto" Then
  If OsMajor() >= 6 Then useModern = True
End If
browser = ""
If useModern Then
  browser = FindBrowser()
  If browser = "" Then useModern = False
End If

If useModern Then
  If Not fso.FileExists(here & "\modern.html") Then
    MsgBox "The calculator files are missing and the shared folder can't be reached." & vbCrLf & "Connect to the network and try again.", 48, "Tool Tip Calculator"
    WScript.Quit
  End If
  w = Setting("width", "760")
  h = Setting("height", "580")
  scale = Replace(Setting("scale", ""), ",", ".")
  url = "file:///" & Replace(Replace(here & "\modern.html", "\", "/"), " ", "%20")
  If scale <> "" Then url = url & "?scale=" & scale
  cmd = Q & browser & Q & " " & Q & "--app=" & url & Q & " --window-size=" & w & "," & h
  sh.Run cmd, 1, False
Else
  If Not fso.FileExists(here & "\classic.hta") Then
    MsgBox "The calculator files are missing and the shared folder can't be reached." & vbCrLf & "Connect to the network and try again.", 48, "Tool Tip Calculator"
    WScript.Quit
  End If
  sh.Run "mshta.exe " & Q & here & "\classic.hta" & Q, 1, False
End If
