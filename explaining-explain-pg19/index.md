---
marp: true
theme: udzura-archive
lang: ja
paginate: true
size: 16:9
title: 'Explaining Explain 補遺 — PostgreSQL 19時代の実行計画を読む'
description: '架空のSaaSの10万件を、手計算とPostgreSQL 19.0の実測で読む。'
header: '**Uchio Kondo** / [Slides](https://udzura.jp/slides/) / [補遺本文](https://udzura.jp/slides/2026/explaining-explain-pg19/supplement.html)'
footer: 'PostgreSQL 19.0　/　技術解説ノート'
---

<!-- _class: hero -->

# Explaining Explain 補遺

PostgreSQL 19時代の実行計画を読む

10万件のイベントから、最新20件を取り出すまで

<!-- Robert Treat 著、日本PostgreSQLユーザ会訳の8.3対応版に対する補遺。https://lets.postgresql.jp/sites/default/files/2016-11/Explaining_Explain_ja.pdf -->

---

# 6件返った。索引の行には `rows=2`

3つのテナントから、最新のイベントを2件ずつ取得する。

```text
Nested Loop        actual rows=6.00  loops=1
  Values Scan      actual rows=3.00  loops=1
  Limit            actual rows=2.00  loops=3
    Index Only Scan      rows=2.00  loops=3
```

残りの4件はどこにある？

<!-- まず loops を隠して口頭で問う。計画は19.0のログ〔1b〕から読み取った抜粋。Values ScanとLimitは兄弟。 -->

---

# 内側の2行を、3回受け取った

**2.00行 × 3ループ = 6行**。`actual rows` は1回当たりの平均。

```text
Index Only Scan  actual time=0.007..0.007  rows=2.00  loops=3
                 Buffers: shared hit=5 read=5
```

- `actual time` も1回の平均。右端の時間 × 3 ≈ 0.021 ms。
- `BUFFERS` は全ループ累計。ここでのアクセスは **10回**。
- 親の数字には子の仕事が入る。木全体の値を足さない。

<!-- 元資料p.9「繰り返し全体の時間」を訂正。出力は丸められる。共有バッファへのreadはOSキャッシュでも満たせる。https://www.postgresql.org/docs/19/using-explain.html -->

---

# 2009年の掛け算を、19.0でも

元資料p.12は `pg_proc` の70ページと1,747行で計算した。
今回は架空のSaaSの `events` を直列で全件読む。

```text
ページを読む    1,640 ページ × 1.00 = 1,640
行を処理する  100,000 行     × 0.01 = 1,000
                                  合計 2,640

Seq Scan on events  (cost=0.00..2640.00 rows=100000 width=103)
```

この単位はプランナの相対コスト。時間は実行して測る。

<!-- ログ〔1a〕。19.0は2026-11-19正式公開。8.3対応版の結合・演算子の命名は今も通じる。 https://www.postgresql.org/docs/19/release-19.html -->

---

<!-- _class: hero -->

# 何件見つかるか

テナントとステータスの分布を数える

---

# 未処理は何件？

テナント1の未処理イベントを、プランナは **24,060件** と見積もった。

| 10万件の内訳 | open | closed | 計 |
|---|---:|---:|---:|
| テナント1 | **100** | 59,900 | 60,000 |
| その他の100テナント | 40,000 | 0 | 40,000 |
| 計 | 40,100 | 59,900 | 100,000 |

24,060という数字を、この表から作ってみよう。

<!-- ログ〔3a〕。テナント数の違いとopen率の違いを別々に指す。値はすべて生成データ。 -->

---

# 独立と仮定すると24,060件

**100,000 × 0.60 × 0.401 = 24,060**

```sql
CREATE STATISTICS events_tenant_status (mcv)
    ON tenant_id, status FROM events;
ANALYZE events;
```

2列の組み合わせを数えると、推定は **100件** に一致した。
一方、実際に索引から候補を拾って捨てた数は、前後とも **59,900件**。

<!-- ログ〔3a・3b〕。統計はプランナの知識を変える。葉で探索できるキーは変わらない。全件取得時の除外数と、最後のLIMIT 20の除外数を区別する。https://www.postgresql.org/docs/19/planner-stats.html -->

---

<!-- _class: hero -->

# どこを読むか

索引の葉とHeapページを分けて考える

---

# テナント2の最新2件を指で追う

括弧の中は `(テナント, 時刻)`。同じ6件を別のキー順で並べる。

```text
テナント → 時刻の降順
(1,06) (1,04) (1,02) | (2,05) (2,03) (2,01)

時刻の降順 → テナント
(1,06) (2,05) (1,04)   (2,03) (1,02) (2,01)
```

上段は2の区間で読み始められる。全テナント横断の最新2件なら？

<!-- 模式図。全テナントなら下段の先頭2項目。INCLUDE(status)は葉で参照できるが探索順を構成しない。https://www.postgresql.org/docs/19/indexes-multicolumn.html -->

---

# 索引の隣が、Heapでも隣とは限らない

`pg_stats.correlation` は、**列値の順とHeap上の物理順**の相関。

| 列 | 今回の実測 | データの作り方 |
|---|---:|---|
| `created_at` | 0.996 | 時刻順に挿入 |
| `tenant_id` | 0.361 | 大小101テナントが混在 |

±1に近いほど、値順にHeapをたどるときページも順に訪ねやすい。
この値だけでは「あるテナント内」の時刻の散らばりは分からない。

<!-- ログ〔4〕。単列統計。昇順・降順の両方に局所性がある。一部の更新後の測定。https://www.postgresql.org/docs/19/view-pg-stats.html -->

---

# Index Only ScanでもHeapを読んだ

テナント2の最新20件。問い合わせは変えず、備考欄を更新した。

| タイミング | 出力行 | Heap Fetches | shared hit |
|---|---:|---:|---:|
| 更新前 | 20 | 0 | 4 |
| 更新直後 | 20 | **35** | 50 |
| VACUUM後 | 20 | 0 | 4 |

索引の値が揃っていても、ページの **all-visible** が外れていれば、Heapで行バージョンの可視性を確かめる。

<!-- ログ〔2〕。可視性確認は候補ごとで20件を超えうる。19では条件を満たす表走査もVMをセットできる。https://www.postgresql.org/docs/19/indexes-index-only-scans.html / https://www.postgresql.org/docs/19/release-19.html -->

---

# 左端の列を指定しないSkip Scan

`(channel, ticket_no)` の索引。9万件、チャネルは3種類だけ。

```sql
SELECT channel FROM delivery WHERE ticket_no = 1234;
```

```text
Index Only Scan using delivery_channel_ticket
  Index Cond: (ticket_no = 1234)     actual rows=3.00  loops=1
  Index Searches: 5
```

18以降は先頭列の値を内部で補って探索し直せる。この5は探索回数。

<!-- ログ〔5〕の抜粋。チャネル数やヒット件数との一対一対応はない。専用ノード名は出ない。https://www.postgresql.org/docs/18/release-18.html / https://www.postgresql.org/docs/19/indexes-multicolumn.html -->

---

# 結合に渡ったのは10万行？

テナント別の備考の合計文字数を取る。19.0が選んだ計画の抜粋。

```text
Finalize GroupAggregate                       101組
  Merge Join                                  101行
    Sort ← Seq Scan on tenants                101行
    Sort ← Partial HashAggregate              101組
             Seq Scan on events           100,000行
```

この環境は並列実行をオフにしている。
19では一部の集約を**結合より手前**で実行できる。

<!-- ログ〔6〕。Partialは部分状態。tenants.idは主キー、イベント側だけで部分和を作れる。https://www.postgresql.org/docs/19/release-19.html -->

---

# 並列なら、参加者の読み分を数える

今度は `Gather` の下に `Parallel Seq Scan` がある。
実験用に並列コストを下げると、予定した2ワーカーが起動した。

| 担当 | 読んだ行数 |
|---|---:|
| Worker 0 | 26,254 |
| Worker 1 | 27,242 |
| リーダー（差し引き） | 46,504 |

`rows=33333.33 loops=3`。**3人の平均 × 3 ≈ 10万行**。

<!-- ログ〔7〕。Partial Aggregateが各1行をGatherに返す。ワーカー数とリーダー分担は実行ごとに変わる。https://www.postgresql.org/docs/19/parallel-plans.html -->

---

<!-- _class: hero -->

# 値がいつ分かるか

テナントIDをSQLに書くか、引数で渡すか

---

# 同じ3つのIDで、3表と8表

`HASH (tenant_id)` で8分割。ID 2・3・4は異なる子に入った。

| 問い合わせの形 | 実行した子 | 計画のどこで分かる？ |
|---|---:|---|
| `IN (2,3,4)` | 3 | 木の子が最初から3本 |
| `IN ($1,$2,$3)` | 3 | `Subplans Removed: 5` |
| `= ANY ($1)` に配列を渡す | **8** | 8本が `loops=1` |

下2行はGeneric Planを指定した19.0実測。結果はどれも1,200行分。

<!-- ログ〔8〕はcount(*)で、集約入力が1,200行。定数・複数の既知の引数位置・未知の配列1本を区別する。残った子は索引なしでも読める。https://www.postgresql.org/docs/19/ddl-partitioning.html -->

---

# 大テナントでは索引を経由する意味が薄い

`WHERE tenant_id = $1` で、索引にない `note` を読む。

| 値 | 実際 | Custom Plan | Generic Plan |
|---|---:|---|---|
| 2 | 400行 | Bitmap、推定400 | Bitmap、推定990 |
| 1 | 60,000行 | Seq Scan、推定60,000 | Bitmap、推定990 |

**大テナントのGenericは、索引の後で全1,640 Heapページを訪ねた。**
通常の `auto` では最初の5回のCustomとGenericの推定コストを比べる。

<!-- ログ〔9〕。実験はforce_custom_plan/force_generic_planをSET LOCALした。自動で6回目から必ずGenericになるわけではない。https://www.postgresql.org/docs/19/sql-prepare.html -->

---

# 行幅からソートの大きさを見積もる

`ORDER BY note, id` の入力は **10万行 × 推定84 B ≈ 8 MiB**。

| work_mem | 実際の方法 | 表示された量 |
|---|---|---|
| 64 kB | external merge | Disk 9,320 kB |
| 32 MB | quicksort | Memory 13,201 kB |

後者はデータに加えてソートの管理領域も使う。
`EXPLAIN (MEMORY)` の `used=18kB` は計画作成時の数字。

<!-- ログ〔10〕。work_memは各演算の目安。64kBではtemp written=4895ブロック。JITや物理ディスクの性能はこの比較では測定していない。https://www.postgresql.org/docs/19/sql-explain.html -->

---

# 本番の「遅い」を記録する

| 問い | 最初に見るもの |
|---|---|
| いまロックで止まっている？ | `pg_stat_activity` の待機イベント |
| 期間全体の負荷が大きい文は？ | `pg_stat_statements` の総実行時間・回数の差分 |
| 遅かったその回はどんな計画？ | 対象を絞った `auto_explain` のログ |

同じSQL形でも、400件と6万件のテナントが平均に混ざる。
採取した時間帯、引数の形、統計と索引の状態を揃えて比較する。

<!-- 運用手段の解説。実習ではpg_stat_activityだけを採取。https://www.postgresql.org/docs/19/pgstatstatements.html / https://www.postgresql.org/docs/19/auto-explain.html -->

---

# 残った4,000行が占めるページ数

2万件のうち、5件ごとに1件だけを残して削除した。

```sql
REPACK (CONCURRENTLY, ANALYZE) archive USING INDEX archive_pkey;
```

| 状態 | 行数 | Heapページ数 |
|---|---:|---:|
| 通常のVACUUM後 | 4,000 | 589 |
| 19組み込みのREPACK後 | 4,000 | **128** |

通常のVACUUMで再利用できた空間を、ファイルを書き直して詰めた。

<!-- ログ〔12〕。コピー中は通常の読み書きができるが、差し替えはACCESS EXCLUSIVE。外部pg_repackはトリガーで差分を記録、標準は論理デコード。古いスナップショットの制約と必要空き容量は補遺12章。同時更新負荷は未測定。https://www.postgresql.org/docs/19/sql-repack.html / https://reorg.github.io/pg_repack/ -->

---

# オンライン再編成の差分はどこに残る？

| | 外部拡張 `pg_repack` | 19組み込み `REPACK (CONCURRENTLY)` |
|---|---|---|
| コピー中の更新を捕捉 | トリガーで変更を記録 | 論理デコードで変更を取得 |
| 対象行の識別 | 主キーまたは条件を満たす一意索引 | 主キーまたは索引によるレプリカアイデンティティ |
| 切り替え | 短い排他区間あり | 最終交換に排他ロック |

組み込み版では、開始前の古いスナップショットから交換後の表が空に見える場合がある。コピー用の空き容量も見積もる。

<!-- 直前の589→128は組み込み版だけの実測。外部拡張の公式1.5.3文書は対応版を18までとする。https://reorg.github.io/pg_repack/ / https://www.postgresql.org/docs/19/sql-repack.html -->

---

<!-- _class: hero -->

# 最新20件の答え合わせ

行数は正しく見積もれた。どこを変えれば読み飛ばせる？

---

# 20件を取るために、11,381件を捨てた

```sql
SELECT created_at FROM events
WHERE tenant_id = 1 AND status = 'open'
ORDER BY created_at DESC LIMIT 20;
```

```text
Index Only Scan using events_tenant_time
  Index Cond: (tenant_id = 1)
  Filter: (status = 'open')       Rows Removed by Filter: 11381
  Heap Fetches: 0                 Buffers: shared hit=60
```

すでに時刻順で、Heap確認もゼロ。**どの仕事が残っている？**

<!-- ログ〔13a〕。最初がopen、その後テナント1の600件ごとに1件open。候補数は1 + 19 × 600 = 11,401。 -->

---

# openだけを時刻順に持つ

```sql
CREATE INDEX events_open_recent ON events (tenant_id, created_at DESC)
WHERE status = 'open';
```

| 同じ20件を取得 | 以前の索引 | 部分索引 |
|---|---:|---:|
| statusで捨てた候補 | 11,381 | 0 |
| 共有ブロックアクセス | 60 hit | 1 hit + 2 read |

統計が教えたのは「100件ある」。部分索引が変えたのは、
**そのうち最新の20件に出会うまでに訪ねる場所**。

<!-- ログ〔13b〕。配列の順序も含め同じ時刻20個を返すことを確認。部分索引の述語が計画時に成立すると分かる必要がある。https://www.postgresql.org/docs/19/indexes-partial.html -->

---

<!-- _class: references -->

# 計画を手元で追う

- [13章の補遺](https://udzura.jp/slides/2026/explaining-explain-pg19/supplement.html) — 元資料のページ対応、式、公式出典
- [再現SQL](lab.sql) ／ [PostgreSQL 19.0の実測ログ](postgresql-19.0-run.txt)
- [元資料『Explaining Explain』日本語版](https://lets.postgresql.jp/sites/default/files/2016-11/Explaining_Explain_ja.pdf)
- [PostgreSQL 19 公式マニュアル『Using EXPLAIN』](https://www.postgresql.org/docs/19/using-explain.html)
- [PostgreSQL 19 リリースノート](https://www.postgresql.org/docs/19/release-19.html)

<!-- 再読するなら、最初の2×3、24,060と100、最後の11,401候補の3ヶ所を、ログを伏せて計算してみてください。 -->
