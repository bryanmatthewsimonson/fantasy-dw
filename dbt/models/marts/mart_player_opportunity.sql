-- Usage and production per player: season vs. last 3 weeks vs. before that
with pw as (
    select * from {{ ref('fct_player_week') }}
    where season = {{ var('season') }}
),
mx as (select max(week) as max_week from pw)
select
    pw.player_id,
    max_by(pw.player_display_name, pw.week)                         as player_name,
    max_by(pw.position, pw.week)                                    as position,
    max_by(pw.team, pw.week)                                        as team,
    max(pw.espn_id)                                                 as espn_id,
    count(*)                                                        as games,
    round(avg(pw.league_points), 1)                                 as ppg_season,
    round(avg(iff(pw.week >  mx.max_week - 3, pw.league_points, null)), 1)        as ppg_l3,
    round(avg(iff(pw.week >  mx.max_week - 3, pw.target_share, null)), 3)         as target_share_l3,
    round(avg(iff(pw.week <= mx.max_week - 3, pw.target_share, null)), 3)         as target_share_before,
    round(avg(iff(pw.week >  mx.max_week - 3, pw.offense_pct, null)), 2)          as snap_pct_l3,
    round(avg(iff(pw.week <= mx.max_week - 3, pw.offense_pct, null)), 2)          as snap_pct_before,
    round(avg(iff(pw.week >  mx.max_week - 3, pw.carries + pw.targets, null)), 1) as opps_l3,
    round(avg(iff(pw.week <= mx.max_week - 3, pw.carries + pw.targets, null)), 1) as opps_before
from pw
cross join mx
group by pw.player_id
