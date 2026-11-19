# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

プロジェクト概要は README.md（英語版は README_en.md）を参照。サンプルを変更する際は、書籍の記述と食い違わないよう注意すること。

## リポジトリ構成

モノレポ構成。サブシステムはすべてローカルの Docker 上で動作する。

- `openmetadata/`: OpenMetadata 本体
- `data-platform/`: OpenMetadata に取り込むサンプルデータ基盤（dbt）
- `lightdash/`: Lightdash
- `en/`: 上記 3 つのサブシステムの英語版（`en/openmetadata/`、`en/data-platform/`、`en/lightdash/`）。ファイル構成は日本語版と同じで、コメント・文字列・説明文を英語に翻訳したもの。コード中の識別子やコマンドは日本語版と同じ

作業時はどのサブシステムに対する変更かを意識し、各ディレクトリ内で完結させること。`en/` 配下は日本語版とは独立したコピーであり、日本語版の変更は自動的には反映されない。

## 言語

- ユーザーとのやり取りはすべて日本語で行うこと。
- ドキュメント、コメント、コミットメッセージなどの成果物もすべて日本語で作成すること（コード中の識別子やコマンドはこの限りではない）。
- 例外: `en/` 配下と `README_en.md` は英語で作成すること。
- 日本語版のサブシステムを変更した場合は、対応する `en/` 配下のファイルにも同じ変更を反映すること。
