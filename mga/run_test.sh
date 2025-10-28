#!/bin/bash
# Test Script to test MGA Muxer  and Demuxer Tools
# Executed from parent directory
mkdir -p "$PWD/mga/test/mga_muxer_out"
mkdir -p "$PWD/mga/test/mga_demuxer_out"

rm -fR $PWD/mga_muxer_out/* $PWD/mga/test/mga_demuxer_out/*

export muxer_exec="python3 $PWD/mga_muxer.py"
export demuxer_exec="python3 $PWD/mga_demuxer.py"

export muxer_out_dir="mga/test/mga_muxer_out"
export demuxer_out_dir="mga/test/mga_demuxer_out"

# Basic tests

eval "$muxer_exec -is test/skip.sadm.xml -ia test/10ch_Skip_16bit_30s.wav -om $muxer_out_dir/10ch_Skip_16bit_30s.mga -os $muxer_out_dir/10ch_Skip_16bit_30s.xml"
eval "$muxer_exec --compress -is test/skip.sadm.xml -ia test/10ch_Skip_16bit_30s.wav -om $muxer_out_dir/10ch_Skip_16bit_30s_gzip.mga -os $muxer_out_dir/10ch_Skip_16bit_30s_gzip.xml"
eval "$muxer_exec -is test/skip.sadm.xml -ia test/10ch_Skip_24bit_30s.wav -om $muxer_out_dir/514_24bit.mga -os $muxer_out_dir/514_24bit.xml"
eval "$muxer_exec --compress -is test/skip.sadm.xml -ia test/10ch_Skip_24bit_30s.wav -om $muxer_out_dir/514_24bit_gzip.mga -os $muxer_out_dir/514_24bit_gzip.xml"

# This checks failure with bad input XML
#eval "$muxer_exec -is test/bad.sadm.xml -ia test/10ch_Skip_24bit_30s.wav -om $muxer_out_dir/bad.mga"
# This checks for a bad wav file input
#eval "$muxer_exec -is test/skip.sadm.xml -ia test/skip.sadm.xml -om $muxer_out_dir/bad.mga"

eval "$demuxer_exec -im $muxer_out_dir/10ch_Skip_16bit_30s.mga -oa $demuxer_out_dir/10ch_Skip_16bit_30s.wav -os $demuxer_out_dir/10ch_Skip_16bit_30s_sadm"
eval "$demuxer_exec -im $muxer_out_dir/514_24bit.mga -oa $demuxer_out_dir/514_24bit.wav -os $demuxer_out_dir/514_24bit_sadm"
eval "$demuxer_exec -im $muxer_out_dir/10ch_Skip_16bit_30s_gzip.mga -oa $demuxer_out_dir/10ch_Skip_16bit_30s_gzip.wav -os $demuxer_out_dir/10ch_Skip_16bit_30s_gzip_sadm"
eval "$demuxer_exec -im $muxer_out_dir/514_24bit_gzip.mga -oa $demuxer_out_dir/514_24bit_gzip.wav -os $demuxer_out_dir/514_24bit_gzip_sadm"

# frame rate tests
eval "$muxer_exec -f 24 -is test/skip.sadm.xml -ia test/10ch_Skip_16bit_30s.wav -om $muxer_out_dir/10ch_Skip_16bit_30s_24fps.mga -os $muxer_out_dir/10ch_Skip_16bit_30s_24fps.xml"
eval "$muxer_exec -f 25 -is test/skip.sadm.xml -ia test/10ch_Skip_16bit_30s.wav -om $muxer_out_dir/10ch_Skip_16bit_30s_25fps.mga -os $muxer_out_dir/10ch_Skip_16bit_30s_25fps.xml"
eval "$muxer_exec -f 29.97 -is test/skip.sadm.xml -ia test/10ch_Skip_16bit_30s.wav -om $muxer_out_dir/10ch_Skip_16bit_30s_2997fps.mga -os $muxer_out_dir/10ch_Skip_16bit_30s_2997fps.xml"
eval "$muxer_exec -f 30 -is test/skip.sadm.xml -ia test/10ch_Skip_16bit_30s.wav -om $muxer_out_dir/10ch_Skip_16bit_30s_30fps.mga -os $muxer_out_dir/10ch_Skip_16bit_30s_30fps.xml"
eval "$muxer_exec -f 50 -is test/skip.sadm.xml -ia test/10ch_Skip_16bit_30s.wav -om $muxer_out_dir/10ch_Skip_16bit_30s_50fps.mga -os $muxer_out_dir/10ch_Skip_16bit_30s_50fps.xml"
eval "$muxer_exec -f 59.94 -is test/skip.sadm.xml -ia test/10ch_Skip_16bit_30s.wav -om $muxer_out_dir/10ch_Skip_16bit_30s_5994fps.mga -os $muxer_out_dir/10ch_Skip_16bit_30s_5994fps.xml"
eval "$muxer_exec -f 60 -is test/skip.sadm.xml -ia test/10ch_Skip_16bit_30s.wav -om $muxer_out_dir/10ch_Skip_16bit_30s_60fps.mga -os $muxer_out_dir/10ch_Skip_16bit_30s_60fps.xml"

eval "$demuxer_exec -im $muxer_out_dir/10ch_Skip_16bit_30s_24fps.mga -oa $demuxer_out_dir/10ch_Skip_16bit_30s_24fps.wav" -os $demuxer_out_dir/10ch_Skip_16bit_30s_24fps_sadm
eval "$demuxer_exec -im $muxer_out_dir/10ch_Skip_16bit_30s_25fps.mga -oa $demuxer_out_dir/10ch_Skip_16bit_30s_25fps.wav" -os $demuxer_out_dir/10ch_Skip_16bit_30s_25fps_sadm
eval "$demuxer_exec -im $muxer_out_dir/10ch_Skip_16bit_30s_2997fps.mga -oa $demuxer_out_dir/10ch_Skip_16bit_30s_2997fps.wav" -os $demuxer_out_dir/10ch_Skip_16bit_30s_2997fps_sadm
eval "$demuxer_exec -im $muxer_out_dir/10ch_Skip_16bit_30s_30fps.mga -oa $demuxer_out_dir/10ch_Skip_16bit_30s_30fps.wav" -os $demuxer_out_dir/10ch_Skip_16bit_30s_30fps_sadm
eval "$demuxer_exec -im $muxer_out_dir/10ch_Skip_16bit_30s_50fps.mga -oa $demuxer_out_dir/10ch_Skip_16bit_30s_50fps.wav" -os $demuxer_out_dir/10ch_Skip_16bit_30s_50fps_sadm
eval "$demuxer_exec -im $muxer_out_dir/10ch_Skip_16bit_30s_5994fps.mga -oa $demuxer_out_dir/10ch_Skip_16bit_30s_5994fps.wav" -os $demuxer_out_dir/10ch_Skip_16bit_30s_5994fps_sadm
eval "$demuxer_exec -im $muxer_out_dir/10ch_Skip_16bit_30s_60fps.mga -oa $demuxer_out_dir/10ch_Skip_16bit_30s_60fps.wav" -os $demuxer_out_dir/10ch_Skip_16bit_30s_60fps_sadm

# Pass /Fail checks

pass_num=0
fail_num=0


compare_wav_file () {
	sox $1 x.raw
	sox $2 y.raw
	export lenx=`wc -c x.raw | awk '{print $1}'`
	export leny=`wc -c y.raw | awk '{print $1}'`

	if (( $leny > $lenx )); then
		echo Failed - $2 is bigger than $1, $leny vs $lenx
		((fail_num++))
		return 1
	fi

	if (( ($lenx - $leny) > 60000 )); then
		echo Failed - $2 is much smaller than $1
		((fail_num++))
		return 1
	fi

	head -c $leny x.raw > z.raw

	if cmp z.raw y.raw; then
		echo Passed
		rm -f x.raw y.raw z.raw
		((pass_num++))
		return 0
	else
		echo Failed comparing $1 with $2
		rm -f x.raw y.raw z.raw
		((fail_num++))
		return 1
	fi
}

compare_sadm_file () {
	if diff $1 $2; then
		echo Passed
		((pass_num++))
		return 0
	else
		echo Failed comparing $1 with $2
		((fail_num++))
		return 1
	fi
}

# Basic tests

compare_wav_file test/10ch_Skip_16bit_30s.wav $demuxer_out_dir/10ch_Skip_16bit_30s.wav
compare_sadm_file $muxer_out_dir/10ch_Skip_16bit_30s.xml $demuxer_out_dir/10ch_Skip_16bit_30s_sadm/00-00-00.00000.xml

compare_wav_file test/10ch_Skip_16bit_30s.wav $demuxer_out_dir/10ch_Skip_16bit_30s_gzip.wav
compare_sadm_file $muxer_out_dir/10ch_Skip_16bit_30s_gzip.xml $demuxer_out_dir/10ch_Skip_16bit_30s_gzip_sadm/00-00-00.00000.xml

compare_wav_file test/10ch_Skip_24bit_30s.wav $demuxer_out_dir/514_24bit.wav
compare_sadm_file $muxer_out_dir/514_24bit.xml $demuxer_out_dir/514_24bit_sadm/00-00-00.00000.xml

compare_wav_file test/10ch_Skip_24bit_30s.wav $demuxer_out_dir/514_24bit_gzip.wav
compare_sadm_file $muxer_out_dir/514_24bit_gzip.xml $demuxer_out_dir/514_24bit_gzip_sadm/00-00-00.00000.xml

# Frame rate tests

compare_wav_file test/10ch_Skip_16bit_30s.wav $demuxer_out_dir/10ch_Skip_16bit_30s_24fps.wav
compare_sadm_file $muxer_out_dir/10ch_Skip_16bit_30s_24fps.xml $demuxer_out_dir/10ch_Skip_16bit_30s_24fps_sadm/00-00-00.00000.xml

compare_wav_file test/10ch_Skip_16bit_30s.wav $demuxer_out_dir/10ch_Skip_16bit_30s_25fps.wav
compare_sadm_file $muxer_out_dir/10ch_Skip_16bit_30s_25fps.xml $demuxer_out_dir/10ch_Skip_16bit_30s_25fps_sadm/00-00-00.00000.xml

compare_wav_file test/10ch_Skip_16bit_30s.wav $demuxer_out_dir/10ch_Skip_16bit_30s_2997fps.wav
compare_sadm_file $muxer_out_dir/10ch_Skip_16bit_30s_2997fps.xml $demuxer_out_dir/10ch_Skip_16bit_30s_2997fps_sadm/00-00-00.00000.xml

compare_wav_file test/10ch_Skip_16bit_30s.wav $demuxer_out_dir/10ch_Skip_16bit_30s_30fps.wav
compare_sadm_file $muxer_out_dir/10ch_Skip_16bit_30s_30fps.xml $demuxer_out_dir/10ch_Skip_16bit_30s_30fps_sadm/00-00-00.00000.xml

compare_wav_file test/10ch_Skip_16bit_30s.wav $demuxer_out_dir/10ch_Skip_16bit_30s_50fps.wav
compare_sadm_file $muxer_out_dir/10ch_Skip_16bit_30s_50fps.xml $demuxer_out_dir/10ch_Skip_16bit_30s_50fps_sadm/00-00-00.00000.xml

compare_wav_file test/10ch_Skip_16bit_30s.wav $demuxer_out_dir/10ch_Skip_16bit_30s_5994fps.wav
compare_sadm_file $muxer_out_dir/10ch_Skip_16bit_30s_5994fps.xml $demuxer_out_dir/10ch_Skip_16bit_30s_5994fps_sadm/00-00-00.00000.xml

compare_wav_file test/10ch_Skip_16bit_30s.wav $demuxer_out_dir/10ch_Skip_16bit_30s_60fps.wav
compare_sadm_file $muxer_out_dir/10ch_Skip_16bit_30s_60fps.xml $demuxer_out_dir/10ch_Skip_16bit_30s_60fps_sadm/00-00-00.00000.xml

echo "Number of passes: " $pass_num
echo "Number of failures: " $fail_num
if [ $fail_num -eq "0" ]; then
	echo "Overall Result: Pass"
	exit 0
else
	echo "Overall Result: Fail"
	exit 1
fi

