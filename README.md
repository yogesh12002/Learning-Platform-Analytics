# Team 8 – Learning Platform Analytics

Batch data engineering and business intelligence project using Python, Azure and Power BI. It analyzes learner enrollment outcomes, course performance and learning activity using sample data.

## Architecture

```mermaid
flowchart LR
 A[Source CSVs] --> B[ADLS raw]
 B --> C[ADF file validation]
 A --> D[Local Python ETL]
 D --> E[Curated CSVs]
 D --> F[Rejected CSVs and quality reports]
 E -->|Manual upload| G[ADLS curated]
 G --> H[ADF Copy Data]
 H --> I[Azure SQL warehouse]
 I --> J[Power BI]
```

The Python ETL is executed locally; file uploads and pipeline execution are separate steps, not end-to-end automated orchestration.

## Technology stack

Python, Pandas, Azure Data Lake Storage Gen2, Azure Data Factory, Azure SQL Database, SQL, Power BI and DAX.

## Repository layout

Suggested layout (adjust paths to match the committed repository):

```text
 data/raw/          # Source CSVs
 data/processed/    # Curated CSVs
 data/rejected/     # Rejected records
 src/etl_pipeline.py
 sql/               # DDL, quality checks, analytics
 reports/           # ETL summary and business-rule validation
 powerbi/           # PBIP report and semantic model
 docs/              # Technical documentation
 screenshots/       # Verified dashboard screenshots
 README.md
```

## Data model

| Source | SQL table | Primary key | Accepted rows |
|---|---|---|---:|
| learners.csv | DimLearner | learner_id | 30 |
| courses.csv | DimCourse | course_id | 8 |
| enrollments.csv | FactEnrollment | enrollment_id | 60 |
| learning_events.csv | FactLearningEvent | event_id | 180 |

Both facts reference DimLearner and DimCourse. Power BI includes a date dimension. Total accepted records: 278; previously reported rejected records: 0.

## Execution

1. Install Python and pandas (`python -m pip install pandas`).
2. Place learners.csv, courses.csv, enrollments.csv and learning_events.csv in `data/raw/`.
3. Run `python src/etl_pipeline.py` from the repository root.
4. Inspect `data/processed/`, `data/rejected/`, `reports/etl_summary.csv` and `reports/business_rule_validation.csv`.
5. Upload source files to ADLS raw and run `PL_Team8_RawFile_Validation`.
6. Manually upload curated files to ADLS curated. Create warehouse tables on a fresh SQL target using the SQL DDL.
7. Run `PL_Team8_Curated_To_SQL` (dimensions before facts), then execute quality and analytical queries.
8. Open the Power BI project, configure authorized SQL credentials, refresh and verify the report.

Do not rerun insert-only loads into populated tables without a controlled reload strategy.

## Dashboard and metric definitions

- **Executive Overview:** enrollment volume, completion, dropout and course/category performance.
- **Course & Learner Engagement:** event distribution, active learners, activity span and experience-level engagement.

| Metric | Definition | Baseline |
|---|---|---:|
| Total Learners | Distinct learner IDs in DimLearner | 30 |
| Total Enrolled Learners | Distinct learner IDs in FactEnrollment | 27 |
| Total Enrollments | Count of enrollment rows | 60 |
| Completed Enrollments | Rows with COMPLETED status | 20 |
| Completion Rate | Completed / total enrollments | 33.33% |
| Dropped Enrollments | Rows with DROPPED status | 20 |
| Dropout Rate | Dropped / total enrollments | 33.33% |
| Total Learning Events | Count of event rows | 180 |
| Active Learners | Distinct learner IDs in events | 30 |
| Average Events per Learner | Events / active learners | 6 |
| Active Courses | Distinct course IDs in events | 8 |
| Learners Without Enrollment | Event learner IDs minus enrollment learner IDs in filter context | 3 |
| Average Activity Duration | Mean first-to-last event day span per learner-course pair with at least two distinct dates | 10.63 days |

## Key findings

- Completion and dropout rates are both 33.33%.
- Course 4 and Course 6 each achieved 44.44% completion.
- Video plays account for 53 of 180 events (29.44%).
- Three event-active learners lack enrollment records in the observed data; investigate source coverage.
- Average activity duration is a calendar-day span, not time spent studying.

## Data quality and limitations

The ETL checks required values, duplicate IDs, date formats and foreign keys; categorical business rules are reported separately. Prior runs reported all four domain checks passed. Current limitations include raw-master FK validation, reporting rather than rejecting invalid domain values, manual uploads and non-idempotent SQL loads. Production improvements include schema checks, curated-master validation, automated orchestration, staging/upserts and monitoring.

## Security and cost

Use managed identity for ADLS where configured. Keep SQL credentials, tokens, personal data and local Power BI caches out of Git. Monitor Azure costs and use only dedicated project resources.

## Documentation

See `docs/Team8_Technical_Documentation.pdf` for the technical design, runbook, metric dictionary and handover notes. Baseline results are from prior project runs; refresh and validate against the current dataset before submission.
