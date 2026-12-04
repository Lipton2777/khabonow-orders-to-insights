-- PART 4: run individually, not as a batch. Admin grants analyst to a dedicated test user first.
-- In a separate worksheet select KHABONOW_ANALYST and KHABONOW_BI_WH; disable secondary roles manually.
-- Expected: success (8 rows).
SELECT * FROM KHABONOW_DB.CONSUME.V_CITY_DAILY_KPIS ORDER BY order_date,city;
-- Expected: permission denied for each of these statements.
SELECT * FROM KHABONOW_DB.CURATED.ORDERS_CURATED;
SELECT * FROM KHABONOW_DB.RAW.ORDERS_RAW;
SELECT * FROM KHABONOW_DB.RAW.DELIVERIES_RAW;
SELECT GET_DDL('VIEW','KHABONOW_DB.CONSUME.V_CITY_DAILY_KPIS');
-- To test ETL usage, attempt to select KHABONOW_ETL_WH in the analyst worksheet; it should be unavailable.
-- If GET_DDL returns a redacted definition rather than an error, record whether any sensitive SQL was exposed.
-- Return to admin worksheet for SHOW GRANTS TO ROLE KHABONOW_ANALYST and verify least privilege.
