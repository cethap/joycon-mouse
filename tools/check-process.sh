#!/bin/bash
# Checks how the program lives and dies: one copy only, revived when killed, clean on signals.
set -uo pipefail
cd "$(dirname "$0")/.."; export PATH="$HOME/.blood/bin:$PATH"
tmp=$(mktemp -d); export JCMOUSE_HOME="$tmp/home"
"${BLOOD:-blood}" build jcmouse.main -o "$tmp/jcmouse" >/dev/null || exit 1
fail=0; boss=
trap 'kill -9 $boss 2>/dev/null; pkill -9 -f "$tmp/jcmouse" 2>/dev/null; rm -rf "$tmp"' EXIT
want() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: wanted [$2], got [$3]"; fail=1; fi; }
child() { pgrep -P "$boss" | head -1; }
start() { "$tmp/jcmouse" 2> "$tmp/log" & boss=$!; for _ in $(seq 50); do [ "$(grep -c 'ready' "$tmp/log")" -ge 1 ] && return; sleep 0.1; done; }
gone() { for _ in $(seq 30); do pgrep -f "$tmp/jcmouse" >/dev/null || { echo yes; return; }; sleep 0.1; done; echo no; }

start; first=$(child)
sleep 0.3; want "it says it is running" 1 "$(grep -c '"running":true' "$JCMOUSE_HOME/status.json")"
"$tmp/jcmouse" work 2>/dev/null; want "a second copy is refused" 2 $?
kill -9 "$first"; sleep 1.5
second=$(child)
want "killed, it comes back" yes "$([ -n "$second" ] && [ "$second" != "$first" ] && echo yes || echo no)"
kill -TERM "$boss"; wait "$boss"; want "stops when asked" 0 $?
want "it says it is off" 1 "$(grep -c '"running":false' "$JCMOUSE_HOME/status.json")"
want "and leaves nobody behind" yes "$(gone)"

start; kill -9 "$boss"; wait "$boss" 2>/dev/null
want "without its keeper, the mouse stops by itself" yes "$(gone)"

start; kill -INT "$(child)"; wait "$boss"; want "Ctrl-C ends both" 0 $?
echo '{"speed": "fast"' > "$JCMOUSE_HOME/config.json"
start; want "a broken settings file does not stop it" 1 "$(grep -c 'usual settings' "$tmp/log")"
kill -TERM "$boss"; wait "$boss"
"$tmp/jcmouse" set speed 1.5 >/dev/null; want "a setting can be changed" 1 "$(grep -c '"speed":1.5' "$JCMOUSE_HOME/config.json")"
"$tmp/jcmouse" set nothing 1 2>/dev/null; want "an unknown setting is refused" 64 $?
exit $fail
