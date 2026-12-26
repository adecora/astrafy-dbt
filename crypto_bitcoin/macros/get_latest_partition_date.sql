{% macro get_latest_partition_date(relation) %}
    {% if not execute %}
        {{ return(none) }}
    {% endif %}

    {% set partition_query %}
        select max(safe.parse_date('%Y%m%d', partition_id)) as latest_date
        from `{{ relation.database }}.{{ relation.schema }}.INFORMATION_SCHEMA.PARTITIONS`
        where table_name = '{{ relation.identifier }}'
            and total_rows > 0
            and regexp_contains(partition_id, r'^[0-9]{8}$')
    {% endset %}

    {% set latest_date = run_query(partition_query).columns[0].values()[0] %}
    {% if latest_date is none %}
        {{ exceptions.raise_compiler_error('No populated daily partitions found for ' ~ relation) }}
    {% endif %}
    {{ return(latest_date.isoformat()) }}
{% endmacro %}
