# Instagram Reels 렌더 리포트

최종 파일: `outputs/instagram/instagram_reels_30s.mp4`  
검수일: 2026-11-29  
인코더: FFmpeg 8.1, libx264, aac

## 규격 대조

| 항목 | 목표 | 측정 |
| --- | --- | --- |
| 길이 | 30.00초 | 30.000000초 |
| 해상도 | 1080×1920 | 1080×1920 |
| 비율 | 9:16 | SAR 1:1, DAR 9:16 |
| 프레임레이트 | 30 fps | 30/1, 900프레임 |
| 비디오 코덱 | H.264 | h264, High profile, level 4.2 |
| 픽셀 포맷 | yuv420p | yuv420p, progressive |
| 오디오 코덱 | AAC | AAC LC |
| 샘플레이트 | 48000 Hz | 48000 Hz, stereo |
| 비디오 비트레이트 | 8 Mbps 목표 | 4,867,797 bps |
| 컨테이너 | MP4, faststart | moov가 파일 앞쪽에 있음 |
| 오디오 피크 | 0 dB 미만 | -2.1 dB |
| 오디오 평균 | — | -16.6 dB |

`-b:v 8M -maxrate 10M -bufsize 16M`으로 인코딩했다. 느린 줌과 팬은 압축이 잘 되어 x264 ABR 결과가 4.87 Mbps에 머물렀다. 화면을 바꾸지 않는 필러 데이터는 넣지 않았다.

## 편집

- CUT 01 0–4초: `cut01.png`, 빠른 중앙 줌인, 첫 프레임부터 훅 문구
- CUT 02 4–10초: `cut02.png`, 좌우 팬
- CUT 03 10–17초: `cut03.png`, 약한 줌인
- CUT 04 17–24초: `cut04.png`, 약한 줌인, `DISCOVER YOUR STYLE`만 크게
- CUT 05 24–30초: `cut05.png`, 4초간 약한 줌 후 고정. 28–30초는 카메라와 CTA가 그대로다
- 컷 사이 `fade` 0.3초. 회전, 왜곡, 번쩍임 없음
- 원본은 9:16 그대로 균등 확대 후 크롭. 검은 여백 없음
- 자막은 중앙 안전 영역, 2줄

## 카피

스토리보드 파일이 없어 사이트 문장을 그대로 배치했다. CUT 02만 예외다.

| 시간 | 자막 |
| --- | --- |
| 0–4초 | Find your / everyday favorite. |
| 4–10초 | 어디부터 봐야 할지 / 모를 때 |
| 10–17초 | 당신의 일상에 영감을 더하는 / 취향의 발견. |
| 17–24초 | CURATED COLLECTION / DISCOVER YOUR STYLE |
| 24–30초 | GrowthShop / growthshop-psj.netlify.app |

같은 내용이 `instagram_subtitles.srt`에 있다. 구매, 배송, 공식몰, 가격, 효능 문구는 없다.

## 오디오

입력: `ffmpeg-mcp-server/inputs/Most Happy Background Music For Videos.mp3` (125.18초).  
원본 앞 1.1초가 거의 무음이라 1.15초부터 30초를 사용했다. 0.3초 페이드인, 29초부터 1초 페이드아웃, -3 dB, 리미터 한도 0.89. `-50 dB` 기준 0.2초 이상 무음은 없다.

## 화면 검수

`blackframe`(amount 90, threshold 32)와 `blackdetect`에 걸린 구간이 없다.

| 시각 | 확인 |
| --- | --- |
| 0.0초 | 옷걸이 전면. 훅 문구가 중앙에 보임 |
| 1.0초 | 같은 훅. 썸네일로 저장 |
| 7.0초 | 문제 자막 2줄, 잘림 없음 |
| 13.5초 | 해결 카피 2줄, 잘림 없음 |
| 20.5초 | 가치 문구. 둘째 줄만 강조 |
| 26.5초 / 29.8초 | CTA 구도가 같음. GrowthShop과 URL이 중앙에 유지 |

썸네일 `instagram_thumbnail.jpg`는 1.0초 프레임, JPEG 1080×1920.

## 도구 한계

FFmpeg MCP에는 Ken Burns, 자막, 크로스페이드, 오디오 페이드, faststart가 없다. Homebrew FFmpeg에도 `drawtext`가 없어 자막 PNG를 합성했다. 사용한 명령과 수정 이유는 `history/instagram_ffmpeg_history.md`에 있다.
