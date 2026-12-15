# merge-probe

main の保護が、書き込みだけの権限では動かせず、管理者でも必須のチェックを飛ばせないかを確かめるための、使い捨てのリポジトリ。

| ファイル | 中身 |
| --- | --- |
| `.github/workflows/mark.yml` | 選んだ値を `gate` に付ける |
| `.github/workflows/ai-role.yml`・`ai-role.sh` | 書き込みだけの権限で、main を動かす操作を試す（主の6つと参考の4つ） |
| `ruleset.json` | 例外なしの main の保護。push できる人の制限は、従来の branch protection で重ねる |
| `ruleset-update.json` | 予備。main を更新できる人を絞るルールセット |

## 段2（2026-12-15〜）

作業 App と公開処理を試すために、次を足した。手順は第二の脳の「AI環境の作業Appと公開処理の検証の手順書」。

| ファイル | 中身 |
| --- | --- |
| `gate/config.json` | 公開処理が読む守る一覧のダミー |
| `CODEOWNERS` | 本人の承認を必須にする |
| `bin/run.sh`・`link`・`日本語/メモ書き.md` | 実行の印・リンク・日本語の名前が残るかを見る |
| `rulesets/stage2/` | 取り込む5つの保護。5番の非常停止は無効のまま取り込む |
