-- PDQ-15: persist data quality test results on every dbt run.
-- create_dq_results_table: runs at the START of every run (on-run-start hook).
-- log_dq_results:          runs at the END of every run (on-run-end hook), one row per test.

{% macro create_dq_results_table() %}
    create table if not exists main.dq_results (
        run_id              varchar,
        run_ts              timestamp,
        test_name           varchar,
        model_tested        varchar,
        status              varchar,
        rows_failed         bigint,
        rows_checked        bigint,
        execution_seconds   double
    )
{% endmacro %}


{% macro log_dq_results(results) %}
    {% if execute %}
        {% for res in results if res.node.resource_type == 'test' %}

            {# find the model or seed this test checks, and count its rows #}
            {% set ns = namespace(found=false, model_name='unknown', rows_checked='null') %}
            {% for dep in res.node.depends_on.nodes %}
                {% if not ns.found and (dep.startswith('model.') or dep.startswith('seed.')) %}
                    {% set parent = graph.nodes[dep] %}
                    {% set count_sql %}select count(*) from {{ parent.schema }}.{{ parent.alias }}{% endset %}
                    {% set count_result = run_query(count_sql) %}
                    {% set ns.rows_checked = count_result.columns[0].values()[0] %}
                    {% set ns.model_name = parent.name %}
                    {% set ns.found = true %}
                {% endif %}
            {% endfor %}

            {% set insert_sql %}
                insert into main.dq_results values (
                    '{{ invocation_id }}',
                    '{{ run_started_at.strftime("%Y-%m-%d %H:%M:%S") }}',
                    '{{ res.node.name }}',
                    '{{ ns.model_name }}',
                    '{{ res.status }}',
                    {{ res.failures if res.failures is not none else 'null' }},
                    {{ ns.rows_checked }},
                    {{ res.execution_time | round(3) }}
                )
            {% endset %}
            {% do run_query(insert_sql) %}

        {% endfor %}
    {% endif %}
    select 1
{% endmacro %}