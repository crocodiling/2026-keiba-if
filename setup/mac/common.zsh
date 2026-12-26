#!/bin/zsh
set -eu
export PATH="$HOME/.docker/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
cd "${0:A:h}/../.."
action=$1
fail() { print -u2 -r -- "[停止] $*"; exit 1; }
compose() { docker compose -f compose.yaml "$@"; }
ready() { docker info >/dev/null 2>&1; }

print "競馬IF | $action | $(uname -m)"
if [[ $action == check ]]; then
  result=0
  probe() {
    local label=$1
    shift
    if "$@" >/dev/null 2>&1; then
      print "[OK] $label"
    else
      print "[要確認] $label"
      result=1
    fi
  }
  probe Git git --version
  probe 'Docker CLI' docker --version
  probe 'Docker Compose' docker compose version
  probe 'Docker エンジン（停止中なら Docker Desktop を起動）' ready
  if [[ -f compose.yaml ]]; then
    probe 'compose.yaml の設定' compose config --quiet
    if ready; then compose ps; fi
  else
    print '[未準備] アプリ側の compose.yaml がありません。Macの設定では解決できません。'
    result=1
  fi
  exit $result
fi

if [[ $action == setup ]]; then
  git --version || fail 'ターミナルで xcode-select --install を実行してください。'
  if [[ ! -d /Applications/Docker.app && ! -d "$HOME/Applications/Docker.app" ]] && ! command -v docker >/dev/null; then
    open 'https://docs.docker.com/desktop/setup/install/mac-install/' || true
    fail 'Docker Desktop を公式サイトからインストールし、起動後に再実行してください。'
  fi
fi
if [[ $action != stop ]] && ! ready; then
  open -a Docker || fail 'Docker Desktop をインストールして起動してください。'
  print 'Docker の起動を待っています。初回は画面の案内を確認してください。'
  for i in {1..60}; do
    if ready; then break; fi
    sleep 2
  done
fi
ready || fail 'Docker に接続できません。Docker Desktop の状態を確認してください。'
docker compose version || fail 'Docker Compose を確認してください。'
[[ -f compose.yaml ]] || fail 'Docker は利用可能です。アプリの起動にはリポジトリ直下の compose.yaml が必要です。'
if [[ $action == setup && -f .env.example && ! -e .env && ! -L .env ]]; then
  git check-ignore -q .env || fail '.env を .gitignore に追加してください。'
  (umask 077; set -C; cat .env.example > .env)
fi
case $action in
  stop) compose down; exit 0 ;;
  setup|rebuild) compose up -d --build ;;
  start) compose up -d ;;
  *) fail '操作が不明です。' ;;
esac
web=http://localhost:5173
api=http://localhost:8000/docs
print '画面とAPIの応答を確認しています。'
for i in {1..30}; do
  if curl -fsS --max-time 2 "$web/" >/dev/null 2>&1 && curl -fsS --max-time 2 "$api" >/dev/null 2>&1; then
    print "[OK] $web  |  $api"
    open "$web" || print 'ブラウザで上記URLを開いてください。'
    exit 0
  fi
  sleep 2
done
compose ps
fail '画面またはAPIが応答しません。リポジトリ直下で docker compose logs を確認してください。'
