---
name: branch-cx-action-brief
description: 支店・チャネル別の顧客離反防止アクションブリーフを公式数値・一次VOC引用・金融コンプラ確認付きで作成する
---

# 営業店向け 離反防止アクションブリーフ作成手順

## 1. 定量データの取得（公式指標）
- 必ず `BANK_AI_HANDSON.SEMANTIC_LAYER.BANK_VOC_ANALYTICS_SV` を参照し、対象支店・チャネル・顧客セグメント別の以下の公式指標を取得する：
  - VOC件数（`voc_count`）
  - 不満率（`complaint_rate_pct`）
  - 流出リスク預り資産（`at_risk_aum_m_jpy`、百万円）
  - 取引縮小顧客数（`attrition_after_voc`）

## 2. 定性根拠の取得（PIIマスク済み一次VOC）
- `BANK_AI_HANDSON.ANALYTICS.BANK_VOC_SEARCH`（または `BANK_AI_HANDSON.ANALYTICS.BANK_VOC_X_ACCOUNTS` の `REDACTED_VOC_JA` 列）から、該当する代表的な不満VOCを 3 件以上引用し、必ず `VOC_ID` と商品カテゴリを明記する。

## 3. 出力フォーマット（全営業店標準）
以下の 4 セクション構成で出力する：
1. **エグゼクティブサマリー**（公式数値 4 指標を表形式で明記）
2. **主な不満要因と一次VOC根拠**（`VOC_ID` 付きの抜粋）
3. **優先改善アクション（3点）**（担当部門・実行難易度・想定効果）
4. **金融コンプライアンス確認チェック**
   - 個人識別情報（氏名・電話番号・住所・口座番号等）が含まれていないこと
   - 根拠のない断定的判断や利回り保証等の不適切表現が含まれていないこと
   - 必要に応じて営業店責任者・コンプライアンス統括部門の確認を経る旨を明記すること
