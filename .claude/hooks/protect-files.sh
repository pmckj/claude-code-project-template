#!/usr/bin/env bash
# Read/Edit/Write 전에 비밀값 파일과 잠금 파일을 지키는 훅.
INPUT=$(cat)
if command -v jq >/dev/null 2>&1; then
  FILE=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // empty')
  TOOL=$(printf '%s' "$INPUT" | jq -r '.tool_name // empty')
elif command -v python3 >/dev/null 2>&1; then
  FILE=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))')
  TOOL=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_name",""))')
else
  echo "훅이 파일 경로를 읽지 못했어요 (jq 또는 python3 필요). 안전을 위해 막습니다." >&2
  exit 2
fi

NAME=$(basename "$FILE")

# 비밀값 파일: 읽기/쓰기 모두 금지 (.env.example 은 허용)
case "$NAME" in
  .env.example) ;;
  .env|.env.*|*.pem|*.key|id_rsa|id_ed25519)
    echo "막았어요: $NAME 은(는) 비밀값 파일이라 열 수 없어요." >&2
    exit 2 ;;
esac

# 잠금 파일: 직접 수정 금지 (패키지 매니저로만 바꾼다)
if [ "$TOOL" != "Read" ]; then
  case "$NAME" in
    package-lock.json|yarn.lock|pnpm-lock.yaml|poetry.lock|Cargo.lock)
      echo "막았어요: $NAME 은(는) 직접 고치지 말고 패키지 매니저 명령으로 바꾸세요." >&2
      exit 2 ;;
  esac
fi
exit 0
