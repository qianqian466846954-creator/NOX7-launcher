#!/bin/zsh
set -e
for m in main clean;do
 until test -s 核对/$m.log && grep -q '完成的合成' 核对/$m.log;do sleep 3;done
 nice -n 12 python3 -u 核对/encode.py "$m" > 核对/encode_$m.log 2>&1
 tail -4 核对/encode_$m.log
done
