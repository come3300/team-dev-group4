#!/usr/bin/env bash
# 開発環境のセットアップ（Mac / Windows 11 の Ubuntu 共通）
# 何度実行しても、既存の .env や DB のデータは消えません。
set -euo pipefail
cd "$(dirname "$0")"

fail() { echo "❌ $1" >&2; exit 1; }

# --- 事前チェック ---
[ "$(id -u)" -ne 0 ] || fail "root では実行できません。sudo を付けず、普通のユーザーで実行してください。"
case "$PWD" in
  /mnt/[a-z]/*) fail "Windows 側のフォルダ（$PWD）では動作が遅く、権限エラーも起きます。Ubuntu の ~/ の下に clone し直してください。" ;;
esac
docker compose version >/dev/null 2>&1 || fail "docker compose が使えません。README の「事前準備」を確認してください。"
docker info >/dev/null 2>&1 || fail "Docker に接続できません。Docker Desktop を起動してください（README の「困ったとき」を参照）。"

# --- docker compose 用の .env ---
if [ ! -f .env ]; then
  sed -e "s/^HOST_UID=.*/HOST_UID=$(id -u)/" -e "s/^HOST_GID=.*/HOST_GID=$(id -g)/" .env.example > .env
  echo "✅ .env を作成しました"
fi

# --- コンテナ起動 ---
docker compose up -d --build --wait

# --- Laravel の準備 ---
run() { docker compose exec -T -u appuser app "$@"; }
run composer install --no-interaction
if [ ! -f src/.env ]; then
  cp src/.env.example src/.env
  echo "✅ src/.env を作成しました"
fi
grep -q '^APP_KEY=base64:' src/.env || run php artisan key:generate
run php artisan migrate --force

echo ""
echo "🎉 セットアップ完了"
echo "   アプリ     : http://$(docker compose port app 80 | sed 's/^0\.0\.0\.0/localhost/')"
echo "   phpMyAdmin : http://$(docker compose port phpmyadmin 80 | sed 's/^127\.0\.0\.1/localhost/')"
