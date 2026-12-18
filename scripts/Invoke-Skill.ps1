<#
.SYNOPSIS
PowerShell runner for standalone skill repository ads-retargeting-full-funnel-matrix.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/ads-retargeting-full-funnel-matrix'
)

$ErrorActionPreference = 'Stop'
$SkillId = '140'
$SkillSlug = 'ads-retargeting-full-funnel-matrix'
$RepoUrl = 'https://github.com/vbc-official/ads-retargeting-full-funnel-matrix.git'

$RequiredInputs = @(
    @{ Field = 'Lưu lượng tệp nguồn (Audience Pool)'; Detail = 'Số lượt truy cập web/tháng, lượt AddToCart/InitiateCheckout, lượng tương tác Fanpage/IG/Video và tệp khách đã mua.' },
    @{ Field = 'Chu kỳ cân nhắc mua hàng (Buying Cycle)'; Detail = 'Thời gian trung bình từ lúc khách biết đến sản phẩm đến khi ra quyết định mua (1-3 ngày với FMCG/Thời trang; 14-30 ngày với giá trị cao).' },
    @{ Field = 'Chính sách ưu đãi & Bằng chứng xã hội'; Detail = 'Mã giảm giá cứu giỏ hàng (Cart Abandonment), chính sách đổi trả/bảo hành, feedback khách hàng, video review.' },
    @{ Field = 'Kênh triển khai'; Detail = 'Meta Ads (DPA/Catalog + Video/Image), Google Display/YouTube/RLSA, TikTok Retargeting.' }
)
$Checklist = @(
    'Ma trận Phễu Remarketing 5 tầng (0-3D, 4-7D, 8-14D, 15-30D, 31-90D) kèm quy tắc Include/Exclude chi tiết.',
    'Kịch bản thông điệp và định dạng Creative tương ứng cho từng tầng.',
    'Bảng phân bổ ngân sách và ngưỡng Frequency Cap an toàn.',
    'Checklist kiểm tra Dynamic Catalog (DPA) và đồng bộ tệp Customer Match.'
)

$WorkflowSteps = @(
    @{ Step = 'Phân tầng tệp đối tượng theo 5 cửa sổ thời gian và loại trừ chéo'; Actions = @('Tầng 1 (0-3 ngày - Siêu nóng): Bỏ giỏ hàng / Bắt đầu thanh toán (AddToCart/IC 3D) nhưng chưa mua -> Loại trừ Purchased 30D.', 'Tầng 2 (4-7 ngày - Nóng): Xem sản phẩm / Bỏ giỏ hàng 7D -> Loại trừ tầng 0-3D và Purchased 30D. Tầng 3 (8-14 ngày - Ấm): Website Visitors / Engaged Social 14D -> Loại trừ 0-7D. Tầng 4 (15-30 ngày) & Tầng 5 (31-90 ngày - Khách cũ mua lại).') },
    @{ Step = 'Thiết kế thông điệp (Messaging) đúng tâm lý từng tầng'; Actions = @('0-3 ngày: Nhắc nhở nhẹ nhàng + Dynamic Product Ads (hiển thị đúng sản phẩm vừa xem) + cam kết giao nhanh/freeship hoặc mã giảm nhẹ chốt đơn.', '4-14 ngày: Đập tan rào cản nghi ngờ bằng Social Proof (review thực tế, chứng nhận chất lượng, hướng dẫn sử dụng chi tiết, chính sách bảo hành).') },
    @{ Step = 'Kích hoạt chiến dịch Tái kích hoạt & Bán chéo (30-90 ngày)'; Actions = @('Nhắm tệp khách đã mua hàng (Purchasers 30-90D) với sản phẩm bổ trợ (Cross-sell), gói nạp lại (Refill) hoặc bộ sưu tập mới.', 'Sử dụng tệp Customer List (email/SĐT) kết hợp Pixel Purchase để tăng độ phủ trên cả Meta và Google.') },
    @{ Step = 'Kiểm soát ngân sách và Frequency Cap tránh làm phiền'; Actions = @('Phân bổ ngân sách Retargeting chỉ chiếm 10%-20% tổng ngân sách (nếu tệp nhỏ < 10.000 người, chạy Reach hoặc gộp vào CBO/ASC tự phân phối).', 'Giữ Frequency 7 ngày ở mức 3-5 lần/người cho tầng nóng (0-7 ngày) và <= 2-3 lần/tuần cho tầng ấm (14-30 ngày).') },
    @{ Step = 'Theo dõi Incrementality (Hiệu quả gia tăng thực tế)'; Actions = @('So sánh CPA và ROAS của từng tầng; chú ý nếu tầng 14-30 ngày chỉ đạt ROAS thấp hoặc Frequency > 7 thì thu hẹp ngân sách.', 'Kiểm tra tỷ lệ khách hàng tự quay lại mua qua Organic/Direct để không trả tiền Retargeting cho những đơn vốn dĩ khách đã định mua.') }
)
$Rules = @(
    'Quy tắc loại trừ bắt buộc: Tầng sau luôn phải EXCLUDE tệp của Tầng trước và EXCLUDE tệp Đã mua hàng (trừ chiến dịch Up-sell/Cross-sell).',
    'Ngưỡng quy mô tệp tối thiểu để tách chiến dịch Retargeting riêng: >= 5.000 - 10.000 người/tệp (nếu nhỏ hơn, gộp chung 30D hoặc để Broad CBO tự retarget).',
    'Tỷ trọng ngân sách Retargeting khuyến nghị: 10%-15% tổng ngân sách (20% vào mùa Big Sale).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Thiết kế phễu Remarketing đa tầng (3, 7, 14, 30 và 90 ngày)'
            Category = 'Quảng cáo Trả phí Đa kênh (Paid Ads & Growth)'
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
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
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
