select
    player_id,
    player_display_name,
    position,
    team,
    opponent_team,
    season,
    week,
    game_id,
    attempts, completions, passing_yards, passing_tds, passing_interceptions,
    passing_2pt_conversions, sack_fumbles_lost,
    carries, rushing_yards, rushing_tds, rushing_2pt_conversions, rushing_fumbles_lost,
    targets, receptions, receiving_yards, receiving_tds, receiving_air_yards,
    receiving_2pt_conversions, receiving_fumbles_lost,
    special_teams_tds,
    target_share,
    air_yards_share,
    wopr,
    fantasy_points_ppr
from {{ source('raw', 'player_week') }}
where season_type = 'REG'
  and position in ('QB', 'RB', 'WR', 'TE')
