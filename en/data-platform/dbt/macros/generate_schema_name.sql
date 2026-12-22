{#
  For models that specify a custom schema (+schema), the model is created in that schema name as is,
  without prefixing the target schema name.
  Example: staging, not analytics_staging
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
