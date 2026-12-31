# Exchange Rate Monitor

A production-oriented Oracle APEX application designed to integrate, persist, monitor, and manage foreign exchange rates obtained from the Central Bank of Brazil (BCB).

This project demonstrates REST API integration, advanced PL/SQL development, database engineering, transactional consistency, automated scheduling, application security, and operational monitoring.

![Exchange Rate Monitor Dashboard](docs/screenshots/01-dashboard.png)

## Project Overview

The application retrieves exchange rate data from the Central Bank of Brazil's Time Series Management System (SGS) and stores historical records in an Oracle database.

It provides a web-based interface for monitoring exchange rates, managing currency series, executing manual synchronization, and analyzing integration logs.

The implementation focuses on reliability, maintainability, data integrity, and reproducible database deployments.

## Technology Stack

| Technology | Purpose |
|---|---|
| Oracle Cloud Infrastructure (OCI) | Cloud hosting |
| Oracle Autonomous AI Database 26ai | Database platform |
| Oracle APEX 26.2 | Web application development |
| SQL and PL/SQL | Database and integration logic |
| REST / OData | External API integration |
| JSON_TABLE | JSON data processing |
| DBMS_SCHEDULER | Automated synchronization |
| Oracle SQLcl | Database scripts and APEX exports |
| JavaScript and CSS | User interface enhancements |
| Git and GitHub | Source code version control |
| Visual Studio Code | Development environment |

## Data Source

The exchange rate data is obtained from the Central Bank of Brazil (BCB) through the SGS OData service.

Endpoint:

https://www3.bcb.gov.br/sgspub/rest/odata/Valores

### Configured Currency Series

| BCB Series Code | Currency Pair | Rate Type |
|---|---|---|
| 1 | USD / BRL | Selling |
| 21619 | EUR / BRL | Selling |

Additional currency series can be configured at the database level without redesigning the integration package.

## Architecture

```mermaid
flowchart TD
    A[Central Bank of Brazil - REST / OData API]
    B[PKG_FX_INTEGRATION]
    C[(FX_EXCHANGE_RATE)]
    D[(FX_SYNC_LOG)]
    E[(FX_CURRENCY_SERIES)]
    F[(FX_SYNC_CONTROL)]
    G[DBMS_SCHEDULER]
    H[PRC_FX_SYNC_ACTIVE_SERIES]
    I[Oracle APEX Application]

    A <-->|HTTP Request / JSON Response| B
    E --> B
    F --> B
    B -->|MERGE| C
    B -->|Execution Logging| D
    G --> H
    H --> B
    I -->|Manual Synchronization| B
    C --> I
    D --> I
    E <-->|Currency Configuration| I
```

The PL/SQL integration layer is independent of the presentation layer. Synchronization can be executed manually through Oracle APEX or automatically through DBMS_SCHEDULER.

## Key Features

### Exchange Rate Dashboard

- Latest USD/BRL and EUR/BRL selling rates.
- Active currency series indicator.
- Historical exchange rate record count.
- Latest synchronization status.
- Scheduled synchronization monitoring.
- Interactive exchange rate trend chart.

### Exchange Rate History

- Historical exchange rate records.
- Currency and date range filters.
- Interactive reporting.
- Creation and last update timestamps displayed in the America/Sao_Paulo time zone.

### Synchronization Monitoring

- Manual and scheduled execution history.
- Synchronization status indicators.
- HTTP response status.
- Request and pagination statistics.
- Received, inserted, updated, and unchanged record counts.
- Execution duration.
- Detailed error information restricted to authorized administrators.

### Currency Configuration

- Active and inactive currency series.
- Configurable initial historical load.
- Configurable incremental lookback period.
- Server-side input validation.
- Controlled editing of integration parameters.

### Manual Synchronization

- Incremental synchronization.
- Latest-record synchronization.
- Date-range synchronization.
- Context-sensitive input fields and descriptions.
- Server-side validation of synchronization parameters.
- Confirmation before execution.

## Database Design

The application uses four core database tables.

| Table | Responsibility |
|---|---|
| FX_CURRENCY_SERIES | Currency series configuration and synchronization parameters |
| FX_EXCHANGE_RATE | Historical exchange rate data |
| FX_SYNC_LOG | Integration execution history and operational statistics |
| FX_SYNC_CONTROL | Synchronization concurrency control |

### Entity Relationship Diagram

```mermaid
erDiagram
    FX_CURRENCY_SERIES ||--o{ FX_EXCHANGE_RATE : contains

    FX_CURRENCY_SERIES {
        number series_code PK
        varchar base_currency
        varchar quote_currency
        varchar rate_type
        varchar description
        char is_active
        number initial_load_days
        number lookback_days
        timestamp created_at
    }

    FX_EXCHANGE_RATE {
        number series_code PK, FK
        date rate_date PK
        number rate_value
        timestamp created_at
        timestamp updated_at
    }

    FX_SYNC_LOG {
        number log_id PK
        number series_code
        varchar sync_mode
        varchar execution_source
        varchar status
        number http_status
        number records_received
        number records_inserted
        number records_updated
        number records_unchanged
        varchar error_message
    }
```

The synchronization log intentionally does not enforce a foreign key on the currency series code. This allows failed attempts involving invalid or unregistered series to be retained for troubleshooting.

The database enforces data integrity through primary keys, foreign keys, unique constraints, check constraints, and mandatory attributes.

## PL/SQL Integration Layer

The core integration logic is encapsulated in the following package:

`PKG_FX_INTEGRATION`

### Public Operations

| Operation | Responsibility |
|---|---|
| FETCH_RATES | Retrieve exchange rate data from the external service |
| SYNC_RATES | Synchronize the most recent exchange rate records |
| SYNC_PERIOD | Synchronize records within a specified date range |
| SYNC_INCREMENTAL | Perform incremental synchronization |

## Synchronization Strategy

The application supports three synchronization modes.

### Incremental

Designed for routine synchronization.

When no historical data exists, the initial load window is used. Otherwise, synchronization uses the configured lookback period to retrieve new and recent records.

The lookback strategy allows recently published exchange rates to be reprocessed and corrected when necessary.

### Latest

Retrieves a configurable number of the most recent records.

Useful for quick synchronization and targeted updates.

### Period

Retrieves exchange rates within an explicitly defined date range.

Useful for historical backfills, recovery operations, and controlled data reconciliation.

## REST API Pagination

The integration uses OData query options to retrieve and process exchange rate data in pages.

The implementation includes:

- Currency series filtering.
- Date range filtering.
- Deterministic ordering.
- Configurable page sizes.
- Offset-based pagination.
- Explicit termination conditions.
- Response validation.
- Pagination and HTTP request statistics.

## JSON Processing and Validation

External API responses are processed using Oracle JSON capabilities, including JSON_TABLE.

The integration validates:

- Currency series information.
- Exchange rate dates.
- Positive exchange rate values.
- Expected date boundaries.
- Record ordering.
- Duplicate records.
- Synchronization parameters.

Invalid inputs or inconsistent API responses result in controlled errors.

## Idempotency

Exchange rate records are uniquely identified by the combination of currency series code and reference date.

Oracle MERGE is used to:

- Insert new exchange rate records.
- Update existing records when the exchange rate changes.
- Preserve existing records when the exchange rate remains unchanged.

Repeated synchronization of the same data does not create duplicate records or perform unnecessary updates.

## Transaction Management

The integration was designed to maintain transactional consistency across paginated API requests.

Key implementation decisions include:

- Savepoint-based transaction control.
- Rollback of synchronization changes when a controlled failure occurs.
- No intermediate commits inside the core integration package.
- Autonomous error logging so failure information survives rollback.
- Caller-controlled transaction management.
- Database-level synchronization locking to prevent concurrent execution.

The scheduled synchronization procedure manages transactions independently for each active currency series.

## Automated Scheduling

Scheduled integration is implemented using Oracle DBMS_SCHEDULER.

| Configuration | Value |
|---|---|
| Job Name | JOB_FX_SYNC_DAILY |
| Frequency | Daily |
| Scheduled Time | 19:00 |
| Time Zone | America/Sao_Paulo |
| Synchronization Mode | Incremental |

The scheduler invokes:

`PRC_FX_SYNC_ACTIVE_SERIES`

This procedure processes active currency series, handles transaction boundaries, and records scheduled executions in the synchronization log.

## Oracle APEX Application

Application name: Exchange Rate Monitor

### Application Pages

| Page | Name | Access |
|---|---|---|
| 1 | Dashboard | Authenticated users |
| 10 | Exchange Rates | Authenticated users |
| 20 | Synchronization Logs | Authenticated users |
| 21 | Synchronization Details | Authenticated users |
| 30 | Currency Settings | Administrators |
| 31 | Edit Currency Settings | Administrators |
| 40 | Manual Synchronization | Administrators |
| 9999 | Login | Public login page |

The application uses native Oracle APEX components, including Cards, Interactive Reports, Charts, Modal Dialogs, Dynamic Actions, and server-side validations.

Custom JavaScript and CSS are used selectively to improve usability without replacing the native APEX architecture.

## Authentication and Authorization

The demonstration environment uses Oracle APEX Accounts for authentication.

Administrative access is controlled through Application Access Control.

### Administrator Role

`FX_ADMIN`

### Authorization Scheme

`FX Administration Rights`

The authorization scheme restricts administrative pages, navigation entries, and sensitive technical error information.

A non-administrative account can access operational dashboards and reports without permission to modify currency configuration or execute manual synchronization.

User accounts and role assignments must be configured in each target environment.

No database passwords, cloud credentials, or wallet files are required in the source code repository.

## Repository Structure

```text
01-rest-api-integration/
├── apex/
│   └── f100/
│       ├── application/
│       └── install.sql
├── api/
├── database/
│   ├── ddl/
│   ├── packages/
│   ├── procedures/
│   └── jobs/
├── docs/
├── tests/
└── README.md
```

The Oracle APEX application is versioned using a split SQL export generated by Oracle SQLcl.

This allows individual pages and shared components to be reviewed and tracked independently through Git.

## Installation

### Prerequisites

- An Oracle database environment.
- Oracle APEX installed and configured.
- An existing APEX workspace and associated parsing schema.
- Oracle SQLcl.
- Appropriate privileges to create database objects and scheduler jobs.
- Outbound HTTPS access to the Central Bank of Brazil API.

The implementation was developed and tested on Oracle Autonomous AI Database 26ai and Oracle APEX 26.2.

These installation steps describe the intended deployment sequence. A complete installation into an independent, clean environment has not yet been separately verified.

### Step 1 - Create Database Objects

From the project directory, connect to the target database schema using SQLcl.

Execute the scripts in the following order:

```sql
@database/ddl/001_create_fx_exchange_rate.sql
@database/ddl/002_create_fx_sync_log.sql
@database/ddl/003_create_fx_sync_control.sql
@database/ddl/004_create_fx_currency_series.sql
@database/ddl/005_seed_fx_currency_series.sql
@database/ddl/006_add_fx_exchange_rate_fk.sql
@database/ddl/007_extend_fx_sync_log.sql
```

### Step 2 - Install the PL/SQL Package

```sql
@database/packages/001_pkg_fx_integration.pks
@database/packages/002_pkg_fx_integration.pkb
```

### Step 3 - Install the Scheduler Procedure

```sql
@database/procedures/001_prc_fx_sync_active_series.sql
```

Review any workspace-specific references in the procedure before installing into a different workspace.

### Step 4 - Create the Scheduler Job

```sql
@database/jobs/001_create_fx_sync_job.sql
```

Keep the scheduler disabled until the application and integration configuration have been verified.

### Step 5 - Install the Oracle APEX Application

For an environment matching the source workspace and application configuration:

```sql
@apex/f100/install.sql
```

For a different target workspace, schema, or application ID, configure the installation context using APEX_APPLICATION_INSTALL before running the export.

Review the target application ID to avoid unintentionally overwriting an existing application.

Official Oracle documentation:

https://docs.oracle.com/en/database/oracle/apex/26.2/aeadm/installing-an-application.html

### Step 6 - Configure Application Access

Create the required user accounts in the target environment.

Using Shared Components > Application Access Control, assign the FX_ADMIN role to authorized administrators.

Users without this role have read-only access to the operational pages.

### Step 7 - Verify and Enable Scheduling

Test a manual synchronization before enabling the scheduled job.

Once the installation and configuration have been validated:

```sql
@database/jobs/002_enable_fx_sync_job.sql
```

## Testing Strategy

The repository includes thirteen SQL test scripts covering the main integration scenarios.

| Test | Scenario |
|---|---|
| 001 | JSON_TABLE parsing |
| 002 | REST API data retrieval |
| 003 | Latest-record synchronization |
| 004 | Synchronization error handling |
| 005 | Date-range synchronization |
| 006 | Incremental synchronization |
| 007 | Date-range parameter validation |
| 008 | Historical data backfill |
| 009 | EUR initial historical load |
| 010 | EUR date-range synchronization |
| 011 | Currency series validation |
| 012 | Existing exchange rate updates |
| 013 | Transaction rollback after a simulated page failure |

Some tests intentionally modify data or simulate failures. Run them in an isolated development or test environment, not against production data.

### Final Database Verification

The development environment was verified on December 31, 2026.

| Verification | Result |
|---|---|
| Invalid database objects | 0 |
| Duplicate exchange rates | 0 |
| Invalid exchange rate values | 0 |
| Invalid rate dates | 0 |
| Orphan exchange rates | 0 |
| Remaining temporary test triggers | 0 |
| Enabled and validated constraints | 42 |
| Stored exchange rate records | 83 |
| Active currency series | 2 |
| Scheduler failures | 0 |

### Idempotency Verification

Three manual synchronization operations were executed during final regression testing.

| Mode | HTTP Status | Received | Inserted | Updated | Unchanged |
|---|---|---|---|---|---|
| Incremental | 200 | 5 | 0 | 0 | 5 |
| Latest | 200 | 5 | 0 | 0 | 5 |
| Period | 200 | 5 | 0 | 0 | 5 |

All three executions completed successfully without creating duplicate records or making unnecessary updates.

## Technical Highlights

This project demonstrates practical experience with:

- REST API integration using PL/SQL.
- OData pagination.
- JSON processing and validation.
- Relational database design.
- MERGE-based upsert operations.
- Idempotent data synchronization.
- Transaction management and failure recovery.
- Autonomous error logging.
- Database concurrency control.
- Automated scheduling.
- Oracle APEX authorization schemes.
- Interactive reports and operational dashboards.
- SQLcl-based application exports.
- Git-based source code version control.
- Database and integration regression testing.

## Application Screenshots

### Exchange Rate History

![Exchange Rates](docs/screenshots/02-exchange-rates.png)

### Synchronization Logs

![Synchronization Logs](docs/screenshots/03-synchronization-logs.png)

### Synchronization Details

![Synchronization Details](docs/screenshots/04-synchronization-details.png)

### Currency Settings

![Currency Settings](docs/screenshots/05-currency-settings.png)

### Edit Currency Settings

![Edit Currency Settings](docs/screenshots/06-edit-currency-settings.png)

### Manual Synchronization

![Manual Synchronization](docs/screenshots/07-manual-synchronization.png)

### Authentication

![Login](docs/screenshots/08-login.png)

## Future Enhancements

Potential improvements include:

- Administrative registration of new currency series.
- Automated deployment pipelines.
- External identity provider integration.
- Integration health alerts and notifications.
- Additional automated regression tests.
- Enhanced monitoring and historical analytics.

## Author

Wagner Lima

Oracle APEX & PL/SQL Developer

Oracle APEX Certified Professional

Part of the Oracle Developer Portfolio 2027.