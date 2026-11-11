select
    pfr_player_id,
    season,
    week,
    team,
    offense_snaps,
    offense_pct
from {{ source('raw', 'snap_counts') }}
where game_type = 'REG'
