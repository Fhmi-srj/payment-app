Set fso = CreateObject("Scripting.FileSystemObject")
Set WshShell = CreateObject("WScript.Shell")

scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
projectDir = fso.GetParentFolderName(scriptDir)
printScript = projectDir & "\print-server\print-server.php"
logFile = projectDir & "\print-server\print-server.log"

phpExe = ""
If fso.FolderExists("C:\laragon\bin\php") Then
    For Each subFolder In fso.GetFolder("C:\laragon\bin\php").SubFolders
        candidate = subFolder.Path & "\php.exe"
        If fso.FileExists(candidate) Then
            phpExe = candidate
        End If
    Next
End If

If phpExe = "" Then
    phpExe = "php.exe"
End If

If fso.FileExists(printScript) Then
    cmd = "cmd /c """"" & phpExe & """ """ & printScript & """ --port=9100 --printer=POS58 > """ & logFile & """ 2>&1"""
    WshShell.Run cmd, 0, False
End If
