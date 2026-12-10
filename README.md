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

## 함께 설치되는 플러그인

`.claude/settings.json` 에 등록되어 있어서, 이 템플릿으로 만든 프로젝트를 처음 열면 설치하라고 안내가 뜬다 (폴더 신뢰 창을 수락한 뒤).

| 플러그인 | 만든 곳 | 하는 일 |
|---|---|---|
| `claude-code-setup@claude-plugins-official` | Anthropic 공식 | 프로젝트를 훑어보고 맞는 훅·스킬·에이전트·MCP를 추천 |
| `agent-skills@addy-agent-skills` | Addy Osmani | `/spec` `/plan` `/build` `/test` `/review` `/ship` 등 단계별 개발 명령어 |

- 둘 다 훅이 없어서 이 템플릿의 안전장치 훅과 충돌하지 않는다.
- agent-skills 는 세션마다 약 4천 토큰을 쓴다. 필요 없는 프로젝트에선 `settings.json` 의 `enabledPlugins` 에서 `false` 로 바꾼다.
- agent-skills 에도 `code-reviewer`, `security-auditor` 에이전트가 있다. 이 템플릿의 `.claude/agents/` 쪽이 프로젝트 전용이므로, 헷갈리면 "프로젝트의 code-reviewer 써줘"라고 말한다.
- `/build auto` 는 계획 한 번 승인 후 끝까지 자동으로 커밋까지 하므로 처음엔 `auto` 없이 쓴다.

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
