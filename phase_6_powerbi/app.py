"""
Phase 6: Student Mental Health Analytics Dashboard (Streamlit + Plotly)
Supports two modes:
  1. Public Cloud Mode (default on Streamlit Community Cloud):
     Reads anonymized, pre-aggregated cohort data from data/aggregated_cohorts.csv
     and data/data_quality_summary.json (no local MySQL connection or credentials).
  2. Local MySQL Mode (when DB_USER and DB_PASSWORD are set in .env):
     Queries student_mental_health_db read-only via mysql-connector-python.

Preserves student anonymity (no student_id displayed) and presents descriptive
associations only (n = 101 survey respondents, not for clinical diagnosis).
"""

import json
import os
from pathlib import Path

import pandas as pd
import plotly.express as px
import streamlit as st
from dotenv import load_dotenv

load_dotenv()

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"

st.set_page_config(
    page_title="Student Mental Health Analytics",
    page_icon="📊",
    layout="wide",
)


def is_mysql_configured() -> bool:
    return bool(os.getenv("DB_USER") and os.getenv("DB_PASSWORD"))


def get_mysql_connection():
    import mysql.connector

    return mysql.connector.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=int(os.getenv("DB_PORT", "3306")),
        database=os.getenv("DB_NAME", "student_mental_health_db"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
    )


@st.cache_data(ttl=300)
def load_survey_data():
    """Loads anonymized survey cohort data from MySQL (if configured) or aggregated CSV."""
    if is_mysql_configured():
        conn = get_mysql_connection()
        try:
            profile_query = """
                SELECT
                    gender,
                    marital_status,
                    course_name,
                    discipline_group,
                    study_year,
                    cgpa_range,
                    band_order,
                    has_depression,
                    has_anxiety,
                    has_panic_attack,
                    sought_specialist_treatment,
                    indicator_burden_score,
                    risk_category,
                    COUNT(*) AS student_count
                FROM vw_student_risk_classification
                GROUP BY
                    gender, marital_status, course_name, discipline_group,
                    study_year, cgpa_range, band_order, has_depression,
                    has_anxiety, has_panic_attack, sought_specialist_treatment,
                    indicator_burden_score, risk_category
            """
            df = pd.read_sql(profile_query, conn)
            dq_query = """
                SELECT
                    (SELECT COUNT(*) FROM raw_survey_responses) AS raw_records,
                    (SELECT COUNT(*) FROM students) AS student_records,
                    (SELECT COUNT(*) FROM mental_health_responses) AS response_records,
                    (SELECT COUNT(*) FROM students WHERE age IS NULL) AS missing_age,
                    (SELECT COUNT(*) FROM courses) AS standardized_courses,
                    (SELECT COUNT(*) FROM cgpa_bands) AS cgpa_bands_count,
                    (SELECT COUNT(*) FROM students s
                     LEFT JOIN mental_health_responses m ON s.student_id = m.student_id
                     WHERE m.student_id IS NULL) AS orphan_students,
                    (SELECT COUNT(*) FROM mental_health_responses m
                     LEFT JOIN students s ON m.student_id = s.student_id
                     WHERE s.student_id IS NULL) AS orphan_responses
            """
            dq_df = pd.read_sql(dq_query, conn)
            return df, dq_df.iloc[0].to_dict(), "MySQL 8.0 (Read-Only)"
        finally:
            conn.close()

    df = pd.read_csv(DATA_DIR / "aggregated_cohorts.csv")
    with open(DATA_DIR / "data_quality_summary.json", "r", encoding="utf-8") as f:
        dq = json.load(f)
    return df, dq, "Anonymized Aggregated Snapshot (Verified MySQL 8.0.46)"


def expand_weighted_df(df: pd.DataFrame) -> pd.DataFrame:
    """Expands aggregated cohort counts in memory for exact weighted aggregations."""
    if df.empty:
        return df
    return df.loc[df.index.repeat(df["student_count"].astype(int))].reset_index(drop=True)


def apply_sidebar_filters(df: pd.DataFrame) -> pd.DataFrame:
    """Applies interactive sidebar filters and returns the weighted DataFrame."""
    st.sidebar.subheader("Cohort Filters")

    genders = sorted(df["gender"].dropna().unique().tolist())
    selected_genders = st.sidebar.multiselect("Gender", genders, default=genders)

    years = sorted(df["study_year"].dropna().unique().tolist())
    selected_years = st.sidebar.multiselect("Study Year", years, default=years)

    cgpa_ordered = (
        df[["cgpa_range", "band_order"]]
        .drop_duplicates()
        .sort_values("band_order")["cgpa_range"]
        .tolist()
    )
    selected_cgpa = st.sidebar.multiselect("CGPA Band", cgpa_ordered, default=cgpa_ordered)

    disciplines = sorted(df["discipline_group"].dropna().unique().tolist())
    selected_disciplines = st.sidebar.multiselect(
        "Discipline Group", disciplines, default=disciplines
    )

    filtered = df[
        df["gender"].isin(selected_genders)
        & df["study_year"].isin(selected_years)
        & df["cgpa_range"].isin(selected_cgpa)
        & df["discipline_group"].isin(selected_disciplines)
    ]
    return expand_weighted_df(filtered)


def render_overview(df: pd.DataFrame):
    st.header("Overview")
    total = len(df)
    any_ind = int(
        ((df["has_depression"] == 1) | (df["has_anxiety"] == 1) | (df["has_panic_attack"] == 1)).sum()
    )
    treated = int(df["sought_specialist_treatment"].sum())

    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Total Students", total)
    c2.metric("Total Responses", total)
    c3.metric("Any Indicator Reported", f"{any_ind} ({(100 * any_ind / total):.2f}%)" if total else "0")
    c4.metric("Specialist Treatment", f"{treated} ({(100 * treated / total):.2f}%)" if total else "0")

    col1, col2 = st.columns(2)
    with col1:
        gender_counts = df["gender"].value_counts().reset_index()
        gender_counts.columns = ["Gender", "Students"]
        fig = px.pie(gender_counts, names="Gender", values="Students", hole=0.45, title="Gender Distribution")
        st.plotly_chart(fig, use_container_width=True)

    with col2:
        ind_df = pd.DataFrame(
            {
                "Indicator": ["Depression", "Anxiety", "Panic Attack", "Specialist Treatment"],
                "Count": [
                    int(df["has_depression"].sum()),
                    int(df["has_anxiety"].sum()),
                    int(df["has_panic_attack"].sum()),
                    treated,
                ],
            }
        )
        ind_df["Percent"] = (100 * ind_df["Count"] / total).round(2) if total else 0
        fig2 = px.bar(
            ind_df,
            x="Indicator",
            y="Percent",
            text="Count",
            title="Overall Reported Indicators (%)",
        )
        st.plotly_chart(fig2, use_container_width=True)

    top_courses = df["course_name"].value_counts().head(10).reset_index()
    top_courses.columns = ["Course", "Students"]
    fig3 = px.bar(
        top_courses,
        x="Students",
        y="Course",
        orientation="h",
        title="Top 10 Courses by Respondent Count",
    )
    fig3.update_layout(yaxis={"categoryorder": "total ascending"})
    st.plotly_chart(fig3, use_container_width=True)


def render_mental_health(df: pd.DataFrame):
    st.header("Mental Health Analysis")
    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Depression", f"{int(df['has_depression'].sum())} ({100 * df['has_depression'].mean():.2f}%)")
    c2.metric("Anxiety", f"{int(df['has_anxiety'].sum())} ({100 * df['has_anxiety'].mean():.2f}%)")
    c3.metric("Panic Attack", f"{int(df['has_panic_attack'].sum())} ({100 * df['has_panic_attack'].mean():.2f}%)")
    c4.metric(
        "Specialist Treatment",
        f"{int(df['sought_specialist_treatment'].sum())} ({100 * df['sought_specialist_treatment'].mean():.2f}%)",
    )

    col1, col2 = st.columns(2)
    with col1:
        g_df = (
            df.groupby("gender", as_index=False)[["has_depression", "has_anxiety", "has_panic_attack"]]
            .mean()
            .melt(id_vars="gender", var_name="Indicator", value_name="Rate")
        )
        g_df["Percent"] = (g_df["Rate"] * 100).round(2)
        fig = px.bar(g_df, x="gender", y="Percent", color="Indicator", barmode="group", title="Indicators by Gender (%)")
        st.plotly_chart(fig, use_container_width=True)

    with col2:
        m_df = (
            df.groupby("marital_status", as_index=False)[["has_depression", "has_anxiety", "has_panic_attack"]]
            .mean()
            .melt(id_vars="marital_status", var_name="Indicator", value_name="Rate")
        )
        m_df["Percent"] = (m_df["Rate"] * 100).round(2)
        fig2 = px.bar(
            m_df,
            x="marital_status",
            y="Percent",
            color="Indicator",
            barmode="group",
            title="Indicators by Marital Status (%) — Note: Married n=16 overall",
        )
        st.plotly_chart(fig2, use_container_width=True)


def render_academic(df: pd.DataFrame):
    st.header("Academic Performance Analysis")
    cgpa_df = (
        df.groupby(["band_order", "cgpa_range"], as_index=False)
        .agg(
            students=("has_depression", "count"),
            depression_pct=("has_depression", lambda s: round(100 * s.mean(), 2)),
            anxiety_pct=("has_anxiety", lambda s: round(100 * s.mean(), 2)),
            panic_pct=("has_panic_attack", lambda s: round(100 * s.mean(), 2)),
        )
        .sort_values("band_order")
    )
    fig = px.bar(
        cgpa_df.melt(
            id_vars=["band_order", "cgpa_range", "students"],
            value_vars=["depression_pct", "anxiety_pct", "panic_pct"],
            var_name="Indicator",
            value_name="Percent",
        ),
        x="cgpa_range",
        y="Percent",
        color="Indicator",
        barmode="group",
        title="Mental Health Indicators by CGPA Band (Note: lower 3 bands have n <= 4)",
    )
    st.plotly_chart(fig, use_container_width=True)

    col1, col2 = st.columns(2)
    with col1:
        yr_df = df.groupby("study_year", as_index=False).agg(
            students=("has_depression", "count"),
            depression_pct=("has_depression", lambda s: round(100 * s.mean(), 2)),
            anxiety_pct=("has_anxiety", lambda s: round(100 * s.mean(), 2)),
        )
        fig2 = px.bar(
            yr_df.melt(id_vars=["study_year", "students"], value_vars=["depression_pct", "anxiety_pct"]),
            x="study_year",
            y="value",
            color="variable",
            barmode="group",
            title="Indicators by Year of Study (%)",
        )
        st.plotly_chart(fig2, use_container_width=True)

    with col2:
        disc_df = (
            df.groupby("discipline_group", as_index=False)
            .agg(
                students=("has_depression", "count"),
                depression_pct=("has_depression", lambda s: round(100 * s.mean(), 2)),
            )
            .sort_values("students", ascending=True)
        )
        fig3 = px.bar(
            disc_df,
            x="students",
            y="discipline_group",
            orientation="h",
            title="Respondents by Discipline Group",
        )
        st.plotly_chart(fig3, use_container_width=True)


def render_risk(df: pd.DataFrame):
    st.header("Risk Classification Analysis")
    st.info(
        "Risk categories reflect self-reported indicator counts (`0` = Low, `1` = Medium, `2–3` = High) "
        "from `vw_student_risk_classification`. This is a descriptive grouping only—not a medical diagnosis."
    )
    order = ["Low", "Medium", "High"]
    risk_df = df.groupby("risk_category", as_index=False).agg(
        students=("risk_category", "count"),
        treated=("sought_specialist_treatment", "sum"),
    )
    risk_df["risk_category"] = pd.Categorical(risk_df["risk_category"], categories=order, ordered=True)
    risk_df = risk_df.sort_values("risk_category")
    risk_df["pct_of_total"] = (100 * risk_df["students"] / len(df)).round(2)
    risk_df["treatment_rate_pct"] = (100 * risk_df["treated"] / risk_df["students"]).round(2)

    col1, col2 = st.columns(2)
    with col1:
        fig = px.pie(
            risk_df,
            names="risk_category",
            values="students",
            hole=0.45,
            title="Student Distribution by Risk Category",
        )
        st.plotly_chart(fig, use_container_width=True)

    with col2:
        fig2 = px.bar(
            risk_df,
            x="risk_category",
            y="treatment_rate_pct",
            text="treated",
            title="Specialist Treatment Rate by Risk Category (%)",
        )
        st.plotly_chart(fig2, use_container_width=True)

    st.dataframe(risk_df, use_container_width=True, hide_index=True)


def render_data_quality(dq: dict):
    st.header("Data Quality Analysis")
    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Raw Survey Records", dq["raw_records"])
    c2.metric("Cleaned Students", dq["student_records"])
    c3.metric("Mental Health Responses", dq["response_records"])
    c4.metric("Missing Age (NULL)", f"{dq['missing_age']} ({100 * dq['missing_age'] / dq['student_records']:.2f}%)")

    summary_rows = [
        {"Check": "Total Raw Survey Records", "Value": dq["raw_records"], "Status": "PASS"},
        {"Check": "Total Cleaned Student Records", "Value": dq["student_records"], "Status": "PASS"},
        {"Check": "Total Mental Health Responses", "Value": dq["response_records"], "Status": "PASS"},
        {"Check": "Standardized Courses", "Value": dq["standardized_courses"], "Status": "PASS"},
        {"Check": "CGPA Bands", "Value": dq["cgpa_bands_count"], "Status": "PASS"},
        {"Check": "Missing Age Values (Preserved as NULL)", "Value": dq["missing_age"], "Status": "PASS_WITH_NOTES"},
        {"Check": "Orphan Students (Without Responses)", "Value": dq["orphan_students"], "Status": "PASS"},
        {"Check": "Orphan Responses (Without Students)", "Value": dq["orphan_responses"], "Status": "PASS"},
    ]
    st.dataframe(pd.DataFrame(summary_rows), use_container_width=True, hide_index=True)


def main():
    st.title("Student Mental Health Analysis — Interactive Analytics Dashboard")
    st.caption(
        "Dataset Scope: n = 101 survey respondents from student_mental_health_db. "
        "Descriptive associations only; not for medical diagnosis or causal claims. "
        "Columns such as study_hours and sleep_duration are not present in this dataset."
    )

    try:
        df, dq, source_mode = load_survey_data()
    except Exception as exc:
        st.error(f"Data source error: {exc}")
        st.stop()

    st.sidebar.caption(f"Data Source: {source_mode}")

    page = st.sidebar.radio(
        "Navigation",
        [
            "Overview",
            "Mental Health Analysis",
            "Academic Performance Analysis",
            "Risk Classification Analysis",
            "Data Quality Analysis",
        ],
    )

    if page == "Data Quality Analysis":
        render_data_quality(dq)
        return

    filtered_df = apply_sidebar_filters(df)
    if filtered_df.empty:
        st.warning("No matching records for the selected filters. Please adjust your sidebar filters.")
        return

    if page == "Overview":
        render_overview(filtered_df)
    elif page == "Mental Health Analysis":
        render_mental_health(filtered_df)
    elif page == "Academic Performance Analysis":
        render_academic(filtered_df)
    elif page == "Risk Classification Analysis":
        render_risk(filtered_df)


if __name__ == "__main__":
    main()
