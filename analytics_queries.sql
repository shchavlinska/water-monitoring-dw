-- PostgreSQL analytical examples. Run after setting the water_dw schema search path.
SET search_path TO water_dw, public;

-- 1. Monthly concentration trend by location and parameter.
SELECT d.year_no, d.month_no, d.month_name, l.location_name,
       p.parameter_name, p.canonical_unit,
       ROUND(AVG(f.measured_value), 4) AS avg_value,
       MAX(f.measured_value) AS max_value,
       COUNT(*) AS result_rows
FROM fact_water_measurement f
JOIN dim_date d ON d.date_key = f.analysis_date_key
JOIN dim_location l ON l.location_key = f.location_key
JOIN dim_parameter p ON p.parameter_key = f.parameter_key
GROUP BY d.year_no, d.month_no, d.month_name, l.location_name,
         p.parameter_name, p.canonical_unit
ORDER BY d.year_no, d.month_no, l.location_name, p.parameter_name;

-- 2. Exceedance counts and rates by location and parameter.
SELECT l.location_name, p.parameter_name, p.canonical_unit,
       COUNT(*) AS total_results,
       COUNT(*) FILTER (WHERE f.exceedance_flag IS TRUE) AS exceeded_results,
       ROUND(100.0 * COUNT(*) FILTER (WHERE f.exceedance_flag IS TRUE)
             / NULLIF(COUNT(*) FILTER (WHERE f.exceedance_flag IS NOT NULL), 0), 2) AS exceedance_pct
FROM fact_water_measurement f
JOIN dim_location l ON l.location_key = f.location_key
JOIN dim_parameter p ON p.parameter_key = f.parameter_key
GROUP BY l.location_name, p.parameter_name, p.canonical_unit
ORDER BY exceedance_pct DESC NULLS LAST, total_results DESC;

-- 3. Sources with the greatest number of limit exceedances.
SELECT s.source_name, s.source_category, p.parameter_name,
       COUNT(*) FILTER (WHERE f.exceedance_flag IS TRUE) AS exceedance_count,
       MAX(f.measured_value) AS peak_value,
       p.canonical_unit
FROM fact_water_measurement f
JOIN dim_source s ON s.source_key = f.source_key
JOIN dim_parameter p ON p.parameter_key = f.parameter_key
WHERE s.source_code <> 'UNKNOWN'
GROUP BY s.source_name, s.source_category, p.parameter_name, p.canonical_unit
ORDER BY exceedance_count DESC, peak_value DESC;

-- 4. Laboratory throughput and average analysis time by month.
SELECT d.year_no, d.month_no, lab.laboratory_name,
       SUM(f.measurement_count) AS analyzed_results,
       ROUND(AVG(f.analysis_duration_minutes), 1) AS avg_minutes_per_result
FROM fact_water_measurement f
JOIN dim_date d ON d.date_key = f.analysis_date_key
JOIN dim_laboratory lab ON lab.laboratory_key = f.laboratory_key
GROUP BY d.year_no, d.month_no, lab.laboratory_name
ORDER BY d.year_no, d.month_no, lab.laboratory_name;

-- 5. Coverage by monitoring program, region, and sample type.
SELECT pr.program_name, l.oblast, st.sample_type_name,
       COUNT(DISTINCT f.sample_code) AS samples,
       SUM(f.measurement_count) AS parameter_results
FROM fact_water_measurement f
JOIN dim_program pr ON pr.program_key = f.program_key
JOIN dim_location l ON l.location_key = f.location_key
JOIN dim_sample_type st ON st.sample_type_key = f.sample_type_key
GROUP BY pr.program_name, l.oblast, st.sample_type_name
ORDER BY pr.program_name, l.oblast, st.sample_type_name;
