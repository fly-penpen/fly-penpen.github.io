#!/usr/bin/env bash
# 非公開リポジトリの docs/privacy-policy.md から、公開用の vtstreamshot/privacy.html を作る。
#   ./build-privacy.sh ../VTStreamShot/docs/privacy-policy.md
# Markdown の変換には GitHub の API を使う（gh のログインが必要）。
set -euo pipefail
src=${1:?privacy-policy.md のパスを指定してください}
out="$(cd "$(dirname "$0")" && pwd)/vtstreamshot/privacy.html"
body=$(jq -n --rawfile t "$src" '{text:$t, mode:"markdown"}' | gh api -X POST markdown --input - 2>/dev/null)
[ -n "$body" ] || { echo '変換に失敗しました' >&2; exit 1; }
{
cat <<'HTML'
<!doctype html>
<html lang="ja">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>VTStreamShot プライバシーポリシー / Privacy Policy</title>
<link rel="icon" href="images/icon128.png">
<link rel="stylesheet" href="style.css">
</head>
<body>
<header class="wrap top">
  <a class="brand" href="./"><img src="images/icon128.png" alt="" width="32" height="32">VTStreamShot</a>
</header>
<main class="wrap doc">
HTML
# 見出しのリンク記号を除き、日本語の文の途中の改行（空白として表示される）を詰め、表を横スクロールできるようにし、
# 英語の部分に lang="en" を付ける
printf '%s\n' "$body" | perl -CSD -Mutf8 -0777 -pe '
  s{<a id="user-content-[^"]*" class="anchor".*?</a>}{}gs;
  s{<div class="markdown-heading">(.*?)</div>}{$1}gs;
  s{ class="heading-element"}{}g;
  s{(?<=[^\x00-\x7F])\n(?=[^\x00-\x7F])}{}g;
  s{<table[^>]*>}{<div class="table"><table>}g; s{</table>}{</table></div>}g;
  s{(<h1>VTStreamShot Privacy Policy.*)}{<div lang="en">\n$1</div>\n}s;
'
cat <<'HTML'
</main>
<footer><div class="wrap"><p><a href="./">VTStreamShot のページへ戻る</a></p></div></footer>
</body>
</html>
HTML
} > "$out"
echo "$out"
