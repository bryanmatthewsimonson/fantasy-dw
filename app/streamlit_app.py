import streamlit as st
from snowflake.snowpark.context import get_active_session
from snowflake.snowpark.functions import col

session = get_active_session()
st.title("Sweaty Palms HQ")

my_team, waivers, trends = st.tabs(["My Team", "Waivers", "Player trends"])

with my_team:
    df = session.table("FANTASY.MARTS.MART_MY_TEAM").to_pandas()
    st.caption("Next week's opponent, Vegas implied team total, and usage trends")
    st.dataframe(df.sort_values(["POSITION", "PPG_L3"], ascending=[True, False]),
                 hide_index=True)

with waivers:
    positions = st.multiselect("Position", ["RB", "WR", "TE"], default=["RB", "WR", "TE"])
    df = session.table("FANTASY.MARTS.MART_WAIVER_RADAR").to_pandas()
    df = df[df["POSITION"].isin(positions)].sort_values("OPPS_TREND", ascending=False)
    st.dataframe(
        df[["PLAYER_NAME", "POSITION", "TEAM", "OPPS_L3", "OPPS_TREND",
            "SNAP_PCT_L3", "TARGET_SHARE_L3", "PPG_L3", "LATEST_INJURY_STATUS"]].head(25),
        hide_index=True,
    )

with trends:
    names = session.sql(
        "select distinct player_display_name from fantasy.core.fct_player_week order by 1"
    ).to_pandas()["PLAYER_DISPLAY_NAME"]
    picks = st.multiselect("Players", names, max_selections=4)
    if picks:
        df = session.table("FANTASY.CORE.FCT_PLAYER_WEEK").filter(
            col("PLAYER_DISPLAY_NAME").isin(picks)
        ).select("PLAYER_DISPLAY_NAME", "WEEK", "LEAGUE_POINTS").to_pandas()
        chart = df.pivot(index="WEEK", columns="PLAYER_DISPLAY_NAME", values="LEAGUE_POINTS")
        st.line_chart(chart)
