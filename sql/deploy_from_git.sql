-- Run after 00 bootstrap, with ACCOUNTADMIN and the ETL warehouse selected.
ALTER GIT REPOSITORY KHABONOW_DB.OPS.TEAM_REPO FETCH;
LS @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/;
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/01_setup.sql;
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/02_file_formats.sql;
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/03_raw_load.sql;
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/04_curated_pipeline.sql;
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/05_consume_and_security.sql;
