{# Fantasy points under your league's scoring, driven by vars in dbt_project.yml #}
{% macro league_points(t) -%}
    coalesce({{ t }}.passing_yards, 0)          * {{ var('pts_pass_yd') }}
  + coalesce({{ t }}.passing_tds, 0)            * {{ var('pts_pass_td') }}
  + coalesce({{ t }}.passing_interceptions, 0)  * {{ var('pts_int') }}
  + (coalesce({{ t }}.rushing_yards, 0) + coalesce({{ t }}.receiving_yards, 0)) * {{ var('pts_rush_rec_yd') }}
  + (coalesce({{ t }}.rushing_tds, 0) + coalesce({{ t }}.receiving_tds, 0)
     + coalesce({{ t }}.special_teams_tds, 0))  * {{ var('pts_rush_rec_td') }}
  + coalesce({{ t }}.receptions, 0)             * {{ var('pts_reception') }}
  + (coalesce({{ t }}.passing_2pt_conversions, 0) + coalesce({{ t }}.rushing_2pt_conversions, 0)
     + coalesce({{ t }}.receiving_2pt_conversions, 0)) * {{ var('pts_two_pt') }}
  + (coalesce({{ t }}.sack_fumbles_lost, 0) + coalesce({{ t }}.rushing_fumbles_lost, 0)
     + coalesce({{ t }}.receiving_fumbles_lost, 0)) * {{ var('pts_fumble_lost') }}
{%- endmacro %}
