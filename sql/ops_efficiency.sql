-- ===========================================================
--  Operational Efficiency Analysis Using BigQuery SQL
--  Author: Estatira
--  Purpose: Identify units with cost overruns relative to revenue
-- ===========================================================


-- ===========================================================
-- 1. Payroll Cost per Unit
-- ===========================================================
-- Calculates:
--   - total regular labor cost
--   - total overtime cost
-- Grouped by unit_id

SELECT
  p.unit_id,
  SUM(p.hours_worked * e.hourly_rate) AS total_regular_cost,
  SUM(p.overtime_hours * e.hourly_rate * 1.5) AS total_overtime_cost
FROM ops_analysis.payroll p
JOIN ops_analysis.employees e
  ON p.employee_id = e.employee_id
GROUP BY p.unit_id;



-- ===========================================================
-- 2. Vendor Spend per Unit
-- ===========================================================
-- Calculates operational vendor payments by unit

SELECT
  unit_id,
  SUM(amount) AS total_vendor_spend
FROM ops_analysis.vendor_spend
GROUP BY unit_id
ORDER BY total_vendor_spend DESC;



-- ===========================================================
-- 3. Revenue per Unit
-- ===========================================================
-- Calculates total revenue generated per unit

SELECT
  unit_id,
  SUM(revenue_amount) AS total_revenue
FROM ops_analysis.revenue
GROUP BY unit_id
ORDER BY total_revenue DESC;



-- ===========================================================
-- 4. FINAL MODEL QUERY
-- ===========================================================
-- Combines payroll + vendor + revenue
-- Produces:
--   - total cost per unit
--   - revenue
--   - cost-to-revenue ratio
-- This is the main KPI to identify inefficiencies.
-- ===========================================================

SELECT
  pay.unit_id,                                  -- which unit this row is about
  pay.total_regular_cost,                       -- regular labor cost
  pay.total_overtime_cost,                      -- overtime cost
  ven.total_vendor_spend,                       -- vendor spend

  -- total operating cost for the unit
  pay.total_regular_cost
    + pay.total_overtime_cost
    + COALESCE(ven.total_vendor_spend, 0) AS total_cost,

  rev.total_revenue,                            -- revenue for the unit

  -- cost efficiency metric
  SAFE_DIVIDE(
    pay.total_reg_
