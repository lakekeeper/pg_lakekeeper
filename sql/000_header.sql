\echo Use "CREATE EXTENSION pg_lakekeeper" to load this file. \quit

-- Installation grants PUBLIC usage of this schema and SELECT on every relation
-- in it, so the schema must hold nothing but what this script creates. Every
-- object in a schema records a dependency on that schema.
DO $empty$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_catalog.pg_depend
               WHERE refclassid = 'pg_catalog.pg_namespace'::pg_catalog.regclass
                 AND refobjid = '@extschema@'::pg_catalog.regnamespace
                 AND classid <> 'pg_catalog.pg_extension'::pg_catalog.regclass) THEN
        RAISE EXCEPTION 'pg_lakekeeper: schema @extschema@ already holds other objects'
            USING HINT = 'Install into a schema of its own: move those objects out of it first.';
    END IF;
END
$empty$;
