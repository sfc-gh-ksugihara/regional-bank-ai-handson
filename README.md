# 地方銀行向け AI ハンズオン（VOC × 預り資産 離反防止）

非 IT 部門の参加者でも **Web ブラウザ（Snowsight）だけ** で完結できる、リテール営業店・チャネル横断のお客様の声（VOC）× 預り資産分析の AI ハンズオン教材リポジトリです。ローカルへのツール導入や CSV ダウンロード・手動アップロードは一切不要です。

## オンライン手順書（GitHub Pages）

以下のページをブラウザで開くと、**実画面スクリーンショット＋強調枠＋1クリックコピーボタン**付きのインタラクティブ手順書を見ながらハンズオンを進められます。

- **インタラクティブ手順書**: https://sfc-gh-ksugihara.github.io/regional-bank-ai-handson/

## ハンズオン全体構成（全 6 セクション）

| Section | テーマ | 主な成果物 |
| --- | --- | --- |
| **0** | 環境構築 ＆ Git 連携 | ロール・WH・DB・Git リポジトリ連携・`COPY FILES` / `COPY INTO` で元データ自動ロード |
| **1** | Cortex AI Functions（Step 0〜4） | `AI_TRANSLATE` / `AI_REDACT` / `AI_FILTER` / `AI_CLASSIFY` / `AI_AGG` → **`BANK_VOC_X_ACCOUNTS`** |
| **2** | Semantic View & Cortex Analyst | 公式指標定義 **`BANK_VOC_ANALYTICS_SV`** の自動生成・デプロイ・検証 |
| **3** | Cortex Search | PII マスク済み VOC ハイブリッド検索 **`BANK_VOC_SEARCH`** の構築・検証 |
| **4** | Skills & Skill Catalog | 営業店標準スキル **`branch-cx-action-brief`** の作成・検証・カタログ共有 |
| **5** | Cortex Agent & CoWork | **`BANK_BRANCH_ADVISOR_AGENT`** の構築・公開・CoWork 登録 |

## クイックスタート（環境構築）

1. Snowsight で **Projects » Workspaces** を開き、新規 SQL ファイルを作成します。
2. [`sql/00_setup_environment.sql`](sql/00_setup_environment.sql) の内容を貼り付けて **Run All（すべて実行）** をクリックします。
3. 自動的に Public GitHub リポジトリと連携され、`data/` 配下のサンプルデータ（支店 6 件・顧客預り資産 300 件・日英混在／架空 PII 入り生 VOC 300 件）が `BANK_AI_HANDSON.RAW` にロードされます。

## リポジトリ構成

```text
├── data/                                   # サンプル元データ（完全架空データ）
│   ├── bank_voc_raw.csv                    # 生 VOC 300件（日本語・英語混在・架空PII入り）
│   ├── branch_master.csv                   # 営業店マスタ（6支店）
│   └── customer_accounts.csv               # 顧客預り資産・取引縮小フラグ（300件）
├── sql/
│   ├── 00_setup_environment.sql            # 環境構築＋Git連携＋自動ロード SQL
│   ├── 01_ai_functions_handson.sql         # Section 1（AI Functions Step 0〜4）SQL
│   └── 99_cleanup.sql                      # クリーンアップ SQL
├── templates/
│   ├── semantic_view_prompt.txt            # Semantic View 用 CoCo 送信プロンプト
│   ├── branch-cx-action-brief/SKILL.md     # カスタム Skill 参考定義
│   └── agent_instructions.md               # Cortex Agent 設定用テキスト一式
└── docs/
    ├── index.html                          # GitHub Pages インタラクティブ手順書
    └── screenshots/                        # 実画面スクリーンショット（WebP）
```
