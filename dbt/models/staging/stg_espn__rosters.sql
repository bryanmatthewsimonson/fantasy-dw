-- Latest ESPN roster snapshot, one row per rostered player
with latest as (
    select payload, scoring_period, loaded_at
    from {{ source('raw', 'espn_league_snapshot') }}
    where view_name = 'mRoster'
    qualify loaded_at = max(loaded_at) over ()
)
select
    t.value:id::int                                     as fantasy_team_id,
    e.value:playerId::int                               as espn_id,
    e.value:playerPoolEntry:player:fullName::string     as player_name,
    e.value:lineupSlotId::int                           as lineup_slot_id,
    e.value:playerPoolEntry:player:injuryStatus::string as espn_injury_status,
    latest.scoring_period,
    latest.loaded_at
from latest,
     lateral flatten(input => latest.payload:teams) t,
     lateral flatten(input => t.value:roster:entries) e
