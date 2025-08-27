#!/usr/bin/env python3
# ****************************************************************************
# *
# *
# * Copyright (c) 2024 Dolby International AB.
# * All rights reserved.

# * Redistribution and use in source and binary forms, with or without
# * modification, are permitted provided that the following conditions are
# * met:
# *
# * 1. Redistributions of source code must retain the above copyright
# *    notice, this list of conditions and the following disclaimer.
# *
# * 2. Redistributions in binary form must reproduce the above copyright
# *    notice, this list of conditions and the following disclaimer in
# *    the documentation and/or other materials provided with the
# *    distribution.
# *
# * 3. Neither the name of the copyright holder nor the names of its
# *    contributors may be used to endorse or promote products derived
# *    from this software without specific prior written permission.
# *
# * NO EXPRESS OR IMPLIED LICENSES TO ANY PARTY'S PATENT RIGHTS ARE GRANTED
# * BY THIS LICENSE. THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND
# * CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING,
# * BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
# * FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
# * HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
# * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
# * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
# * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
# * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
# * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
# * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
# *
# ******************************************************************************

import argparse
import sys
import os
import subprocess
import soundfile as sf
import time
import mga.mga_file
import numpy as np
import math

__version__ = 'v0.9.4'


def get_cmd_stdio(args):
    run_output = subprocess.run(args, stdout=subprocess.PIPE)
    text = str(run_output.stdout.decode("utf-8"))
    text = text.replace('\\n', '\n')
    text = text.replace('\\r', '\r')
    text = text.replace('\\t', '\t')
    return text


#        0                   1                   2                   3
#    0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1
#   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
#   |   identifier  |                     length                    |
#   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
#   |               | S-ADM PL Tag  |      length (BER encoded)     |
#   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
#   :                             ....                              |
#   +=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+=+
#   |   version     |     format    |
#   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+


frame_sizes = [(24, [2000]), (25, [1920]),
               (29.97, [1602, 1601, 1602, 1601, 1602]),
               (30, [1600]), (50, [960]),
               (59.94, [801, 801, 801, 801, 800]),
               (60, [800])]


def sadm_frame_compare(sadm_frame1, sadm_frame2):
    lines1 = sadm_frame1.splitlines()
    lines2 = sadm_frame2.splitlines()
    if len(lines1) != len(lines2):
        return True


def convert_bytes_to_24bit_np_array(ab, channels):
    num_frames = math.floor(len(ab) / (3 * channels))
    if num_frames == 0:
        return None
    output_array = np.empty([num_frames, channels], dtype='int32')
    bc = 0
    with np.nditer(output_array, op_flags=['readwrite']) as it:
        for sample in it:
            # Little Endian as per ST382
            sample[...] = int.from_bytes(ab[bc:bc+3], byteorder='little', signed=True) << 8
            bc = bc + 3
    return output_array


def main():
    parser = argparse.ArgumentParser(description='Metadata Guided Audio (MGA) Demuxer')
    parser.add_argument('-im', '--input_mga_file', type=argparse.FileType('r'),
                        default='input_mga.mga', help='MGA filename for input (default: %(default)s)')
    parser.add_argument('-oa', '--output_audio_wav', type=argparse.FileType('w'),
                        default='mga_demux_out.wav', help='Audio wav filename for output (default: %(default)s)')
    parser.add_argument('-os', '--output_sadm_xml_folder', type=str,
                        default='mga_demux_out', help='Folder name to write SADM XML files (default: %(default)s)')
    parser.add_argument('--debug', action='store_const', const=True,
                        default=False, help='Enables debug mode (default: %(default)s)')
    args = parser.parse_args()

    if args.input_mga_file is None:
        raise ValueError('Error: no intput MGA filename')

    filename = args.input_mga_file.name
    mga_file = mga.mga_file.MGAFile(filename, 'r')

    mga_file_info = mga_file.get_info()
    if mga_file_info is None:
        raise Exception('Error: Input MGA file is invalid')

    if mga_file_info.bits_per_sample == 16:
        mga_audio_subtype = 'PCM_16'
    elif mga_file_info.bits_per_sample == 24:
        mga_audio_subtype = 'PCM_24'
    else:
        raise Exception('Error: Audio in MGA file uses an unsupported bit depth, only 16 & 24 bit supported')

    if args.output_audio_wav is None:
        raise ValueError('Error: no intput MGA filename')
    try:
        audio_wav_file = sf.SoundFile(args.output_audio_wav.name, 'w', mga_file_info.samplerate,
                                      mga_file_info.channels, mga_audio_subtype, 'LITTLE',
                                      'WAV')  # little endian wave file
    except sf.SoundFileError as e:
        raise sf.SoundFileError("Error: Unable to open audio output file", e, e.args)

    if not os.path.exists(args.output_sadm_xml_folder):
        os.mkdir(args.output_sadm_xml_folder)

    last_sadm_xml_frame = ''
    print("Reading ", filename, '...')
    start_time = time.time()
    frame_no = 1
    while not mga_file.eof():
        # Update S-ADM frame counter and update (compress) metadata payload for this frame
        time_code = mga_file.get_time_code()
        # time code typically uses colon as seperator which won't work in a filename
        time_code_no_colon = time_code.replace(':', '-')
        audio_frame_bytes, sadm_xml_frames = mga_file.read()

        # Check to see if the S-ADM we have is a new one
        # If so create a new file in folder
        for sadm_xml in sadm_xml_frames:
            if sadm_frame_compare(sadm_xml, last_sadm_xml_frame):
                output_xml_file_name = os.path.join(args.output_sadm_xml_folder, time_code_no_colon + '.xml')
                f = open(output_xml_file_name, 'wb')
                f.write(sadm_xml)
                f.close()
                last_sadm_xml_frame = sadm_xml

        if len(audio_frame_bytes) > 0:
            if mga_file_info.bits_per_sample == 16:
                audio_frame = np.frombuffer(audio_frame_bytes, dtype=np.dtype(np.int16).newbyteorder('<'))
                audio_frame = audio_frame.reshape(int(len(audio_frame_bytes) / (2 * mga_file_info.channels)), mga_file_info.channels)
            elif mga_file_info.bits_per_sample == 24:
                audio_frame = convert_bytes_to_24bit_np_array(audio_frame_bytes, mga_file_info.channels)
            else:
                raise Exception('Error: Audio in MGA file uses an unsupported bit depth, only 16 & 24 bit supported')
            if audio_frame is None:
                raise Exception('Error: Bad Audio frame detected')
            else:
                audio_wav_file.write(audio_frame)

        # print progress
        percent_complete = (mga_file.get_bytes_processed() / mga_file_info.file_size) * 100
        time_elapsed = time.time() - start_time
        time_remaining = ((100 - percent_complete) / percent_complete) * time_elapsed
        time_remaining_str = time.strftime("%H:%M:%S", time.gmtime(time_remaining))
        sys.stdout.write("\rCompleted " + str(int(percent_complete)) + "%,  Time Remaining " + time_remaining_str)
        frame_no = frame_no + 1
    if args.debug:
        mga_file.print_debug()
    mga_file.close()
    audio_wav_file.close()
    print("\nMGA File successfully demuxed")


if __name__ == '__main__':
    main()
