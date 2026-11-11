select
    gsis_id as player_id,
    season,
    week,
    team,
    report_status,
    report_primary_injury,
    practice_status
from {{ source('raw', 'injuries') }}
where season_type = 'REG'
