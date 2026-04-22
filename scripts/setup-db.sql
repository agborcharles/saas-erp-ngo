-- =============================================================================
-- setup-db.sql — create application user + dev/test databases
--
-- Run as the postgres superuser:
--
--   $env:PGPASSWORD = "<your-postgres-superuser-password>"
--   psql -U postgres -v app_password="<your-strong-app-password>" -f scripts\setup-db.sql
--   Remove-Item Env:\PGPASSWORD
--
-- NOTE: the app_password value is passed WITHOUT single quotes on the command line.
-- psql's :'app_password' syntax handles SQL quoting automatically.
--
-- This script is idempotent — safe to re-run.
-- =============================================================================

-- Abort if app_password variable is missing
\if :{?app_password}
\else
  \echo 'ERROR: -v app_password=<password> is required'
  \quit
\endif

-- Create or update the app role ----------------------------------------------
SELECT
    CASE
        WHEN EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'saas_erp_user')
        THEN format('ALTER ROLE saas_erp_user WITH LOGIN PASSWORD %L', :'app_password')
        ELSE format('CREATE ROLE saas_erp_user WITH LOGIN PASSWORD %L', :'app_password')
    END AS cmd
\gset

:cmd ;

-- Grant CREATEDB (required so pytest-django can spin up the test database)
ALTER ROLE saas_erp_user CREATEDB;

-- Create the dev database if it does not exist ------------------------------
SELECT 'CREATE DATABASE saas_erp_dev OWNER saas_erp_user ENCODING ''UTF8'''
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'saas_erp_dev')
\gexec

-- Create the test database if it does not exist -----------------------------
SELECT 'CREATE DATABASE saas_erp_test OWNER saas_erp_user ENCODING ''UTF8'''
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'saas_erp_test')
\gexec

-- Verification output -------------------------------------------------------
\echo ''
\echo '=== Setup complete — verification below ==='
\du saas_erp_user
\l saas_erp_dev
\l saas_erp_test
