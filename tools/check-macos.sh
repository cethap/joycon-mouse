#!/bin/bash
# Checks the whole way from the engine to a real macOS window: clicks, double click, drag, other
# buttons, scrolling, and stepping aside for another mouse. It moves the pointer for 6 seconds.
set -euo pipefail
cd "$(dirname "$0")/.."; export PATH="$HOME/.blood/bin:$PATH"
target=; tmp=$(mktemp -d); trap 'kill $target 2>/dev/null || true; rm -rf "$tmp"' EXIT
swiftc -O tools/Target.swift -o "$tmp/target"
"${BLOOD:-blood}" build jcmouse.act.main -o "$tmp/act" >/dev/null
"$tmp/target" > "$tmp/log" & target=$!
until grep -q '^at ' "$tmp/log"; do sleep 0.1; done
sleep 0.5
read -r _ x y < "$tmp/log"
"$tmp/act" "$x" "$y" 2> "$tmp/act.log"
sleep 0.3
"${BLOOD:-blood}" build jcmouse.main -o "$tmp/jcmouse" >/dev/null
cp "$tmp/log" "$tmp/before"
"$tmp/act" "$x" "$y" crash; sleep 0.2; "$tmp/jcmouse" release; sleep 0.3
stuck=$(tail -n +"$(($(wc -l < "$tmp/before") + 1))" "$tmp/log" | grep ' L ' | paste -sd, -)
cp "$tmp/before" "$tmp/log"
cp "$tmp/log" "${KEEP:-/dev/null}" 2>/dev/null || true
fail=0
want() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: wanted [$2], got [$3]"; fail=1; fi; }
want "clicks and double click" "down L 1,up L 1,down L 1,up L 1,down L 2,up L 2,down L 1,up L 1" "$(grep ' L ' "$tmp/log" | paste -sd, -)"
want "other buttons" "down R,up R,down 2,up 2,down 3,up 3,down 4,up 4" "$(grep -E '^(down|up) (R|[0-9])' "$tmp/log" | paste -sd, -)"
want "drag goes right" yes "$(awk '/^drag/{if(!n++)a=$2; b=$2} END{print (n>20 && b-a>60)?"yes":"no " n " " b-a}' "$tmp/log")"
want "scroll goes up, by pixels" yes "$(awk '/^wheel/{s+=$2; if($3!="true")bad=1} END{print (s>200 && !bad)?"yes":"no " s}' "$tmp/log")"
want "another mouse wins" "yield true" "$(cat "$tmp/act.log")"
want "a button left pressed is let go of" "down L 1,up L 1" "$stuck"
exit $fail
