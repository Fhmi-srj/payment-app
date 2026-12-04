Set fso = CreateObject("Scripting.FileSystemObject")
Set WshShell = CreateObject("WScript.Shell")

userProfile = WshShell.ExpandEnvironmentStrings("%USERPROFILE%")
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)

cfExe = ""
If fso.FileExists("C:\Program Files (x86)\cloudflared\cloudflared.exe") Then
    cfExe = "C:\Program Files (x86)\cloudflared\cloudflared.exe"
ElseIf fso.FileExists("C:\Program Files\cloudflared\cloudflared.exe") Then
    cfExe = "C:\Program Files\cloudflared\cloudflared.exe"
Else
    cfExe = "cloudflared.exe"
End If

cfDir = ""
If fso.FileExists(userProfile & "\.cloudflared-annajah\config.yml") Then
    cfDir = userProfile & "\.cloudflared-annajah"
ElseIf fso.FileExists("C:\cloudflared\config.yml") Then
    cfDir = "C:\cloudflared"
ElseIf fso.FileExists(scriptDir & "\config.yml") Then
    cfDir = scriptDir
End If

If cfDir <> "" Then
    cmd = """" & cfExe & """ tunnel --config """ & cfDir & "\config.yml"" --logfile """ & cfDir & "\tunnel.log"" run"
    WshShell.Run cmd, 0, False
End If
