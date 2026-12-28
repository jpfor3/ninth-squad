#!/bin/bash
# ./check.sh  -> script errors only
cd "$(dirname "$0")"; ./gd.sh --headless --import 2>&1 | grep -A2 "SCRIPT ERROR\|Parse Error"; ./gd.sh --headless --quit-after 30 2>&1 | grep -A3 "ERROR" | awk "!s[\$0]++" | head -40; echo checked
