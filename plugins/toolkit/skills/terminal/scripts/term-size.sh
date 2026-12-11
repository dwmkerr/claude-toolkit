#!/usr/bin/env bash
# Prints the size of the terminal pane the agent is answering in, and how many
# rows a response can use. Best effort: always prints one line and exits 0.
#
# Usage: term-size.sh [--reserve N]
# Output: cols=100 rows=57 budget=45 source=tmux
#
# The reserve is the rows kept free for the harness UI (input box, status
# lines) and a paragraph-length reply from the user. Set it with --reserve or
# TERM_SIZE_RESERVE. The default is 12.

reserve="${TERM_SIZE_RESERVE:-12}"
while [ $# -gt 0 ]; do
  case "$1" in
    --reserve) reserve="${2:-}"; shift 2 2>/dev/null || shift ;;
    --reserve=*) reserve="${1#*=}"; shift ;;
    *) shift ;;
  esac
done

is_num() { case "$1" in ''|*[!0-9]*) return 1 ;; *) [ "$1" -gt 0 ] ;; esac; }
is_num "${reserve}" || [ "${reserve}" = "0" ] || reserve=12

cols=""
rows=""
source=""

# The agent's shell has no TTY, so tmux is the only source that knows the real
# pane size. Target TMUX_PANE so we measure the agent's pane, not whichever
# pane is active in the session.
if [ -z "${source}" ] && [ -n "${TMUX:-}" ] && command -v tmux >/dev/null 2>&1; then
  if [ -n "${TMUX_PANE:-}" ]; then
    size="$(tmux display-message -p -t "${TMUX_PANE}" '#{pane_width} #{pane_height}' 2>/dev/null)"
  else
    size="$(tmux display-message -p '#{pane_width} #{pane_height}' 2>/dev/null)"
  fi
  read -r c r <<< "${size}"
  if is_num "${c}" && is_num "${r}"; then cols="${c}"; rows="${r}"; source="tmux"; fi
fi

if [ -z "${source}" ]; then
  size="$( (stty size < /dev/tty) 2>/dev/null)"
  read -r r c <<< "${size}"
  if is_num "${c}" && is_num "${r}"; then cols="${c}"; rows="${r}"; source="stty"; fi
fi

# Without a terminal, tput falls back to terminfo defaults (80x24), which look
# real but are not, so only trust it when stderr is a terminal.
if [ -z "${source}" ] && [ -t 2 ] && command -v tput >/dev/null 2>&1; then
  c="$(tput cols 2>/dev/null)"
  r="$(tput lines 2>/dev/null)"
  if is_num "${c}" && is_num "${r}"; then cols="${c}"; rows="${r}"; source="tput"; fi
fi

if [ -z "${source}" ] && is_num "${COLUMNS:-}" && is_num "${LINES:-}"; then
  cols="${COLUMNS}"; rows="${LINES}"; source="env"
fi

if [ -z "${source}" ]; then
  cols=100; rows=40; source="default (a guess, no terminal found)"
fi

budget=$(( rows - reserve ))
[ "${budget}" -lt 5 ] && budget=5

echo "cols=${cols} rows=${rows} budget=${budget} source=${source}"
exit 0
