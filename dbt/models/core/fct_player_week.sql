with w as (select * from {{ ref('stg_nflverse__player_week') }}),
     p as (select * from {{ ref('stg_nflverse__players') }}),
     s as (select * from {{ ref('stg_nflverse__snap_counts') }})
select
    w.player_id || '-' || w.season || '-' || lpad(w.week::string, 2, '0') as player_week_key,
    w.*,
    p.espn_id,
    s.offense_pct,
    round({{ league_points('w') }}, 2) as league_points
from w
left join p on p.player_id = w.player_id
left join s on s.pfr_player_id = p.pfr_id
           and s.season = w.season
           and s.week = w.week
