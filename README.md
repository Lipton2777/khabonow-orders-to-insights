# KhaboNow — Sprint 1 Assignment (Jira 10.1)

**Implementation:** Option B — Dynamic Tables. Intended for team member B or D. If you are A or C, obtain the team's approval for this option or implement Option A instead. This is a standalone training project; use a dedicated Snowflake environment. All persistent source objects are fully qualified and deployment SQL contains no `USE` statements.

**Status:** GitHub-ready files; no remote repository created or Snowflake account execution performed. The provided HTML names three companion artifacts (vendor generator, tests, README template) that were not supplied. Included substitutes use synthetic records and independently defined checks. They match the public checkpoints but are not the official fixtures or T01–T22 tests. The facilitator-only reference solution is not included. If your trainer supplies the original files, use those instead of these substitutes, in a clean environment. Do not mix both datasets.

## 1. Project architecture

```mermaid
flowchart TD
  A[QuickRider CSV and JSON] --> B[LANDING.VENDOR_DROP]
  B -->|COPY INTO| C[RAW.ORDERS_RAW]
  B -->|COPY INTO| D[RAW.DELIVERIES_RAW]
  B -->|TRY conversions| Q[RAW.ORDERS_REJECTED]
  C --> E[CURATED.ORDERS_LATEST]
  D --> F[CURATED.DELIVERIES_PARSED]
  E --> G[CURATED.ORDERS_CURATED]
  F --> G
  G --> H[CONSUME.V_CITY_DAILY_KPIS]
  H --> I[KHABONOW_ANALYST]
  J[GitHub main] --> K[OPS.TEAM_REPO]
  K -->|EXECUTE IMMEDIATE FROM| L[SQL 01 through 05]
```

## 2. Step-by-step configuration (M0–M8)

### M0 — GitHub repository

1. If a team repo already exists, clone it and copy this package's `members/Lipton2777/` directory into the team repo root. Do not overwrite other members' folders. The member folder uses the GitHub username `Lipton2777`; change it and all deployment paths if necessary.
2. Otherwise, create an empty private repository in GitHub (suggested name `khabonow-orders-to-insights`), with your team's approval. If using a new standalone repo, extract the ZIP, open a terminal inside the extracted `khabonow-orders-to-insights` folder, and run:

```bash
git init -b main
git add .
git commit -m "Implement KhaboNow Sprint 1 pipeline"
git remote add origin https://github.com/<OWNER>/khabonow-orders-to-insights.git
git push -u origin main
```

Replace `<OWNER>` with the repo owner. Authenticate using GitHub CLI, a credential manager, or a GitHub token when prompted; never paste tokens into committed files or remote URLs. For an existing team repo, `git add members/Lipton2777`, commit, and follow the team's PR/main workflow. Alternative: GitHub web → Add file → Upload files (preserve the directory hierarchy). Verify the member folder exists on `main`.

### M1 — Snowflake environment and first vendor drop

1. Open Snowsight and create a SQL worksheet. For a dedicated training account, select `ACCOUNTADMIN` for the bootstrap and deployment; a production system should use dedicated least-privilege roles. If you lack administrative permissions, ask the account administrator to provision objects and grants. Do not run against a shared team database that already contains someone else's data.
2. Copy and run `sql/01_setup.sql`. It creates the five schemas, both warehouses, and internal stage. Select `KHABONOW_ETL_WH` in the worksheet warehouse selector after creation.
3. Run `sql/02_file_formats.sql` now so staged CSV inspection honors quoted commas.
4. Run `data/batch_1.sql` once. It is PART 1 of the included synthetic `khabonow_vendor_file_generator.sql`. If the official generator is supplied, run its PART 1 instead. Do not run both. The unload statements refuse to overwrite existing files; if the stage is already populated, inspect rather than regenerating.
5. Inspect files and record counts and bytes:

```sql
LIST @KHABONOW_DB.LANDING.VENDOR_DROP;
SELECT relative_path, size FROM DIRECTORY(@KHABONOW_DB.LANDING.VENDOR_DROP);
SELECT $1,$3,$5,$7, METADATA$FILENAME, METADATA$FILE_ROW_NUMBER
FROM @KHABONOW_DB.LANDING.VENDOR_DROP/orders/
 (FILE_FORMAT => 'KHABONOW_DB.RAW.FF_ORDERS_CSV');
```

Expected: four files. In the synthetic data only, the three invalid values are `BAD_ID` (intended order 1047), `INVALID_DATE` (1048), and `BAD_AMOUNT` (1050). The original generator may use other values. Record actual values if using it.

### M2 — Raw ingestion

Run `sql/03_raw_load.sql` and inspect both COPY result sets. Repeat unchanged. The second execution should load zero additional rows; verify the counts below. The quarantine is rebuilt from retained staged files using TRY conversions, which avoids the transformed COPY validation limitation. It is designed for typed conversion errors in the assignment's otherwise parseable CSV; structural corruption would require a separate error capture strategy. Keep stage files for audit. If transformed COPY behaves differently on your account, inspect errors and consult the assignment fallback; do not use FORCE indiscriminately.

```sql
SELECT COUNT(*) FROM KHABONOW_DB.RAW.ORDERS_RAW;
SELECT COUNT(*) FROM KHABONOW_DB.RAW.DELIVERIES_RAW;
SELECT * FROM KHABONOW_DB.RAW.ORDERS_REJECTED;
```

Expected 47, 31, and 3 rejected rows. Re-sent files with different names will be deliberately retained in RAW. Snowflake file load history prevents reloading the same known files (subject to the retention window); it does not de-duplicate business events.

### M3 — Parse deliveries

Open `sql/04_curated_pipeline.sql`; execute just the `CREATE OR REPLACE VIEW ... V_DELIVERIES_TYPED` statement first. Then run:

```sql
SELECT * FROM KHABONOW_DB.CURATED.V_DELIVERIES_TYPED;
SELECT COUNT(*) FROM KHABONOW_DB.CURATED.V_DELIVERIES_TYPED WHERE rider_id IS NULL;
```

Expected 31 events and zero missing rider IDs. Delivery records 1047 and 1050 have no valid order at this point and remain in RAW; they join when corrected orders arrive. Missing ratings stay NULL. `item_lines` is the count of item entries, not sum of item quantities; `delivery_minutes` measures pickup to dropoff.

### M4 — Dynamic tables

Run all of `sql/04_curated_pipeline.sql`. Both intermediate dynamic tables have `TARGET_LAG = DOWNSTREAM`; final table has a five-minute target lag. AUTO allows Snowflake to choose the supported refresh mode. A target lag is a freshness objective, not a guaranteed interval. New RAW records trigger scheduled refresh without manual DML. For immediate demo, execute `tests/refresh.sql`.

```sql
SHOW DYNAMIC TABLES IN SCHEMA KHABONOW_DB.CURATED;
SELECT * FROM KHABONOW_DB.CURATED.ORDERS_CURATED ORDER BY order_id;
```

Run `tests/batch_1_checkpoint.sql`; record actual PASS/FAIL. Inspect refresh history with `tests/inspect_and_evidence.sql` (run only relevant statements before M6). For unchanged deployments `IF NOT EXISTS` preserves the dynamic tables. If a definition changes later, plan a controlled replacement/reinitialization, not a silent migration.

### M5 — Second vendor drop

Run `data/batch_2.sql` once (or official PART 2 if using official PART 1). It creates two CSVs (including a re-send under a new name) and an array-format JSON file. The file format already uses `STRIP_OUTER_ARRAY = TRUE`; no code change is needed. Re-run `03_raw_load.sql` unchanged. Allow automatic refresh or run `tests/refresh.sql`. The batch 2 scorecard also queries the secure view, so finish M6 before running it in full. For idempotency, open `tests/idempotency.sql`, execute its first statement, rerun 03 and refresh, then run the comparison in the same session. Expect four PASS results.

| Metric | Batch 1 | Batch 2 |
|---|---:|---:|
| Stage files | 4 | 7 |
| ORDERS_RAW | 47 | 96 |
| DELIVERIES_RAW | 31 | 54 |
| ORDERS_REJECTED (synthetic) | 3 | 3 |
| ORDERS_CURATED | 47 | 63 |
| Cancelled | 4 | 9 |
| Delivered | 29 | 51 |
| Out for delivery | 9 | 2 |
| Placed | 1 | 0 |
| Preparing | 4 | 1 |
| Delivered revenue (BDT) | 20,790.00 | 39,060.00 |

Order 1003 remains DELIVERED; 1044's amount is 640.00. Latest `updated_ts` wins; identical-timestamp events use deterministic load and filename tie-breaks. For actual conflicting equal-time events ask the vendor for a sequence number. Delivery duplicates collapse by order ID and latest dropoff time (then ingestion metadata and payload). Non-delivered orders expose no delivery columns.

### M6 — Secure analytics and security testing

Run `sql/05_consume_and_security.sql` as admin. Verify the view returns eight city/date groups and run `tests/batch_2_scorecard.sql` (independent S01–S22 checks). Record actual results. If the official tests are available, run their parts 2–4 as instructed by the trainer.

```sql
SELECT * FROM KHABONOW_DB.CONSUME.V_CITY_DAILY_KPIS ORDER BY order_date, city;
SHOW GRANTS TO ROLE KHABONOW_ANALYST;
```

As admin, grant the analyst role to a dedicated test user with no admin/other data-access roles:

```sql
GRANT ROLE KHABONOW_ANALYST TO USER <ANALYST_TEST_USER>;
```

Replace the placeholder with an existing authorized test user. Sign in as that user or switch to the role in a separate worksheet with secondary roles disabled. If needed run `USE SECONDARY ROLES NONE;` manually in the worksheet (not a deployment script). Select `KHABONOW_BI_WH`. Run each statement of `tests/security.sql` separately: KPI query succeeds; raw/curated queries and secure view definition access fail or hide the definition; ETL warehouse must not be usable. Test with isolated privileges, not ACCOUNTADMIN. Analysts receive only database and CONSUME schema usage, BI warehouse usage and SELECT on secure view. No direct source access is granted. Do not give analysts the SYSADMIN role; the role is granted upward to SYSADMIN, not vice versa.

### M7 — GitHub → Snowflake deployment

1. Ensure all scripts are committed to the team's `main` branch. Create a fine-grained GitHub personal access token under Settings → Developer settings → Personal access tokens → Fine-grained tokens. Restrict it to the team repo and read-only Contents permission. Organization policy may require approval. Never commit or share the token. Public repo option only if the team approves.
2. As ACCOUNTADMIN, run the placeholder `sql/00_git_bootstrap.sql` in a worksheet after substituting the actual owner, repo and credentials. Do not save the filled version in Git. The bootstrap creates the database and OPS schema if needed, followed by the secret, API integration and repo object. The prefix must match the actual remote owner and URL, not the member directory. For a public repo, omit the secret and both secret-related settings.
3. Verify integration and repository:

```sql
DESC API INTEGRATION KHABONOW_GIT_API;
DESC GIT REPOSITORY KHABONOW_DB.OPS.TEAM_REPO;
ALTER GIT REPOSITORY KHABONOW_DB.OPS.TEAM_REPO FETCH;
LS @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/;
```

If Snowflake says location not allowed, compare `ORIGIN` against `API_ALLOWED_PREFIXES` in DESC, and have the admin correct the prefix rather than create unrelated integrations. IF NOT EXISTS does not update existing secrets, prefixes or origins. If updating an existing repo object, coordinate with teammates first.

4. Run `sql/deploy_from_git.sql` (or execute the following lines one by one in the admin worksheet with ETL warehouse selected):

```sql
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/01_setup.sql;
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/02_file_formats.sql;
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/03_raw_load.sql;
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/04_curated_pipeline.sql;
EXECUTE IMMEDIATE FROM @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/Lipton2777/sql/05_consume_and_security.sql;
```

5. Refresh, rerun the final scorecard, compare counts/fingerprints and repeat the security checks. Capture Git fetch and deployment query IDs. Do not run both batch generators again during deployment; they are simulation scripts, not deployment scripts.

### M8 — Review and stop compute

Record actual 22-check results (official test results if available), screenshots/query IDs, security checks, idempotency, and observed warehouse credits in section 3. Submit your team repository member folder link in Jira task 10.1 and move to In review. After review, run `tests/stop_compute.sql` to suspend the dynamic tables and both warehouses. To restart, resume both intermediate tables and then the final table, refresh, and select the appropriate warehouse (auto-resume enabled).

## 3. Decisions and evidence

### 3.1 ON_ERROR choice

Orders use CONTINUE because one malformed row must not block valid orders in that file. ABORT_STATEMENT blocks the entire COPY on an error; SKIP_FILE excludes otherwise valid rows in the bad file, temporarily understating revenue. CONTINUE accepts valid rows and requires quarantine and review. Delivery JSON uses ABORT_STATEMENT for unexpected malformed JSON rather than silently lose a delivery. No bad order is silently ignored within the supplied typed-error scenario. Re-sent files are preserved in RAW, then deduplicated in CURATED. The quarantine tracks file, row, raw field values, and reason. For structurally broken CSV, add a parser-level error table or separate landing validation.

### 3.2 JSON format and parsing

STRIP_OUTER_ARRAY accepts both line-delimited objects and an outer JSON array. Nested rider fields use path notation and typed casts. Missing rating is NULL, excluded by AVG; missing delivery data is not filled with invented values. The typed view exposes all events for inspection; a separate dynamic table deduplicates them. No delivery or order is manually inserted into curated.

### 3.3 Dynamic table design

ROW_NUMBER partitions by order ID and sorts by event time; older arrivals cannot supersede newer statuses. LEFT JOIN preserves orders without delivery data, with the status predicate preventing delivery values on non-delivered orders. Five-minute target lag is reasonable for the scenario's few daily file drops. Snowflake's actual chosen mode must be observed with SHOW DYNAMIC TABLES. Manual stage COPY is required by the core exercise (M2 and M5); automatic downstream refresh begins after RAW is loaded. Fully automated file ingestion would require a scheduled COPY or Snowpipe (optional stretch, not implemented).

### 3.4 Warehouse sizing

| Warehouse | Size | Auto-suspend | Reason |
|---|---|---:|---|
| KHABONOW_ETL_WH | X-SMALL | 60 seconds | Seven small files, under 100 valid order events in the sample and simple transformations; smallest standard size is adequate as a starting point. |
| KHABONOW_BI_WH | X-SMALL | 60 seconds | Only eight aggregate groups and low expected analyst concurrency. Separate warehouse isolates BI from ETL. |

Both auto-resume. Snowflake bills warehouse startup with a minimum usage period, so frequent manual refreshes can add costs. Validate actual runtime and credits; scale only with evidence. Run `tests/inspect_and_evidence.sql` (metering view may have reporting delay).

| Evidence | Actual observed |
|---|---|
| Batch 1 file count / bytes | Pending Snowflake execution |
| Batch 2 file count / bytes | Pending Snowflake execution |
| ETL credits used | Pending Snowflake execution |
| BI credits used | Pending Snowflake execution |
| Actual dynamic refresh mode | Pending Snowflake execution |

### 3.5 Review evidence (fill after execution)

| Item | Result / query ID |
|---|---|
| Batch 1 checkpoint | Pending |
| Official final scorecard T01–T22 | Pending official tests and live execution |
| Independent final scorecard S01–S22 | Pending live execution |
| Idempotency (counts and hash) | Pending |
| Analyst view allowed | Pending |
| Raw / curated / GET_DDL denied or hidden | Pending |
| ETL warehouse denied | Pending |
| Git fetch + 01–05 re-deploy | Pending |
| Compute suspended | Pending |

Local synthetic fixture verification (not Snowflake execution): Batch 1 valid/raw order count 47, curated 47, delivered revenue 20,790; Batch 2 raw 96, curated 63, delivered revenue 39,060, eight KPI groups. Delivery events 31/54. The script has not been executed on a live Snowflake account; SQL compilation, runtime behavior, permissions, actual credit usage, and the official scorecard still need verification.

## 4. References

- Assignment: `sprint1-assignment-khabonow.html` (provided separately).
- [Snowflake COPY INTO table](https://docs.snowflake.com/en/sql-reference/sql/copy-into-table)
- [Dynamic tables](https://docs.snowflake.com/en/user-guide/dynamic-tables/create)
- [Git repository integration](https://docs.snowflake.com/en/developer-guide/git/git-setting-up-public)
- [Git operations and SQL deployment](https://docs.snowflake.com/en/developer-guide/git/git-operations)
