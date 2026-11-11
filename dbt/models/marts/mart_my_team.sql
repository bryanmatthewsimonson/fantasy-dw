-- Your roster with usage trends and next week's opponent and Vegas implied total
with r as (
    select * from {{ ref('stg_espn__rosters') }}
    where fantasy_team_id = {{ var('my_team_id') }}
),
o as (select * from {{ ref('mart_player_opportunity') }}),
nw as (
    select max(week) + 1 as next_week
    from {{ ref('fct_player_week') }}
    where season = {{ var('season') }}
),
sched as (
    select s.* from {{ ref('stg_nflverse__schedules') }} s
    join nw on s.week = nw.next_week
    where s.season = {{ var('season') }}
),
g as (
    -- nflverse spread_line is positive when the home team is favored
    select home_team as team, away_team as opponent, 'home' as venue,
           total_line / 2 + spread_line / 2 as implied_total
    from sched
    union all
    select away_team, home_team, 'away',
           total_line / 2 - spread_line / 2
    from sched
)
select
    r.player_name,
    r.lineup_slot_id,
    r.espn_injury_status,
    o.position,
    o.team,
    coalesce(g.opponent, 'BYE')  as opponent,
    g.venue,
    round(g.implied_total, 1)    as implied_team_total,
    o.ppg_season,
    o.ppg_l3,
    o.snap_pct_l3,
    o.target_share_l3,
    o.opps_l3
from r
left join o on o.espn_id = r.espn_id
left join g on g.team = o.team
