-- Reading a view takes the caller's privileges on Lakekeeper's tables, not the
-- extension owner's.

CREATE ROLE pgl_reader;

SET ROLE pgl_reader;
DO $$
BEGIN
    PERFORM count(*) FROM pglakekeeper.warehouse;
    RAISE EXCEPTION 'ASSERTION FAILED: an ungranted role read the warehouse view';
EXCEPTION WHEN insufficient_privilege THEN
    NULL;
END $$;
RESET ROLE;

DO $$
DECLARE
    src text := (SELECT lakekeeper_schema FROM pglakekeeper.info);
BEGIN
    EXECUTE format('GRANT USAGE ON SCHEMA %I TO pgl_reader', src);
    EXECUTE format('GRANT SELECT ON %I.warehouse TO pgl_reader', src);
END $$;

SET ROLE pgl_reader;

SELECT pgl_test.ok(
    (SELECT count(*) FROM pglakekeeper.warehouse) = 3,
    'a role granted the upstream table reads the view');

DO $$
BEGIN
    PERFORM count(*) FROM pglakekeeper.namespace;
    RAISE EXCEPTION 'ASSERTION FAILED: the grant reached a table it did not name';
EXCEPTION WHEN insufficient_privilege THEN
    NULL;
END $$;

RESET ROLE;
DROP OWNED BY pgl_reader;
DROP ROLE pgl_reader;
