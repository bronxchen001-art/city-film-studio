#!/bin/bash
set -eo pipefail
for src in ../原始底稿/*.png;do
 name=$(basename "$src")
 dest="../4K无字底稿/$name"
 if [ -s "$dest" ];then continue;fi
 echo "$name"
 ffmpeg -loglevel error -i "$src" -vf scale=1672:940:flags=lanczos -pix_fmt rgba -f rawvideo - | ./super | ffmpeg -loglevel error -f rawvideo -pix_fmt rgba -s 6688x3760 -i - -vf 'scale=3840:2160:flags=lanczos,format=rgb24' -frames:v 1 -compression_level 3 -y "$dest"
done
