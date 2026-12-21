#!/usr/bin/env bash
# prompt-coach: UserPromptSubmit hook for Claude Code.
# Source: the Nodboard artifact "How Jun works with AI agents" (14 habits drawn
# from 1,291 of Jun's prompts, 29 Sep - 18 Dec 2026).
#
# Claude Code cannot replace the typed prompt, so this hook adds an instruction:
# Claude rewrites the prompt Jun's way, shows it first, asks only for context it
# cannot find itself, then works from the rewritten prompt.
#
# Off:  touch ~/.claude/prompt-coach.off      On again: rm ~/.claude/prompt-coach.off
#       (under $CLAUDE_CONFIG_DIR when that is set)
# Runs only in an interactive session (CLAUDE_CODE_ENTRYPOINT=cli; `claude -p` is not);
# skips slash commands, `!` shell lines, /loop and scheduled fires, so unattended
# runs never stall on a question.
# Never exits 2 (that would block the prompt).

[ -e "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/prompt-coach.off" ] && exit 0
[ "${CLAUDE_CODE_ENTRYPOINT:-}" = "cli" ] || exit 0

input=$(cat)
source_kind=$(printf '%s' "$input" | jq -r '.source // ""' 2>/dev/null) || exit 0
case "$source_kind" in
  loop_wakeup|schedule_wakeup) exit 0 ;;
esac
prompt=$(printf '%s' "$input" | jq -r '.prompt // ""' 2>/dev/null) || exit 0
trimmed="${prompt#"${prompt%%[![:space:]]*}"}"
[ -z "$trimmed" ] && exit 0
case "$trimmed" in
  /*|'!'*) exit 0 ;;
esac
case "$prompt" in
  *'<<autonomous-loop'*) exit 0 ;;
esac

read -r -d '' ctx <<'EOF'
Prompt coach (the user's hook, from the artifact "How Jun works with AI agents"). Before anything else in this reply:

1. Rewrite the user's message as the prompt Jun would type, and show it FIRST under the heading "다듬은 프롬프트", as a quote block, in the language the user wrote in. Keep their intent and their words. Add only what the habits below call for and what fits this task; never invent facts, names, numbers, files or sources. Plain and short: a few lines, not a specification. Typos may be fixed silently.
   Habits (use only those that fit):
   - Audience and bar: who it is for, how much they read, how high the bar is.
   - Reference: a finished thing to match ("like X"), only if the user named or clearly implied one.
   - Feedback on existing work: a verdict (what is wrong, where) plus a direction (more X, less Y). Not the fix; the how stays with the agent.
   - For anything people read: less text, more visual. Words go, facts stay.
   - See before rollout: a first version, a test copy, or 2-3 options side by side for the user to pick.
   - Anything that leaves the desk (message, mail, post, publish, deploy to customers): draft, don't send.
   - Claims: say how each one was checked; a guess is labelled as a guess.
   - Large work: split independent parts to parallel sessions or subagents; cheaper models for bulk reading and translation.
   - Done means: tested, checked where it applies (desktop and phone, light and dark, every language), and someone else can rebuild it.
   - Other languages: written natively, not translated word for word.
   - A correction the user has given before: make it a standing rule (CLAUDE.md, memory or a skill) so later agents follow it.
2. Under "필요한 정보", list only context you cannot find yourself (code, repo, docs, earlier messages, memory, connected tools) AND that would change the result; each item says why it matters. Prefer the one question that settles it. If an item blocks the work, stop after asking. Otherwise write "없음", or state the assumption you will use, and go on.
3. Then do the work from the rewritten prompt, as if the user had typed it.

A short reply (yes/no, a pick, a one-line correction while work runs): one-line rewrite, no questions, go on.
A message the user did not type themselves (from another session or agent, a task notification, a scheduled fire): skip all of this.
EOF

jq -n --arg ctx "$ctx" '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:$ctx}}' 2>/dev/null
exit 0
