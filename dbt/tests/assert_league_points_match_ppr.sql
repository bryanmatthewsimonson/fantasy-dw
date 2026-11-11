-- With default PPR vars, our scoring must match nflverse's fantasy_points_ppr.
-- Returns rows (= test failure) where they disagree by more than 0.01.
select player_week_key, league_points, fantasy_points_ppr
from {{ ref('fct_player_week') }}
where abs(league_points - fantasy_points_ppr) > 0.01
