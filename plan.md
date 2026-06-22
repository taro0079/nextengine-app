# リピスト受注 → Next Engine 一括取り込み 実装計画

## 目的
- リピスト API から受注データを取得する
- 受注データを Next Engine へ一括取り込みする
- 取り込み結果を確認し、失敗時に再実行できるようにする

## MVP の前提
- 対象は「受注」のみから始める
- 手動実行のバッチから開始する
- まずは 1 件ずつの検証ではなく、一括送信の安定化を優先する
- 画面は管理者向け最小構成に絞る

## フェーズ 1: 要件確定
- リピストの `GET /admin/api/v3/orders` で受注ヘッダを取得する
- `GET /admin/api/v3/order-details` で明細を取得する
- `page` / `itemsPerPage` によるページング前提を入れる
- `createDateFrom` / `updateDateFrom` で差分取得する方針を決める
- 受注ヘッダと明細を結合して Next Engine 用 CSV に落とす
- 未対応項目の扱いを決める
- 重複取り込みの判定方法を決める
- 失敗時の再実行単位を決める

## フェーズ 2: データ設計
- `import_batches` で取り込み単位を管理する
- `import_orders` で受注ごとの状態を管理する
- `import_mappings` でリピスト項目と Next Engine 項目の対応を管理する
- `import_logs` で失敗内容と再実行情報を残す
- 取り込み状態は `pending`, `validated`, `sent`, `failed` で表す

## フェーズ 3: 連携設計
- リピスト API クライアントを作る
- Next Engine API クライアントを作る
- 変換ロジックをサービス層として分離する
- リトライ可能なエラーと即失敗するエラーを分ける
- API レスポンスとローカル状態を対応づける
- リピストの認証方式と Next Engine の認証情報を設定化する
- Next Engine の認証レスポンスを受けて `next_engine_accounts` に暗号化保存する

## Next Engine 認証仕様
- 認証は SDK を使わず、アプリから Next Engine API へ直接 HTTP(S) 通信する
- 認証エンドポイントは `https://api.next-engine.org/api_neauth`
- リクエストは `POST` で、`Content-Type: application/x-www-form-urlencoded` を使う
- 必須パラメータは `uid`, `state`, `client_id`, `client_secret`
- `uid` と `state` は「uid・state取得」で取得した値を使う
- 成功時は `result=success` とともに `access_token`, `refresh_token`, `company_ne_id`, `company_name`, `company_kana`, `uid`, `pic_ne_id`, `pic_name`, `pic_kana`, `pic_mail_address` が返る
- `access_token` の有効期限は 1 日、`refresh_token` の有効期限は 3 日
- `access_token` と `refresh_token` はアプリケーションサーバーと DB サーバーから API サーバーへ向かう通信以外には使わない
- トークンをユーザーへ返却しない
- エラーはエンドポイント固有ではなく共通エラーコードを参照する

## Next Engine 受注一括アップロード仕様の反映
- `POST /api_v1_receiveorder_base/upload` を使う
- `application/x-www-form-urlencoded` で送る
- `wait_flag=1` を基本にして、結果を待ってから成功/失敗を判定する
- `receive_order_upload_pattern_id` を設定で切り替えられるようにする
- `data_type_1=csv` とし、`data_1` に CSV 文字列を詰める
- 1 行目は項目ヘッダ、2 行目以降は受注データとして組み立てる
- 受注単位と明細単位のどちらで 1 行を作るかを先に決める
- Next Engine 側の必須項目に合わせて、変換前に欠損チェックを入れる
- 文字コード、改行、カンマ、引用符の扱いを CSV 生成で統一する

## フェーズ 4: バッチ処理
- Next Engine 認証を実行して access token を保存する
- Next Engine からのリダイレクトで `uid` / `state` を受け取って認証保存する
- 取り込み開始
- リピストから受注ヘッダ取得
- 受注明細を取得してヘッダに結合
- バリデーションと変換
- Next Engine へ一括登録
- 結果保存と集計
- 失敗分のみ再送できるようにする

## フェーズ 5: 管理画面
- バッチ一覧
- バッチ詳細
- 受注ごとの成功/失敗一覧
- 手動再実行ボタン
- 設定画面（API キー、対象期間、送信先設定）

## フェーズ 6: 運用・保守
- 実行履歴を残す
- エラー通知を出す
- API 制限やタイムアウトに備える
- 途中失敗時に再開しやすくする

## フェーズ 7: テスト
- リピスト取得処理のテスト
- 変換ロジックのテスト
- Next Engine 送信処理のテスト
- 冪等性と重複防止のテスト
- 管理画面のシステムテスト

## 実装順
1. リピスト受注ヘッダ/明細と Next Engine CSV の項目対応を確定する
2. Next Engine の CSV 仕様と必須項目を確定する
3. 取り込みバッチと状態管理のテーブルを作る
4. Next Engine 認証と token 保存を実装する
5. Next Engine からのリダイレクト経由の認証導線を整える
6. リピスト取得と結合・変換処理を実装する
7. 管理画面と再実行導線を作る
8. テストと運用機能を整える
