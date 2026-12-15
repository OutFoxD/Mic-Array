#!/bin/bash
for p in "$@"; do
  openscad -o stl/$p.stl -D "part=\"$p\"" mic_array_v5.scad > out/exp_$p.log 2>&1
  echo "$p fertig" >> out/export_done.txt
done
