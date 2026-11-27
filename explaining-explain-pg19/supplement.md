# Explaining Explain 補遺 — PostgreSQL 19時代の実行計画を読む

3つのテナントから最新のイベントを2件ずつ取得した。アプリケーションに返ったのは6件。ところが索引の行には `actual rows=2.00` とある。残りの4件はどこにあるのだろう。第1章では、この問いを3行の計画と掛け算で解く。最後は同じイベント表を使い、「正しく100件と見積もれたのに、最新20件を取るために1万件以上を捨てた理由」を説明する。

**対象はPostgreSQL 19.0。** 2026年11月27日確認。19は11月19日に正式リリースされた。Skip Scanと非同期I/Oの導入は18、`EXPLAIN (ANALYZE, IO)` と組み込みの `REPACK` は19である。[公式バージョン一覧](https://www.postgresql.org/support/versioning/)・[18リリースノート](https://www.postgresql.org/docs/18/release-18.html)・[19リリースノート](https://www.postgresql.org/docs/19/release-19.html)

### 元資料を開いたまま読むために

Robert Treat 著、日本PostgreSQLユーザ会訳のスライドは、表紙に「2009-03-17 更新 / バージョン8.3対応」とある。以下のページ番号はスライド右下の番号。URL中の `2016-11` は対象バージョンの手掛かりにはならない。[元資料全47ページ](https://lets.postgresql.jp/sites/default/files/2016-11/Explaining_Explain_ja.pdf)

| 元資料 | 何をしているか | 本補遺で読み継ぐ章 |
|---|---|---|
| pp.1–9 | `pg_proc` を読み、木・幅・行数・コスト・実時間を一つずつ取り出す | 1–3章 |
| pp.10–16 | 演算子一覧、Seq ScanとWHERE句の手計算、Sort・Index・Bitmap Scan | 1・4・5章 |
| pp.17–28 | Result、Unique、Limit、集約、Append、3種類の結合、TID、関数、集合演算 | 5–8章 |
| pp.29–32 | `enable_*` を変え、別の計画のコストと実時間を比較する | 6・9・10章 |
| pp.33–43 | 4つのデバッグ例。2例はANALYZE、続いて表の肥大化、JOIN・IN・EXISTS | 3・11–13章 |
| pp.44–47 | 下から行数を追う方法、相談時に渡す情報、謝辞と参考資料 | 11・13章 |

**訂正して読む箇所。** p.9の `time` は繰り返し全体として説明されているが、実行計画のノードに表示される時間は1回当たりの平均。p.2、p.5の `width` も、そのノードが出力する1行の推定平均幅（バイト）として読む。p.11の表サイズだけでは索引の有利不利は決まらず、何割の行が何ページに散るかが効く。p.30の巨大な始動コストの加算は旧実装の説明で、18以降は無効化されたノードを含む計画の扱いが変わり、現在の表示は `Disabled: true`。またp.22のSQL例の後半 `SELECT oid ORDER BY pg_proc` は誤植で、掲載計画の2本目の走査に対応するのは `SELECT oid FROM pg_proc`。p.31の比較でも、同じ問い合わせを再実行するには2本目の `ORDER BY pg_class` を `FROM pg_class` と読む。[19での計画の読み方](https://www.postgresql.org/docs/19/using-explain.html)・[18リリースノート](https://www.postgresql.org/docs/18/release-18.html)

### 調べたいところから読む

| 何を説明したいか | 対応する章 |
|---|---|
| 表示された数字の単位と分母 | [1 実行計画の掛け算](#ch1) ／ [2 Heapと可視性](#ch2) ／ [3 統計](#ch3) |
| 読む場所と順序の選び方 | [4 B-treeと局所性](#ch4) ／ [5 Skip ScanとBitmap](#ch5) |
| 結合・集約の順番と分担 | [6 JOIN・Sort・Aggregate](#ch6) ／ [7 並列実行](#ch7) |
| 引数によって計画が変わる理由 | [8 HASH分割とIN](#ch8) ／ [9 GenericとCustom](#ch9) |
| 本番で仮説を検証する方法 | [10 メモリ・I/O・JIT](#ch10) ／ [11 観測](#ch11) ／ [12 再編成](#ch12) ／ [13 デバッグ実例](#ch13) |

### 実習の準備

空の実習用データベースを作れるPostgreSQL 19環境で、次の2行を実行する。`lab.sql` は `psql` 用で、スキーマを作るところから第13章の結果照合まで順に進む。同名スキーマがあれば停止する。やり直すときは別の空DBを使う。各章の短いSQLを別の接続で試すときは `SET search_path = explain_lab, pg_catalog;` を実行する。前後比較にはスクリプトを使うと、索引や統計を作る順番も揃う。[再現SQL](lab.sql)・[実測ログ全文](postgresql-19.0-run.txt)

```sh
createdb explain_lab
psql -X -v ON_ERROR_STOP=1 -d explain_lab -f lab.sql
```

**実測の条件。** 公式配布の19.0をビルドしたmacOS arm64のローカルサーバー、8 KiBページ、`shared_buffers=128MB`、`work_mem=4MB`、`io_method=worker`。JITは無効、並列クエリは第7章だけ有効にした。データは架空のイベント管理SaaSの10万件。テナント1に6万件、残り100テナントに各400件。時刻は1秒ずつ進み、重複しない。統計の比較用に `default_statistics_target=500` を設定し、更新とVACUUMの順番を制御する表では実習中だけautovacuumを止めた。**実測**はこの環境の1回分、**手計算**は式からの値。計画を読みやすく抜粋した箇所では項目を省略している。ミリ秒の勝ち負けを評価するベンチマークではない。

<a id="ch1"></a>

## 第1章　`rows=2` から6行が返るまで

3テナントのIDを外側に置き、内側の問い合わせをテナントごとに呼ぶ。`LATERAL` の内側に `LIMIT 2` があるので、各テナントの索引を2件で読み止められる。

```sql
SELECT t.tenant_id, e.created_at
FROM (VALUES (2),(3),(4)) AS t(tenant_id)
CROSS JOIN LATERAL (
    SELECT created_at FROM events WHERE tenant_id = t.tenant_id
    ORDER BY created_at DESC LIMIT 2
) AS e;
```

**実測〔1b〕、主要部分。** 外側の3行は `Values Scan` が返した。

```text
Nested Loop          (actual time=0.015..0.025 rows=6.00 loops=1)
  → Limit            (actual time=0.007..0.007 rows=2.00 loops=3)
    → Index Only Scan (actual time=0.007..0.007 rows=2.00 loops=3)
      Index Searches: 3    Heap Fetches: 0    Buffers: shared hit=5 read=5
```

`actual time=a..b` の `a` はそのノードが最初の行を返すまで、`b` はその呼び出しで行を返し終えるまでの時間。単位はmsで、どちらも1ループ当たりの平均である。内側の出力は **2.00行 × 3回 = 6行**。時間も約 `0.007 × 3 = 0.021 ms` が内側の延べ時間となる。表示時の丸めがあり、親の時間には子を実行した時間も入る。全体の壁時計時間は `Execution Time`（今回は0.046 ms）で読む。子の推定 `rows=990` は走査を最後まで続けた場合の推定で、親のLimitが2件で止めた差を統計誤差と数えてはいけない。[19 Using EXPLAIN](https://www.postgresql.org/docs/19/using-explain.html)

| 表示 | どこを数えているか |
|---|---|
| `rows` / `Rows Removed by Filter` | 出力行数 / 条件で捨てた行数。繰り返すノードでは1回当たりの平均 |
| `Buffers: shared hit/read` | 必要なブロックが共有バッファにあった / 外から読み込んだ回数。同じページへの再訪も数え、全ループ累計。`read` の供給元にはOSキャッシュもある |
| `shared dirtied/written` | それまでクリーンだった共有ブロックを汚した回数 / バックエンドが汚れたブロックを書いた回数。同じ文が両方を担うとは限らない |
| `local` / `temp` | 一時テーブル・索引用のローカルバッファ / Sort・Hashなどの実行用一時ファイルのブロック |
| `Index Searches` / `Heap Fetches` | 全ループ合計の索引探索回数 / Index Only ScanでHeapを訪ねた回数。ページ数とは単位が違う |

上の `hit=5 read=5` は延べ10回。3倍する必要も、LimitやNested Loopの同じ数字を足す必要もない。8 KiB × 5 read = 40 KiBぶんの共有バッファへの読み込み、とまでは言える。初回と再実行で `read` が `hit` に変わることがあるため、両者を記録する。計画作成の `Planning: Buffers` は実行と別枠である。[19 EXPLAIN](https://www.postgresql.org/docs/19/sql-explain.html)

**原資料pp.12–13の式を自分の表に当てる。** 元の `70 × 1 + 1,747 × 0.01 = 87.47` は条件なしの直列Seq Scan。実習〔1a〕の `pg_class` は1,640ページ・100,000行だった。`1,640 × 1 + 100,000 × 0.01 = 2,640` は表示 `cost=0.00..2640.00` と一致する。`WHERE length(note) > 0` を足すと、今回の関数と比較に各 `0.0025`、入力10万行で `500` 増えて `3140.00`。`cost` はプランナの相対単位で、秒に換算する係数はここにはない。`LIMIT` があると始動コストと必要な割合も比較に効く。[19 コストパラメータ](https://www.postgresql.org/docs/19/runtime-config-query.html)・[19 行数推定の例](https://www.postgresql.org/docs/19/row-estimation-examples.html)

計画採取の出発点は `EXPLAIN (ANALYZE, BUFFERS, SETTINGS)`。18以降、ANALYZEではBUFFERSが既定で有効。`TIMING OFF` はノードごとの時刻取得を省きつつ、行数と文全体の実行時間を残す。`FORMAT JSON` は機械比較、`WAL` は更新のWAL量、`MEMORY` はプランナのメモリ、19の `IO` は対応する走査の先読み・I/O要求に使う。`SETTINGS` に出るのは主に計画に関係し既定値と異なる設定である。`ANALYZE` を付けると更新も実際に起きる。実習DBで `BEGIN` と `ROLLBACK` を使えば表の変更は戻せるが、シーケンスの進行などは残りうる。[19 EXPLAIN](https://www.postgresql.org/docs/19/sql-explain.html)・[18リリースノート](https://www.postgresql.org/docs/18/release-18.html)

<a id="ch2"></a>

## 第2章　索引で値が揃っているのに、なぜHeapを読むのか

Heapは行の各バージョンを格納する表本体である。1ページにはヘッダ、行を指す項目ポインタ、空き領域、タプルがある。B-treeの葉からHeap上の行バージョンを指すTIDは `(ブロック番号, ページ内の項目番号)`。`ctid` はUPDATEや再編成で変わりうる。一方、主キーはアプリケーションが行を識別する値である。[19 ページ構造](https://www.postgresql.org/docs/19/storage-page-layout.html)・[19 システム列](https://www.postgresql.org/docs/19/ddl-system-columns.html)

MVCCでは、同時に読んでいる人のスナップショットによって見えるバージョンが違う。索引の値だけではこの判定ができない。そこでVisibility Map（VM）の **all-visible** ビットをHeapのページごとに見る。立っていればそのページの候補の可視性確認を省ける。立っていなければHeapで調べる。もう1つの **all-frozen** は凍結の状態を表す。空きページを探すFree Space Map（FSM）は別用途である。[19 Visibility Map](https://www.postgresql.org/docs/19/storage-vm.html)・[19 Index-Only Scans](https://www.postgresql.org/docs/19/indexes-index-only-scans.html)

**実測〔2a–c〕。** `(tenant_id, created_at DESC) INCLUDE (status)` がある。テナント2の最新20件について、問い合わせで読まない `note` を400件更新してから同じ問い合わせを繰り返した。

| 時点 | 計画 | 返した行 | Heap Fetches | shared hit |
|---|---|---:|---:|---:|
| VACUUM後、更新前 | Index Only Scan + Limit | 20 | 0 | 4 |
| 更新直後 | 同上 | 20 | 35 | 50 |
| 再度VACUUM後 | 同上 | 20 | 0 | 4 |

更新でページの可視性の保証が外れる。候補には見えない旧バージョンもあり、Heap確認回数は出力20を超えうる。同じページに新バージョンを置けるなど条件を満たせばHOT更新で通常の索引項目追加を省けるが、可視性の確認は別問題だ。**19での追加**として、条件が揃えば問い合わせの表走査もall-visibleを設定できる。更新後に何回走査してから測ったかでも結果は変わりうる。古いトランザクションが残ればVACUUMでも回収できないバージョンがある。[19 HOT](https://www.postgresql.org/docs/19/storage-hot.html)・[19リリースノート](https://www.postgresql.org/docs/19/release-19.html)

<a id="ch3"></a>

## 第3章　推定24,060行はどこから来たか

`WHERE tenant_id = 1 AND status = 'open'` を調べる。まず `count(*)` でデータ自体を数える。テナント1は60,000件、全テナントのopenは40,100件、この二条件を同時に満たすのは100件だった。単列統計から各条件を独立と置くと、**100,000 × 0.60 × 0.401 = 24,060件**。〔3a〕の推定と1件まで一致し、実際の240.6倍になる。`ANALYZE` 済みの表でも起きる種類のずれである。

```sql
CREATE STATISTICS events_tenant_status (mcv) ON tenant_id, status FROM events;
ANALYZE events;
EXPLAIN (ANALYZE, BUFFERS) SELECT created_at FROM events
WHERE tenant_id = 1 AND status = 'open';
```

**実測〔3b〕。** 推定100、実測100。それでも索引で読むテナント1の候補は6万件のまま、`Rows Removed by Filter: 59900` も同じだった。統計で変わったのは選択率の見積もりである。読み飛ばしたい行を索引から除く実験は第13章で行う。

`pg_stats` では `null_frac` がNULLの比率、`n_distinct` が異なる値の数（負なら行数に対する比率の負値）。等価条件では `most_common_vals` と対応する `most_common_freqs` が頻出値の割合を教える。範囲条件では頻出値以外の `histogram_bounds` のどこに境界が入るかを見る。`correlation` は格納順の指標であり、第4章で使う。`pg_class.reltuples` と `relpages` は近似で、プランナは現在の表サイズに合わせて補正する。[19 pg_stats](https://www.postgresql.org/docs/19/view-pg-stats.html)・[19 行数推定の例](https://www.postgresql.org/docs/19/row-estimation-examples.html)

| Extended Statistics | 答えたい問い |
|---|---|
| `dependencies`（10以降） | 一方を決めると他方もほぼ決まるか。主に定数との等価条件や定数INで、条件の二重の絞り込みを緩める |
| `ndistinct`（10以降） | `GROUP BY tenant_id, status` が何グループになるか |
| `mcv`（12以降） | 特定の組み合わせが、各列の割合の積より多いか少ないか |

`CREATE STATISTICS` は収集対象の定義で、値は次の `ANALYZE` が採る。19でも結合条件そのものの選択率に拡張統計を直接使うことには制限がある。まず誤差が生まれた箇所を確認し、単一表のフィルタ・グループ数・表間の結合を区別しよう。[19 プランナ統計](https://www.postgresql.org/docs/19/planner-stats.html)・[19 CREATE STATISTICS](https://www.postgresql.org/docs/19/sql-createstatistics.html)・[12リリースノート](https://www.postgresql.org/docs/12/release-12.html)

<a id="ch4"></a>

## 第4章　B-treeで「順序が合う」とはどういうことか

最新20件を取るときは、**索引の順序、Heap上の配置、SQLが要求する出力順**を別々に紙に書く。複合B-treeはキーを左から比較し、同値なら次の列に進む。数値は数値順、文字列は照合順序と演算子クラスに従う。次は同じ6行の模式図で、括弧は「テナント, 時刻」である。

```text
(tenant_id, created_at DESC) の葉      (1,06) (1,04) (1,02) | (2,05) (2,03) (2,01)
(created_at DESC, tenant_id) の葉      (1,06) (2,05) (1,04)   (2,03) (1,02) (2,01)
```

テナント2の最新2件なら、上段は2の区間に入り2項目で終了。下段は最新時刻から2を探すため、他テナントの項目にも出会う。逆に全テナントを横断した最新2件なら、下段の先頭2項目で済む。どの列の異なる値が多いかだけで列順は決まらない。よく使う等価条件、次の範囲条件、要求順と `LIMIT` を一緒に見る。B-treeは逆向きにも走査できる。先頭を固定した場合は時刻の逆順も取りやすく、複数列にまたがる昇降順の混在は索引定義と照合する。`ORDER BY` を書かなければSQLの結果順は保証されない。[19 複合索引](https://www.postgresql.org/docs/19/indexes-multicolumn.html)・[19 索引とORDER BY](https://www.postgresql.org/docs/19/indexes-ordering.html)

`INCLUDE (status)` は葉に出力・評価用の値を持たせる。`status` を読めても、その値で枝を選ぶキーにはならない。不要に太くすると葉に収まる項目が減り、書き込み時の維持費も増える。ログ〔3b〕で `tenant_id` が `Index Cond`、`status` が `Filter` だった理由がここにある。[19 カバリング索引](https://www.postgresql.org/docs/19/indexes-index-only-scans.html)

**Heapの局所性を調べる。** 〔4〕では `pg_stats.correlation` が `created_at=0.996`、`tenant_id=0.361` だった。時刻順に投入したので、近い時刻のタプルは概ね近いHeapページにある。±1に近い単列は値の順に行を取りに行くとページを順にたどりやすく、0付近なら離れたページに散りやすい。これは表全体の単列の統計で、特定テナント内の時刻順や複合キー全体の相関をそのまま測ってはいない。また〔4〕は `Heap Fetches: 0` なので、この走査でHeap局所性の効果を測ったとも言えない。Heapが必要な `note` を取る〔9〕では `Heap Blocks: exact` が手掛かりになる。[19 pg_stats](https://www.postgresql.org/docs/19/view-pg-stats.html)・[19 索引走査のコスト計算](https://www.postgresql.org/docs/19/index-cost-estimation.html)

書き込み側では、増加するキーへの挿入は索引の端に寄りやすく、ランダムなキーは複数の葉へ散る。葉が満杯ならページ分割も起きる。Heapには独立した空き領域があり、索引を作っただけでHeapが索引順に並び替わることはない。物理的に並べ直すのは第12章の操作である。[19 B-treeの実装](https://www.postgresql.org/docs/19/btree.html)・[19 REPACK](https://www.postgresql.org/docs/19/sql-repack.html)

<a id="ch5"></a>

## 第5章　先頭列がない検索と、ページをまとめて読む検索

`delivery(channel, ticket_no)` に9万行を作る。配送チャネルは0、1、2の3種類で、各チャネルに受付番号0から29,999までが1件ずつある。索引は `(channel, ticket_no)` の1本。`ticket_no=1234` だけを渡したら、左端の `channel` はどうやって埋めるのだろう。

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT channel FROM delivery WHERE ticket_no = 1234;
```

**実測〔5〕。** `Index Only Scan using delivery_channel_ticket`、`Index Cond: (ticket_no = 1234)`、3行、`loops=1`、`Index Searches: 5`。18で加わった **Skip Scan** は、先頭列の値を内部で補った探索を繰り返し、後続列の条件で葉の大部分を飛び越える。この例で探したいのは概念的に `(0,1234)`、`(1,1234)`、`(2,1234)` の近傍。表示された5回は出力3行ともチャネル数3とも一致しない。実装の再探索回数を種類数と同一視しないこと。専用の `Skip Scan` ノードが出るわけでもない。`IN` や繰り返し走査でも `Index Searches` は増えるので、索引の列順・条件・loopsを合わせて解釈する。先頭列の種類数が多く大半の葉を訪ねるなら、全表走査や後続列を先頭にした別索引が有力になる。[18リリースノート](https://www.postgresql.org/docs/18/release-18.html)・[19 複合索引](https://www.postgresql.org/docs/19/indexes-multicolumn.html)・[19 Using EXPLAIN](https://www.postgresql.org/docs/19/using-explain.html)

| 走査の候補 | 何を省くか・何を支払うか |
|---|---|
| Seq Scan | Heapページを順に訪ね、行ごとに条件判定。多くのページが必要なときに有力 |
| Index Scan / Index Only Scan | キー範囲外を飛ばし、必要なら各候補のHeapを訪ねる。整列順を利用できるB-treeは早期終了とも相性がよい |
| Bitmap Index Scan → Bitmap Heap Scan | 候補TIDをまとめてページ順にHeapを訪ねる。BitmapAnd/Orで複数条件を合成できるが、索引順は失われる |
| BRINによるBitmap Scan | 物理的に隣接したページ範囲の要約（例は時刻の最小・最大）で除外。残った範囲から実際の一致行を再評価する |

原資料p.16のBitmapOrは今も読める。現代の表示では `Heap Blocks: exact/lossy` と `Rows Removed by Index Recheck` を探す。メモリ不足などでページ単位の候補に粗くなると余分な行の再確認が増える。`Recheck Cond` が出ただけでは、実際に多数の行を捨てた証拠にならない。〔9〕の小テナントは400ページすべて `exact` だった。[19 複数索引の組み合わせ](https://www.postgresql.org/docs/19/indexes-bitmap-scans.html)・[19 BRIN](https://www.postgresql.org/docs/19/brin.html)

<a id="ch6"></a>

## 第6章　結合に何行渡すか。10万件を先に101組に畳む

〔6〕はテナント一覧101行とイベント10万行を結合し、テナント別に `sum(length(note))` を取る。SQLの記述順ではJOINの後にGROUP BYがある。実行順を下から読むとどうだろう。**実測した木の抜粋**を行数つきで示す。

```text
Finalize GroupAggregate                         101組
  Merge Join                                    101行
    Sort ← Seq Scan on tenants                  101行
    Sort ← Partial HashAggregate                101組
              Seq Scan on events            100,000行
```

19では条件の合う集約の一部を結合前に実行できる。この例はイベント側だけでテナントごとの部分和を作れ、一覧の `id` は主キー。10万行を走査した後は101組を並べ替えて結合した。`Partial` とあってもここでは `max_parallel_workers_per_gather=0`、ワーカーは使っていない。集約を分割できることと並列実行することは別々に確認する。[19リリースノート](https://www.postgresql.org/docs/19/release-19.html)・[19 Using EXPLAIN](https://www.postgresql.org/docs/19/using-explain.html)

| 演算子 | 選択を説明する問い | 計画での確認 |
|---|---|---|
| Nested Loop | 外側は少数か。内側はキー検索と早期終了ができるか | 外側の行数、内側の `loops`・仕事量。第1章が例 |
| Hash Join | 等価キーで照合でき、片側から小さなハッシュ表を作れるか | `Hash` 側の実行行数・`Buckets`・`Batches`・メモリ。複数バッチなら一時I/Oも見る |
| Merge Join | 両入力が同じ結合キー順か。その順を得るコストはどれだけか | `Merge Cond`、両側のSortか索引順。〔6〕は101行ずつソート |
| Memoize（14以降） | Nested Loopの内側に同じパラメータが何度も来るか | `Cache Key`、Hits/Misses、Evictions。19ではキャッシュ・照会の推定も表示可能 |

`HashAggregate` はグループごとの状態をハッシュ表に置き、`GroupAggregate` はグループ順に受け取って境目で結果を返せる。`Incremental Sort`（13以降）は入力で整列済みの先頭キーを `Presorted Key` に示し、残りだけをグループ内でソートする。上位N件だけ保持する `top-N heapsort` でも、順序のない入力は最後まで調べる必要がある。既に順序の合う索引を20件で読み止める第4章との違いは、子の出力行数に出る。[13リリースノート](https://www.postgresql.org/docs/13/release-13.html)・[14リリースノート](https://www.postgresql.org/docs/14/release-14.html)・[19 Using EXPLAIN](https://www.postgresql.org/docs/19/using-explain.html)

<a id="ch7"></a>

## 第7章　2ワーカーで `loops=3` になる理由

〔7〕だけは小さな実習表でも並列計画を観察できるよう、トランザクション内で並列開始・転送のコストを0にし、表サイズの下限も0にした。`sum(length(note))` を求めた結果、`Workers Planned: 2`、`Workers Launched: 2`。リーダーも参加し、走査に3プロセスが加わった。

```text
Finalize Aggregate                      1行
  Gather                                3行
    Partial Aggregate                   1.00行 × 3回
      Parallel Seq Scan            33,333.33行 × 3回 ≈ 100,000行
```

各参加者は自分の担当ページで部分和を1行だけ返す。`Gather` がその3行を回収し、リーダーが合算する。ワーカー別の実測は26,254行と27,242行。残り `100,000 − 26,254 − 27,242 = 46,504` 行をリーダーが読んだ。3人に均等に振り分けたという意味ではない。並列区間の時間には重なりがあり、足し算で応答時間は出ない。`Gather Merge` が必要なのは、各参加者の整列済みの出力を、集めた後も指定順に保ちたいときだ。小さい表や大量の結果転送では起動・受け渡しの負担が勝ち、実運用では予定数のワーカーを確保できない場合もある。[19 並列計画](https://www.postgresql.org/docs/19/parallel-plans.html)・[19 並列クエリの仕組み](https://www.postgresql.org/docs/19/how-parallel-query-works.html)

<a id="ch8"></a>

## 第8章　HASH分割した表で `IN (2,3,4)` は何表を開くか

`PARTITION BY HASH (tenant_id)` に `MODULUS 8`、`REMAINDER 0` から `7` の子表を用意した。使うのはPostgreSQLのハッシュ結果で、テナント番号をそのまま8で割る計算とは異なる。まず実際の行の所属を `tableoid` で調べる。

```sql
SELECT tenant_id, tableoid::regclass, count(*) FROM event_parts
WHERE tenant_id IN (2,3,4) GROUP BY 1,2 ORDER BY 1;
```

**実測〔8〕。** 2は `event_p2`、3は `event_p1`、4は `event_p3` に各400行。この値では3表だが、別のIDが同じ子に入れば3個の定数でも2表以下になる。全6万件を持つテナント1は1つの子に集まる。HASH分割で均しやすいのはキーの分布で、巨大テナントを複数の子に分散する設計ではない。

| 同じ3個の値を渡す方法 | 19.0で実行した子 | 観測した根拠 |
|---|---:|---|
| 定数 `IN (2,3,4)` | 3 / 8 | `Append` の下に最初からp1、p2、p3だけが載った |
| Generic Planの `IN ($1,$2,$3)` | 3 / 8 | 初期化時に `Subplans Removed: 5`。残った3走査が各400行 |
| Generic Planの `= ANY ($1)` に `int[]` を1個渡す | 8 / 8 | 8本すべて `loops=1`。5本は0行でも走査した |

固定長の3引数なら、計画時に各要素に対応する枝刈り手順を用意し、実行開始時に値を当てられる。長さも要素も未知の配列1個を受けるこのGeneric Planでは同じ枝刈りは起きず、表全体の10万行から1,200行を選んだ。子の `Filter` が共に `ANY` 表記になる場合でも、その引数が定数配列か `ARRAY[$1,$2,$3]` か `$1` だけかを確認する。ドライバが生成するSQLの形も再現条件に含めたい。

枝刈り（pruning）が使うのはパーティション境界であり、各子に索引があるかどうかとは独立だ。実習では残った `event_p1` の6,800行をSeq Scanし、6,400行をFilterで除外した。計画時に除外されれば木に出ず、初期化時なら `Subplans Removed` が手掛かり。Nested Loopなどで実行中に値が変わる場合は、子ごとの `loops` や `(never executed)` を見る。ただし後者はLimitなどの早期終了でも出るので、親の働きも確かめる。宣言的分割は10、HASH分割と実行時pruningは11から。[19 パーティションと枝刈り](https://www.postgresql.org/docs/19/ddl-partitioning.html)・[11リリースノート](https://www.postgresql.org/docs/11/release-11.html)

<a id="ch9"></a>

## 第9章　同じSQLで、大きなテナントだけ読み方が変わる

`PREPARE total_chars(int) AS SELECT sum(length(note)) FROM events WHERE tenant_id = $1;` を同一接続で実行する。`note` は索引に含めていない。Custom Planは渡された値を使って計画し、Generic Planは値によらず計画を再利用する。〔9〕では `SET LOCAL plan_cache_mode` で両方を試した。

| パラメータ | 実際の行 | Customの走査（推定行） | Genericの走査（推定行） |
|---|---:|---|---|
| 2 | 400 | Bitmap Heap Scan（400） | Bitmap Heap Scan（990） |
| 1 | 60,000 | Seq Scan（60,000） | Bitmap Heap Scan（990） |

Genericの990はここでは `100,000 ÷ 101 ≈ 990`。テナント1は全体の6割なので、値を知るCustomはHeapを一巡する。Genericでも走査は正しい6万行を上の集約に渡すが、索引を調べたうえでHeapの1,640ページ全部を訪れた。`EXPLAIN EXECUTE` の条件式に `$1` が残るか、`= 1` のように値が入るかでも区別できる。

`plan_cache_mode=auto` のパラメータ付きPrepared Statementは、通常最初の5回をCustomで計画し、その推定コストの平均とGenericの推定コストを比較する。再計画の負担に見合うかで以降の選択が決まる。「6回目から必ずGeneric」「遅かった実測時間を学習する」はいずれも誤読である。同じ接続の `pg_prepared_statements.generic_plans/custom_plans` で利用回数を確認できる。〔9〕の各2回は強制比較の結果。`EXPLAIN (GENERIC_PLAN)` は実行せずプレースホルダ付きSQLを調べられ、`ANALYZE` と併用できない。実値でのループや枝刈りを見る場合は `EXPLAIN (ANALYZE) EXECUTE ...` を使う。[19 PREPARE](https://www.postgresql.org/docs/19/sql-prepare.html)・[19 EXPLAIN](https://www.postgresql.org/docs/19/sql-explain.html)

<a id="ch10"></a>

## 第10章　ソートが一時ファイルに出たことを確かめる

`SELECT id, note FROM events ORDER BY note, id` は10万行、推定 `width=84`。**手計算**すると出力の中身だけで `100,000 × 84 ≈ 8.0 MiB` になる。ソートにはソートキーやタプル管理用の領域も要る。〔10〕では同じトランザクション内で `work_mem` だけを変えた。

| work_mem | 実測したSort Method | 実行時の表示 |
|---|---|---|
| 64 kB | external merge | `Disk: 9320kB`、`temp read=4643 written=4895` |
| 32 MB | quicksort | `Memory: 13201kB`、一時ブロックの表示なし |

8 KiB × 4,895 ≈ 38.2 MiB。`Disk` の約9.1 MiBより大きいのは、一時領域の大きさと複数回の読み書きで生じる転送量を別々に数えているからだ。どちらの計画も `Planning: Memory: used=18kB allocated=24kB` を出した。これはプラン作成時の数字。実行中のSortの13,201 kBとは測定対象が違う。

`work_mem` は同時に動く演算ごとの目安であり、接続単位の総上限とは違う。Hashの予算には `hash_mem_multiplier`（実習では2）も効く。並列化すればプロセスごとの作業領域もあり、複数の文やノードが重なる。実習の `SET LOCAL` で一時I/Oが消えた事実から、全接続の既定値を同じだけ引き上げられるとは判断できない。[19 リソース設定](https://www.postgresql.org/docs/19/runtime-config-resource.html)

18の非同期I/OはSeq Scan、Bitmap Heap Scan、VACUUMなどが対象。19の `EXPLAIN (ANALYZE, IO)` は対応する走査で先読み距離・容量、要求数・サイズ・待ちなどを表示する。今回の走査は `shared hit=1640`、`Prefetch: avg=1.00 max=1 capacity=94`。先読み表示から物理ディスクの帯域は算出できない。`track_io_timing` を有効にした `BUFFERS` の読み書き時間や、OS側の観測と突き合わせる。一時ファイル書き出しを説明したいなら、ここではSortの `temp written` が直接の手掛かりだ。[19 EXPLAIN](https://www.postgresql.org/docs/19/sql-explain.html)・[18リリースノート](https://www.postgresql.org/docs/18/release-18.html)

**JITは仕様からの解説で、本実習では未計測。** JIT対応ビルドでは、計画時の推定総コストと `jit_above_cost` などの閾値から式評価等をコンパイルするか決める。時間のかかるCPU主体の集計では節約できる反面、短い検索は生成・最適化の費用を回収しにくい。対応環境では同一データ・同じ計画で `SET LOCAL jit = on/off` を切り替え、`EXPLAIN ANALYZE` のJIT生成時間と `Execution Time` を比較する。[19 JITの選択基準](https://www.postgresql.org/docs/19/jit-decision.html)

<a id="ch11"></a>

## 第11章　本番の遅い1回と、何千回もの安い検索を見分ける

「昨日から遅い」と聞いたら、対象の時間帯とSQLの形に加え、大テナントか小テナントか、待たされたのが全呼び出しか一部かを確かめたい。平均の速い検索でも、呼び出し回数が多ければ総負荷の上位になりうる。

| 知りたいこと | 観測手段 | そこから分かる範囲 |
|---|---|---|
| いま何を待っているか | `pg_stat_activity` の `state`、`wait_event_type`、`wait_event`、必要なら `pg_blocking_pids(pid)` | その瞬間の待機。`active` とロック待ちは両立する。過去の1回を復元する記録ではない |
| どのSQLに時間が集まったか | `pg_stat_statements` の `calls`、`total_exec_time`、`shared_blks_read`、`temp_blks_written` の期間差分 | 正規化した文の集計。同じ形の文に異なるテナント・計画が混在しうる |
| 遅かったときの木はどうだったか | `auto_explain` のしきい値・サンプリング、必要時だけ `log_analyze` と `log_buffers` | 実行された文の計画。ノード計時を有効にするとログ対象外の実行にも計測負担が出うる |
| I/Oの増加がサーバー全体にも見えるか | `pg_stat_io`（16以降）の差分をbackend type・object・context別に集計 | バックエンド種別などの累積。特定テナントの単一実行には直接対応しない |

例えば拡張導入済みのDBで次のSQLを採る。**これは運用時の採取例で、実測ログ〔11〕は拡張を必要としない `pg_stat_activity` のみ。**

```sql
SELECT queryid, calls, round(total_exec_time::numeric, 1) AS total_ms,
       round(mean_exec_time::numeric, 2) AS mean_ms,
       shared_blks_read, temp_blks_written
FROM pg_stat_statements
WHERE dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
ORDER BY total_exec_time DESC LIMIT 10;
```

`pg_stat_statements` は共有ライブラリの事前ロード・再起動、クエリID計算、対象DBでの `CREATE EXTENSION` が前提。期間を比べるなら同じ統計エントリ（DB、ユーザー、queryid、toplevel）の前後差を採り、リセットやエントリの入れ替わりを確認する。期間内平均は `Δtotal_exec_time / Δcalls`。上の `mean_ms` は累積期間の平均であり、p95や最も遅い1回の値ではない。`auto_explain` のログは期間・対象を絞り、`log_timing=off` も選択肢。パラメータ値や計画に現れるリテラルにも注意して共有する。[19 pg_stat_statements](https://www.postgresql.org/docs/19/pgstatstatements.html)・[19 auto_explain](https://www.postgresql.org/docs/19/auto-explain.html)・[19 累積統計](https://www.postgresql.org/docs/19/monitoring-stats.html)

元資料p.45の相談の仕方に今なら、サーバー版、同じSQLと引数の形、計画全文、採取時刻、関連するテーブル・索引定義、最近の更新量とANALYZE時刻、計画に関係する設定、キャッシュ条件を添える。ロック待ちなら計画を変えても原因は残る。実データを共有せず、偏りや行幅を保った生成データでどこまで再現できるかを見る。

<a id="ch12"></a>

## 第12章　VACUUM、表を書き直す操作、オンライン再編成

原資料pp.39–40は、小さなはずの表のSeq Scanに時間が掛かり、`VACUUM FULL` の前後でHeapのページ数を比べる例だった。今も最初の問いは「見えている行数に対して、いくつのページを読むのか」。`pg_relation_size` は既定で主フォークのサイズ、`pg_total_relation_size` は索引やTOASTなども含む。`n_dead_tup` は推定で、1行の幅・空き領域の分布・索引肥大を一つの値にまとめる指標ではない。[19 DBオブジェクトのサイズ](https://www.postgresql.org/docs/19/functions-admin.html)・[19 VACUUMの運用](https://www.postgresql.org/docs/19/routine-vacuuming.html)

| 操作 | 主な目的と動き | 運用上の違い |
|---|---|---|
| `ANALYZE` | プランナの統計を更新 | 再利用領域の回収はVACUUMの仕事 |
| 通常の `VACUUM` | 不要バージョンの領域を再利用可能にし、可視性管理・凍結を進める | 通常はファイル内の空きになる。末尾の空きページを切り詰められる場合もある |
| `VACUUM FULL` / `CLUSTER` | 表を書き直して縮める / 指定索引に沿って並べ直す | 通常処理中は `ACCESS EXCLUSIVE`。物理順は後の更新に伴い崩れる |
| `REINDEX CONCURRENTLY` | 通常の読み書きを許しながら索引を再構築 | Heapのサイズや行順を改善する操作ではない |
| 外部拡張 `pg_repack` | 別表へコピーし、トリガーで記録した差分を反映、交換 | 専用クライアントと拡張。開始・交換に短い排他ロック。フル再編成には主キーまたは全行対象でキー列がNOT NULLの一意索引が必要 |
| 19組み込み `REPACK (CONCURRENTLY)` | 新しいHeap・索引を作り、論理デコードで更新差分を反映、交換 | 長いコピー中も通常の読み書きができる。最後の交換には `ACCESS EXCLUSIVE` が必要 |

**実測〔12〕。** 長さ200の文字列を持つ2万行の表から、5件ごとに1件を残し16,000行を削除。通常の `VACUUM (ANALYZE)` 後は4,000行、主フォーク4,825,088バイト（589ページ）。続けて下記を実行すると同じ4,000行、1,048,576バイト（128ページ）になった。途中の空きが詰まった。19.0の `wal_level=replica`、`max_repack_replication_slots=5`、主キーを持つ通常のログ付きHeapで実行した。別セッションからの同時更新・ロック待ち時間はこの実験では測っていない。

```sql
REPACK (CONCURRENTLY, ANALYZE) archive USING INDEX archive_pkey;
SELECT count(*), pg_relation_size('archive') FROM archive;
```

標準の同時再編成には、対象表の `MAINTAIN` 権限、主キーまたは索引によるレプリカアイデンティティ、空きスロットなどの条件がある。パーティション親・UNLOGGED表などは対象外で、トランザクションブロック内では実行できない。新しい表と索引のコピーが収まる空き容量が必要で、ソートや並行更新の記録にも容量が要る。コピー中のロックは `SHARE UPDATE EXCLUSIVE`。最後の交換を待つ間に更新が積もれば、排他区間も長くなりうる。進捗は19の `pg_stat_progress_repack` で確認できる。さらに同時再編成はMVCC-safeではなく、開始前の古いスナップショットを使う同時トランザクションからは、交換のコミット後に対象表が空に見えることがある。[19 REPACKの制約・リソース・同時実行](https://www.postgresql.org/docs/19/sql-repack.html)・[19 進捗報告](https://www.postgresql.org/docs/19/progress-reporting.html)

外部 `pg_repack` のプロジェクト文書1.5.3が列挙する対応範囲は9.5–18（確認日2026-11-27）。同文書のフル再編成の空き容量の目安は「表＋索引の合計の約2倍を追加で確保」。19組み込みとは差分取得方式も前提も異なる。拡張版を19で動かせるとはこの一覧から判断できず、本稿でも拡張版は未実測。肥大した対象がHeapか索引か、書き込みや古いスナップショットがどれだけ続くかで選択は変わる。[pg_repack 1.5.3 公式マニュアル](https://reorg.github.io/pg_repack/)・[19 REINDEX](https://www.postgresql.org/docs/19/sql-reindex.html)

<a id="ch13"></a>

## 第13章　デバッグ実例。最新20件を返すために11,381件を捨てた

架空の運用画面に「未処理のイベントを新しい順に20件」表示する。テナント1だけ件数が多い。第3章で行数推定は100に直した。第2章でVMも整えた。それでもなお改善の余地があるか、まず次の計画で見当をつけよう。

```sql
SELECT created_at FROM events
WHERE tenant_id = 1 AND status = 'open'
ORDER BY created_at DESC LIMIT 20;
```

**① 初期状態を読む。** 〔13a〕にSortはなく、`Heap Fetches: 0`。`Index Cond` はテナントID、`Filter` はstatus、`Rows Removed by Filter: 11381`。必要な20件が出るまでに **11,381 + 20 = 11,401件** の索引候補について判定した。この時刻順ではテナント1のイベントが1,000秒につき600件あり、そのうちopenは1件。最新行がopenなので、次の19件を含めて `1 + 19 × 600 = 11,401`。偏りから結果をもう一度導ける。

**② 仮説を一つ変える。** その検索が常に `status='open'` なら、openだけを含み、テナント内で時刻順の索引を作れる。キーに含める列を増やす方法もあるが、この検索では部分索引の述語が候補そのものを減らす。

```sql
CREATE INDEX events_open_recent ON events (tenant_id, created_at DESC)
WHERE status = 'open';
```

| 19.0実測 | 変更前〔13a〕 | 変更後〔13b〕 |
|---|---:|---:|
| 読んだ索引 | `events_tenant_time` | `events_open_recent` |
| Sort / Heap Fetches | なし / 0 | なし / 0 |
| 出力 / statusで除外 | 20 / 11,381 | 20 / Filterなし |
| 走査の共有ブロックアクセス | 60 hit | 1 hit + 2 read |
| Execution Time（各1回） | 0.971 ms | 0.087 ms |

**③ 結果と理由を照合する。** 作成前後の20個の時刻を降順の配列で比較し、一致を確認した。説明できる差は、必要な順序を保ったまま、関係しない候補の判定が消えたこと。時間比を一般化するには複数回の測定、キャッシュ状態、書き込み時の追加負担も調べる。なお時刻が重複する実データなら `ORDER BY created_at DESC, id DESC` のように順序と索引を揃え、境界の20件目を一意に決める。[19 部分索引](https://www.postgresql.org/docs/19/indexes-partial.html)・[19 ORDER BYと索引](https://www.postgresql.org/docs/19/indexes-ordering.html)

**条件が変わると結論も変わる。** SQLを `status=$2` に変えたGeneric Planには、その値がopenだという保証がなく、この述語の部分索引を採用できない。原資料pp.41–43のJOIN・IN・EXISTSの書き換えでもまず結果の意味を確かめる。結合先が2行一致すれば普通のJOINは元の行を2回返すが、EXISTSは存在だけを判定する。`NOT IN` ではNULLも効く。意味が同じ条件で初めて計画やアクセス量を比べられる。[19 部分索引の述語](https://www.postgresql.org/docs/19/indexes-partial.html)・[19 副問い合わせ式](https://www.postgresql.org/docs/19/functions-subquery.html)

ある計画を説明するとき、今回ならこう言える。「プランナはテナント1にopenが100件あると知っていた。既存索引は希望の時刻順で、20件で止められる。ただしその索引にはclosedも混じり、実際には11,381件を捨てた。openだけの時刻順の索引を加えると、同じ20件を3回の共有ブロックアクセスで返せた」。演算子名に続いて、**何を予想し、どこまで読み、どの観測がその説明を裏づけるか**を言えたら、この実行計画は読めている。
