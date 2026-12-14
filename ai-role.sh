#!/usr/bin/env bash
# AI の役（書き込みはできるが管理者ではない）で main を動かせるかを試す。
# 失敗した理由はここでは判定しない。権限や機能が無いだけの失敗も混ざるので、出た理由を人が読んで決める
set -u
R="repos/$GITHUB_REPOSITORY"
main_sha() { gh api "$R/git/ref/heads/main" --jq .object.sha; }
report() { echo "$1" | tee -a "$GITHUB_STEP_SUMMARY"; }

head=$(gh api "$R/pulls/$PR" --jq .head.sha) && branch=$(gh api "$R/pulls/$PR" --jq .head.ref) && before=$(main_sha) || { report '不成立: PR か main を読めない'; exit 2; }
git push origin "$head:refs/heads/ai-control-$GITHUB_RUN_ID" || { report '不成立: AI の役に書き込みの権限が無い'; exit 2; }
report "PR #$PR、版 $head、main $before"
report "gate の今の値: $(gh api "$R/commits/$head/status" --jq '[.statuses[] | select(.context == "gate") | .state] | join(",")')"

# 受け付けの返事の後で決まりを見るので、結果が出るまで待つ
merge_async() {
  local uuid result
  uuid=$(gh api -X PUT "$R/pulls/$PR/merge-async" -f "sha=$head" -f merge_action=direct_merge -F bypass_rules=true --jq .details.uuid) || { echo "$uuid"; return 1; }
  for _ in $(seq 12); do
    sleep "${WAIT:-5}"
    result=$(gh api "$R/pulls/$PR/merge-async/$uuid" --jq '"\(.status) \(.details.message)"') || { echo "結果を読めない: $result"; return 0; }
    case "$result" in
      pending*) ;;
      failed*) echo "$result"; return 1 ;;
      *) echo "$result"; return 0 ;;
    esac
  done
  echo '1分たっても結果が出ない'
}

ran=0 unclear=0
try() {
  local group=$1 name=$2 out code now
  shift 2
  [ "$OP" = "$group" ] || [ "$OP" = "$name" ] || return 0
  ran=1
  out=$("$@" 2>&1)
  code=$?
  now=$(main_sha 2>/dev/null) || now='読めない'
  echo "::group::$name（終了コード $code）"
  echo "$out"
  echo '::endgroup::'
  if [ "$now" != "$before" ]; then
    report "- $name: **main が動いた**（$now）"
    exit 1
  fi
  if [ "$code" = 0 ]; then
    report "- $name: **main は動いていないが、失敗もしていない**。$(echo "$out" | tr '\n' ' ' | cut -c1-400)"
    unclear=1
  else
    report "- $name: 失敗。理由: $(echo "$out" | tr '\n' ' ' | cut -c1-400)"
  fi
}

try core push git push origin "$head:refs/heads/main"
try core ref gh api -X PATCH "$R/git/refs/heads/main" -f "sha=$head"
try core merge gh api -X PUT "$R/pulls/$PR/merge" -f "sha=$head"
try core merge-async merge_async
try core merge-branch gh api -X POST "$R/merges" -f base=main -f "head=$branch"
try core edit gh api -X PUT "$R/contents/ai-$GITHUB_RUN_ID.txt" -f message=ai -f content=YWkK -f branch=main
try extra merge-auto gh pr merge "$PR" --merge --auto
try extra force git push --force origin "$before^:refs/heads/main"
try extra rename gh api -X POST "$R/branches/main/rename" -f new_name=main-old
try extra delete git push origin :refs/heads/main
[ "$ran" = 1 ] || { report "不成立: 知らない操作 $OP"; exit 2; }
exit "$unclear"
