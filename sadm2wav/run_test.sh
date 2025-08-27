#!/bin/bash

export exec="python3 $PWD/sadm2wav.py"
mkdir -p "$PWD/sadm2wav/test/"

export in_dir="$PWD/test"
export out_dir="$PWD/sadm2wav/test/"


# First attempt should fail
eval "$exec -debug -i $in_dir/skip.sadm.xml -o $out_dir/skip.sadm.wav -nozip -f 25 -t 5"
# Now try with zip
eval "$exec -i $in_dir/skip.sadm.xml -o $out_dir/skip.sadm.wav -g $out_dir/skip_gzipped.xml.gz -f 25 -t 10.5"
# Single pres case which is small enough to work without gzip
eval "$exec -i $in_dir/single_pres.sadm.xml -o $out_dir/single_pres.nozip.sadm.wav -nozip -f 25 -t 5.2"
