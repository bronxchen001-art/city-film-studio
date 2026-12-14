set -eo pipefail
for f in intro.mp4 main.mp4; do echo "file $f"; done > concat.txt
ffmpeg -v error -y -f concat -safe 0 -i concat.txt -map 0:v -c:v copy full.mp4
for v in main full;do
 if test "$v" = "main";then
  a=6.5; o="../景德镇·一滴青花_纯正片13秒_4K.mp4";fil='volume=-2dB,afade=t=in:st=0:d=0.016'
 else
  a=0; o="../景德镇·一滴青花_完整版19.5秒_4K.mp4";fil='volume=-2dB'
 fi
 ffmpeg -v error -y -i "$v.mp4" -ss $a -i ../创作资料/*wav -map 0:v -map 1:a -af "$fil" -c:v copy -c:a aac -b:a 288k -movflags +faststart -metadata title="景德镇·一滴青花" -metadata comment="AI生成概念短片 · 开场界面为动画演绎 · 画面经超分及数字动画合成" "$o"
done
ffmpeg -v error -y -hwaccel videotoolbox -i "$o" -filter_threads 4 -vf scale=1920:1080:flags=bicubic -c:v h264_videotoolbox -b:v 15M -g 30 -c:a copy -movflags +faststart ../景德镇·一滴青花_速览1080p.mp4
