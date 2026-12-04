"""KhaboNow BI dashboard — Streamlit in Snowflake Workspaces (container runtime).

Set query warehouse KHABONOW_BI_WH in the workspace and deploy target. The only business
object queried is the secure city/day KPI view. No credentials required.
"""
from datetime import datetime, timezone

import pandas as pd
import streamlit as st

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
    conn = st.connection("snowflake")
    return prepare_data(conn.query(QUERY, ttl=0))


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
    stamp = st.session_state["khabonow_loaded_at"].strftime("%Y-%m-%d %H:%M:%S UTC")
    st.sidebar.caption(f"Last fetched: {stamp}")
    st.sidebar.caption("Refresh reads the current view; it does not run or refresh the ETL pipeline.")
    if df.empty:
        st.info("No KPI data available yet. Load the vendor files and let the curated pipeline refresh.")
        st.stop()

    cities = sorted(df["CITY"].dropna().unique().tolist())
    selected = st.sidebar.multiselect("Cities", cities, default=cities)
    first, last = df["ORDER_DATE"].min().date(), df["ORDER_DATE"].max().date()
    date_range = st.sidebar.date_input("Order date range", value=(first, last),
                                      min_value=first, max_value=last)
    if not isinstance(date_range, (tuple, list)) or len(date_range) != 2:
        st.info("Select both a start and an end date.")
        st.stop()
    if not selected:
        st.info("Select at least one city.")
        st.stop()
    start, end = map(pd.Timestamp, date_range)
    filtered = df.loc[df["CITY"].isin(selected) & df["ORDER_DATE"].between(start, end)].copy()
    if filtered.empty:
        st.info("No data for the selected cities and dates.")
        st.stop()
    filtered = add_rates(filtered)
    total = int(filtered["TOTAL_ORDERS"].sum())
    delivered = int(filtered["DELIVERED_ORDERS"].sum())
    cancelled = int(filtered["CANCELLED_ORDERS"].sum())
    pending = int(filtered["PENDING_ORDERS"].sum())
    revenue = filtered["DELIVERED_REVENUE"].sum()

    st.subheader("Performance overview")
    for col, (label, value) in zip(st.columns(4), [
        ("Total orders", f"{total:,}"), ("Delivered", f"{delivered:,}"),
        ("Cancelled", f"{cancelled:,}"), ("Delivered revenue", f"৳{revenue:,.2f}")
    ]):
        col.metric(label, value)
    for col, (label, value) in zip(st.columns(4), [
        ("Other / in progress", f"{pending:,}"), ("Delivery rate", fmt_rate(delivered, total)),
        ("Cancellation rate", fmt_rate(cancelled, total)),
        ("Revenue per delivered order", f"৳{revenue / delivered:,.2f}" if delivered else "N/A")
    ]):
        col.metric(label, value)

    daily = grouped(filtered, "ORDER_DATE")
    city = grouped(filtered, "CITY")
    st.divider()
    st.subheader("Order volume and revenue")
    left, right = st.columns(2)
    with left:
        st.markdown("**Daily order status**")
        st.bar_chart(daily[["DELIVERED_ORDERS", "CANCELLED_ORDERS", "PENDING_ORDERS"]].rename(columns=LABELS))
    with right:
        st.markdown("**Daily delivered revenue (BDT)**")
        st.bar_chart(daily[["DELIVERED_REVENUE"]].rename(columns=LABELS))
    left, right = st.columns(2)
    with left:
        st.markdown("**Orders by city**")
        st.bar_chart(city[["TOTAL_ORDERS"]].rename(columns=LABELS))
    with right:
        st.markdown("**Delivered revenue by city (BDT)**")
        st.bar_chart(city[["DELIVERED_REVENUE"]].rename(columns=LABELS))

    st.divider()
    st.subheader("Delivery quality by city and day")
    left, right = st.columns(2)
    with left:
        st.markdown("**Average delivery time (minutes)**")
        if filtered["AVG_DELIVERY_MINUTES"].notna().any():
            quality_chart(filtered, "AVG_DELIVERY_MINUTES")
        else:
            st.info("No delivery time measurements for this selection.")
    with right:
        st.markdown("**Average customer rating**")
        if filtered["AVG_RATING"].notna().any():
            quality_chart(filtered, "AVG_RATING")
        else:
            st.info("No customer ratings for this selection.")
    st.caption("Delivery time and rating are shown at the original city/day grain. "
               "The secure view does not expose non-null measurement counts, so an exact "
               "overall weighted average cannot be reconstructed. Missing averages are not zero.")

    st.divider()
    st.subheader("City performance summary")
    city_table = city.reset_index().rename(columns=LABELS)
    for label in ["Revenue (BDT)", "Delivery rate (%)", "Cancellation rate (%)"]:
        city_table[label] = city_table[label].round(2)
    st.dataframe(city_table, use_container_width=True, hide_index=True)

    st.subheader("Daily KPI details")
    details = filtered.sort_values(["ORDER_DATE", "CITY"]).copy()
    details["ORDER_DATE"] = details["ORDER_DATE"].dt.date
    details = details[["ORDER_DATE", "CITY"] + SUM_COLUMNS + ["PENDING_ORDERS"]
                      + AVG_COLUMNS + ["DELIVERY_RATE", "CANCELLATION_RATE"]].rename(columns=LABELS)
    details["Delivery rate (%)"] = details["Delivery rate (%)"].round(2)
    details["Cancellation rate (%)"] = details["Cancellation rate (%)"].round(2)
    st.dataframe(details, use_container_width=True, hide_index=True)
    st.caption(f"{len(details)} city/day rows • {len(selected)} selected cities • {start.date()} to {end.date()}")
    st.download_button("Download filtered KPIs (CSV)", data=details.to_csv(index=False).encode("utf-8-sig"),
                       file_name="khabonow_city_daily_kpis.csv", mime="text/csv")
    st.caption(f"Source: {VIEW} • Read-only dashboard")


if __name__ == "__main__":
    main()
