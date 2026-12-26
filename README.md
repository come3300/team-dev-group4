# Bloom Myself（Group 4）

1日の予定・目標・習慣を記録して、夜にふり返るアプリです。
作るものの詳細は [要件定義書](./docs/要件定義書team-dev-group4.md) を見てください。

**Mac** と **Windows 11 の Ubuntu（WSL2）** のどちらでも、同じ手順で開発できます。
PHP・Composer・MySQL は Docker の中で動くので、PC へのインストールは不要です。

| 使うもの | バージョン |
| --- | --- |
| PHP / Apache | 8.2 / 2.4 |
| Laravel | 12 |
| MySQL | 8.0 |
| phpMyAdmin | 5 |

## 1. 事前準備（最初の1回だけ）

### Mac の人

1. [Docker Desktop](https://www.docker.com/products/docker-desktop/) を入れて起動する（Apple シリコン / Intel は自分の Mac に合うものを選ぶ）
2. ターミナルで `git --version` を実行する。入っていなければ、画面の案内に従ってインストールする

### Windows 11 の人

1. PowerShell を**管理者として**開き、Ubuntu を入れる。終わったら PC を再起動する

   ```powershell
   wsl --install -d Ubuntu
   ```

2. Ubuntu を開き、ユーザー名とパスワードを決める
3. [Docker Desktop](https://www.docker.com/products/docker-desktop/) を Windows に入れて起動する
4. Docker Desktop の **Settings → Resources → WSL Integration** で **Ubuntu** をオンにして、**Apply** を押す
5. Ubuntu のターミナルで Git を入れる

   ```bash
   sudo apt update && sudo apt install -y git
   ```

> ⚠️ これ以降のコマンドは、PowerShell ではなく **Ubuntu のターミナル**で実行します。
> ファイルは必ず Ubuntu の `~/` の下に置いてください。`/mnt/c/...`（C ドライブ）では動作が遅く、エラーも起きます。

### 2人とも：Git の名前とメールを設定する

```bash
git config --global user.name "自分の名前"
git config --global user.email "GitHubに登録したメールアドレス"
```

## 2. セットアップ（Mac・Ubuntu 共通）

```bash
cd ~
git clone https://github.com/come3300/team-dev-group4.git
cd team-dev-group4
bash setup.sh
```

初回は数分かかります。`🎉 セットアップ完了` と出たら、ブラウザで開きます。

| 画面 | URL |
| --- | --- |
| アプリ | http://localhost:8000 |
| phpMyAdmin（DB の中身を見る） | http://localhost:8080 |

VS Code で開くときは、`team-dev-group4` フォルダで `code .` を実行します。
Windows の人は、先に VS Code の拡張機能 **WSL** を入れてください。

## 3. 毎日の使い方

`team-dev-group4` フォルダで実行します。

| やりたいこと | コマンド |
| --- | --- |
| 始める | `docker compose up -d` |
| 終わる | `docker compose stop` |
| コンテナに入る | `docker compose exec -u appuser app bash` |
| ログを見る | `docker compose logs -f app` |
| **`git pull` した後** | `bash setup.sh`（パッケージと DB を最新にする） |

コンテナに入った後に使うコマンド：

| やりたいこと | コマンド |
| --- | --- |
| モデルとマイグレーションを作る | `php artisan make:model Goal -m` |
| テーブルを作る・更新する | `php artisan migrate` |
| テストする | `php artisan test` |
| コードの形を整える | `./vendor/bin/pint` |

> ⚠️ コンテナに入るときは `-u appuser` を忘れないでください。忘れるとファイルが root のものになり、編集できなくなります。

## 4. フォルダの構成

```
team-dev-group4/
├── docs/                 要件定義書
├── php/Dockerfile        PHP + Apache + Composer の環境
├── src/                  Laravel（コードはここに書く）
├── docker-compose.yml    Docker 全体の設定
├── setup.sh              セットアップ用スクリプト
└── .env                  docker compose 用の設定（自動で作られる）
```

`.env` と `src/.env` は**別のファイル**です。どちらも PC ごとに違うので、Git には入れません。
`src/.env` に項目を増やしたときは、`src/.env.example` にも書いて共有してください。

DB の接続情報（アプリと phpMyAdmin には設定済み）：ホスト `db` / DB 名 `bloom_db` / ユーザー `user` / パスワード `password`
開発専用の値なので、本番環境では使わないでください。

## 5. 困ったとき

| 症状 | 直し方 |
| --- | --- |
| `Docker に接続できません` / `Cannot connect to the Docker daemon` | Docker Desktop を起動する。Windows の人は WSL Integration がオンかも確認する |
| `docker: command not found`（Ubuntu） | WSL Integration をオンにして、Ubuntu を開き直す |
| `permission denied ... docker.sock`（Ubuntu） | `sudo usermod -aG docker $USER` を実行し、PowerShell で `wsl --shutdown` してから Ubuntu を開き直す |
| `port is already allocated` | `.env` の `APP_PORT` か `PMA_PORT` を別の番号（例：`8001`）に変えて、`docker compose up -d` を実行する |
| 保存すると `Permission denied`（Ubuntu） | `sudo chown -R $USER:$USER src` を実行する |
| 画面に 500 エラーが出る | `src/storage/logs/laravel.log` の最後を読む。直らなければ `bash setup.sh` をもう一度実行する |
| DB を最初からやり直したい | `docker compose down -v` の後に `bash setup.sh`（⚠️ **DB のデータは全部消えます**） |
