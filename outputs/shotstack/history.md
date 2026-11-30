# GrowthShop Shotstack 릴스 작업 기록

작업일: 2026-11-29  
브랜드: GrowthShop  
최종 파일: `outputs/shotstack/growthshop_reels.mp4`  
상태: Sandbox 렌더 완료. 오류 없이 `done`.

## 1. 첫 시도

처음 MCP는 헤더의 Sandbox 키로 production `v1`을 호출해 403이 났다. 같은 키는 `stage`만 통과했다. Sandbox가 확인되지 않아 업로드와 렌더를 하지 않았다. 이후 `.cursor/mcp.json`에서 키 헤더가 빠지고 OAuth로 다시 연결됐다.

## 2. 소재

입력: `ffmpeg-mcp-server/inputs`  
원본은 읽기만 했다. 수정하거나 삭제하지 않았다.

| 파일 | 검사 |
| --- | --- |
| `cut01.png` | PNG 1080×1920. 옷걸이. 광고 자막 없음 |
| `cut02.png` | PNG 1080×1920. 커피와 스마트폰. 광고 자막 없음 |
| `cut03.png` | PNG 1080×1920. 거리 광고판 |
| `cut04.png` | PNG 1080×1920. 빨간 코트 |
| `cut05.png` | PNG 1080×1920. 매장 네온. 소품 글자 “Make A Stylish Choice”는 카피로 쓰지 않음 |
| `Most Happy Background Music For Videos.mp3` | 44.1 kHz stereo, 125.20초 |

카피:

| 시간 | 문구 |
| --- | --- |
| 0–4초 | Find your / everyday favorite. |
| 4–10초 | 어디부터 봐야 할지 / 모를 때 |
| 10–17초 | 당신의 일상에 영감을 더하는 / 취향의 발견. |
| 17–24초 | CURATED COLLECTION / DISCOVER YOUR STYLE |
| 24–30초 | GrowthShop / growthshop-psj.netlify.app |

## 3. Sandbox 확인

`create_upload`가 돌려준 주소 호스트는 `shotstack-ingest-api-stage-sources`다. 렌더 상태의 `plan`은 `sandbox`다. 출력 URL 호스트는 `shotstack-api-stage-output`이다. AI 생성 도구는 호출하지 않았다.

## 4. 사용한 MCP 도구

| 도구 | 결과 |
| --- | --- |
| `get_shotstack_guide` | Edit JSON과 motion 규칙 |
| `list_ingested_media` | 재연결 후 빈 목록. 인증 성공 |
| `get_render_status` | 없는 ID는 404. 키는 해당 환경에서 유효 |
| `create_upload` | Sandbox 업로드 슬롯 |
| `get_ingest_status` | 이미지 5개와 MP3 모두 `ready` |
| `inspect` | 1, 7, 13.5, 20.5, 26.5, 29.5초 프레임. 컷과 자막 확인 |
| `render_video` | 큐 등록 |
| `get_render_status` | `done` |

호출하지 않은 도구: `generate_asset`, `quote_generation`, `render_template`.

로컬 파일은 `create_upload` 주소로 PUT했다. 인제스트 ID:

| 소재 | ID |
| --- | --- |
| cut01.png | `zzz01m8j-v6j6w-r38bs-arndr-7jsj70` |
| cut02.png | `zzz01m8j-v6j98-nkry0-a4rzm-fhs2hm` |
| cut03.png | `zzz01m8j-v6jcf-sd4z8-8cxaq-kdgctm` |
| cut04.png | `zzz01m8j-v6kdj-bjsax-vz2y2-dhh9vv` |
| cut05.png | `zzz01m8j-v6k8k-w85zd-wv034-4sdz4a` |
| bgm.mp3 | `zzz01m8j-v6kbh-y7d3c-qqsjk-jsetyb` |

환경 확인용으로 만든 `env-probe.txt` 슬롯에는 파일을 넣지 않았다.

## 5. 편집 설정

`timeline.json`과 동일하다.

- 출력: MP4, 1080×1920, 30 fps, quality high
- 배경: `#111111`
- 폰트: Noto Sans KR 700. Google Fonts CSS에서 복사한 ttf. family는 파일명
- 이미지 `fit`은 `crop`. 비율을 늘려 맞추지 않음
- CUT 01 0–4.5초: `zoomIn`
- CUT 02 4–10.5초: `slideRightSlow`, 입구 `fadeFast` 0.5초
- CUT 03 10–17.5초: `zoomInSlow`, `fadeFast`
- CUT 04 17–24.5초: `zoomInSlow`, `fadeFast`
- CUT 05 24–30초: 앞 4초 `scale` 1→1.08, 이후 1.08 유지, `fadeFast`
- 들어오는 컷은 위 트랙에 두어 0.5초 크로스페이드
- 자막은 화면 중앙 두 줄. 흰색, 그림자. 등장 애니메이션은 fadeIn, slideIn, ascend, shift
- 음원: 원본 1.15초부터 30초. 0–0.3초 볼륨 0→0.7, 29–30초 0.7→0

## 6. 렌더 결과

| 항목 | 값 |
| --- | --- |
| 렌더 ID | `2801db97-d18f-4b96-aaa0-864500dbdd73` |
| plan | sandbox |
| 상태 | done |
| 오류 | 없음 |
| duration | 30 |
| 응답의 billable | 30 |
| renderTime | 49.4초 |
| URL | `https://shotstack-api-stage-output.s3-ap-southeast-2.amazonaws.com/2jrq9gu6gx/2801db97-d18f-4b96-aaa0-864500dbdd73.mp4` |

로컬 파일 측정:

| 항목 | 측정 |
| --- | --- |
| 컨테이너 | MP4 |
| 길이 | 30.000초 |
| 해상도 | 1080×1920, SAR 1:1, DAR 9:16 |
| 프레임 | 30 fps, 900프레임, yuv420p, H.264 High |
| 오디오 | AAC LC, 48 kHz, stereo |
| 크기 | 54,246,639 bytes |

음량: 시작 0.2초 최대 -9.5 dB, 중간 최대 -3.1 dB, 끝 0.35초 최대 -11.4 dB. 페이드 인과 아웃이 있다.

1초 프레임에서 카피 “Find your / everyday favorite.”가 중앙에 있다. Sandbox 워터마크(SHOTSTACK 로고)가 화면 중앙에 겹친다. Production으로 빼지 않았으므로 워터마크는 그대로다.

## 7. 오류

최종 렌더 오류는 없다. 첫 시도의 MCP 403은 위 1절에 있다. 다운로드는 제한된 네트워크에서 403이 났고, 네트워크를 연 뒤 같은 Sandbox URL에서 받았다.
