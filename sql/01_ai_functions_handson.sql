-- ============================================================================
-- Section 1: Cortex AI Functions ハンズオン（Step 0 〜 Step 4）
-- ============================================================================
-- 目的:
--   日英混在・個人情報（PII）入りの生 VOC 300 件を SQL だけで整備し、
--   後半ハンズオン（Semantic View / Search / Skills / Agent）の土台となる
--   Gold 統合テーブル ANALYTICS.BANK_VOC_X_ACCOUNTS を構築します。
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Step 0: Bronze — 実行コンテキスト設定と生 VOC 300 件の確認
-- ----------------------------------------------------------------------------
USE ROLE BANK_HANDSON_ROLE;
USE WAREHOUSE BANK_HANDSON_WH;
USE DATABASE BANK_AI_HANDSON;

-- チャネル別の VOC 件数を確認（計 300 件）
SELECT channel_type, COUNT(*) AS voc_cnt
FROM RAW.BANK_VOC_RAW
GROUP BY channel_type;

-- 英語混在・PII 入りの生データを確認
SELECT voc_id, branch_code, channel_type, product_category, voc_raw
FROM RAW.BANK_VOC_RAW
LIMIT 15;

-- ----------------------------------------------------------------------------
-- Step 1: Silver (Clean) — AI_TRANSLATE + AI_REDACT で日本語統一・PII マスク
-- ----------------------------------------------------------------------------
CREATE OR REPLACE TABLE ANALYTICS.VOC_SILVER_CLEAN AS
SELECT
  voc_id,
  customer_id,
  branch_code,
  channel_type,
  product_category,
  voc_date,
  voc_raw,
  -- 元言語を自動判定（''）して日本語へ統一
  AI_TRANSLATE(voc_raw, '', 'ja') AS voc_ja,
  -- 氏名・電話・メール・住所等の PII を自動マスク（VARCHAR へキャスト）
  AI_REDACT(
    AI_TRANSLATE(voc_raw, '', 'ja')
  )::VARCHAR AS redacted_voc_ja
FROM RAW.BANK_VOC_RAW;

-- 翻訳・PII マスク前後の比較を確認
SELECT voc_id, voc_raw, voc_ja, redacted_voc_ja
FROM ANALYTICS.VOC_SILVER_CLEAN
WHERE voc_raw LIKE '%@example.%' OR voc_raw RLIKE '.*[A-Za-z]{8,}.*'
LIMIT 15;

-- ----------------------------------------------------------------------------
-- Step 2: Silver (Enrich) — AI_FILTER + AI_CLASSIFY で不満判定・5 カテゴリ分類
-- ----------------------------------------------------------------------------
CREATE OR REPLACE TABLE ANALYTICS.VOC_SILVER_ENRICHED AS
SELECT
  *,
  -- 不満・解約・離反リスクの有無を TRUE / FALSE で判定
  AI_FILTER(PROMPT(
    'お客様が銀行のサービスに対する不満や、解約・他行移管などの離反リスクを示しているか: {0}',
    redacted_voc_ja
  )) AS is_complaint,
  -- 銀行業務の 5 課題カテゴリへ単一ラベル分類
  AI_CLASSIFY(
    redacted_voc_ja,
    [
      '手続き・待ち時間',
      'アプリ・非対面UI',
      '商品・金利・手数料',
      '接客・提案品質',
      'ATM・店舗設備'
    ]
  ):labels[0]::VARCHAR AS issue_category
FROM ANALYTICS.VOC_SILVER_CLEAN;

-- 分類・判定結果の分布を確認
SELECT is_complaint, issue_category, COUNT(*) AS cnt
FROM ANALYTICS.VOC_SILVER_ENRICHED
GROUP BY is_complaint, issue_category
ORDER BY is_complaint DESC, cnt DESC;

-- ----------------------------------------------------------------------------
-- Step 3: Gold — 支店・預り資産と SQL JOIN し統合テーブルを作成
-- ----------------------------------------------------------------------------
CREATE OR REPLACE TABLE ANALYTICS.BANK_VOC_X_ACCOUNTS AS
SELECT
  v.voc_id,
  v.voc_date,
  v.channel_type,
  v.product_category,
  v.redacted_voc_ja,
  v.is_complaint,
  v.issue_category,
  b.branch_code,
  b.branch_name,
  a.customer_segment,
  a.is_priority_customer,
  a.deposit_balance_m_jpy,
  a.total_aum_m_jpy,
  a.is_attrition_after_voc
FROM ANALYTICS.VOC_SILVER_ENRICHED v
JOIN RAW.BRANCH_MASTER b
  ON v.branch_code = b.branch_code
JOIN RAW.CUSTOMER_ACCOUNTS a
  ON v.customer_id = a.customer_id;

-- ベースライン集計（後半の Semantic View 検証時の突合基準）
SELECT
  branch_name,
  channel_type,
  customer_segment,
  COUNT(*) AS voc_count,
  ROUND(SUM(IFF(is_complaint, 1, 0)) * 100.0 / COUNT(*), 1) AS complaint_rate_pct,
  SUM(IFF(is_complaint AND is_attrition_after_voc, 1, 0)) AS attrition_after_voc,
  ROUND(SUM(IFF(is_complaint, total_aum_m_jpy, 0)), 1) AS at_risk_aum_m_jpy
FROM ANALYTICS.BANK_VOC_X_ACCOUNTS
GROUP BY 1, 2, 3
ORDER BY at_risk_aum_m_jpy DESC;

-- ----------------------------------------------------------------------------
-- Step 4: Output — AI_AGG で支店・チャネル別の不満要因と改善策を 3 点集約
-- ----------------------------------------------------------------------------
SELECT
  branch_name,
  channel_type,
  COUNT(*) AS complaint_cnt,
  ROUND(SUM(total_aum_m_jpy), 1) AS at_risk_aum_m_jpy,
  AI_AGG(
    redacted_voc_ja,
    'この支店・チャネルにおけるお客様の主な不満要因と、優先して取り組むべき改善策を3点に要約して日本語で出力してください。'
  ) AS action_summary
FROM ANALYTICS.BANK_VOC_X_ACCOUNTS
WHERE is_complaint = TRUE
GROUP BY branch_name, channel_type
ORDER BY at_risk_aum_m_jpy DESC;
