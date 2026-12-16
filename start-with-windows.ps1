$ahk = 'C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe'
$script = Join-Path $PSScriptRoot 'ai-pad.ahk'
$link = Join-Path ([Environment]::GetFolderPath('Startup')) 'AI Magic Pad.lnk'
$s = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
$s.TargetPath = $ahk
$s.Arguments = '/restart "' + $script + '"'
$s.WorkingDirectory = $PSScriptRoot
$s.Save()
"shortcut: $link  exists=$(Test-Path $link)"
Start-Process $link
Start-Sleep 3
"running from: " + (Get-CimInstance Win32_Process -Filter "Name='AutoHotkey64.exe'").CommandLine
"ollama at startup: $(Test-Path (Join-Path ([Environment]::GetFolderPath('Startup')) 'Ollama.lnk'))"
