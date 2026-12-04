"""KhaboNow BI dashboard — Streamlit in Snowflake (warehouse runtime).

Deploy in KHABONOW_DB.CONSUME using KHABONOW_BI_WH. The only business
object queried is the secure city/day KPI view. No credentials required.
"""
from datetime import datetime, timezone

import pandas as pd
import streamlit as st
from snowflake.snowpark.context import get_active_session

WAREHOUSE = "KHABONOW_BI_WH"
VIEW = "KHABONOW_DB.CONSUME.V_CITY_DAILY_KPIS"
QUERY = """
SELECT CITY, ORDER_DATE, TOTAL_ORDERS, DELIVERED_ORDERS,
       CANCELLED_ORDERS, DELIVERED_REVENUE, AVG_DELIVERY_MINUTES, AVG_RATING
FROM KHABONOW_DB.CONSUME.V_CITY_DAILY_KPIS
ORDER BY ORDER_DATE, CITY
"""
SUM_COLUMNS = ["TOTAL_ORDERS", "DELIVERED_ORDERS", "CANCELLED_ORDERS", "DELIVERED_REVENUE"]
AVG_COLUMNS = ["AVG_DELIVERY_MINUTES", "AVG_RATING"]
LABELS = {
    "CITY": "City", "ORDER_DATE": "Order date", "TOTAL_ORDERS": "Total orders",
    "DELIVERED_ORDERS": "Delivered", "CANCELLED_ORDERS": "Cancelled",
    "PENDING_ORDERS": "Other / in progress", "DELIVERED_REVENUE": "Revenue (BDT)",
    "AVG_DELIVERY_MINUTES": "Avg delivery (min)", "AVG_RATING": "Avg rating",
    "DELIVERY_RATE": "Delivery rate (%)", "CANCELLATION_RATE": "Cancellation rate (%)",
}


def prepare_data(frame):
    """Normalize Snowpark output, retaining missing ratings and times."""
    frame = frame.copy()
    frame.columns = frame.columns.str.upper()
    frame["ORDER_DATE"] = pd.to_datetime(frame["ORDER_DATE"]).dt.normalize()
    for name in SUM_COLUMNS + AVG_COLUMNS:
        frame[name] = pd.to_numeric(frame[name], errors="raise")
    frame["PENDING_ORDERS"] = (frame["TOTAL_ORDERS"] - frame["DELIVERED_ORDERS"]
                               - frame["CANCELLED_ORDERS"])
    return frame


def add_rates(frame):
    frame = frame.copy()
    denominator = frame["TOTAL_ORDERS"].where(frame["TOTAL_ORDERS"] != 0)
    frame["DELIVERY_RATE"] = 100 * frame["DELIVERED_ORDERS"] / denominator
    frame["CANCELLATION_RATE"] = 100 * frame["CANCELLED_ORDERS"] / denominator
    return frame


def load_data():
    session = get_active_session()
    session.use_warehouse(WAREHOUSE)
    return prepare_data(session.sql(QUERY).to_pandas())


def grouped(frame, key):
    return add_rates(frame.groupby(key, sort=True)[SUM_COLUMNS + ["PENDING_ORDERS"]].sum())


def fmt_rate(numerator, denominator):
    return f"{100 * numerator / denominator:.1f}%" if denominator else "N/A"


def city_series(frame, metric):
    return frame.pivot(index="ORDER_DATE", columns="CITY", values=metric).sort_index()


def quality_chart(frame, metric):
    series = city_series(frame, metric)
    if len(series.index) == 1:
        # A single date has no trend; compare cities without stacking averages.
        st.bar_chart(series.iloc[0].rename(LABELS[metric]).to_frame())
    else:
        st.line_chart(series)


def main():
    st.set_page_config(page_title="KhaboNow | City Operations", page_icon="🍛", layout="wide")
    st.title("🍛 KhaboNow | City Operations")
    st.caption("Orders-to-Insights • Daily operations and delivered revenue • BDT")
    st.sidebar.header("Dashboard filters")
    st.sidebar.caption("Warehouse: KHABONOW_BI_WH")
    refresh = st.sidebar.button("Refresh from Snowflake", use_container_width=True)
    # Session-local snapshot avoids queries on every filter interaction.
    if refresh or "khabonow_data" not in st.session_state:
        try:
            with st.spinner("Reading secure KPI view…"):
                st.session_state["khabonow_data"] = load_data()
                st.session_state["khabonow_loaded_at"] = datetime.now(timezone.utc)
        except Exception:
            # Do not expose internal Snowflake details in an owner-rights app.
            st.error("Unable to read the KPI view. Ask the app owner to check the BI warehouse, "
                     "view availability and permissions, then retry Refresh.")
            st.stop()
    df = st.session_state["khabonow_data"]
