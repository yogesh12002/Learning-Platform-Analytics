from pathlib import Path
import pandas as pd

# ---------- 1. FOLDERS ----------
BASE_DIR = Path(__file__).resolve().parent.parent
RAW_DIR = BASE_DIR / "data" / "raw"
PROCESSED_DIR = BASE_DIR / "data" / "processed"
REJECTED_DIR = BASE_DIR / "data" / "rejected"
REPORT_DIR = BASE_DIR / "reports"
for folder in [PROCESSED_DIR, REJECTED_DIR, REPORT_DIR]:
    folder.mkdir(parents=True, exist_ok=True)

# ---------- 2. SETTINGS ----------
PRIMARY_KEYS = {
    "learners": "learner_id",
    "courses": "course_id",
    "enrollments": "enrollment_id",
    "learning_events": "event_id",
}
REQUIRED = {
    "learners": ["learner_id", "learner_name", "experience_level"],
    "courses": ["course_id", "course_name", "category"],
    "enrollments": ["enrollment_id", "learner_id", "course_id", "enrollment_date", "enrollment_status"],
    "learning_events": ["event_id", "learner_id", "course_id", "event_date", "event_type"],
}
DATE_COLUMNS = {"enrollments": "enrollment_date", "learning_events": "event_date"}
DATE_FORMAT = "%d-%m-%Y"
ALLOWED = {
    "learners": ("experience_level", ["Beginner", "Intermediate", "Advanced"]),
    "courses": ("category", ["Cloud", "Data", "Analytics", "Programming"]),
    "enrollments": ("enrollment_status", ["ACTIVE", "COMPLETED", "DROPPED"]),
    "learning_events": ("event_type", ["LOGIN", "VIDEO_PLAY", "QUIZ_ATTEMPT", "LESSON_COMPLETE"]),
}

# ---------- 3. LOAD DATA + REMOVE EXTRA SPACES ----------
data = {}
for name in PRIMARY_KEYS:
    df = pd.read_csv(RAW_DIR / f"{name}.csv", dtype=str)
    df.columns = df.columns.str.strip()
    for col in df.columns:
        df[col] = df[col].str.strip()
    data[name] = df

# ---------- 4. QUICK PROFILE ----------
print("===== SOURCE DATA PROFILE =====")
for name, df in data.items():
    print(f"\n{name}: {len(df)} rows, {len(df.columns)} columns")
    print("Duplicate rows:", df.duplicated().sum())
    print("Null values:")
    print(df.isnull().sum().to_string())

enr = data["enrollments"]
repeated = enr.duplicated(subset=["learner_id", "course_id"]).sum()
print("\nRepeated learner-course enrollments:", repeated)

# ---------- 5. LISTS OF VALID IDS ----------
valid_learners = set(data["learners"]["learner_id"].dropna())
valid_courses = set(data["courses"]["course_id"].dropna())

# ---------- 6. VALIDATE EACH DATASET ----------
summary = []
curated = {}

for name, df in data.items():
    df = df.copy()
    reasons = pd.Series("", index=df.index)

    # a) required fields must not be empty
    for col in REQUIRED[name]:
        empty = df[col].isna() | (df[col] == "")
        reasons[empty] += f"Missing {col}; "

    # b) primary key must be unique
    key = PRIMARY_KEYS[name]
    duplicate = df[key].notna() & df[key].duplicated(keep=False)
    reasons[duplicate] += f"Duplicate {key}; "

    # c) dates must be valid, then saved as YYYY-MM-DD
    if name in DATE_COLUMNS:
        col = DATE_COLUMNS[name]
        parsed = pd.to_datetime(df[col], format=DATE_FORMAT, errors="coerce")
        bad_date = df[col].notna() & parsed.isna()
        reasons[bad_date] += f"Invalid date {col}; "
        df.loc[parsed.notna(), col] = parsed.dt.strftime("%Y-%m-%d")

    # d) learner_id and course_id must exist in master tables
    if name in ["enrollments", "learning_events"]:
        reasons[~df["learner_id"].isin(valid_learners)] += "Unknown learner_id; "
        reasons[~df["course_id"].isin(valid_courses)] += "Unknown course_id; "

    # e) split into good rows and rejected rows
    rejected_mask = reasons != ""
    good = df[~rejected_mask]
    bad = df[rejected_mask].copy()
    bad["rejection_reason"] = reasons[rejected_mask].str.rstrip("; ")

    good.to_csv(PROCESSED_DIR / f"{name}_curated.csv", index=False)
    bad.to_csv(REJECTED_DIR / f"{name}_rejected.csv", index=False)
    curated[name] = good

    summary.append({"dataset": name, "source": len(df), "curated": len(good), "rejected": len(bad)})

summary_df = pd.DataFrame(summary)
summary_df.to_csv(REPORT_DIR / "etl_summary.csv", index=False)
print("\n===== ETL SUMMARY =====")
print(summary_df.to_string(index=False))

# ---------- 7. CHECK ALLOWED VALUES (BUSINESS RULES) ----------
results = []
for name, (col, allowed) in ALLOWED.items():
    actual = set(curated[name][col].dropna().unique())
    unexpected = actual - set(allowed)
    results.append({
        "dataset": name,
        "column": col,
        "unexpected_values": ", ".join(sorted(unexpected)),
        "missing_allowed_values": ", ".join(sorted(set(allowed) - actual)),
        "status": "FAIL" if unexpected else "PASS",
    })

report = pd.DataFrame(results)
report.to_csv(REPORT_DIR / "business_rule_validation.csv", index=False)
print("\n===== BUSINESS RULE VALIDATION =====")
print(report.to_string(index=False))

if (report["status"] == "FAIL").any():
    print("\nSome values need investigation.")
else:
    print("\nAll values passed validation.")
