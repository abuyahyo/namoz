Set objShell = CreateObject("WScript.Shell")
strScriptPath = WScript.ScriptFullName
strFolder = Left(strScriptPath, InStrRev(strScriptPath, "\"))
strLogPath = strFolder & "startup.log"
strCommand = "cmd.exe /d /c powershell.exe -NoProfile -WindowStyle Hidden -File """ & strFolder & "widget.ps1"" 1>>""" & strLogPath & """ 2>&1"
objShell.Run strCommand, 0, False
