# sync-eclipse-workspaces.ps1
# SPD2Code のルール（Copilot の規約・Gemini スキル・Claude スキル）を、Eclipse のインストールスクリプト
# （auto-setup-eclipse-2026）に同梱するワークスペースのサンプルプロジェクトの .github へ写す。
#
#   Java     → eclipse-2026\workspace\basic\.github
#   SpringBoot → eclipse-2026\workspace_spring\sample\.github
#   css\style.css → eclipse-2026\workspace_spring\sample\src\main\resources\static\css\style.css
#                   （Thymeleaf テンプレート用の CSS。.github と違い、フォルダの他のファイルは消さない）
#
# 使い方（どこからでもよい）:
#   powershell -ExecutionPolicy Bypass -File I:\SPD2Code\tools\sync-eclipse-workspaces.ps1
#   powershell -ExecutionPolicy Bypass -File I:\SPD2Code\tools\sync-eclipse-workspaces.ps1 -Target D:\work\auto-setup-eclipse-2026
#
# SpringBoot/Gemini-skill/build/build-skill.ps1 と Java/Claude-skill/build/build-claude.ps1 の最後に呼ばれる。
#
# - 下の表（$map）に書いたファイルだけを写す。内容が同じファイルは写さない。
# - 表に無いファイルがコピー先の .github にあれば消す（古い規約が残って Copilot に読まれないように）。
# - Copilot は .github の直下の copilot-instructions.md と .github\instructions\ しか読まないので、規約はそこに置く。
# - README・CHANGELOG・HowTo の html・build は写さない（ワークスペースで使わないため）。
# - コピー先のフォルダが無いとき（別のパソコンなど）は、何もせずに知らせるだけで、エラーにしない。
# - auto-setup-eclipse-2026 のコミットとプッシュはしない。
#
# このスクリプトは UTF-8（BOM付き）で保存すること（Windows PowerShell 5.1 が日本語を正しく読むため）。

param(
    # auto-setup-eclipse-2026 のフォルダ
    [string]$Target = 'I:\work-eclipse\auto-setup-eclipse-2026'
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot

# コピー先（.github からの相対パス） = コピー元（SPD2Code からの相対パス）
$map = @{
    'eclipse-2026\workspace\basic\.github' = [ordered]@{
        'copilot-instructions.md'               = 'Java\GitHub-Copilot\copilot-instructions.md'
        'Claude-skill\spd-to-java-generator.zip' = 'Java\Claude-skill\spd-to-java-generator.zip'
        'Gemini-skill\SKILL.md'                 = 'Java\Gemini-skill\SKILL.md'
        'Gemini-skill\ガイドライン.txt'         = 'Java\Gemini-skill\ガイドライン.txt'
        'Gemini-skill\pom.xml'                  = 'Java\Gemini-skill\pom.xml'
    }
    'eclipse-2026\workspace_spring\sample\.github' = [ordered]@{
        'copilot-instructions.md'                     = 'SpringBoot\GitHub-Copilot\copilot-instructions.md'
        'instructions\spd-core.instructions.md'       = 'SpringBoot\GitHub-Copilot\instructions\spd-core.instructions.md'
        'spd-rules\springboot-java.md'                = 'SpringBoot\GitHub-Copilot\spd-rules\springboot-java.md'
        'spd-rules\thymeleaf.md'                      = 'SpringBoot\GitHub-Copilot\spd-rules\thymeleaf.md'
        'Claude-skill\spd-to-springboot-generator.zip' = 'SpringBoot\Claude-skill\spd-to-springboot-generator.zip'
        'Gemini-skill\SKILL.md'                       = 'SpringBoot\Gemini-skill\SKILL.md'
        'Gemini-skill\ガイドライン-共通.txt'          = 'SpringBoot\Gemini-skill\ガイドライン-共通.txt'
        'Gemini-skill\ガイドライン-SpringBoot.txt'    = 'SpringBoot\Gemini-skill\ガイドライン-SpringBoot.txt'
        'Gemini-skill\ガイドライン-Thymeleaf.txt'     = 'SpringBoot\Gemini-skill\ガイドライン-Thymeleaf.txt'
        'Gemini-skill\pom.xml'                        = 'SpringBoot\Gemini-skill\pom.xml'
    }
}

# .github の外に写す1つずつのファイル：コピー先（auto-setup-eclipse-2026 からの相対パス） = コピー元
# コピー先のフォルダにある他のファイルは消さない。プロジェクト（コピー先の最初の3階層）が無ければ写さない。
$singles = [ordered]@{
    'eclipse-2026\workspace_spring\sample\src\main\resources\static\css\style.css' = 'css\style.css'
}

if (-not (Test-Path -LiteralPath $Target)) {
    Write-Host "Eclipse のワークスペースへの同期：$Target が無いので、何もしませんでした"
    return
}

function Test-SameFile([string]$a, [string]$b) {
    if (-not (Test-Path -LiteralPath $b)) { return $false }
    if ((Get-Item -LiteralPath $a).Length -ne (Get-Item -LiteralPath $b).Length) { return $false }
    return (Get-FileHash -LiteralPath $a -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $b -Algorithm SHA256).Hash
}

$changed = 0
foreach ($ws in $map.Keys) {
    $dest = Join-Path $Target $ws
    $files = $map[$ws]
    if (-not (Test-Path -LiteralPath (Split-Path -Parent $dest))) {
        Write-Host "同期しません（プロジェクトが無い）: $ws"
        continue
    }
    New-Item -ItemType Directory -Path $dest -Force | Out-Null

    # 表のファイルを写す
    foreach ($rel in $files.Keys) {
        $src = Join-Path $repo $files[$rel]
        if (-not (Test-Path -LiteralPath $src)) { throw "コピー元がありません: $src" }
        $to = Join-Path $dest $rel
        if (Test-SameFile $src $to) { continue }
        New-Item -ItemType Directory -Path (Split-Path -Parent $to) -Force | Out-Null
        Copy-Item -LiteralPath $src -Destination $to -Force
        Write-Host "更新  $ws\$rel"
        $changed++
    }

    # 表に無いファイルを消す
    $keep = @($files.Keys | ForEach-Object { (Join-Path $dest $_).ToLowerInvariant() })
    foreach ($f in @(Get-ChildItem -LiteralPath $dest -Recurse -File -Force)) {
        if ($keep -notcontains $f.FullName.ToLowerInvariant()) {
            Remove-Item -LiteralPath $f.FullName -Force
            Write-Host ("削除  $ws\" + $f.FullName.Substring($dest.Length + 1))
            $changed++
        }
    }
    # 空になったフォルダを消す（深いものから）
    foreach ($d in @(Get-ChildItem -LiteralPath $dest -Recurse -Directory -Force | Sort-Object { $_.FullName.Length } -Descending)) {
        if (-not (Get-ChildItem -LiteralPath $d.FullName -Force)) {
            Remove-Item -LiteralPath $d.FullName -Force
            Write-Host ("削除  $ws\" + $d.FullName.Substring($dest.Length + 1) + '\')
        }
    }
}

foreach ($rel in $singles.Keys) {
    $project = Join-Path $Target (($rel -split '\\')[0..2] -join '\')
    if (-not (Test-Path -LiteralPath $project)) {
        Write-Host "同期しません（プロジェクトが無い）: $rel"
        continue
    }
    $src = Join-Path $repo $singles[$rel]
    if (-not (Test-Path -LiteralPath $src)) { throw "コピー元がありません: $src" }
    $to = Join-Path $Target $rel
    if (Test-SameFile $src $to) { continue }
    New-Item -ItemType Directory -Path (Split-Path -Parent $to) -Force | Out-Null
    Copy-Item -LiteralPath $src -Destination $to -Force
    Write-Host "更新  $rel"
    $changed++
}

if ($changed -eq 0) {
    Write-Host 'Eclipse のワークスペースへの同期：変更なし'
} else {
    Write-Host "Eclipse のワークスペースへの同期：$changed 件（auto-setup-eclipse-2026 のコミットは手で行う）"
}
