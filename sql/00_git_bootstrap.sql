-- TEMPLATE ONLY: fill in actual GitHub owner/repo and private PAT in a worksheet.
-- Do not commit the filled-in version. Run as ACCOUNTADMIN in the training account.
CREATE DATABASE IF NOT EXISTS KHABONOW_DB;
CREATE SCHEMA IF NOT EXISTS KHABONOW_DB.OPS;
CREATE SECRET IF NOT EXISTS KHABONOW_DB.OPS.GH_PAT TYPE = PASSWORD
 USERNAME = '<github-user>' PASSWORD = '<read-only-contents-PAT>';
CREATE API INTEGRATION IF NOT EXISTS KHABONOW_GIT_API
 API_PROVIDER = git_https_api API_ALLOWED_PREFIXES = ('https://github.com/<org-or-user>/')
 ALLOWED_AUTHENTICATION_SECRETS = (KHABONOW_DB.OPS.GH_PAT) ENABLED = TRUE;
CREATE GIT REPOSITORY IF NOT EXISTS KHABONOW_DB.OPS.TEAM_REPO
 API_INTEGRATION = KHABONOW_GIT_API GIT_CREDENTIALS = KHABONOW_DB.OPS.GH_PAT
 ORIGIN = 'https://github.com/<org-or-user>/<repo>.git';
ALTER GIT REPOSITORY KHABONOW_DB.OPS.TEAM_REPO FETCH;
LS @KHABONOW_DB.OPS.TEAM_REPO/branches/main/members/;
-- PUBLIC repo: omit CREATE SECRET, ALLOWED_AUTHENTICATION_SECRETS and GIT_CREDENTIALS (only with team approval).
-- Existing wrong origin/prefix? Inspect DESC before changing; IF NOT EXISTS does not modify existing configuration.
