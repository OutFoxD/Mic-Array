#!/bin/bash
for n in "$@"; do
  openscad -D "part=\"none\"" -o $n.stl $n.scad > $n.log 2>&1
  python3 -c "
import trimesh,sys
try:
  m=trimesh.load('$n.stl'); print('$n', 'Volumen %.3f mm3' % abs(m.volume), 'Bounds', m.bounds.round(1).tolist())
except Exception as e: print('$n', 'leer/kein Schnitt' , e)
" >> results.txt 2>&1
done
