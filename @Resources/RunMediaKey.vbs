Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
act = "playpause"
If WScript.Arguments.Count > 0 Then
    act = WScript.Arguments(0)
End If
cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & scriptDir & "\MediaKey.ps1"" -Action " & act
shell.Run cmd, 0, False
