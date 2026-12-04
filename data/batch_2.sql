-- SYNTHETIC SUBSTITUTE: official companion generator was not attached. Run each batch once.
COPY INTO @KHABONOW_DB.LANDING.VENDOR_DROP/orders/2026-12-02/orders_2026-12-02_updates.csv
FROM (SELECT column1 AS "order_id", column2 AS "customer_id", column3 AS "restaurant", column4 AS "city", column5 AS "order_ts", column6 AS "status", column7 AS "amount", column8 AS "updated_ts" FROM VALUES
('1033','C005','Khabo Kitchen','Chattogram','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1034','C006','Khabo Kitchen','Sylhet','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1035','C007','Khabo Kitchen','Khulna','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1036','C008','Pizza Point, Banani','Dhaka','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1037','C009','Khabo Kitchen','Chattogram','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1038','C010','Khabo Kitchen','Sylhet','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1039','C011','Khabo Kitchen','Khulna','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1042','C014','Khabo Kitchen','Sylhet','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1043','C015','Pizza Point, Banani','Khulna','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1045','C017','Khabo Kitchen','Chattogram','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1046','C018','Khabo Kitchen','Sylhet','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1047','C019','Khabo Kitchen','Khulna','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1050','C022','Pizza Point, Banani','Sylhet','2026-12-01 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1051','C001','Khabo Kitchen','Khulna','2026-12-02 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1052','C002','Khabo Kitchen','Dhaka','2026-12-02 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1053','C003','Khabo Kitchen','Chattogram','2026-12-02 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1054','C004','Khabo Kitchen','Sylhet','2026-12-02 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1055','C005','Khabo Kitchen','Khulna','2026-12-02 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1056','C006','Khabo Kitchen','Dhaka','2026-12-02 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1057','C007','Khabo Kitchen','Chattogram','2026-12-02 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1058','C008','Khabo Kitchen','Sylhet','2026-12-02 12:00:00','DELIVERED','840.00','2026-12-02 14:00:00'),
('1059','C009','Khabo Kitchen','Khulna','2026-12-02 12:00:00','DELIVERED','810.00','2026-12-02 14:00:00'),
('1048','C020','Khabo Kitchen','Dhaka','2026-12-01 12:00:00','CANCELLED','500.00','2026-12-02 14:00:00'),
('1060','C010','Khabo Kitchen','Dhaka','2026-12-02 12:00:00','CANCELLED','500.00','2026-12-02 14:00:00'),
('1061','C011','Khabo Kitchen','Chattogram','2026-12-02 12:00:00','CANCELLED','500.00','2026-12-02 14:00:00'),
('1062','C012','Khabo Kitchen','Sylhet','2026-12-02 12:00:00','CANCELLED','500.00','2026-12-02 14:00:00'),
('1063','C013','Khabo Kitchen','Khulna','2026-12-02 12:00:00','CANCELLED','500.00','2026-12-02 14:00:00'),
('1044','C016','Khabo Kitchen','Dhaka','2026-12-01 12:00:00','DELIVERED','640.00','2026-12-02 15:00:00'),
('1003','C005','Khabo Kitchen','Khulna','2026-12-01 12:00:00','PREPARING','720.00','2026-12-01 12:30:00'))
FILE_FORMAT = (TYPE = CSV COMPRESSION = NONE FIELD_OPTIONALLY_ENCLOSED_BY = '"')
HEADER = TRUE SINGLE = TRUE OVERWRITE = FALSE;
COPY INTO @KHABONOW_DB.LANDING.VENDOR_DROP/orders/2026-12-02/orders_2026-12-01_part1_resend.csv
FROM (SELECT column1 AS "order_id", column2 AS "customer_id", column3 AS "restaurant", column4 AS "city", column5 AS "order_ts", column6 AS "status", column7 AS "amount", column8 AS "updated_ts" FROM VALUES
('1001','C003','Burger Lab','Chattogram','2026-12-01 18:00:00','DELIVERED','620.00','2026-12-01 18:59:00'),
('1002','C007','Fuchka Corner','Sylhet','2026-12-01 12:40:00','DELIVERED','630.00','2026-12-01 13:19:00'),
('1003','C005','Khabo Kitchen','Khulna','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1004','C006','Khabo Kitchen','Dhaka','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1005','C007','Khabo Kitchen','Chattogram','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1006','C008','Khabo Kitchen','Sylhet','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1007','C009','Khabo Kitchen','Khulna','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1008','C010','Pizza Point, Banani','Dhaka','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1009','C011','Khabo Kitchen','Chattogram','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1010','C012','Khabo Kitchen','Sylhet','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1011','C013','Khabo Kitchen','Khulna','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1012','C014','Khabo Kitchen','Dhaka','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1013','C015','Khabo Kitchen','Chattogram','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1014','C016','Khabo Kitchen','Sylhet','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1015','C017','Pizza Point, Banani','Khulna','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1016','C018','Khabo Kitchen','Dhaka','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1017','C019','Khabo Kitchen','Chattogram','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1018','C020','Khabo Kitchen','Sylhet','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1019','C021','Khabo Kitchen','Khulna','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'),
('1020','C022','Khabo Kitchen','Dhaka','2026-12-01 12:00:00','DELIVERED','720.00','2026-12-01 13:00:00'))
FILE_FORMAT = (TYPE = CSV COMPRESSION = NONE FIELD_OPTIONALLY_ENCLOSED_BY = '"')
HEADER = TRUE SINGLE = TRUE OVERWRITE = FALSE;
COPY INTO @KHABONOW_DB.LANDING.VENDOR_DROP/deliveries/2026-12-02/deliveries_2026-12-02.json
FROM (SELECT PARSE_JSON(column1) FROM VALUES
('[{"order_id":1033,"rider":{"id":"R08","name":"Rider 8","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":4},{"order_id":1034,"rider":{"id":"R09","name":"Rider 9","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":5},{"order_id":1035,"rider":{"id":"R01","name":"Rider 1","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":3},{"order_id":1036,"rider":{"id":"R02","name":"Rider 2","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}]},{"order_id":1037,"rider":{"id":"R03","name":"Rider 3","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":5},{"order_id":1038,"rider":{"id":"R04","name":"Rider 4","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":3},{"order_id":1039,"rider":{"id":"R05","name":"Rider 5","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":4},{"order_id":1042,"rider":{"id":"R08","name":"Rider 8","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":4},{"order_id":1043,"rider":{"id":"R09","name":"Rider 9","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":5},{"order_id":1045,"rider":{"id":"R02","name":"Rider 2","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":4},{"order_id":1046,"rider":{"id":"R03","name":"Rider 3","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":5},{"order_id":1051,"rider":{"id":"R08","name":"Rider 8","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":4},{"order_id":1052,"rider":{"id":"R09","name":"Rider 9","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}]},{"order_id":1053,"rider":{"id":"R01","name":"Rider 1","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":3},{"order_id":1054,"rider":{"id":"R02","name":"Rider 2","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":4},{"order_id":1055,"rider":{"id":"R03","name":"Rider 3","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":5},{"order_id":1056,"rider":{"id":"R04","name":"Rider 4","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}]},{"order_id":1057,"rider":{"id":"R05","name":"Rider 5","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":4},{"order_id":1058,"rider":{"id":"R06","name":"Rider 6","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":5},{"order_id":1059,"rider":{"id":"R07","name":"Rider 7","vehicle":"motorbike"},"pickup_ts":"2026-12-02 12:10:00","dropoff_ts":"2026-12-02 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":3},{"order_id":1001,"rider":{"id":"R06","name":"Arif","vehicle":"motorbike"},"pickup_ts":"2026-12-01 18:22:00","dropoff_ts":"2026-12-01 18:59:00","distance_km":1.8,"items":[{"sku":"FRIES","qty":1,"price":150},{"sku":"BEEF_BURGER","qty":1,"price":350},{"sku":"SHAKE","qty":3,"price":220}],"rating":4},{"order_id":1002,"rider":{"id":"R04","name":"Rider 4","vehicle":"motorbike"},"pickup_ts":"2026-12-01 12:10:00","dropoff_ts":"2026-12-01 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}],"rating":3},{"order_id":1044,"rider":{"id":"R01","name":"Rider 1","vehicle":"motorbike"},"pickup_ts":"2026-12-01 12:10:00","dropoff_ts":"2026-12-01 12:40:00","distance_km":2.5,"items":[{"sku":"MEAL","qty":2,"price":300}]}]'))
FILE_FORMAT = (TYPE = JSON COMPRESSION = NONE) SINGLE = TRUE OVERWRITE = FALSE;
ALTER STAGE KHABONOW_DB.LANDING.VENDOR_DROP REFRESH;
LIST @KHABONOW_DB.LANDING.VENDOR_DROP;
