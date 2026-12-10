# Claude Code 프로젝트 템플릿

새 프로젝트를 시작할 때 이 폴더 내용을 프로젝트 맨 위에 복사해서 쓰는 기본 세트.

## 구조

```
your-project/
├── CLAUDE.md                  ← 모두가 쓰는 기본 지시 (짧게!)
├── CLAUDE.local.md.example    ← 나만 쓰는 메모 예시 (이름 바꿔서 사용, git 제외)
├── .mcp.json                  ← 외부 도구 연결 (처음엔 비어 있음)
├── .mcp.json.example          ← 노션 등 연결 예시 (토큰은 ${환경변수}로)
├── .gitignore                 ← 개인 설정·비밀값 제외
└── .claude/
    ├── settings.json          ← 권한 + 훅 연결 (팀 공용)
    ├── rules/
    │   ├── code-style.md      ← src 코드 만질 때만 켜짐
    │   └── testing.md         ← 테스트 파일 만질 때만 켜짐
    ├── skills/
    │   ├── deploy/SKILL.md    ← /deploy 로 직접 부를 때만 실행
    │   └── new-feature/SKILL.md ← 새 기능 요청 시 자동: 계획→구현→테스트→리뷰
    ├── agents/
    │   ├── code-reviewer.md   ← 구현 끝나면 리뷰 (코드 수정 안 함)
    │   └── security-auditor.md← 로그인·결제·입력 처리 점검
    └── hooks/
        ├── guard-bash.sh      ← 위험한 쉘 명령 차단/확인
        └── protect-files.sh   ← .env·키 파일·lock 파일 보호
```

## 원본 자료 대비 고친 점

| 원본 | 고친 점 |
|---|---|
| `paths: "src/*/.{ts,tsx}"` | `src/**/*.{ts,tsx}` 로 수정 (원본은 거의 매칭 안 됨) |
| `$CLAUDEPROJECTDIR` | `$CLAUDE_PROJECT_DIR` 로 수정 (원본은 훅이 조용히 실패) |
| `grep "rm -rf"` 만 검사 | `-fr`, `-r -f`, `-Rf`, `--recursive --force`, `sudo` 모두 차단 |
| jq 없으면 그냥 통과 | jq → python3 순으로 시도, 둘 다 없으면 **막음** |
| `Read(.env)` 만 차단 | `cat .env` 같은 쉘 우회, Edit/Write 도 차단 |
| 막기만 있음 | force push, `reset --hard`, `DROP TABLE` 은 **사용자 확인(ask)** |
| — | lock 파일 직접 수정 금지, `curl ... \| bash` 차단 |

## 쓰는 법

1. 이 폴더 내용을 새 프로젝트 맨 위에 복사
2. `CLAUDE.md` 의 `[ ]` 부분을 프로젝트에 맞게 바꾸기 (또는 Claude에게 "CLAUDE.md 채워줘")
3. `chmod +x .claude/hooks/*.sh` (복사하면서 실행 권한이 빠졌을 때)
4. `jq` 설치 권장: 맥은 `brew install jq` (없어도 python3 로 동작)
5. Claude Code 에서 `/status`, `/hooks` 로 설정이 읽혔는지 확인

## 키워 가는 순서

1. 같은 실수를 두 번 하면 → `rules/` 에 한 줄
2. 같은 절차를 세 번 설명하면 → `skills/` 로
3. 꼭 막아야 할 게 생기면 → `hooks/` 에 추가
4. 따로 맡길 일이 생기면 → `agents/` 에 추가

개인 취향(답변 언어 등)은 프로젝트가 아니라 `~/.claude/CLAUDE.md` 에 두면 모든 프로젝트에 적용된다.

## Claude에게 시작을 부탁할 때

> "이 템플릿 저장소로 새 프로젝트 시작해줘: [저장소 주소]. 프로젝트는 [무엇]이고 스택은 [무엇]이야.
> CLAUDE.md 채우고, 스택에 맞게 rules·settings 권한·deploy 스킬을 고쳐줘."
