# skills 폴더의 스킬을 Claude Code 스킬 폴더에 설치합니다.
#   -Force  같은 이름의 스킬이 있으면 새 버전으로 바꿉니다.
#   -Link   복사하지 않고 이 폴더를 연결합니다(스킬을 직접 고치는 PC용).
param(
    [switch]$Force,
    [switch]$Link,
    [string]$Target = (Join-Path $env:USERPROFILE '.claude\skills')
)
$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'skills'
New-Item -ItemType Directory -Force -Path $Target | Out-Null

foreach ($skill in Get-ChildItem -LiteralPath $source -Directory) {
    $dest = Join-Path $Target $skill.Name
    $old = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
    if ($old) {
        if (-not $Force) {
            Write-Host "건너뜀: $($skill.Name) (이미 있습니다. 바꾸려면 -Force를 붙이세요.)"
            continue
        }
        # 연결된 폴더는 연결만 끊고 원본은 남깁니다.
        if ($old.LinkType) { [IO.Directory]::Delete($dest) }
        else { Remove-Item -LiteralPath $dest -Recurse -Force }
    }
    if ($Link) {
        New-Item -ItemType Junction -Path $dest -Target $skill.FullName | Out-Null
        Write-Host "연결함: $($skill.Name)"
    }
    else {
        Copy-Item -LiteralPath $skill.FullName -Destination $dest -Recurse
        Get-ChildItem -LiteralPath $dest -Recurse -File | Unblock-File
        Write-Host "설치함: $($skill.Name)"
    }
}
Write-Host "완료했습니다. Claude Code를 새로 시작하면 적용됩니다."
