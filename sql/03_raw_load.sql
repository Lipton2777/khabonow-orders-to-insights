-- Retain load metadata; never FORCE or replace these raw tables.
CREATE TABLE IF NOT EXISTS KHABONOW_DB.RAW.ORDERS_RAW (
 order_id NUMBER(38,0), customer_id VARCHAR, restaurant VARCHAR, city VARCHAR,
 order_ts TIMESTAMP_NTZ, status VARCHAR, amount NUMBER(10,2), updated_ts TIMESTAMP_NTZ,
 _source_file VARCHAR, _row_number NUMBER, _loaded_at TIMESTAMP_LTZ
);
CREATE TABLE IF NOT EXISTS KHABONOW_DB.RAW.DELIVERIES_RAW (
 src VARIANT, _source_file VARCHAR, _loaded_at TIMESTAMP_LTZ
);
COPY INTO KHABONOW_DB.RAW.ORDERS_RAW
 (order_id, customer_id, restaurant, city, order_ts, status, amount, updated_ts, _source_file, _row_number, _loaded_at)
 FROM (SELECT t.$1::NUMBER(38,0), t.$2::VARCHAR, t.$3::VARCHAR, t.$4::VARCHAR,
 TO_TIMESTAMP_NTZ(t.$5,'YYYY-MM-DD HH24:MI:SS'), t.$6::VARCHAR, t.$7::NUMBER(10,2),
 TO_TIMESTAMP_NTZ(t.$8,'YYYY-MM-DD HH24:MI:SS'), METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
 FROM @KHABONOW_DB.LANDING.VENDOR_DROP/orders/ t)
 FILE_FORMAT = (FORMAT_NAME = 'KHABONOW_DB.RAW.FF_ORDERS_CSV')
 PATTERN = '.*orders_.*[.]csv([.]gz)?' ON_ERROR = CONTINUE FORCE = FALSE;
COPY INTO KHABONOW_DB.RAW.DELIVERIES_RAW (src, _source_file, _loaded_at)
 FROM (SELECT t.$1, METADATA$FILENAME, METADATA$START_SCAN_TIME
 FROM @KHABONOW_DB.LANDING.VENDOR_DROP/deliveries/ t)
 FILE_FORMAT = (FORMAT_NAME = 'KHABONOW_DB.RAW.FF_DELIVERIES_JSON')
 PATTERN = '.*deliveries_.*[.]json([.]gz)?' ON_ERROR = ABORT_STATEMENT FORCE = FALSE;
-- Rebuild a deterministic quarantine from the retained CSV files (conversion failures).
-- This covers the assignment's malformed typed values, not arbitrarily broken CSV quoting.
CREATE OR REPLACE TABLE KHABONOW_DB.RAW.ORDERS_REJECTED AS
WITH staged AS (
 SELECT METADATA$FILENAME AS _source_file, METADATA$FILE_ROW_NUMBER AS _row_number,
 t.$1::VARCHAR AS v1, t.$2::VARCHAR AS v2, t.$3::VARCHAR AS v3, t.$4::VARCHAR AS v4,
 t.$5::VARCHAR AS v5, t.$6::VARCHAR AS v6, t.$7::VARCHAR AS v7, t.$8::VARCHAR AS v8
 FROM @KHABONOW_DB.LANDING.VENDOR_DROP/orders/ (FILE_FORMAT => 'KHABONOW_DB.RAW.FF_ORDERS_CSV', PATTERN => '.*orders_.*[.]csv([.]gz)?') t
), checked AS (
 SELECT *, ARRAY_CONSTRUCT_COMPACT(
 IFF(v1 IS NOT NULL AND TRY_TO_NUMBER(v1,38,0) IS NULL,'Invalid order_id',NULL),
 IFF(v5 IS NOT NULL AND TRY_TO_TIMESTAMP_NTZ(v5,'YYYY-MM-DD HH24:MI:SS') IS NULL,'Invalid order_ts',NULL),
 IFF(v7 IS NOT NULL AND TRY_TO_NUMBER(v7,10,2) IS NULL,'Invalid amount',NULL),
 IFF(v8 IS NOT NULL AND TRY_TO_TIMESTAMP_NTZ(v8,'YYYY-MM-DD HH24:MI:SS') IS NULL,'Invalid updated_ts',NULL)
 ) AS errors FROM staged
)
SELECT _source_file, _row_number,
 OBJECT_CONSTRUCT_KEEP_NULL('order_id',v1,'customer_id',v2,'restaurant',v3,'city',v4,
 'order_ts',v5,'status',v6,'amount',v7,'updated_ts',v8) AS raw_values,
 ARRAY_TO_STRING(errors,'; ') AS reason
FROM checked WHERE ARRAY_SIZE(errors) > 0;
