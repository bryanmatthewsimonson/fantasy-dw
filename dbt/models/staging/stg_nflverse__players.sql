select
    gsis_id                  as player_id,
    display_name             as player_name,
    position,
    latest_team,
    try_to_number(espn_id)   as espn_id,
    pfr_id,
    status
from {{ source('raw', 'players') }}
where gsis_id is not null
