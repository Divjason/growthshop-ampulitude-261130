# Instagram Reels 30초 제작 기록

작업일: 2026-11-29  
브랜드: GrowthShop  
랜딩: https://growthshop-psj.netlify.app/  
최종 파일: `outputs/instagram/instagram_reels_30s.mp4`

## 1. 소재 확인

입력 폴더: `ffmpeg-mcp-server/inputs`

| 파일 | 종류 | 검사 결과 |
| --- | --- | --- |
| `cut01.png` | Hook | PNG, 1080×1920, 9:16 |
| `cut02.png` | Problem | PNG, 1080×1920, 9:16 |
| `cut03.png` | Solution | PNG, 1080×1920, 9:16 |
| `cut04.png` | Value | PNG, 1080×1920, 9:16 |
| `cut05.png` | CTA | PNG, 1080×1920, 9:16 |
| `Most Happy Background Music For Videos.mp3` | BGM | MP3, 44100 Hz, stereo, 125.18초, 피크 0.0 dB |

누락 파일은 없다. 다섯 이미지는 모두 목표 해상도와 같았고, 대체 이미지는 쓰지 않았다. 이미지 안에 광고 자막은 없다. `cut05.png`의 “Make A Stylish Choice”는 매장 소품 글자이므로 자막으로 다시 만들지 않았다.

프로젝트 안에 스토리보드 파일은 없었다. 카피는 라이브 사이트 `index.html`의 실측 문장과 브리프의 브랜드명·URL만 사용했다. 사이트에 문제 문장이 없어 CUT 02만 상황 자막으로 작성했다. 구매, 배송, 공식몰, 할인율, 효능은 넣지 않았다.

| CUT | 시간 | 화면 문구 | 출처 |
| --- | --- | --- | --- |
| 01 Hook | 0–4초 | Find your / everyday favorite. | 사이트 히어로 H1 |
| 02 Problem | 4–10초 | 어디부터 봐야 할지 / 모를 때 | 스토리보드 없음. 상황 자막 |
| 03 Solution | 10–17초 | 당신의 일상에 영감을 더하는 / 취향의 발견. | 사이트 히어로 본문 |
| 04 Value | 17–24초 | CURATED COLLECTION / DISCOVER YOUR STYLE | 사이트 혜택 바. 둘째 줄만 크게 |
| 05 CTA | 24–30초 | GrowthShop / growthshop-psj.netlify.app | 브리프의 브랜드명과 URL |

## 2. FFmpeg MCP 확인

연결된 FFmpeg MCP 도구는 `extract_audio`, `convert_video`, `encode_audio_video`, `preset_video`, `control_video_quality`, `bitrate_set`, `framerate_set`, `resolution_or_scaling`, `trim_video`, `video_merge`이다.

이 도구들로는 정지 이미지의 Ken Burns, 자막, 0.3초 크로스페이드, 페이드가 있는 BGM 믹스, `+faststart`를 만들 수 없다. `video_merge`는 컷을 이어 붙이기만 한다. 브리프에 따라 이후 작업은 터미널 FFmpeg 8.1 (`/opt/homebrew/bin/ffmpeg`)로 진행했다.

Homebrew FFmpeg 8.1에는 `drawtext`와 `subtitles` 필터가 없다. 자막은 Pretendard로 1080×1920 투명 PNG를 만든 뒤 `overlay`로 합성했다.

## 3. 타임라인

30fps 기준 900프레임. 전환은 `xfade=fade` 0.3초(9프레임)이고, 전환이 각 컷 경계에서 겹치므로 최종 길이는 30.00초다.

| 컷 | 클립 길이 | 전환 시작 | 모션 |
| --- | --- | --- | --- |
| CUT 01 | 4.3초 / 129프레임 | 4.0초 | 중앙 줌인 18% |
| CUT 02 | 6.3초 / 189프레임 | 10.0초 | 좌에서 우로 팬 |
| CUT 03 | 7.3초 / 219프레임 | 17.0초 | 중앙 줌인 10% |
| CUT 04 | 7.3초 / 219프레임 | 24.0초 | 중앙 줌인 8% |
| CUT 05 | 6.0초 / 180프레임 | — | 4초까지 줌인 8%, 이후 고정 |

CUT 05의 고정 구간은 출력 28–30초다. 이미지는 9:16을 유지한 채 균등 확대 후 크롭했다. 가로·세로를 따로 늘리지 않았다.

자막 판은 화면 중앙(x 70–1010, y 800–1120)이다. Instagram 상단 계정 영역과 하단 캡션 영역을 피한다. 모든 자막은 2줄이다.

## 4. 자막 PNG

```bash
python3 -m venv outputs/instagram/_build/venv
outputs/instagram/_build/venv/bin/pip install pillow
outputs/instagram/_build/venv/bin/python outputs/instagram/_build/render_overlays.py
```

폰트:

- `/Users/admin/Library/Fonts/Pretendard-Bold.otf`
- `/Users/admin/Library/Fonts/Pretendard-Medium.otf`
- `/Users/admin/Library/Fonts/Pretendard-Regular.otf`

생성 파일: `outputs/instagram/_build/ov01.png`–`ov05.png`. 작업 후 가상환경은 삭제했다.

## 5. 영상 렌더

필터: `outputs/instagram/_build/filter.txt`

```bash
ffmpeg -y \
  -loop 1 -framerate 30 -t 4.3 -i "ffmpeg-mcp-server/inputs/cut01.png" \
  -loop 1 -framerate 30 -t 6.3 -i "ffmpeg-mcp-server/inputs/cut02.png" \
  -loop 1 -framerate 30 -t 7.3 -i "ffmpeg-mcp-server/inputs/cut03.png" \
  -loop 1 -framerate 30 -t 7.3 -i "ffmpeg-mcp-server/inputs/cut04.png" \
  -loop 1 -framerate 30 -t 6.0 -i "ffmpeg-mcp-server/inputs/cut05.png" \
  -i "ffmpeg-mcp-server/inputs/Most Happy Background Music For Videos.mp3" \
  -loop 1 -framerate 30 -t 4.3 -i "outputs/instagram/_build/ov01.png" \
  -loop 1 -framerate 30 -t 6.3 -i "outputs/instagram/_build/ov02.png" \
  -loop 1 -framerate 30 -t 7.3 -i "outputs/instagram/_build/ov03.png" \
  -loop 1 -framerate 30 -t 7.3 -i "outputs/instagram/_build/ov04.png" \
  -loop 1 -framerate 30 -t 6.0 -i "outputs/instagram/_build/ov05.png" \
  -/filter_complex "outputs/instagram/_build/filter.txt" \
  -map "[vout]" -map "[aout]" \
  -c:v libx264 -preset medium -profile:v high -level 4.2 \
  -pix_fmt yuv420p -r 30 \
  -b:v 8M -maxrate 10M -bufsize 16M \
  -c:a aac -b:a 192k -ar 48000 -ac 2 \
  -movflags +faststart \
  -t 30 \
  "outputs/instagram/instagram_reels_30s.mp4"
```

결과: 900프레임, 영상·음성 모두 30.000초. 로그에 `Starting second pass: moving the moov atom`이 있고, 파일 앞부분에서 `moov`를 확인했다.

`-b:v 8M`을 지정했지만 x264 ABR이 저모션 장면에서 비트를 다 쓰지 않아 영상 비트레이트는 4,867,797 bps(약 4.87 Mbps)다. 필러로 8 Mbps를 채우면 용량만 늘고 화면은 같으므로 재인코딩하지 않았다.

## 6. 오디오 수정

원본 앞 1.1초는 RMS가 -40 dB 이하다. 0초부터 자르면 훅 구간이 사실상 무음이었다. 음악이 올라오는 1.15초부터 30초를 잘랐다. 영상 스트림은 복사했다.

```bash
ffmpeg -y \
  -i "outputs/instagram/instagram_reels_30s.mp4" \
  -ss 1.15 -t 30 -i "ffmpeg-mcp-server/inputs/Most Happy Background Music For Videos.mp3" \
  -filter_complex "[1:a]atrim=start=0:end=30,asetpts=PTS-STARTPTS,afade=t=in:st=0:d=0.3,afade=t=out:st=29:d=1,volume=-3dB,alimiter=limit=0.89:level=0,aresample=48000,aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo[a]" \
  -map 0:v:0 -map "[a]" \
  -c:v copy -c:a aac -b:a 192k -ar 48000 -ac 2 \
  -movflags +faststart \
  -t 30 \
  "outputs/instagram/_build/instagram_reels_30s.audiofix.mp4"
```

수정 후 평균 -16.6 dB, 피크 -2.1 dB. `-50 dB`에서 0.2초 이상 지속되는 무음 구간은 없다. 시작 0.3초 페이드인, 종료 1초 페이드아웃은 유지했다. `filter.txt`의 오디오 트림도 `1.15–31.15`로 맞춰 두었다.

## 7. 검수

```bash
ffprobe -v error -show_format -show_streams -of json outputs/instagram/instagram_reels_30s.mp4
ffmpeg -i outputs/instagram/instagram_reels_30s.mp4 -vf blackframe=amount=90:threshold=32 -f null -
ffmpeg -i outputs/instagram/instagram_reels_30s.mp4 -vf blackdetect=d=0.1:pic_th=0.98 -f null -
ffmpeg -i outputs/instagram/instagram_reels_30s.mp4 -af volumedetect -f null -
ffmpeg -i outputs/instagram/instagram_reels_30s.mp4 -af silencedetect=n=-50dB:d=0.2 -f null -
```

| 항목 | 결과 |
| --- | --- |
| 길이 | 영상 30.000000초, 음성 30.000000초, 900프레임 |
| 해상도 | 1080×1920, SAR 1:1, DAR 9:16 |
| FPS | 30/1 |
| 비디오 | H.264 High, yuv420p, progressive |
| 오디오 | AAC LC, 48000 Hz, stereo |
| 검은 화면 | `blackframe`, `blackdetect` 검출 없음 |
| 무음 | 0.2초 이상 구간 없음 |
| 피크 | -2.1 dB |
| 시작 프레임 | 옷걸이 전면, 훅 문구 표시 |
| 종료 프레임 | GrowthShop과 URL, 28초 이후와 같은 구도 |

프레임 확인 시각: 0.0, 1.0, 7.0, 13.5, 20.5, 26.5, 29.8초. 자막이 잘리거나 상·하단 UI 영역에 있지 않았다. 썸네일은 1.0초 프레임이다.

```bash
ffmpeg -y -ss 1.0 -i outputs/instagram/instagram_reels_30s.mp4 -frames:v 1 -q:v 2 outputs/instagram/instagram_thumbnail.jpg
```

썸네일: JPEG, 1080×1920.

## 8. 산출물

- `outputs/instagram/instagram_reels_30s.mp4`
- `outputs/instagram/instagram_thumbnail.jpg`
- `outputs/instagram/instagram_subtitles.srt`
- `outputs/instagram/instagram_render_report.md`
- `history/instagram_ffmpeg_history.md`
