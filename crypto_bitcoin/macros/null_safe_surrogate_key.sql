{% macro null_safe_surrogate_key(natural_key, record_source='record_source') %}
    case
        when {{ natural_key }} is null then null
        else {{ dbt_utils.generate_surrogate_key([record_source, natural_key]) }}
    end
{% endmacro %}
