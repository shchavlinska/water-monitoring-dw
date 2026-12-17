-- Synthetic teaching records only; not official environmental measurements.
-- Run after schema.sql in an otherwise empty water_dw schema. Re-runnable by natural codes.
SET search_path TO water_dw, public;

INSERT INTO dim_date(date_key, full_date, day_of_month, month_no, month_name, quarter_no, year_no, iso_week_no, weekday_name) VALUES
(20251110,DATE '2025-11-10',10,11,'Листопад',4,2025,46,'Понеділок'),
(20251111,DATE '2025-11-11',11,11,'Листопад',4,2025,46,'Вівторок'),
(20251210,DATE '2025-12-10',10,12,'Грудень',4,2025,50,'Середа'),
(20251211,DATE '2025-12-11',11,12,'Грудень',4,2025,50,'Четвер')
ON CONFLICT (date_key) DO NOTHING;

INSERT INTO dim_location(location_key,location_code,location_name,location_type,oblast,river_basin,municipality,latitude,longitude) VALUES
(1,'DNIPRO-KYIV','р. Дніпро, Київ','river','Київська','Дніпро','Київ',50.450100,30.523400),
(2,'IRPIN-01','р. Ірпінь, контрольний створ','river','Київська','Дніпро','Ірпінь',50.516700,30.250000),
(3,'OUTFALL-01','Випуск стічних вод, приклад','outfall','Київська','Дніпро','Київ',50.460000,30.540000)
ON CONFLICT (location_code) DO NOTHING;

INSERT INTO dim_parameter(parameter_key,parameter_code,parameter_name,parameter_category,canonical_unit,standard_reference) VALUES
(1,'NO3','Нітрати','хімічний показник','мг/л','Навчальний поріг для прикладу'),
(2,'PO4','Фосфати','хімічний показник','мг/л','Навчальний поріг для прикладу')
ON CONFLICT (parameter_code) DO NOTHING;
INSERT INTO dim_sample_type(sample_type_key,sample_type_code,sample_type_name,description) VALUES
(1,'SURFACE','Проба поверхневої води','Синтетичний приклад'),
(2,'EFFLUENT','Проба стічної води','Синтетичний приклад')
ON CONFLICT (sample_type_code) DO NOTHING;
INSERT INTO dim_laboratory(laboratory_key,laboratory_code,laboratory_name,accreditation_no,oblast) VALUES
(1,'LAB-KYIV-01','Навчальна регіональна лабораторія',NULL,'Київська')
ON CONFLICT (laboratory_code) DO NOTHING;
INSERT INTO dim_program(program_key,program_code,program_name,program_type,reporting_period) VALUES
(1,'STATE-WATER-01','Державний моніторинг вод','державна','2025')
ON CONFLICT (program_code) DO NOTHING;
INSERT INTO dim_source(source_key,source_code,source_name,source_category,water_user_name,oblast) VALUES
(1,'UNKNOWN','Невідоме або не вказане джерело','невідоме',NULL,'Київська'),
(2,'WWTP-01','Умовний випуск очисних споруд','точкове','Навчальний водокористувач','Київська')
ON CONFLICT (source_code) DO NOTHING;

INSERT INTO fact_water_measurement(measurement_key,sample_date_key,analysis_date_key,location_key,parameter_key,sample_type_key,laboratory_key,program_key,source_key,sample_code,protocol_number,source_result_code,measured_value,threshold_value,exceedance_flag,measurement_count,analysis_duration_minutes) VALUES
(1,20251110,20251111,1,1,1,1,1,1,'S-001','P-2025-001','EXAMPLE-001',1.2000,1.0000,TRUE,1,95),
(2,20251110,20251111,1,2,1,1,1,1,'S-001','P-2025-001','EXAMPLE-002',0.0800,0.1000,FALSE,1,80),
(3,20251210,20251211,2,1,1,1,1,1,'S-002','P-2025-002','EXAMPLE-003',0.8000,1.0000,FALSE,1,90),
(4,20251210,20251211,3,1,2,1,1,2,'S-003','P-2025-003','EXAMPLE-004',1.4000,1.0000,TRUE,1,105)
ON CONFLICT (source_result_code) DO NOTHING;

-- Synchronize generated identity sequences after inserting explicit teaching keys.
SELECT setval(pg_get_serial_sequence('water_dw.dim_location','location_key'), (SELECT MAX(location_key) FROM dim_location), true);
SELECT setval(pg_get_serial_sequence('water_dw.dim_parameter','parameter_key'), (SELECT MAX(parameter_key) FROM dim_parameter), true);
SELECT setval(pg_get_serial_sequence('water_dw.dim_sample_type','sample_type_key'), (SELECT MAX(sample_type_key) FROM dim_sample_type), true);
SELECT setval(pg_get_serial_sequence('water_dw.dim_laboratory','laboratory_key'), (SELECT MAX(laboratory_key) FROM dim_laboratory), true);
SELECT setval(pg_get_serial_sequence('water_dw.dim_program','program_key'), (SELECT MAX(program_key) FROM dim_program), true);
SELECT setval(pg_get_serial_sequence('water_dw.dim_source','source_key'), (SELECT MAX(source_key) FROM dim_source), true);
SELECT setval(pg_get_serial_sequence('water_dw.fact_water_measurement','measurement_key'), (SELECT MAX(measurement_key) FROM fact_water_measurement), true);
