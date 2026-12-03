# WangJengCarcare database

The database scripts target SQL Server 2019 or later and use `WangJengCarcareDB` with the `Thai_100_CI_AS` database collation.

## Prerequisites

- SQL Server 2019 or later is installed and running.
- Run each file in SQL Server Management Studio (SSMS) as a separate script using **Execute** (F5); SQLCMD mode is not required.
- The account used in SSMS can create a database and tables, and can insert into the seed tables.
- The schema script creates the database if it does not exist. If an existing database is empty but has a different collation, the script changes its database collation to `Thai_100_CI_AS`. If it contains user objects, the script stops without changing it; back up its data and prepare an empty database before continuing.
- `Infrastructure\appsettings.json` has a valid local connection string before running the Desktop or Web application. Do not commit credentials or secrets in that file.

## Create and seed

1. Open `01_CreateDatabaseTables.sql` in SSMS and execute it against the target SQL Server instance. It creates `WangJengCarcareDB` with the required collation, all 63 tables, constraints, indexes, and usable starter records in one transaction. Starter records include common inventory units, vehicle types, payment methods, default customer/product/service categories, a cashier and warehouse, roles and permissions, an `admin` account row with the `ADMIN` role, VAT configuration, and document-number sequences. The admin row has a placeholder password hash and cannot be used to log in until the application initializes it with a bootstrap password. The business name, VAT registration/rate, vehicle size factors, and starter records must be checked for the actual shop. Units are labels only; the schema does not convert quantities between units.
2. `02_SeedSampleData.sql` is optional and intended only for trying out the system. It adds sample customer, vehicle, service, service package, product, supplier, employee, prices, and opening stock in a transaction. Generated business codes use the configured prefixes and six-digit format, and the script advances those sequences to avoid collisions. It can be run again without duplicating those rows; do not treat demo prices or quantities as the shop's real operating data.
3. Configure the `WangJengCarcareDB` connection string in `Infrastructure\appsettings.json`. Connection string configuration is owned by Infrastructure and is copied into the Desktop/Web output by the project reference.

If the database was created using an earlier version of these scripts, do not rerun `01_CreateDatabaseTables.sql`. Run `03_MigrateDocumentSequences.sql` against that database instead; it safely adds missing sequence definitions and advances counters past any existing matching codes. If the old optional sample data was already added, run the updated `02_SeedSampleData.sql` after the migration to normalize its demo business codes to the configured prefixes and six-digit format.

Before live operation, add the shop's actual vehicle brands/models, employees, suppliers, products and services, real prices, and opening stock. These values depend on each business and are deliberately not invented by the schema script.

Every table uses a numeric `bigint IDENTITY` primary key for relationships. Human-readable codes are separate fields, not primary keys. The Infrastructure layer generates customer, supplier, employee, product, service, and operational document codes on save. Their prefixes and next numbers are stored in `dbo.DocumentSequences` (for example, `CUST000001` and `SUPPLY000001`). Static configuration codes such as roles, units, payment methods, and warehouses remain explicitly defined.

Detail forms show the numeric ID, last-modified time, and the name from the latest audit record as read-only values. New inserts, edits, and soft-deletes made through the Desktop and Web applications are recorded in `dbo.AuditLogs` under the signed-in user. Existing rows without audit records have no editor name to display.

Desktop and Web administrator screens cover all 63 database tables through the Infrastructure entities. IDs and timestamps are read-only, row versions and password hashes are not exposed as editable fields, and generated document codes are read-only. Directly editing operational records can bypass the normal business workflow and should be reserved for administrator maintenance.

The scripts contain no connection string, SQL Server login credentials, or usable administrator password. The schema creates the application account `admin` with a placeholder password hash; the application must initialize it using a secret kept outside the SQL files and source control.

If either script reports an error, fix the reported issue before proceeding. The seed script rolls back its entire transaction if an insert or constraint fails.

## Verify

In SQL Server Management Studio, run:

```sql
USE [WangJengCarcareDB];
SELECT COUNT(*) AS TableCount FROM sys.tables WHERE is_ms_shipped = 0;
SELECT CustomerCode, DisplayName FROM dbo.Customers;
SELECT Code, Name FROM dbo.Roles;
SELECT ProductCode, Name FROM dbo.Products;
```

The first query should return 63 tables. The roles should already exist after step 1. The sample customer and product appear only after running the optional sample-data script.

To check the starter units and payment methods created by step 1:

```sql
SELECT Code, Name FROM dbo.Units ORDER BY Code;
SELECT Code, Name FROM dbo.PaymentMethods ORDER BY Code;
```

Desktop and Web authenticate against `dbo.Users.PasswordHash`, with administrator access determined by `dbo.UserRoles` and the active `ADMIN` role. They do not create or reset an administrator account at startup. The schema seed stores `Administrator@admin` in the seeded `admin` row. On the first successful login using that database value, the application replaces it with a password hash. Existing databases retain their current account and password data.
