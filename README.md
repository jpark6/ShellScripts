# 🐚 Shell Scripts Collection

터미널/에디터 테마·폰트 변경, 시스템 관리 등 개인용 셸 스크립트 모음입니다.

## 📂 Scripts

### 🎨 테마 / 폰트 변경 (`change_*`)

fzf 로 목록을 고르고(fzf 가 없으면 `select`), 미리보기를 보면서 설정 파일에 바로 적용합니다.

| 스크립트 | 설명 |
| --- | --- |
| `change_alacritty_theme.sh` | Alacritty 테마 선택 (색상 미리보기) |
| `change_alacritty_random_theme.sh` | Alacritty 테마 랜덤 적용 |
| `change_ghostty_theme.sh` | Ghostty 테마 선택 (fixed / system dark·light / 변경 이력) |
| `change_ghostty_font.sh` | Ghostty 폰트 선택 (폰트 미리보기) |
| `change_nvim_lualine_theme.sh` | Neovim lualine 테마 선택 (미리보기) |
| `change_nvim_lualine_random_theme.sh` | Neovim lualine 테마 랜덤 적용 |
| `change_starship_theme.sh` | Starship preset 선택 (git/Node/Rust/Python 등 상황별 프롬프트 미리보기, 기존 설정 백업) |
| `change_wezterm_theme.sh` | WezTerm 색상 스킴 선택 |
| `change_wezterm_random_theme.sh` | WezTerm 색상 스킴 랜덤 적용 |
| `change_wezterm_font.sh` | WezTerm 폰트 선택 |
| `change_wezterm_random_font.sh` | WezTerm 폰트 랜덤 적용 |

### 🛠️ 시스템 / 유틸리티

| 스크립트 | 설명 |
| --- | --- |
| `arch_install_programs.sh` | zsh 플러그인 설치 및 dotfiles 심볼릭 링크 생성 |
| `del_old_files.sh` | N일 이상 수정되지 않은 파일 삭제 (삭제 목록 로그 저장) |
| `docker_image_total.sh` | Docker 이미지 총 용량 합산 |
| `kill_tmux_session.sh` | attach 되지 않은 tmux 세션 종료 |
| `scoop_list.sh` | 설치된 Scoop 앱 목록을 `scoop_list.txt` 로 저장 (zsh) |
| `update_scoop.sh` | Scoop 및 앱 전체 업데이트 + 로그 (zsh) |

## 🚀 Getting Started

### ⚙️ Prerequisites

- bash (일부 스크립트는 zsh), macOS / Linux / WSL
- [fzf](https://github.com/junegunn/fzf) — 선택 UI (없으면 `select` 로 대체)
- 스크립트별: `starship`, `ghostty`, `wezterm`, `alacritty`, `nvim`, `tmux`, `docker`, `scoop`
- 테마/폰트 스크립트는 `~/Repos/dotfiles` 경로의 설정 파일을 수정합니다.

### ▶️ Usage

```bash
git clone git@github.com:jpark6/ShellScripts.git
cd ShellScripts
./change_starship_theme.sh
```

### 🧹 Lint / Format

```bash
shellcheck *.sh
shfmt -i 2 -ci -w *.sh
```
