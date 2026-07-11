#!/bin/bash
# Assembly script: "4TH OF JULY BOIS" deadpan teaser (9:16, 29.8s)
# Inputs: 4thofJuly.mp4 (3840x2160@60), music.mp3 (Surfside Sunset), vo.mp3 (ElevenLabs trailer VO)
set -euo pipefail
cd "$(dirname "$0")"
S=4thofJuly.mp4
OUT=segments
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf
mkdir -p "$OUT" vo

VOPTS="-r 30 -c:v libx264 -preset medium -crf 18 -pix_fmt yuv420p"
AOPTS="-c:a aac -b:a 192k -ar 44100 -ac 2"

clip () { # name ss dur cropx
  ffmpeg -v error -y -ss "$2" -t "$3" -i "$S" \
    -vf "crop=1215:2160:$4:0,scale=1080:1920,fps=30,setsar=1" \
    -af "aresample=44100,pan=stereo|c0=c0|c1=c1" \
    $VOPTS $AOPTS "$OUT/$1.mp4"
}
card () { # name dur text
  ffmpeg -v error -y -f lavfi -i "color=c=black:s=1080x1920:r=30:d=$2" \
    -f lavfi -i "anullsrc=r=44100:cl=stereo" -t "$2" \
    -vf "drawtext=fontfile=$FONT:text='$3':fontcolor=white:fontsize=64:x=(w-text_w)/2:y=(h-text_h)/2" \
    -shortest $VOPTS $AOPTS "$OUT/$1.mp4"
}

# Timeline (total 29.8s):
# 0.0  aerial | 2.0 card1 | 3.2 box | 5.6 card2 | 6.8 hat | 9.0 card3
# 10.2 girl (music stop 11.0) | 13.1 card4 (music back) | 14.4 fwy | 16.6 jet
# 18.8 card5 | 20.0 "250" | 22.4 sip | 25.3 title ... 29.8
clip 01_aerial 2.3 2.0 1312
card 02_card 1.2 'T H I S   S U M M E R.'
clip 03_box 6.0 2.4 2100
card 04_card 1.2 'F O U R   M E N.'
ffmpeg -v error -y -ss 16.5 -t 1.1 -i "$S" \
  -vf "crop=1215:2160:1000:0,scale=1080:1920,setpts=2*PTS,fps=30,setsar=1" \
  -af "aresample=44100,atempo=0.5,volume=0.4" \
  $VOPTS $AOPTS "$OUT/05_hat.mp4"
card 06_card 1.2 'T H R E E   C O O L E R S.'
clip 07_girl 31.5 2.9 1312
card 08_card 1.3 'O N E   D E S T I N Y.'
clip 09_fwy 38.0 2.2 1500
clip 10_jet 49.6 2.2 1312
card 11_card 1.2 'A N D   A   J E T.'
ffmpeg -v error -y -ss 68.8 -t 2.4 -i "$S" \
  -vf "split[a][b];[a]scale=1080:1920,gblur=sigma=30[bg];[b]scale=1080:-2[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,fps=30,setsar=1" \
  -af "aresample=44100,pan=stereo|c0=c0|c1=c1" \
  $VOPTS $AOPTS "$OUT/12_250.mp4"
ffmpeg -v error -y -ss 74.6 -t 2.0 -i "$S" \
  -vf "crop=1215:2160:900:0,scale=1080:1920,fps=30,tpad=stop_mode=clone:stop_duration=0.9,setsar=1" \
  -af "aresample=44100,apad=pad_dur=0.9" \
  $VOPTS $AOPTS "$OUT/13_sip.mp4"
ffmpeg -v error -y -f lavfi -i "color=c=black:s=1080x1920:r=30:d=4.5" \
  -f lavfi -i "anullsrc=r=44100:cl=stereo" -t 4.5 \
  -vf "drawtext=fontfile=$FONT:text='4TH OF JULY':fontcolor=white:fontsize=120:x=(w-text_w)/2:y=760,\
drawtext=fontfile=$FONT:text='B O I S':fontcolor=white:fontsize=150:x=(w-text_w)/2:y=920,\
drawtext=fontfile=$FONT:text='America turns 250. They brought chairs.':fontcolor=white:fontsize=42:x=(w-text_w)/2:y=1180,\
drawtext=fontfile=$FONT:text='COMING EVENTUALLY':fontcolor=white@0.85:fontsize=36:x=(w-text_w)/2:y=1700" \
  -shortest $VOPTS $AOPTS "$OUT/14_title.mp4"

: > "$OUT/list.txt"
for f in 01_aerial 02_card 03_box 04_card 05_hat 06_card 07_girl 08_card 09_fwy 10_jet 11_card 12_250 13_sip 14_title; do
  echo "file '$f.mp4'" >> "$OUT/list.txt"
done
ffmpeg -v error -y -f concat -safe 0 -i "$OUT/list.txt" -c copy trailer_v2_picture.mp4

# ---- VO lines (cut from vo.mp3 at silence boundaries) ----
ffmpeg -v error -y -ss 0.00 -t 1.10 -i vo.mp3 -ar 44100 -ac 2 vo/L1.wav   # This summer.
ffmpeg -v error -y -ss 1.50 -t 1.10 -i vo.mp3 -ar 44100 -ac 2 vo/L2.wav   # Four men.
ffmpeg -v error -y -ss 3.21 -t 1.25 -i vo.mp3 -ar 44100 -ac 2 vo/L3.wav   # Three coolers.
ffmpeg -v error -y -ss 5.09 -t 2.00 -i vo.mp3 -ar 44100 -ac 2 vo/L4.wav   # One... destiny.
ffmpeg -v error -y -ss 7.43 -t 0.95 -i vo.mp3 -ar 44100 -ac 2 vo/L5.wav   # And a jet.
ffmpeg -v error -y -ss 8.56 -t 2.16 -i vo.mp3 -ar 44100 -ac 2 vo/L6.wav   # Fourth of July... boys.
ffmpeg -v error -y -ss 10.90 -t 1.93 -i vo.mp3 -ar 44100 -ac 2 vo/L7.wav  # Coming... eventually.

# ---- Music bus: full 0-11.0, silence to 13.1, resume, fade out at end ----
ffmpeg -v error -y -i music.mp3 -t 11.0 -af "volume=0.9,afade=t=out:st=10.95:d=0.05" -ar 44100 -ac 2 m1.wav
ffmpeg -v error -y -ss 11.0 -t 16.7 -i music.mp3 -af "volume=0.9,afade=t=in:st=0:d=0.03,afade=t=out:st=15.1:d=1.5" -ar 44100 -ac 2 m2.wav
ffmpeg -v error -y -f lavfi -i "anullsrc=r=44100:cl=stereo" -t 2.1 gap.wav
ffmpeg -v error -y -i m1.wav -i gap.wav -i m2.wav -filter_complex "[0:a][1:a][2:a]concat=n=3:v=0:a=1[out]" -map "[out]" music_bus.wav

# ---- Final mix ----
# VO placements (card starts +0.05): L1@2.05 L2@5.65 L3@9.05 L4@13.15 L5@18.85 L6@25.45 L7@27.80
# Music ducks to 0.45 under each VO line; natural audio full only in the 11.0-13.1 silence gag
ffmpeg -v error -y -i trailer_v2_picture.mp4 -i music_bus.wav \
  -i vo/L1.wav -i vo/L2.wav -i vo/L3.wav -i vo/L4.wav -i vo/L5.wav -i vo/L6.wav -i vo/L7.wav \
  -filter_complex "\
[0:a]volume='if(between(t,11.0,13.1),1.0,0.3)':eval=frame[nat];\
[1:a]volume='if(between(t,2.05,3.15)+between(t,5.65,6.75)+between(t,9.05,10.3)+between(t,13.15,15.15)+between(t,18.85,19.8)+between(t,25.45,27.61)+between(t,27.8,29.73),0.45,1)':eval=frame[mus];\
[2:a]volume=1.6,adelay=2050|2050[v1];[3:a]volume=1.6,adelay=5650|5650[v2];\
[4:a]volume=1.6,adelay=9050|9050[v3];[5:a]volume=1.6,adelay=13150|13150[v4];\
[6:a]volume=1.6,adelay=18850|18850[v5];[7:a]volume=1.6,adelay=25450|25450[v6];\
[8:a]volume=1.6,adelay=27800|27800[v7];\
[nat][mus][v1][v2][v3][v4][v5][v6][v7]amix=inputs=9:duration=first:normalize=0,alimiter=limit=0.95[aout]" \
  -map 0:v -map "[aout]" -c:v copy -c:a aac -b:a 192k -ar 44100 -movflags +faststart trailer_final.mp4
ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1 trailer_final.mp4
echo "BUILD OK"
