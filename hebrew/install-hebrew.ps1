$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot '..\target\release'
$dst = Join-Path $env:LOCALAPPDATA 'Programs\rustyfiles-hebrew'
$running = Get-Process rustyfiles -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$dst\*" }
if ($running) { Write-Host 'Close the Hebrew rustyfiles window first, then run this again.'; exit 1 }
New-Item -ItemType Directory -Force $dst | Out-Null
foreach ($f in 'rustyfiles.exe', 'directlook.exe', 'rustyfiles-elevated.exe', 'rustyfiles-shellguard.exe') {
    Copy-Item (Join-Path $src $f) $dst -Force
}
$exe = Join-Path $dst 'rustyfiles.exe'
$cmd = "`$env:RUSTYFILES_INSTANCE='hebrew'; `$env:RUSTYFILES_CONFIG_DIR=Join-Path `$env:APPDATA 'rustyfiles-hebrew'; Start-Process -FilePath '$exe' -WorkingDirectory `$env:USERPROFILE"
$enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd))
$sh = New-Object -ComObject WScript.Shell
foreach ($dir in [Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs')) {
    $s = $sh.CreateShortcut((Join-Path $dir 'rustyfiles עברית.lnk'))
    $s.TargetPath = "$env:WINDIR\System32\conhost.exe"
    $s.Arguments = "--headless powershell.exe -NoProfile -WindowStyle Hidden -EncodedCommand $enc"
    $s.WorkingDirectory = $env:USERPROFILE
    $s.IconLocation = "$exe,0"
    $s.Description = 'rustyfiles in Hebrew, right to left'
    $s.Save()
}
Write-Host "Installed to $dst"
Get-ChildItem $dst | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize
