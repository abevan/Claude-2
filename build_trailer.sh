#!/bin/bash
# Assembly script: "4TH OF JULY BOIS" deadpan teaser (9:16, <30s)
# Source: 4thofJuly.mp4 (3840x2160 @60fps, 81.8s)
set -euo pipefail
cd "$(dirname "$0")"
S=4thofJuly.mp4
OUT=segments
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf
mkdir -p "$OUT"

# Common output format for every segment so concat is seamless
VOPTS="-r 30 -c:v libx264 -preset medium -crf 18 -pix_fmt yuv420p"
AOPTS="-c:a aac -b:a 192k -ar 44100 -ac 2"

clip () { # name ss dur cropx extra_vf
  local name=$1 ss=$2 dur=$3 x=$4 extra=${5:-null}
  ffmpeg -v error -y -ss "$ss" -t "$dur" -i "$S" \
    -vf "crop=1215:2160:${x}:0,scale=1080:1920,${extra},fps=30,setsar=1" \
    -af "aresample=44100,pan=stereo|c0=c0|c1=c1" \
    $VOPTS $AOPTS "$OUT/$name.mp4"
}

card () { # name dur text fontsize
  local name=$1 dur=$2 text=$3 size=${4:-64}
  ffmpeg -v error -y -f lavfi -i "color=c=black:s=1080x1920:r=30:d=$dur" \
    -f lavfi -i "anullsrc=r=44100:cl=stereo" -t "$dur" \
    -vf "drawtext=fontfile=$FONT:text='$text':fontcolor=white:fontsize=$size:x=(w-text_w)/2:y=(h-text_h)/2" \
    -shortest $VOPTS $AOPTS "$OUT/$name.mp4"
}

# 01 — cold open: aerial LA at golden hour (source super fades out by 2.3s)
clip 01_aerial 2.3 2.2 1312

# 02 — "THIS SUMMER."
card 02_card 1.2 'T H I S   S U M M E R.'

# 03 — the fireworks box goes in the trunk
clip 03_box 6.0 2.6 2100

# 04 — "FOUR MEN."
card 04_card 1.2 'F O U R   M E N.'

# 05 — bucket hat, 0.5x slow-mo for mock drama
ffmpeg -v error -y -ss 16.5 -t 1.1 -i "$S" \
  -vf "crop=1215:2160:1000:0,scale=1080:1920,setpts=2*PTS,fps=30,setsar=1" \
  -af "aresample=44100,atempo=0.5,volume=0.4" \
  $VOPTS $AOPTS "$OUT/05_hat.mp4"

# 06 — "THREE COOLERS."
card 06_card 1.2 'T H R E E   C O O L E R S.'

# 07 — the drive-thru girl (music hard-stops here in the final mix)
clip 07_girl 31.5 3.2 1312

# 08 — "ONE DESTINY."
card 08_card 1.3 'O N E   D E S T I N Y.'

# 09 — freeway flag run
clip 09_fwy 38.0 2.2 1500

# 10 — jet flyover
clip 10_jet 49.6 2.4 1312

# 11 — "AND A JET."
card 11_card 1.2 'A N D   A   J E T.'

# 12 — fireworks spell 250 (too wide to crop: blurred pillarbox)
ffmpeg -v error -y -ss 68.8 -t 2.4 -i "$S" \
  -vf "split[a][b];[a]scale=1080:1920,gblur=sigma=30[bg];[b]scale=1080:-2[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,fps=30,setsar=1" \
  -af "aresample=44100,pan=stereo|c0=c0|c1=c1" \
  $VOPTS $AOPTS "$OUT/12_250.mp4"

# 13 — the sip, ending on a 1s freeze frame
ffmpeg -v error -y -ss 74.6 -t 2.0 -i "$S" \
  -vf "crop=1215:2160:900:0,scale=1080:1920,fps=30,tpad=stop_mode=clone:stop_duration=1.0,setsar=1" \
  -af "aresample=44100,apad=pad_dur=1.0" \
  $VOPTS $AOPTS "$OUT/13_sip.mp4"

# 14 — title card
ffmpeg -v error -y -f lavfi -i "color=c=black:s=1080x1920:r=30:d=3.2" \
  -f lavfi -i "anullsrc=r=44100:cl=stereo" -t 3.2 \
  -vf "drawtext=fontfile=$FONT:text='4TH OF JULY':fontcolor=white:fontsize=120:x=(w-text_w)/2:y=760,\
drawtext=fontfile=$FONT:text='B O I S':fontcolor=white:fontsize=150:x=(w-text_w)/2:y=920,\
drawtext=fontfile=$FONT:text='America turns 250. They brought chairs.':fontcolor=white:fontsize=42:x=(w-text_w)/2:y=1180,\
drawtext=fontfile=$FONT:text='COMING EVENTUALLY':fontcolor=white@0.85:fontsize=36:x=(w-text_w)/2:y=1700" \
  -shortest $VOPTS $AOPTS "$OUT/14_title.mp4"

# Concat
: > "$OUT/list.txt"
for f in 01_aerial 02_card 03_box 04_card 05_hat 06_card 07_girl 08_card 09_fwy 10_jet 11_card 12_250 13_sip 14_title; do
  echo "file '$f.mp4'" >> "$OUT/list.txt"
done
ffmpeg -v error -y -f concat -safe 0 -i "$OUT/list.txt" -c copy trailer_v1_picture.mp4
ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1 trailer_v1_picture.mp4
echo "BUILD OK"

# ---- Final mix (requires music.mp3 = Surfside Sunset) ----
# Music bus: full 0-11.4s, hard stop, silence 11.4-13.8s, resume 13.8s, fade out on title
ffmpeg -v error -y -i music.mp3 -t 11.4 -af "volume=0.9,afade=t=out:st=11.35:d=0.05" -ar 44100 -ac 2 m1.wav
ffmpeg -v error -y -ss 11.4 -t 15.7 -i music.mp3 -af "volume=0.9,afade=t=in:st=0:d=0.03,afade=t=out:st=14.2:d=1.4" -ar 44100 -ac 2 m2.wav
ffmpeg -v error -y -f lavfi -i "anullsrc=r=44100:cl=stereo" -t 2.4 gap.wav
ffmpeg -v error -y -i m1.wav -i gap.wav -i m2.wav -filter_complex "[0:a][1:a][2:a]concat=n=3:v=0:a=1[out]" -map "[out]" music_bus.wav
# Natural audio ducked to 0.3 under music, full during the silence gag
ffmpeg -v error -y -i trailer_v1_picture.mp4 -i music_bus.wav \
  -filter_complex "[0:a]volume='if(between(t,11.4,13.8),1.0,0.3)':eval=frame[nat];[nat][1:a]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.95[aout]" \
  -map 0:v -map "[aout]" -c:v copy -c:a aac -b:a 192k -ar 44100 -movflags +faststart trailer_final.mp4
echo "MIX OK"
