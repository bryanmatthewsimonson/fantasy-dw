select
    game_id, season, week, gameday,
    away_team, home_team, away_score, home_score,
    spread_line,   -- positive = home team favored
    total_line
from {{ source('raw', 'schedules') }}
where game_type = 'REG'
