-- Run one numbered section at a time against the local demo database.
-- These queries are read-only. nv = 9007199254740991 selects current versions, not historical rows.
-- Numeric feature IDs are stored in fn (as ordinals); the id column can be NULL for those rows.

-- 1. Initialize (`init`): expect both columns to be true.
SELECT to_regnamespace('demo_catalog') IS NOT NULL AS catalog_exists,
       to_regclass('demo_catalog.demo_collection') IS NOT NULL AS collection_exists;

-- 2. Import (`import 2000`): expect 1,000 features in each of the two groups.
SELECT split_part(tag, ':=', 2)::integer AS group_number,
       count(*) AS feature_count
FROM demo_catalog.demo_collection AS f
CROSS JOIN LATERAL unnest(f.tags) AS tags(tag)
WHERE f.nv = 9007199254740991
  AND tag LIKE 'group:=%'
GROUP BY group_number
ORDER BY group_number;

-- 3. Parallel import (`import_parallel 2000`): see how rows landed across physical partitions.
-- The counts should add up to 2,000 if you chose this import on an empty collection.
SELECT f.tableoid::regclass AS partition_table,
       count(*) AS feature_count
FROM demo_catalog.demo_collection AS f
WHERE f.nv = 9007199254740991
GROUP BY partition_table
ORDER BY feature_count DESC, partition_table;

-- 4. List features (`all_features`): show the total and a sample of 10 decoded features.
-- Decode the whole row so Naksha can resolve JBON2 reference books and restore materialized fields.
SELECT
  count(*) OVER () AS total_features,
  "naksha~admin".ordinal_to_fn(f.fn) AS feature_number,
  "naksha~admin".naksha_feature(f) AS feature
FROM demo_catalog.demo_collection AS f
WHERE f.nv = 9007199254740991
ORDER BY f.fn
LIMIT 10;

-- 5. Find by group (`find_groups 0 1`): && matches either tag in the array.
SELECT coalesce(f.id, "naksha~admin".ordinal_to_fn(f.fn)::text) AS id,
       "naksha~admin".ordinal_to_fn(f.fn) AS feature_number,
       count(*) OVER () AS total_matches
FROM demo_catalog.demo_collection AS f
WHERE f.nv = 9007199254740991
  AND f.tags && ARRAY['group:=0', 'group:=1']
ORDER BY f.fn
LIMIT 10;

-- 6. Find by HERE tile (`find_ref_quad 13.4 52.5 10`): the level-10 tile key is 1460537.
-- Stored keys are level 15. The inclusive bounds below cover all descendants of that tile.
-- A zero-row result is normal for randomly generated locations.
SELECT coalesce(f.id, "naksha~admin".ordinal_to_fn(f.fn)::text) AS id,
       f.here_tile,
       "naksha~admin".naksha_ref_point(f.ref_point) AS reference_point
FROM demo_catalog.demo_collection AS f
WHERE f.nv = 9007199254740991
  AND f.here_tile BETWEEN 1495589888 AND 1495590911
ORDER BY f.here_tile, f.fn;

-- 7. Parallel read/cache (`performance_demo`): see the matching IDs, newest first.
-- The new feature has name Eliot. The CLI, not this SQL, reports the cache/read timings.
SELECT coalesce(f.id, "naksha~admin".ordinal_to_fn(f.fn)::text) AS id,
       "naksha~admin".naksha_feature(f) #>> '{properties,name}' AS name,
       f.version
FROM demo_catalog.demo_collection AS f
WHERE f.nv = 9007199254740991
  AND coalesce(f.id, "naksha~admin".ordinal_to_fn(f.fn)::text) LIKE '%0000'
ORDER BY f.version DESC, f.fn;

-- 8. Clear (`clear`): expect both columns to be true. No demo table is read here.
SELECT to_regnamespace('demo_catalog') IS NULL AS catalog_removed,
       to_regclass('demo_catalog.demo_collection') IS NULL AS collection_removed;
