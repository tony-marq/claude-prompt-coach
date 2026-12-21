# prompt-coach

프롬프트를 보낼 때마다 Claude가 그 프롬프트를 Jun이 AI 에이전트에게 쓰는 방식으로 다듬어 먼저 보여 주고, 다듬은 프롬프트를 기준으로 작업하게 하는 Claude Code plugin입니다. 근거는 Nodboard artifact "How Jun works with AI agents"입니다(2026년 9월 29일 ~ 12월 18일에 Jun이 입력한 프롬프트 1,291개에서 뽑은 습관 14가지).

## 동작

1. **UserPromptSubmit hook**: 직접 입력한 프롬프트마다 짧은 지시문을 컨텍스트에 넣습니다.
2. Claude는 답변 맨 위에 **다듬은 프롬프트**를 인용 블록으로 보여 줍니다. 입력한 언어로 쓰고, 의도와 표현은 그대로 둔 채 작업에 맞는 습관만 더합니다. 대상과 기준, 참고할 완성물, 평가와 방향, 시안 비교, 초안만 쓰고 보내지 않기, 주장 검증, 병렬 작업, "완료"의 기준 같은 것들입니다. 사실, 이름, 숫자는 지어내지 않습니다.
3. 그 아래 **필요한 정보**에는 Claude가 코드, 문서, 이전 대화, 메모리에서 스스로 찾을 수 없고 결과를 바꾸는 것만 적습니다. 막히는 항목이 있으면 묻고 멈추고, 없으면 "없음"이나 쓸 가정을 적고 진행합니다.
4. 이후 작업은 다듬은 프롬프트를 입력한 것처럼 진행합니다.

"응", "그걸로 가" 같은 짧은 답은 한 줄로만 다듬고 묻지 않습니다.

Claude Code의 hook은 입력한 글자 자체를 바꿀 수 없습니다. 그래서 다듬은 프롬프트는 Claude가 답변 맨 위에 보여 주는 방식입니다.

## 건너뛰는 경우

- 대화형 세션이 아닐 때 (`claude -p`, SDK 등). 자동 실행이 질문 때문에 멈추지 않도록 합니다.
- `/`로 시작하는 명령, `!` 셸 입력
- `/loop`, 예약 작업이 보낸 프롬프트, 다른 세션이나 에이전트가 보낸 메시지

## 요구 사항

- `jq` (없으면 아무것도 하지 않습니다)
- `bash`

## 설치

```
/plugin marketplace add tony-marq/claude-prompt-coach
/plugin install prompt-coach@claude-prompt-coach
```

터미널에서는 다음과 같습니다.

```
claude plugin marketplace add tony-marq/claude-prompt-coach
claude plugin install prompt-coach@claude-prompt-coach
```

설치 후 새 세션부터 적용됩니다. 비공개 repo이므로 GitHub 인증이 필요합니다(`gh auth login` 후 `gh auth setup-git`).

같은 hook을 `~/.claude/settings.json`에 직접 등록해 쓰고 있었다면, 두 번 실행되지 않도록 그 항목을 지워 주세요.

## 업데이트

```
claude plugin marketplace update claude-prompt-coach
claude plugin update prompt-coach@claude-prompt-coach
```

새 세션부터 적용됩니다.

## 끄기와 켜기

```
touch ~/.claude/prompt-coach.off   # 끄기
rm ~/.claude/prompt-coach.off      # 다시 켜기
```

hook이 프롬프트마다 이 파일을 확인하므로 다음 메시지부터 바로 적용됩니다. `CLAUDE_CONFIG_DIR`을 쓰면 그 디렉터리 아래의 파일을 봅니다. plugin을 아예 끄려면 `claude plugin disable prompt-coach@claude-prompt-coach`를 씁니다.

## 참고

- 모델을 따로 부르지 않습니다. 지시문만 넣으므로 추가 비용은 프롬프트마다 지시문 길이(약 2,300자)만큼의 입력 토큰입니다.
- 지시문 안의 제목("다듬은 프롬프트", "필요한 정보")은 한국어로 고정되어 있습니다.
