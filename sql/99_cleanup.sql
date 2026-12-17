-- ============================================================================
-- 地方銀行向け AI ハンズオン クリーンアップスクリプト
-- ============================================================================
-- 注意: ハンズオンで作成したデータベース・ウェアハウス・連携・ロールを削除します。
-- ============================================================================

USE ROLE ACCOUNTADMIN;

DROP DATABASE IF EXISTS BANK_AI_HANDSON;
DROP WAREHOUSE IF EXISTS BANK_HANDSON_WH;
DROP WAREHOUSE IF EXISTS BANK_CORTEX_WH;
DROP API INTEGRATION IF EXISTS BANK_HANDSON_GIT_API_INT;
DROP ROLE IF EXISTS BANK_HANDSON_ROLE;
