#!/bin/bash

# 미리보기용 샘플 프로젝트 생성 (git 변경/Node/Rust/Python). 이미 있으면 재사용
make_demo() {
  local root="${TMPDIR:-/tmp}/starship_preview_demo"
  if [[ ! -f "$root/.ready" ]]; then
    mkdir -p "$root"/{repo,node-app,rust-app,py-app}
    (
      cd "$root/repo" && git init -q -b main &&
        echo one >a.txt && echo two >b.txt && git add . &&
        git -c user.name=demo -c user.email=demo@example.com commit -qm init &&
        echo changed >>a.txt && echo new >c.txt && git rm -q --cached b.txt
    )
    echo '{"name":"demo","version":"1.0.0"}' >"$root/node-app/package.json"
    printf '[package]\nname = "demo"\nversion = "0.1.0"\n' >"$root/rust-app/Cargo.toml"
    echo 'print("hi")' >"$root/py-app/main.py"
    touch "$root/.ready"
  fi
  (cd "$root" && pwd -P)
}

# 프리셋 미리보기: preview_preset <프리셋 이름>
# 임시 설정 파일로 여러 상황(기본/git/Node 실패/Rust 소요시간/Python)의 실제 프롬프트를 렌더링
# (STARSHIP_SHELL이 있으면 zsh/bash용 %{ %} 감싸기가 붙으므로 해제)
preview_preset() {
  local tmp cols=${FZF_PREVIEW_COLUMNS:-60} root
  root=$(make_demo)
  tmp=$(mktemp -t starship_preset).toml
  starship preset "$1" >"$tmp" 2>/dev/null

  # scene <제목> <디렉터리> [starship prompt 옵션...]
  scene() {
    local title="$1" dir="$2"
    shift 2
    printf '\033[2m# %s\033[0m\n' "$title"
    (cd "$root/$dir" && env -u STARSHIP_SHELL HOME="$root" STARSHIP_CONFIG="$tmp" \
      starship prompt --terminal-width="$cols" "$@" 2>/dev/null)
    printf '\033[0m\n\n'
  }

  printf '\033[1m%s\033[0m\n\n' "$1"
  scene "기본 (홈)" "."
  scene "git: 수정/스테이징/untracked" "repo"
  scene "Node 프로젝트 · 명령 실패(exit 1)" "node-app" --status=1
  scene "Rust 프로젝트 · 5.2초 소요 · 백그라운드 작업 2개" "rust-app" --cmd-duration=5200 --jobs=2
  scene "Python 프로젝트" "py-app"
  rm -f "$tmp"
}

# fzf --preview 에서 재호출되는 미리보기 모드: $0 --preview <프리셋 이름>
if [[ "$1" == "--preview" ]]; then
  preview_preset "$2"
  exit 0
fi

STARSHIP_FILE="$HOME/.config/starship.toml"

# 현재 사용 가능한 preset 목록 가져오기
PRESETS=$(starship preset --list)

# 프리셋 목록이 비어있다면 종료
if [[ -z "$PRESETS" ]]; then
  echo "❌ starship preset 목록을 불러올 수 없습니다."
  exit 1
fi

# 현재 설정과 내용이 같은 프리셋 찾기 (starship.toml에는 프리셋 이름이 기록되지 않음)
CURRENT_PRESET=""
if [[ -f "$STARSHIP_FILE" ]]; then
  while IFS= read -r name; do
    if [[ "$(starship preset "$name" 2>/dev/null)" == "$(cat "$STARSHIP_FILE")" ]]; then
      CURRENT_PRESET="$name"
      break
    fi
  done <<<"$PRESETS"
fi

echo "$STARSHIP_FILE"
if [[ -f "$STARSHIP_FILE" ]]; then
  echo "현재 프리셋: ${CURRENT_PRESET:-(프리셋과 일치하지 않음)}"
else
  echo "현재 프리셋: (설정 파일 없음)"
fi

# fzf 또는 select로 preset 선택
if command -v fzf >/dev/null; then
  SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
  SELECTED=$(echo "$PRESETS" | fzf --preview "\"$SELF\" --preview {}" "--preview-window=right,60%" \
    --prompt="🌟 Current: ${CURRENT_PRESET:-none} 🌟 Select Starship Preset: ")
else
  echo "🌟 사용할 Starship preset을 선택하세요:"
  # shellcheck disable=SC2086
  select opt in $PRESETS; do
    SELECTED="$opt"
    break
  done
fi

# 선택한 preset이 비어있으면 종료
if [[ -z "$SELECTED" ]]; then
  echo "❌ 선택이 취소되었습니다."
  exit 1
fi

# 적용
echo "✅ '$SELECTED' 프리셋을 적용합니다..."

# 기존 설정이 프리셋과 다른 내용이면 덮어쓰기 전에 백업
if [[ -f "$STARSHIP_FILE" && -z "$CURRENT_PRESET" ]]; then
  cp "$STARSHIP_FILE" "$STARSHIP_FILE.bak"
  echo "💾 기존 설정을 $STARSHIP_FILE.bak 으로 백업했습니다."
fi

mkdir -p "$(dirname "$STARSHIP_FILE")"
# cat으로 덮어써서 심볼릭 링크 유지
starship preset "$SELECTED" | cat >"$STARSHIP_FILE"

echo "✨ Starship preset '$SELECTED' 이(가) 적용되었습니다!"
