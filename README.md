# merge-probe

main の保護が、書き込みだけの権限では動かせず、管理者でも必須のチェックを飛ばせないかを確かめるための、使い捨てのリポジトリ。

| ファイル | 中身 |
| --- | --- |
| `.github/workflows/mark.yml` | 選んだ値を `gate` に付ける |
| `.github/workflows/ai-role.yml`・`ai-role.sh` | 書き込みだけの権限で、main を動かす操作を試す（主の6つと参考の4つ） |
| `ruleset.json` | 例外なしの main の保護。push できる人の制限は、従来の branch protection で重ねる |
| `ruleset-update.json` | 予備。main を更新できる人を絞るルールセット |
