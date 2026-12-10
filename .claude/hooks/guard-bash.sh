#!/usr/bin/env bash
# Bash 명령 실행 전 위험한 명령을 막는 훅.
# exit 2 = 막기 (stderr 내용이 Claude에게 전달됨), exit 0 = 통과
# JSON 출력의 permissionDecision "ask" = 사용자에게 확인 받기

INPUT=$(cat)

# 명령어 꺼내기: jq → python3 순서로 시도. 둘 다 없으면 안전하게 막는다(fail-closed).
if command -v jq >/dev/null 2>&1; then
  CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty')
elif command -v python3 >/dev/null 2>&1; then
  CMD=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))')
else
  echo "훅이 명령을 읽지 못했어요 (jq 또는 python3 필요). 안전을 위해 막습니다." >&2
  exit 2
fi

block() { echo "막았어요: $1" >&2; exit 2; }
ask() {
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}\n' "$1"
  exit 0
}

# 1) rm 의 재귀+강제 삭제: -rf, -fr, -r -f, -Rf, --recursive --force 등 모든 형태
if printf '%s' "$CMD" | grep -Eq '(^|[;&|[:space:]])(sudo[[:space:]]+)?rm[[:space:]]'; then
  RM_PART=$(printf '%s' "$CMD" | grep -Eo '(^|[;&|[:space:]])(sudo[[:space:]]+)?rm[[:space:]][^;&|]*' | head -n 50)
  HAS_R=$(printf '%s' "$RM_PART" | grep -Eq '(^|[[:space:]])(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)([[:space:]]|$)' && echo 1)
  HAS_F=$(printf '%s' "$RM_PART" | grep -Eq '(^|[[:space:]])(-[a-zA-Z]*f[a-zA-Z]*|--force)([[:space:]]|$)' && echo 1)
  if [ -n "$HAS_R" ] && [ -n "$HAS_F" ]; then
    block "rm -rf 계열 명령은 쓸 수 없어요. 지울 파일을 하나씩 지정하거나 사용자에게 직접 실행을 부탁하세요."
  fi
fi

# 2) 디스크/시스템을 망가뜨리는 명령
printf '%s' "$CMD" | grep -Eq '(^|[;&|[:space:]])(mkfs(\.[a-z0-9]+)?|dd[[:space:]]+[^;&|]*of=/dev/)' \
  && block "디스크를 덮어쓰는 명령은 쓸 수 없어요."
printf '%s' "$CMD" | grep -Eq 'chmod[[:space:]]+(-R[[:space:]]+)?777[[:space:]]+/' \
  && block "루트 경로 권한을 777로 바꿀 수 없어요."

# 3) 인터넷에서 받은 스크립트를 바로 실행
printf '%s' "$CMD" | grep -Eq '(curl|wget)[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z)?sh' \
  && block "인터넷에서 받은 스크립트를 바로 실행할 수 없어요. 먼저 내용을 받아서 확인하세요."

# 4) 되돌리기 어려운 git 작업은 사용자에게 확인
printf '%s' "$CMD" | grep -Eq 'git[[:space:]]+push[^;&|]*(--force|[[:space:]]-f([[:space:]]|$))' \
  && ask "강제 푸시(force push)는 다른 사람 작업을 지울 수 있어요."
printf '%s' "$CMD" | grep -Eq 'git[[:space:]]+reset[[:space:]]+--hard' \
  && ask "git reset --hard 는 저장 안 한 변경을 지워요."
printf '%s' "$CMD" | grep -Eq 'git[[:space:]]+clean[[:space:]]+-[a-zA-Z]*f' \
  && ask "git clean 은 추적 안 하는 파일을 지워요."

# 5) DB를 통째로 지우는 SQL
printf '%s' "$CMD" | grep -Eiq '(drop[[:space:]]+(table|database|schema)|truncate[[:space:]]+table)' \
  && ask "테이블/DB 삭제 명령이 들어 있어요."

# 6) 비밀값 파일을 쉘로 읽기 (Read 도구 차단을 우회하는 경우)
printf '%s' "$CMD" | grep -Eq '(cat|less|more|head|tail|grep|cp|mv|source|\.)[[:space:]]+[^;&|]*\.env([[:space:]]|$|\.[a-zA-Z]+)' \
  && ! printf '%s' "$CMD" | grep -q '\.env\.example' \
  && block ".env 파일은 쉘로도 읽을 수 없어요. 필요한 값의 이름만 사용자에게 물어보세요."

exit 0
