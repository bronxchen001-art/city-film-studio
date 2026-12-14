set -eo pipefail
node intro.cjs 3840 | ffmpeg -v error -y -f image2pipe -framerate 30 -c:v mjpeg -i - -vf 'scale=in_color_matrix=bt601:out_color_matrix=bt709:in_range=full:out_range=tv,format=yuv420p' -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_videotoolbox -b:v 66000k -maxrate 92000k -g 30 -bf 0 -tag:v avc1 intro.mp4
