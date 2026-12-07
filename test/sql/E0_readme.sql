-- The queries the README shows. They run, and they return rows.

SELECT pgl_test.ok((SELECT count(*) FROM (
    SELECT w.warehouse_name, t.full_name, t.typ, t.location
    FROM pglakekeeper.tabular t
    JOIN pglakekeeper.warehouse w USING (warehouse_id)
    WHERE t.is_live
    ORDER BY 1, 2) q) > 0,
    'the live tabular listing returns rows');

SELECT pgl_test.ok((SELECT count(*) FROM (
    SELECT t.full_name, t.metadata_location
    FROM pglakekeeper.namespace n
    JOIN pglakekeeper.tabular t USING (warehouse_id, namespace_id)
    WHERE n.warehouse_id = (SELECT warehouse_id FROM pglakekeeper.warehouse
                            WHERE project_id = '00000000-0000-0000-0000-000000000000'
                              AND warehouse_name = 'wh_hard')
      AND n.namespace_name = ARRAY['sales', 'eu']
      AND t.name = 'orders') q) = 1,
    'the lookup-by-name example returns the one table');

SELECT pgl_test.ok((SELECT count(*) FROM (
    SELECT t.full_name, s.total_records, s.total_data_files, s.total_files_size
    FROM pglakekeeper.iceberg_table t
    JOIN pglakekeeper.table_snapshot s
      ON s.warehouse_id = t.warehouse_id
     AND s.table_id = t.table_id
     AND s.snapshot_id = t.current_snapshot_id) q) > 0,
    'the current snapshot query returns rows');

SELECT pgl_test.ok((SELECT count(*) FROM (
    SELECT t.full_name, f.field_id, f.name AS column_name, g.tag_name, g.value
    FROM pglakekeeper.tag g
    JOIN pglakekeeper.iceberg_table t
      ON t.warehouse_id = g.warehouse_id
     AND t.table_id = g.tabular_id
    JOIN pglakekeeper.field f
      ON f.warehouse_id = t.warehouse_id
     AND f.tabular_id = t.table_id
     AND f.schema_id = t.current_schema_id
     AND f.field_id = g.field_id
    WHERE g.target_type = 'column') q) = 1,
    'the column tag query returns one row per tagged column');

SELECT pgl_test.ok(
    pglakekeeper.load_table(
        (SELECT warehouse_id FROM pglakekeeper.warehouse
          WHERE project_id = '00000000-0000-0000-0000-000000000000' AND warehouse_name = 'wh_hard'),
        ARRAY['sales', 'eu'], 'orders') IS NOT NULL,
    'the load_table example returns a document');
