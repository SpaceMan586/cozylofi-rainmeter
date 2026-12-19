Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
mode = "battery"
If WScript.Arguments.Count > 0 Then
    mode = WScript.Arguments(0)
End If
cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & scriptDir & "\SwitchMode.ps1"" -Mode " & mode
shell.Run cmd, 0, False
