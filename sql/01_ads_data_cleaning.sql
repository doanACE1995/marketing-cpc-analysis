-- 1. Kiểm tra quy mô, khung thời gian và dữ liệu bất thường (Data Profiling)
-- Kết quả: 1,800 rows | 2024-01-01 đến 2024-12-30 | 0 NULL | 0 anomalous_rows
SELECT
    COUNT(*) AS total_rows,
    MIN(date) AS min_date,
    MAX(date) AS max_date,
    COUNT(*) - COUNT(ad_spend) AS null_spend,
    COUNT(*) - COUNT(revenue) AS null_revenue,
    SUM(CASE WHEN ad_spend <= 0 OR clicks > impressions THEN 1 ELSE 0 END) AS anomalous_rows
FROM global_ads_performance_dataset;

-- 2. Hiệu suất tổng thể và ROAS thực tế theo từng nền tảng
-- Kết quả: Tổng chi $11.11M, Doanh thu $54.18M (ROAS 4.88x).
-- Google Ads chiếm 57.2% ngân sách nhưng ROAS thấp nhất (3.47x, CPA $48.43), trong khi TikTok Ads chỉ chiếm 23.9% chi tiêu nhưng đạt ROAS 7.62x (CPA $21.67).
SELECT
    platform,
    COUNT(*) AS total_campaigns,
    ROUND(SUM(ad_spend), 2) AS total_spend,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(revenue) * 1.0 / NULLIF(SUM(ad_spend), 0), 2) AS actual_roas,
    ROUND(SUM(ad_spend) * 1.0 / NULLIF(SUM(clicks), 0), 2) AS actual_cpc,
    ROUND(SUM(ad_spend) * 1.0 / NULLIF(SUM(conversions), 0), 2) AS actual_cpa
FROM global_ads_performance_dataset
GROUP BY platform
ORDER BY actual_roas DESC;
