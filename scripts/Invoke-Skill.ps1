<#
.SYNOPSIS
PowerShell runner for standalone skill repository tax-cit-quarterly-80pct-guard.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/tax-cit-quarterly-80pct-guard'
)

$ErrorActionPreference = 'Stop'
$SkillId = '034'
$SkillSlug = 'tax-cit-quarterly-80pct-guard'
$RepoUrl = 'https://github.com/vbc-official/tax-cit-quarterly-80pct-guard.git'

$RequiredInputs = @(
    @{ Field = 'Báo cáo KQKD quý & lũy kế'; Detail = 'Doanh thu, giá vốn, chi phí hoạt động, thu nhập khác lũy kế từ đầu năm đến cuối quý.' },
    @{ Field = 'Ước tính chi phí không được trừ'; Detail = 'Các khoản chi phí dự kiến loại trừ tại chỉ tiêu B4 (phạt vi phạm, khấu hao vượt mức, lãi vay vượt 30% EBITDA...).' },
    @{ Field = 'Lỗ năm trước được chuyển'; Detail = 'Số lỗ còn trong thời hạn 5 năm được phép chuyển sang bù trừ vào thu nhập tính thuế kỳ này.' },
    @{ Field = 'Số thuế TNDN đã tạm nộp'; Detail = 'Chứng từ nộp NSNN thuế TNDN của các quý trước trong năm.' }
)
$Checklist = @(
    'Bảng tính thuế TNDN tạm nộp từng quý (Q1, Q2, Q3, Q4).',
    'Báo cáo kiểm tra ngưỡng an toàn 80% trước hạn 30/01 năm sau.',
    'Giấy nộp tiền NSNN (đúng tiểu mục 1052) cho các kỳ phát sinh số thuế phải nộp.',
    'Bảng đối chiếu số thuế TNDN đã tạm nộp trên cổng eTax và sổ cái TK 3334.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Tính tạm nộp Thuế TNDN quý và kiểm soát ngưỡng an toàn 80%'
            Category = 'Thuế & Kế toán Doanh nghiệp 2026'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
