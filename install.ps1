# Namoz prayer widget - one-line installer
# Usage:
#   irm https://raw.githubusercontent.com/abuyahyo/namoz/main/install.ps1 | iex

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ErrorActionPreference = 'Stop'

$Repo       = 'abuyahyo/namoz'
$InstallDir = Join-Path $env:USERPROFILE 'PrayerWidget'
$TmpRoot    = Join-Path $env:TEMP ("namoz-install-{0}" -f ([guid]::NewGuid().ToString('N')))
$TmpZip     = Join-Path $TmpRoot 'namoz-install.zip'
$TmpExtract = Join-Path $TmpRoot 'extract'

function Step([string]$msg) {
    Write-Host ('  ' + $msg) -NoNewline -ForegroundColor Gray
}
function StepOk { Write-Host ('  ' + [char]0x2713) -ForegroundColor Green }
function StepFail([string]$err) { Write-Host ('  ' + [char]0x2717) -ForegroundColor Red; Write-Host "    $err" -ForegroundColor Red }
function Remove-TemporaryFiles {
    Remove-Item $TmpRoot -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host '  Namoz vidjetini o''rnatish' -ForegroundColor Cyan
Write-Host ('  ' + ([char]0x2500).ToString() * 26) -ForegroundColor DarkGray
Write-Host ''

try {
    New-Item -ItemType Directory -Force -Path $TmpRoot | Out-Null

    # 1. Resolve the current main commit through the GitHub API.
    Step '1. Joriy main commit aniqlanmoqda...'
    $apiHeaders = @{ 'Accept' = 'application/vnd.github+json'; 'User-Agent' = 'namoz-installer' }
    $commitInfo = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/commits/main" -Headers $apiHeaders -UseBasicParsing
    $CommitSha = [string]$commitInfo.sha
    if ($CommitSha -notmatch '^[0-9a-fA-F]{40}$') {
        throw "GitHub API noto'g'ri commit SHA qaytardi."
    }
    $CommitSha = $CommitSha.ToLowerInvariant()
    $ZipUrl = "https://github.com/$Repo/archive/$CommitSha.zip"
    Write-Host ('  ' + [char]0x2713) -ForegroundColor Green
    Write-Host "    Tanlangan commit: $CommitSha" -ForegroundColor DarkGray

    # 2. Download an archive addressed by the exact, validated commit SHA.
    Step '2. Yuklab olinmoqda...'
    Invoke-WebRequest -Uri $ZipUrl -OutFile $TmpZip -UseBasicParsing
    StepOk

    # 3. Extract and validate the expected GitHub archive root and files.
    Step '3. Arxiv ochilmoqda va tekshirilmoqda...'
    New-Item -ItemType Directory -Force -Path $TmpExtract | Out-Null
    Expand-Archive -Path $TmpZip -DestinationPath $TmpExtract -Force
    $roots = @(Get-ChildItem $TmpExtract -Directory -Force)
    if ($roots.Count -ne 1 -or $roots[0].Name -notmatch ("^namoz-{0}$" -f $CommitSha)) {
        throw "Arxiv ildizi kutilgan namoz-$CommitSha katalogi emas."
    }
    $extracted = $roots[0]
    foreach ($required in @('install.ps1', 'start.vbs', 'widget.ps1', 'namoz.ico')) {
        $requiredPath = Join-Path $extracted.FullName $required
        if (-not (Test-Path $requiredPath -PathType Leaf)) {
            throw "Arxivda zarur fayl topilmadi: $required"
        }
    }
    StepOk

    # 4. Ask before stopping or replacing an existing installation.
    if (Test-Path $InstallDir) {
        Write-Host ''
        Write-Host "  Mavjud o'rnatma almashtiriladi: $InstallDir" -ForegroundColor Yellow
        Write-Host "  Commit: $CommitSha" -ForegroundColor Yellow
        $answer = Read-Host '  Davom etilsinmi? [y/N]'
        if ($answer -notmatch '^(y|yes|ha|h)$') {
            Write-Host '  O''rnatish bekor qilindi.' -ForegroundColor Yellow
            exit 0
        }
    }

    # 5. Stop any running instance only after explicit confirmation.
    Step '4. Eski nusxa to''xtatilmoqda...'
    try {
        Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object {
            $_.Name -eq 'powershell.exe' -and $_.CommandLine -like '*PrayerWidget*widget.ps1*'
        } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
        Start-Sleep -Milliseconds 700
        StepOk
    } catch { StepFail $_.Exception.Message }

    # 6. Replace files while preserving user state and development metadata.
    Step '5. Fayllar joylashtirilmoqda...'
    $configBackup = $null
    $cfgPath = Join-Path $InstallDir 'config.json'
    if (Test-Path $cfgPath -PathType Leaf) { $configBackup = Get-Content $cfgPath -Raw -Encoding UTF8 }

    if (Test-Path $InstallDir) {
        $preserved = @('config.json', '.git')
        Get-ChildItem $InstallDir -Force |
            Where-Object { $preserved -notcontains $_.Name } |
            Remove-Item -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    Get-ChildItem $extracted.FullName -Force | Copy-Item -Destination $InstallDir -Recurse -Force

    if ($null -ne $configBackup) {
        Set-Content -Path $cfgPath -Value $configBackup -Encoding utf8 -NoNewline
    }

    # This only removes download blocking metadata after the user confirmed this install.
    Get-ChildItem $InstallDir -Recurse -File |
        Where-Object { $_.Extension -in @('.ps1', '.vbs') } |
        Unblock-File
    StepOk

    # 7. Create Desktop + Startup shortcuts.
    Step '6. Yorliqlar yaratilmoqda...'
    try {
        $wsh    = New-Object -ComObject WScript.Shell
        $target = Join-Path $InstallDir 'start.vbs'
        $icon   = Join-Path $InstallDir 'namoz.ico'
        foreach ($folder in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Startup'))) {
            $lnk = Join-Path $folder 'Namoz.lnk'
            $sc = $wsh.CreateShortcut($lnk)
            $sc.TargetPath       = $target
            $sc.WorkingDirectory = $InstallDir
            $sc.IconLocation     = "$icon,0"
            $sc.Description      = 'Namoz vaqtlari widgeti'
            $sc.Save()
        }
        [Runtime.InteropServices.Marshal]::ReleaseComObject($wsh) | Out-Null
        StepOk
    } catch { StepFail $_.Exception.Message }

    # 8. Launch.
    Step '7. Vidjet ishga tushirilmoqda...'
    try {
        Start-Process wscript.exe -ArgumentList (Join-Path $InstallDir 'start.vbs')
        StepOk
    } catch { StepFail $_.Exception.Message }

    Write-Host ''
    Write-Host ('  ' + [char]0x2713 + ' Namoz vidjeti muvaffaqiyatli o''rnatildi') -ForegroundColor Green
    Write-Host "  Commit: $CommitSha" -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Joylashuv:        ' -NoNewline -ForegroundColor DarkGray; Write-Host $InstallDir
    Write-Host '  Ish stoli yorlig'': ' -NoNewline -ForegroundColor DarkGray; Write-Host 'Namoz'
    Write-Host '  Avtomatik ishga tushish: ' -NoNewline -ForegroundColor DarkGray; Write-Host 'Yoqilgan (Windows yoqilganida ochiladi)'
    Write-Host ''
    Write-Host ('  ' + [char]0x2699 + ' tugmasini bosib shahar va davlatni sozlang.') -ForegroundColor Yellow
    Write-Host ''
    Write-Host '  Olib tashlash uchun:' -ForegroundColor DarkGray
    Write-Host '    irm https://raw.githubusercontent.com/abuyahyo/namoz/main/uninstall.ps1 | iex' -ForegroundColor DarkGray
    Write-Host ''
} catch {
    StepFail $_.Exception.Message
    exit 1
} finally {
    Remove-TemporaryFiles
}
