set -eo pipefail
swiftc -O Make.swift -o makeFilm
./makeFilm 3840 1 2>render.log | ffmpeg -v error -y -filter_threads 4 -f rawvideo -pixel_format bgra -video_size 3840x2160 -framerate 30 -i - -vf 'scale=out_color_matrix=bt709,format=yuv420p' -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_videotoolbox -b:v 72000k -maxrate 98000k -g 30 -bf 0 -tag:v avc1 main.mp4
