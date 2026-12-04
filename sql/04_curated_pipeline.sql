-- Option B. IF NOT EXISTS avoids resetting refresh state on an unchanged deployment.
CREATE DYNAMIC TABLE IF NOT EXISTS KHABONOW_DB.CURATED.ORDERS_LATEST
 TARGET_LAG = DOWNSTREAM WAREHOUSE = KHABONOW_ETL_WH REFRESH_MODE = AUTO INITIALIZE = ON_CREATE
 AS SELECT order_id, customer_id, restaurant, city, order_ts, TO_DATE(order_ts) AS order_date,
 status, amount, updated_ts
 FROM KHABONOW_DB.RAW.ORDERS_RAW
 QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY updated_ts DESC, _loaded_at DESC, _source_file DESC, _row_number DESC) = 1;
CREATE OR REPLACE VIEW KHABONOW_DB.CURATED.V_DELIVERIES_TYPED AS
 SELECT src:order_id::NUMBER AS order_id, src:rider.id::VARCHAR AS rider_id,
 src:rider.name::VARCHAR AS rider_name, src:rider.vehicle::VARCHAR AS vehicle,
 src:distance_km::NUMBER(6,1) AS distance_km,
 src:pickup_ts::TIMESTAMP_NTZ AS pickup_ts, src:dropoff_ts::TIMESTAMP_NTZ AS dropoff_ts,
 DATEDIFF('minute', src:pickup_ts::TIMESTAMP_NTZ, src:dropoff_ts::TIMESTAMP_NTZ) AS delivery_minutes,
 ARRAY_SIZE(src:items) AS item_lines, src:rating::NUMBER AS rating, _loaded_at, _source_file,
 TO_JSON(src) AS payload_tiebreaker
 FROM KHABONOW_DB.RAW.DELIVERIES_RAW;
CREATE DYNAMIC TABLE IF NOT EXISTS KHABONOW_DB.CURATED.DELIVERIES_PARSED
 TARGET_LAG = DOWNSTREAM WAREHOUSE = KHABONOW_ETL_WH REFRESH_MODE = AUTO INITIALIZE = ON_CREATE
 AS SELECT order_id, rider_id, rider_name, vehicle, distance_km, pickup_ts, dropoff_ts, delivery_minutes, item_lines, rating
 FROM (
 SELECT src:order_id::NUMBER AS order_id, src:rider.id::VARCHAR AS rider_id,
 src:rider.name::VARCHAR AS rider_name, src:rider.vehicle::VARCHAR AS vehicle,
 src:distance_km::NUMBER(6,1) AS distance_km,
 src:pickup_ts::TIMESTAMP_NTZ AS pickup_ts, src:dropoff_ts::TIMESTAMP_NTZ AS dropoff_ts,
 DATEDIFF('minute', src:pickup_ts::TIMESTAMP_NTZ, src:dropoff_ts::TIMESTAMP_NTZ) AS delivery_minutes,
 ARRAY_SIZE(src:items) AS item_lines, src:rating::NUMBER AS rating, _loaded_at, _source_file,
 TO_JSON(src) AS payload_tiebreaker
 FROM KHABONOW_DB.RAW.DELIVERIES_RAW
 ) AS typed
 QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY dropoff_ts DESC, _loaded_at DESC, _source_file DESC, payload_tiebreaker DESC) = 1;
CREATE DYNAMIC TABLE IF NOT EXISTS KHABONOW_DB.CURATED.ORDERS_CURATED
 TARGET_LAG = '5 minutes' WAREHOUSE = KHABONOW_ETL_WH REFRESH_MODE = AUTO INITIALIZE = ON_CREATE
 AS SELECT o.order_id, o.customer_id, o.restaurant, o.city, o.order_ts, o.order_date, o.status, o.amount, o.updated_ts,
 d.rider_id, d.rider_name, d.vehicle, d.distance_km, d.pickup_ts, d.dropoff_ts, d.delivery_minutes, d.item_lines, d.rating
 FROM KHABONOW_DB.CURATED.ORDERS_LATEST o LEFT JOIN KHABONOW_DB.CURATED.DELIVERIES_PARSED d
 ON o.order_id = d.order_id AND o.status = 'DELIVERED';
