#!/bin/bash

export exec="python3 $PWD/sadm_analyzer.py"
mkdir -p "$PWD/sadm_analyzer/test/"

export in_dir="$PWD/test/sadm_analyzer"
export out_dir="$PWD/sadm_analyzer/test/"

for sadm_file in "$in_dir"/*.wav; do
  stem=$(basename "$sadm_file" ".wav")
  out_file="$out_dir$stem.txt"
  echo infile: "$sadm_file"
  echo outfile: "$out_file"
  eval "$exec -i $sadm_file > $out_file"
done
