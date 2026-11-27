-- PostgreSQL 19.0 / psql。新規の実習用データベースに対して一度だけ実行。
-- psql -X -v ON_ERROR_STOP=1 -d explain_lab -f lab.sql
\set ON_ERROR_STOP on
\pset pager off
\pset format unaligned
\pset tuples_only on
\echo [環境]
SELECT version();
SELECT name, setting, unit FROM pg_settings
WHERE name IN ('block_size','shared_buffers','work_mem','hash_mem_multiplier',
               'seq_page_cost','random_page_cost','cpu_tuple_cost','cpu_operator_cost',
               'effective_cache_size','io_method','wal_level','max_repack_replication_slots')
ORDER BY name;

-- 同名スキーマがあればここで停止し、既存データを保護する。
CREATE SCHEMA explain_lab;
SET search_path = explain_lab, pg_catalog;
SET max_parallel_workers_per_gather = 0;
SET jit = off;
SET default_statistics_target = 500;
CREATE TABLE events (
    id integer PRIMARY KEY,
    tenant_id integer NOT NULL,
    created_at timestamp NOT NULL,
    status text NOT NULL,
    note text NOT NULL
) WITH (autovacuum_enabled = false);
INSERT INTO events
SELECT g, CASE WHEN g % 10 < 6 THEN 1 ELSE 2 + (g / 10) % 100 END,
       timestamp '2026-01-01' + g * interval '1 second',
       CASE WHEN g % 10 >= 6 OR g % 1000 = 0 THEN 'open' ELSE 'closed' END,
       repeat('x', 80)
FROM generate_series(1, 100000) AS s(g)
ORDER BY g;
CREATE INDEX events_tenant_time ON events (tenant_id, created_at DESC) INCLUDE (status);
VACUUM (ANALYZE) events;

\echo [1a コスト]
SELECT relpages, reltuples FROM pg_class WHERE oid = 'events'::regclass;
EXPLAIN SELECT * FROM events;
EXPLAIN SELECT * FROM events WHERE length(note) > 0;
\echo [1b loops]
EXPLAIN (ANALYZE, BUFFERS, SETTINGS)
SELECT t.tenant_id, e.created_at
FROM (VALUES (2),(3),(4)) AS t(tenant_id)
CROSS JOIN LATERAL (
    SELECT created_at FROM events WHERE tenant_id = t.tenant_id
    ORDER BY created_at DESC LIMIT 2
) AS e;
\echo [2a 更新前]
EXPLAIN (ANALYZE, BUFFERS) SELECT created_at FROM events
WHERE tenant_id = 2 ORDER BY created_at DESC LIMIT 20;
UPDATE events SET note = 'edited' WHERE tenant_id = 2;
\echo [2b 更新直後]
EXPLAIN (ANALYZE, BUFFERS) SELECT created_at FROM events
WHERE tenant_id = 2 ORDER BY created_at DESC LIMIT 20;
VACUUM (ANALYZE) events;
\echo [2c VACUUM後]
EXPLAIN (ANALYZE, BUFFERS) SELECT created_at FROM events
WHERE tenant_id = 2 ORDER BY created_at DESC LIMIT 20;

\echo [3a 単列統計]
SELECT tenant_id = 1 AS largest_tenant, status, count(*)
FROM events GROUP BY 1, 2 ORDER BY 1, 2;
EXPLAIN (ANALYZE, BUFFERS) SELECT created_at FROM events
WHERE tenant_id = 1 AND status = 'open';
CREATE STATISTICS events_tenant_status (mcv) ON tenant_id, status FROM events;
ANALYZE events;
\echo [3b 複数列統計]
EXPLAIN (ANALYZE, BUFFERS) SELECT created_at FROM events
WHERE tenant_id = 1 AND status = 'open';

\echo [4 配置と順序]
SELECT attname, n_distinct, round(correlation::numeric,3)
FROM pg_stats WHERE schemaname = 'explain_lab' AND tablename = 'events'
  AND attname IN ('tenant_id','created_at') ORDER BY attname;
EXPLAIN (ANALYZE, BUFFERS) SELECT created_at FROM events
WHERE tenant_id = 2 ORDER BY created_at DESC LIMIT 20;

\echo [5 Skip Scan]
CREATE TABLE delivery AS
SELECT g % 3 AS channel, g / 3 AS ticket_no FROM generate_series(0, 89999) AS s(g);
CREATE INDEX delivery_channel_ticket ON delivery (channel, ticket_no);
VACUUM (ANALYZE) delivery;
EXPLAIN (ANALYZE, BUFFERS) SELECT channel FROM delivery WHERE ticket_no = 1234;

\echo [6 結合と集約]
CREATE TABLE tenants AS SELECT g AS id FROM generate_series(1, 101) AS s(g);
ALTER TABLE tenants ADD PRIMARY KEY (id);
ANALYZE tenants;
EXPLAIN (ANALYZE, BUFFERS) SELECT t.id, sum(length(e.note))
FROM tenants t JOIN events e ON e.tenant_id = t.id GROUP BY t.id;

\echo [7 並列集約・実験用にコストを変更]
BEGIN;
SET LOCAL max_parallel_workers_per_gather = 2;
SET LOCAL min_parallel_table_scan_size = 0;
SET LOCAL parallel_setup_cost = 0;
SET LOCAL parallel_tuple_cost = 0;
EXPLAIN (ANALYZE, BUFFERS, VERBOSE) SELECT sum(length(note)) FROM events;
COMMIT;

\echo [8 HASH分割]
CREATE TABLE event_parts (tenant_id integer, event_id integer) PARTITION BY HASH (tenant_id);
DO $body$
BEGIN
    FOR part IN 0..7 LOOP
        EXECUTE format('CREATE TABLE event_p%s PARTITION OF event_parts
                        FOR VALUES WITH (MODULUS 8, REMAINDER %s)', part, part);
    END LOOP;
END
$body$;
INSERT INTO event_parts SELECT tenant_id, id FROM events;
ANALYZE event_parts;
SELECT tenant_id, tableoid::regclass, count(*) FROM event_parts
WHERE tenant_id IN (2, 3, 4) GROUP BY 1, 2 ORDER BY 1;
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM event_parts WHERE tenant_id IN (2, 3, 4);
BEGIN;
SET LOCAL plan_cache_mode = force_generic_plan;
PREPARE part_lookup(int,int,int) AS SELECT count(*) FROM event_parts WHERE tenant_id IN ($1,$2,$3);
EXPLAIN (ANALYZE, BUFFERS) EXECUTE part_lookup(2,3,4);
PREPARE part_array(int[]) AS SELECT count(*) FROM event_parts WHERE tenant_id = ANY ($1);
EXPLAIN (ANALYZE, BUFFERS) EXECUTE part_array(ARRAY[2,3,4]);
DEALLOCATE part_lookup;
DEALLOCATE part_array;
COMMIT;

\echo [9 大小のテナント]
PREPARE total_chars(int) AS SELECT sum(length(note)) FROM events WHERE tenant_id = $1;
BEGIN;
SET LOCAL plan_cache_mode = force_custom_plan;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE total_chars(2);
EXPLAIN (ANALYZE, BUFFERS) EXECUTE total_chars(1);
SET LOCAL plan_cache_mode = force_generic_plan;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE total_chars(2);
EXPLAIN (ANALYZE, BUFFERS) EXECUTE total_chars(1);
SELECT name, generic_plans, custom_plans FROM pg_prepared_statements WHERE name = 'total_chars';
COMMIT;
DEALLOCATE total_chars;

\echo [10 ソートの作業領域]
BEGIN;
SET LOCAL work_mem = '64kB';
EXPLAIN (ANALYZE, BUFFERS, IO, MEMORY) SELECT id, note FROM events ORDER BY note, id;
SET LOCAL work_mem = '32MB';
EXPLAIN (ANALYZE, BUFFERS, IO, MEMORY) SELECT id, note FROM events ORDER BY note, id;
COMMIT;

\echo [11 観測の入口]
SELECT pg_backend_pid() = pid AS own_backend, state, wait_event_type, wait_event
FROM pg_stat_activity WHERE pid = pg_backend_pid();

\echo [12 再編成]
CREATE TABLE archive (id integer PRIMARY KEY, note text)
WITH (autovacuum_enabled = false);
INSERT INTO archive SELECT g, repeat('x',200) FROM generate_series(1,20000) AS s(g);
DELETE FROM archive WHERE id % 5 <> 0;
VACUUM (ANALYZE) archive;
SELECT count(*), pg_relation_size('archive') AS heap_bytes FROM archive;
-- CONCURRENTLY に必要なサーバ設定が無いときも、残りの実習は続ける。
SELECT current_setting('max_repack_replication_slots')::int > 0
   AND current_setting('wal_level') <> 'minimal' AS repack_ready \gset
\if :repack_ready
REPACK (CONCURRENTLY, ANALYZE) archive USING INDEX archive_pkey;
SELECT count(*), pg_relation_size('archive') AS heap_bytes FROM archive;
\else
\echo [12 CONCURRENTLY を省略・スロット上限またはwal_levelを確認]
\endif

\echo [13a 最新の未処理イベント]
EXPLAIN (ANALYZE, BUFFERS) SELECT created_at FROM events
WHERE tenant_id = 1 AND status = 'open' ORDER BY created_at DESC LIMIT 20;
CREATE TEMP TABLE original_result AS SELECT created_at FROM events
WHERE tenant_id = 1 AND status = 'open' ORDER BY created_at DESC LIMIT 20;
CREATE INDEX events_open_recent ON events (tenant_id, created_at DESC) WHERE status = 'open';
\echo [13b 部分インデックス作成後]
EXPLAIN (ANALYZE, BUFFERS) SELECT created_at FROM events
WHERE tenant_id = 1 AND status = 'open' ORDER BY created_at DESC LIMIT 20;
WITH new_result AS (
    SELECT created_at FROM events WHERE tenant_id = 1 AND status = 'open'
    ORDER BY created_at DESC LIMIT 20
)
SELECT (SELECT array_agg(created_at ORDER BY created_at DESC) FROM original_result)
     = (SELECT array_agg(created_at ORDER BY created_at DESC) FROM new_result) AS same_top20;
ALTER TABLE events RESET (autovacuum_enabled);
ALTER TABLE archive RESET (autovacuum_enabled);
