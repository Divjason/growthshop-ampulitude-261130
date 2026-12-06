-- EDIT SELECT 사업실적 분석
-- 실행: 2026-12-06 12:37 KST, BigQuery MCP run_query, 리전 US
-- 테이블: growthmarketing-261122-psj.marketing_lab.daily_performance (TABLE, 365행)
-- 원천: Google Sheets Daily_Performance (스프레드시트 1RLpiM_OvL4tdGKkI0LYY5MxpZj-1-1M9sxtKAfhpYKo)
-- 외부 테이블 growth_marketing.daily_sales, growth_marketing_261206.daily_sales 는
-- Drive 자격 증명 거부(Permission denied while getting Drive credentials)로 조회되지 않는다.
-- 기간: 2025-11-01 ~ 2026-10-31, 일별 1행
--
-- 비율은 일별 비율 컬럼(conversion_rate, cost_rate, operating_margin,
-- cancel_return_rate)의 평균이 아니다. 아래 식은 모두 기간 합계다.
--   구매 전환율     = SUM(orders) / SUM(visitors)
--   원가율           = SUM(cogs) / SUM(net_sales)
--   영업이익률       = SUM(operating_profit) / SUM(net_sales)
--   취소·반품률      = SUM(cancellations + returns) / SUM(orders)
--   광고비율         = SUM(ad_cost) / SUM(net_sales)
--   판매관리비율     = SUM(operating_expenses) / SUM(net_sales)
--   객단가           = SUM(net_sales) / SUM(net_orders)
--
-- 사업분기는 달력 분기가 아니다. 2025-11부터 3개월씩이다.
--   Q1 2025-11~2026-01, Q2 2026-02~2026-04, Q3 2026-05~2026-07, Q4 2026-08~2026-10
--
-- 이 파일은 읽기 전용 SELECT 3개다. BigQuery 스크립트가 아니므로 문단마다 따로 실행한다.

-- ---------------------------------------------------------------------------
-- 1. 정의식 점검. 차이가 0이 아니면 집계 전에 멈춘다.
-- ---------------------------------------------------------------------------
SELECT
  COUNT(*) AS days,
  MIN(date) AS period_start,
  MAX(date) AS period_end,
  COUNTIF(net_orders != orders - cancellations - returns) AS net_orders_gap,
  COUNTIF(net_sales != gross_sales - discount - cancel_refund - return_refund) AS net_sales_gap,
  COUNTIF(gross_profit != net_sales - cogs) AS gross_profit_gap,
  COUNTIF(
    operating_expenses
      != shipping_cost + ad_cost + payment_fee + labor_cost + system_cost + other_cost
  ) AS opex_gap,
  COUNTIF(operating_profit != net_sales - cogs - operating_expenses) AS operating_profit_gap,
  COUNTIF(orders = 0 OR visitors = 0 OR net_sales = 0 OR net_orders = 0) AS zero_denominator_days
FROM `growthmarketing-261122-psj.marketing_lab.daily_performance`;

-- ---------------------------------------------------------------------------
-- 2. 연간·월별·분기별 실적. 비율은 해당 기간 합계로 다시 계산한다.
-- ---------------------------------------------------------------------------
WITH daily AS (
  SELECT
    date,
    visitors,
    orders,
    cancellations,
    returns,
    net_orders,
    gross_sales,
    discount,
    cancel_refund,
    return_refund,
    net_sales,
    cogs,
    gross_profit,
    shipping_cost,
    ad_cost,
    payment_fee,
    labor_cost,
    system_cost,
    other_cost,
    operating_expenses,
    operating_profit,
    CASE EXTRACT(MONTH FROM date)
      WHEN 11 THEN 1
      WHEN 12 THEN 1
      WHEN 1 THEN 1
      WHEN 2 THEN 2
      WHEN 3 THEN 2
      WHEN 4 THEN 2
      WHEN 5 THEN 3
      WHEN 6 THEN 3
      WHEN 7 THEN 3
      WHEN 8 THEN 4
      WHEN 9 THEN 4
      WHEN 10 THEN 4
    END AS fiscal_quarter
  FROM `growthmarketing-261122-psj.marketing_lab.daily_performance`
),
labeled AS (
  SELECT
    'year' AS grain,
    0 AS period_order,
    '2025-11~2026-10' AS period_label,
    date,
    visitors,
    orders,
    cancellations,
    returns,
    net_orders,
    gross_sales,
    discount,
    cancel_refund,
    return_refund,
    net_sales,
    cogs,
    gross_profit,
    shipping_cost,
    ad_cost,
    payment_fee,
    labor_cost,
    system_cost,
    other_cost,
    operating_expenses,
    operating_profit
  FROM daily
  UNION ALL
  SELECT
    'month',
    EXTRACT(YEAR FROM date) * 100 + EXTRACT(MONTH FROM date),
    FORMAT_DATE('%Y-%m', date),
    date,
    visitors,
    orders,
    cancellations,
    returns,
    net_orders,
    gross_sales,
    discount,
    cancel_refund,
    return_refund,
    net_sales,
    cogs,
    gross_profit,
    shipping_cost,
    ad_cost,
    payment_fee,
    labor_cost,
    system_cost,
    other_cost,
    operating_expenses,
    operating_profit
  FROM daily
  UNION ALL
  SELECT
    'quarter',
    fiscal_quarter,
    CONCAT('Q', CAST(fiscal_quarter AS STRING)),
    date,
    visitors,
    orders,
    cancellations,
    returns,
    net_orders,
    gross_sales,
    discount,
    cancel_refund,
    return_refund,
    net_sales,
    cogs,
    gross_profit,
    shipping_cost,
    ad_cost,
    payment_fee,
    labor_cost,
    system_cost,
    other_cost,
    operating_expenses,
    operating_profit
  FROM daily
),
agg AS (
  SELECT
    grain,
    period_order,
    period_label,
    MIN(date) AS period_start,
    MAX(date) AS period_end,
    COUNT(*) AS days,
    COUNTIF(operating_profit < 0) AS loss_days,
    SUM(visitors) AS visitors,
    SUM(orders) AS orders,
    SUM(cancellations) AS cancellations,
    SUM(returns) AS returns,
    SUM(net_orders) AS net_orders,
    SUM(gross_sales) AS gross_sales,
    SUM(discount) AS discount,
    SUM(cancel_refund) AS cancel_refund,
    SUM(return_refund) AS return_refund,
    SUM(net_sales) AS net_sales,
    SUM(cogs) AS cogs,
    SUM(gross_profit) AS gross_profit,
    SUM(shipping_cost) AS shipping_cost,
    SUM(ad_cost) AS ad_cost,
    SUM(payment_fee) AS payment_fee,
    SUM(labor_cost) AS labor_cost,
    SUM(system_cost) AS system_cost,
    SUM(other_cost) AS other_cost,
    SUM(operating_expenses) AS operating_expenses,
    SUM(operating_profit) AS operating_profit
  FROM labeled
  GROUP BY grain, period_order, period_label
)
SELECT
  grain,
  period_order,
  period_label,
  period_start,
  period_end,
  days,
  loss_days,
  visitors,
  orders,
  net_orders,
  cancellations,
  returns,
  SAFE_DIVIDE(orders, visitors) AS conversion_rate,
  SAFE_DIVIDE(cancellations, orders) AS cancel_rate,
  SAFE_DIVIDE(returns, orders) AS return_rate,
  SAFE_DIVIDE(cancellations + returns, orders) AS cancel_return_rate,
  gross_sales,
  discount,
  SAFE_DIVIDE(discount, gross_sales) AS discount_rate,
  cancel_refund,
  return_refund,
  net_sales,
  cogs,
  SAFE_DIVIDE(cogs, net_sales) AS cost_rate,
  gross_profit,
  SAFE_DIVIDE(gross_profit, net_sales) AS gross_margin,
  shipping_cost,
  ad_cost,
  payment_fee,
  labor_cost,
  system_cost,
  other_cost,
  operating_expenses,
  SAFE_DIVIDE(ad_cost, net_sales) AS ad_to_sales,
  SAFE_DIVIDE(operating_expenses, net_sales) AS opex_to_sales,
  SAFE_DIVIDE(ad_cost, operating_expenses) AS ad_share_of_opex,
  operating_profit,
  SAFE_DIVIDE(operating_profit, net_sales) AS operating_margin,
  SAFE_DIVIDE(net_sales, net_orders) AS aov
FROM agg
ORDER BY
  CASE grain WHEN 'year' THEN 0 WHEN 'quarter' THEN 1 ELSE 2 END,
  period_order;

-- ---------------------------------------------------------------------------
-- 3. 사업 Q1 대비 Q4. change_amount = Q4 - Q1, change_ratio = (Q4 - Q1) / Q1.
--    비율 지표(is_rate)의 change_amount는 퍼센트포인트의 소수 표현이다(0.01 = 1%p).
--    객단가는 원 단위라 is_rate가 아니다.
-- ---------------------------------------------------------------------------
WITH daily AS (
  SELECT
    CASE EXTRACT(MONTH FROM date)
      WHEN 11 THEN 1
      WHEN 12 THEN 1
      WHEN 1 THEN 1
      WHEN 2 THEN 2
      WHEN 3 THEN 2
      WHEN 4 THEN 2
      WHEN 5 THEN 3
      WHEN 6 THEN 3
      WHEN 7 THEN 3
      WHEN 8 THEN 4
      WHEN 9 THEN 4
      WHEN 10 THEN 4
    END AS fiscal_quarter,
    visitors,
    orders,
    cancellations,
    returns,
    net_orders,
    gross_sales,
    discount,
    cancel_refund,
    return_refund,
    net_sales,
    cogs,
    gross_profit,
    shipping_cost,
    ad_cost,
    payment_fee,
    labor_cost,
    system_cost,
    other_cost,
    operating_expenses,
    operating_profit
  FROM `growthmarketing-261122-psj.marketing_lab.daily_performance`
),
quarter AS (
  SELECT
    fiscal_quarter,
    SUM(visitors) AS visitors,
    SUM(orders) AS orders,
    SUM(cancellations) AS cancellations,
    SUM(returns) AS returns,
    SUM(net_orders) AS net_orders,
    SUM(gross_sales) AS gross_sales,
    SUM(discount) AS discount,
    SUM(cancel_refund) AS cancel_refund,
    SUM(return_refund) AS return_refund,
    SUM(net_sales) AS net_sales,
    SUM(cogs) AS cogs,
    SUM(gross_profit) AS gross_profit,
    SUM(shipping_cost) AS shipping_cost,
    SUM(ad_cost) AS ad_cost,
    SUM(payment_fee) AS payment_fee,
    SUM(labor_cost) AS labor_cost,
    SUM(system_cost) AS system_cost,
    SUM(other_cost) AS other_cost,
    SUM(operating_expenses) AS operating_expenses,
    SUM(operating_profit) AS operating_profit,
    SAFE_DIVIDE(SUM(orders), SUM(visitors)) AS conversion_rate,
    SAFE_DIVIDE(SUM(cancellations), SUM(orders)) AS cancel_rate,
    SAFE_DIVIDE(SUM(returns), SUM(orders)) AS return_rate,
    SAFE_DIVIDE(SUM(cancellations) + SUM(returns), SUM(orders)) AS cancel_return_rate,
    SAFE_DIVIDE(SUM(cogs), SUM(net_sales)) AS cost_rate,
    SAFE_DIVIDE(SUM(operating_profit), SUM(net_sales)) AS operating_margin,
    SAFE_DIVIDE(SUM(ad_cost), SUM(net_sales)) AS ad_to_sales,
    SAFE_DIVIDE(SUM(operating_expenses), SUM(net_sales)) AS opex_to_sales,
    SAFE_DIVIDE(SUM(discount), SUM(gross_sales)) AS discount_rate,
    SAFE_DIVIDE(SUM(net_sales), SUM(net_orders)) AS aov
  FROM daily
  GROUP BY fiscal_quarter
),
ends AS (
  SELECT
    q1.visitors AS q1_visitors,
    q4.visitors AS q4_visitors,
    q1.orders AS q1_orders,
    q4.orders AS q4_orders,
    q1.net_orders AS q1_net_orders,
    q4.net_orders AS q4_net_orders,
    q1.cancellations AS q1_cancellations,
    q4.cancellations AS q4_cancellations,
    q1.returns AS q1_returns,
    q4.returns AS q4_returns,
    q1.conversion_rate AS q1_conversion_rate,
    q4.conversion_rate AS q4_conversion_rate,
    q1.cancel_rate AS q1_cancel_rate,
    q4.cancel_rate AS q4_cancel_rate,
    q1.return_rate AS q1_return_rate,
    q4.return_rate AS q4_return_rate,
    q1.cancel_return_rate AS q1_cancel_return_rate,
    q4.cancel_return_rate AS q4_cancel_return_rate,
    q1.gross_sales AS q1_gross_sales,
    q4.gross_sales AS q4_gross_sales,
    q1.discount AS q1_discount,
    q4.discount AS q4_discount,
    q1.discount_rate AS q1_discount_rate,
    q4.discount_rate AS q4_discount_rate,
    q1.cancel_refund AS q1_cancel_refund,
    q4.cancel_refund AS q4_cancel_refund,
    q1.return_refund AS q1_return_refund,
    q4.return_refund AS q4_return_refund,
    q1.net_sales AS q1_net_sales,
    q4.net_sales AS q4_net_sales,
    q1.cogs AS q1_cogs,
    q4.cogs AS q4_cogs,
    q1.cost_rate AS q1_cost_rate,
    q4.cost_rate AS q4_cost_rate,
    q1.gross_profit AS q1_gross_profit,
    q4.gross_profit AS q4_gross_profit,
    q1.ad_cost AS q1_ad_cost,
    q4.ad_cost AS q4_ad_cost,
    q1.ad_to_sales AS q1_ad_to_sales,
    q4.ad_to_sales AS q4_ad_to_sales,
    q1.shipping_cost AS q1_shipping_cost,
    q4.shipping_cost AS q4_shipping_cost,
    q1.payment_fee AS q1_payment_fee,
    q4.payment_fee AS q4_payment_fee,
    q1.labor_cost AS q1_labor_cost,
    q4.labor_cost AS q4_labor_cost,
    q1.system_cost AS q1_system_cost,
    q4.system_cost AS q4_system_cost,
    q1.other_cost AS q1_other_cost,
    q4.other_cost AS q4_other_cost,
    q1.operating_expenses AS q1_operating_expenses,
    q4.operating_expenses AS q4_operating_expenses,
    q1.opex_to_sales AS q1_opex_to_sales,
    q4.opex_to_sales AS q4_opex_to_sales,
    q1.operating_profit AS q1_operating_profit,
    q4.operating_profit AS q4_operating_profit,
    q1.operating_margin AS q1_operating_margin,
    q4.operating_margin AS q4_operating_margin,
    q1.aov AS q1_aov,
    q4.aov AS q4_aov
  FROM quarter AS q1
  CROSS JOIN quarter AS q4
  WHERE q1.fiscal_quarter = 1
    AND q4.fiscal_quarter = 4
),
compared AS (
  SELECT 10 AS sort_key, '방문자수' AS metric, FALSE AS is_rate, q1_visitors AS q1_value, q4_visitors AS q4_value FROM ends
  UNION ALL SELECT 20, '주문수', FALSE, q1_orders, q4_orders FROM ends
  UNION ALL SELECT 30, '순주문수', FALSE, q1_net_orders, q4_net_orders FROM ends
  UNION ALL SELECT 40, '구매 전환율', TRUE, q1_conversion_rate, q4_conversion_rate FROM ends
  UNION ALL SELECT 50, '취소건수', FALSE, q1_cancellations, q4_cancellations FROM ends
  UNION ALL SELECT 60, '반품건수', FALSE, q1_returns, q4_returns FROM ends
  UNION ALL SELECT 70, '취소율', TRUE, q1_cancel_rate, q4_cancel_rate FROM ends
  UNION ALL SELECT 80, '반품률', TRUE, q1_return_rate, q4_return_rate FROM ends
  UNION ALL SELECT 90, '취소·반품률', TRUE, q1_cancel_return_rate, q4_cancel_return_rate FROM ends
  UNION ALL SELECT 100, '총상품매출', FALSE, q1_gross_sales, q4_gross_sales FROM ends
  UNION ALL SELECT 110, '할인액', FALSE, q1_discount, q4_discount FROM ends
  UNION ALL SELECT 120, '할인율', TRUE, q1_discount_rate, q4_discount_rate FROM ends
  UNION ALL SELECT 130, '취소환불액', FALSE, q1_cancel_refund, q4_cancel_refund FROM ends
  UNION ALL SELECT 140, '반품환불액', FALSE, q1_return_refund, q4_return_refund FROM ends
  UNION ALL SELECT 150, '순매출', FALSE, q1_net_sales, q4_net_sales FROM ends
  UNION ALL SELECT 160, '매출원가', FALSE, q1_cogs, q4_cogs FROM ends
  UNION ALL SELECT 170, '원가율', TRUE, q1_cost_rate, q4_cost_rate FROM ends
  UNION ALL SELECT 180, '매출총이익', FALSE, q1_gross_profit, q4_gross_profit FROM ends
  UNION ALL SELECT 190, '광고비', FALSE, q1_ad_cost, q4_ad_cost FROM ends
  UNION ALL SELECT 200, '광고비율', TRUE, q1_ad_to_sales, q4_ad_to_sales FROM ends
  UNION ALL SELECT 210, '배송비', FALSE, q1_shipping_cost, q4_shipping_cost FROM ends
  UNION ALL SELECT 220, '결제수수료', FALSE, q1_payment_fee, q4_payment_fee FROM ends
  UNION ALL SELECT 230, '인건비', FALSE, q1_labor_cost, q4_labor_cost FROM ends
  UNION ALL SELECT 240, '임차·시스템비', FALSE, q1_system_cost, q4_system_cost FROM ends
  UNION ALL SELECT 250, '기타 판관비', FALSE, q1_other_cost, q4_other_cost FROM ends
  UNION ALL SELECT 260, '판매관리비', FALSE, q1_operating_expenses, q4_operating_expenses FROM ends
  UNION ALL SELECT 270, '판매관리비율', TRUE, q1_opex_to_sales, q4_opex_to_sales FROM ends
  UNION ALL SELECT 280, '영업이익', FALSE, q1_operating_profit, q4_operating_profit FROM ends
  UNION ALL SELECT 290, '영업이익률', TRUE, q1_operating_margin, q4_operating_margin FROM ends
  UNION ALL SELECT 300, '객단가', FALSE, q1_aov, q4_aov FROM ends
)
SELECT
  sort_key,
  metric,
  is_rate,
  q1_value,
  q4_value,
  q4_value - q1_value AS change_amount,
  SAFE_DIVIDE(q4_value - q1_value, q1_value) AS change_ratio
FROM compared
ORDER BY sort_key;
