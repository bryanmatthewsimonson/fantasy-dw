-- Unrostered players in your league whose usage is rising
with o as (select * from {{ ref('mart_player_opportunity') }}),
rostered as (select distinct espn_id from {{ ref('stg_espn__rosters') }}),
inj as (
    select player_id, report_status
    from {{ ref('stg_nflverse__injuries') }}
    where season = {{ var('season') }}
    qualify row_number() over (partition by player_id order by week desc) = 1
)
select
    o.*,
    o.opps_l3 - o.opps_before            as opps_trend,
    o.snap_pct_l3 - o.snap_pct_before    as snap_trend,
    o.ppg_l3 - o.ppg_season              as ppg_trend,
    inj.report_status                    as latest_injury_status
from o
left join rostered r on r.espn_id = o.espn_id
left join inj on inj.player_id = o.player_id
where r.espn_id is null
  and o.position in ('RB', 'WR', 'TE')
  and o.snap_pct_l3 >= 0.30
