$ErrorActionPreference = 'Stop'

$taskName = 'AutoHotkey CapsLock IME'
$exePath = "$PSScriptRoot\Switch_AutoEN_By_John_Ver2.3.exe"
$workDir = "$PSScriptRoot"
$startupPath = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\Switch_AutoEN_By_John_Ver2.3.exe.lnk"
$backupDir = "$PSScriptRoot\StartupShortcutBackup"
$backupPath = Join-Path $backupDir 'Switch_AutoEN_By_John_Ver2.3.exe.lnk'
$userId = "$env:USERDOMAIN\$env:USERNAME"

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principalCheck = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principalCheck.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw '이 설치 스크립트는 관리자 권한이 필요합니다.'
}

if (-not (Test-Path -LiteralPath $exePath -PathType Leaf)) {
    throw "실행 파일이 없습니다: $exePath"
}

$resolvedExe = (Resolve-Path -LiteralPath $exePath).Path
$resolvedWork = (Resolve-Path -LiteralPath $workDir).Path
if (-not $resolvedExe.StartsWith($resolvedWork, [StringComparison]::OrdinalIgnoreCase)) {
    throw '실행 파일 경로 검증에 실패했습니다.'
}

$action = New-ScheduledTaskAction -Execute $resolvedExe -WorkingDirectory $resolvedWork
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $userId
$principal = New-ScheduledTaskPrincipal -UserId $userId -LogonType Interactive -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet `
    -StartWhenAvailable `
    -MultipleInstances IgnoreNew `
    -ExecutionTimeLimit ([TimeSpan]::Zero)

Register-ScheduledTask `
    -TaskName $taskName `
    -Action $action `
    -Trigger $trigger `
    -Principal $principal `
    -Settings $settings `
    -Description 'Caps Lock short press toggles Korean/English; long press toggles Caps Lock. Runs elevated for administrator terminals.' `
    -Force | Out-Null

$registered = Get-ScheduledTask -TaskName $taskName
if ($registered.Principal.RunLevel -ne 'Highest') {
    throw '예약 작업이 최고 권한으로 등록되지 않았습니다.'
}

if (Test-Path -LiteralPath $startupPath -PathType Leaf) {
    if (-not (Test-Path -LiteralPath $backupDir)) {
        New-Item -ItemType Directory -Path $backupDir | Out-Null
    }

    $resolvedBackupDir = (Resolve-Path -LiteralPath $backupDir).Path
    if (-not $resolvedBackupDir.StartsWith($resolvedWork, [StringComparison]::OrdinalIgnoreCase)) {
        throw '시작프로그램 바로가기 백업 경로 검증에 실패했습니다.'
    }

    if (Test-Path -LiteralPath $backupPath) {
        $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        $backupPath = Join-Path $backupDir "Switch_AutoEN_By_John_Ver2.3.exe.$timestamp.lnk"
    }

    Move-Item -LiteralPath $startupPath -Destination $backupPath
}

Get-CimInstance Win32_Process |
    Where-Object { $_.ExecutablePath -eq $resolvedExe } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force }

Start-ScheduledTask -TaskName $taskName
Start-Sleep -Seconds 2

$taskInfo = Get-ScheduledTaskInfo -TaskName $taskName
# 267009(0x41301) = 실행 중. 스크립트가 계속 켜져 있으므로 정상이다.
if ($taskInfo.LastTaskResult -notin 0, 267009) {
    throw "예약 작업 실행 결과가 정상이 아닙니다: $($taskInfo.LastTaskResult)"
}

exit 0
