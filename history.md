# EDIT SELECT 마케팅 프로젝트 작업 기록

프로젝트 최상위 누적 로그다. 기존 항목은 삭제하거나 덮어쓰지 않고, 작업이 끝난 뒤에만 아래에 시간순으로 추가한다. 실행하지 않은 작업은 완료로 적지 않는다.

단계 순서는 Business Problem Definition에서 시작해 마케팅 전략기획으로 이어진다. 아래 시각은 한국 표준시(KST)다.

---

## 2026-11-29 09:54 — 브랜드 분석

- **작업 단계:** 브랜드 분석 (3C · SWOT · 타겟 · 메시지). Business Problem Definition 문서는 이 시점에 없다.
- **작업 목적:** Meta 광고 캠페인 전에 EDIT SELECT 라이브 사이트와 경쟁 맥락을 정리한다.
- **활용한 MCP 및 도구:** 보고서가 조사 방법으로 적은 Playwright(홈, 카테고리, 검색, 상품 상세, 장바구니, 모의 주문). 같은 세션에서 사이트가 로드하는 상품·리뷰 JSON과 `app.js`를 집계. 이 로그를 쓸 때 해당 탐색을 다시 실행하지는 않았다.
- **수행 내용:** `https://growthshop-psj.netlify.app/` 를 조사해 `reports/01_brand_analysis.md`를 작성했다. 문서의 조사일은 2026-11-15이고, 이 폴더의 파일 시각은 2026-11-29 09:54다. 데스크톱 뷰만 확인했다.
- **주요 분석 결과:**
  - 사이트는 W Concept 공식몰이 아닌 수업용 데모다. 결제·배송·회원은 없고, 주문은 `DEMO-` 번호로 끝난다.
  - 상품 200개, 브랜드 98개. 의류 156개(78%). 의류 안에서는 아우터 53개, 니트 43개가 가장 많다.
  - 최종가 중앙값 ₩116,991. 10만–20만 원 구간이 78개로 가장 많고, 평균 할인율 31.4%.
  - Meta Pixel은 PageView만 확인됐다. 라이브 `app.js`에서 담기·구매 이벤트 문자열은 없었다. GTM `GTM-5G5G6H9M`은 컨테이너 내부까지 열지 않았다.
  - 핵심 타겟 가설은 25–34세 여성, 10만–20만 원대 니트·아우터. 구매 대신 랜딩 조회·컬렉션 탐색을 목표로 두는 판단이다.
  - 광고 문안 초안 3개(브랜드, 상품 증거, 탐색). 구매·배송·공식몰 표현은 빼도록 적혀 있다.
- **생성된 파일 및 URL:**
  - `reports/01_brand_analysis.md`
  - 조사 대상: https://growthshop-psj.netlify.app/
  - 외부 출처: [한국금융신문, 2026-04-26](https://www.fntimes.com/html/view.php?ud=202604260026114810dd55077bc2_18), [서울경제, 2026-10-25](https://www.sedaily.com/article/20105515), [매일경제, 2026-07-28](https://www.mk.co.kr/news/business/12109205)
- **오류 및 미완료 사항:** 모바일 별도 검수 없음. GTM 컨테이너 내부 태그는 확인하지 않음. 회원·구매 고객 데이터는 사이트에 없음. Business Problem Definition 단계 산출물은 없음.

---

## 2026-11-29 13:26–13:36 — Instagram Reels 30초

- **작업 단계:** 콘텐츠 제작 (Instagram Reels)
- **작업 목적:** GrowthShop / EDIT SELECT 랜딩으로 보내는 30초 세로 광고. 구조는 Hook → Problem → Solution → Value → CTA.
- **활용한 MCP 및 도구:** FFmpeg MCP 도구 목록을 확인했다. Ken Burns, 자막, 크로스페이드, 오디오 페이드, faststart는 그 도구로 만들 수 없어 이후는 터미널 FFmpeg 8.1(`/opt/homebrew/bin/ffmpeg`)과 Pillow(자막 PNG)를 사용했다. 상세는 `history/instagram_ffmpeg_history.md`.
- **수행 내용:** `ffmpeg-mcp-server/inputs`의 `cut01.png`–`cut05.png`와 BGM을 검사한 뒤 1080×1920, 30fps, H.264, AAC 30.00초 MP4를 만들었다. 자막은 사이트 문장과 브랜드명·URL만 사용했다. CUT 02만 상황 자막이다. BGM은 앞 1.15초 무음대를 피하고 페이드를 넣었다.
- **주요 분석 결과:**
  - 다섯 이미지는 모두 PNG 1080×1920. 누락 없음. 이미지 안 광고 자막은 없음.
  - 영상·음성 모두 30.000초, 900프레임, 9:16, yuv420p. 피크 -2.1 dB, 평균 -16.6 dB. 0.2초 이상 무음과 검은 화면은 검출되지 않음.
  - 목표 영상 비트레이트 8 Mbps에 대해 실측은 약 4.87 Mbps. 저모션 장면의 x264 ABR 결과라 필러로 다시 인코딩하지 않음.
- **생성된 파일 및 URL:**
  - `outputs/instagram/instagram_reels_30s.mp4`
  - `outputs/instagram/instagram_thumbnail.jpg`
  - `outputs/instagram/instagram_subtitles.srt`
  - `outputs/instagram/instagram_render_report.md`
  - `history/instagram_ffmpeg_history.md`
  - 랜딩: https://growthshop-psj.netlify.app/
- **오류 및 미완료 사항:** FFmpeg MCP만으로는 요청한 편집을 완료할 수 없었다. Homebrew FFmpeg에는 `drawtext`와 `subtitles` 필터가 없어 자막 PNG를 합성했다. 스토리보드 파일은 없었다.

---

## 2026-11-29 13:37–14:17 — Shotstack Sandbox 릴스

- **작업 단계:** 콘텐츠 제작 (Shotstack Sandbox 재렌더)
- **작업 목적:** 같은 다섯 컷과 카피로 30초 9:16 릴스를 Sandbox에서 렌더한다. AI 소재 생성과 Production은 사용하지 않는다.
- **활용한 MCP 및 도구:** Shotstack MCP — `get_shotstack_guide`, `list_ingested_media`, `get_render_status`, `create_upload`, `get_ingest_status`, `inspect`, `render_video`. 호출하지 않은 도구: `generate_asset`, `quote_generation`, `render_template`. 로컬 파일은 `create_upload` 주소로 PUT했다.
- **수행 내용:** 원본 `ffmpeg-mcp-server/inputs`는 읽기만 했다. 이미지 5개와 MP3를 Sandbox에 올린 뒤 `outputs/shotstack/timeline.json`으로 렌더했다. 출력은 MP4, 1080×1920, 30fps. 자막은 Noto Sans KR. 컷마다 줌·슬라이드와 0.5초 크로스페이드. BGM은 1.15초부터 30초, 페이드 인·아웃.
- **주요 분석 결과:**
  - 렌더 ID `2801db97-d18f-4b96-aaa0-864500dbdd73`, plan `sandbox`, 상태 `done`, duration 30, renderTime 49.4초.
  - 로컬 파일은 30.000초, 1080×1920, H.264 High, AAC LC 48 kHz stereo, 54,246,639 bytes.
  - 1초 프레임에 훅 카피가 있다. Sandbox 워터마크가 화면 중앙에 겹친다.
- **생성된 파일 및 URL:**
  - `outputs/shotstack/growthshop_reels.mp4`
  - `outputs/shotstack/timeline.json`
  - `outputs/shotstack/history.md`
  - Sandbox 출력: `https://shotstack-api-stage-output.s3-ap-southeast-2.amazonaws.com/2jrq9gu6gx/2801db97-d18f-4b96-aaa0-864500dbdd73.mp4`
- **오류 및 미완료 사항:** 첫 MCP 호출은 Sandbox 키로 production `v1`을 쳐 403이 났다. `stage`만 통과한 뒤 업로드·렌더를 보류했고, 이후 OAuth로 다시 연결해 완료했다. 다운로드도 제한된 네트워크에서 403이 났고, 네트워크를 연 뒤 같은 Sandbox URL에서 받았다. 최종 렌더 오류는 없다. Production으로는 내보내지 않았다. 환경 확인용 `env-probe.txt` 슬롯에는 파일을 넣지 않았다.

---

## 2026-11-29 16:39 — 작업 기록 파일 생성

- **작업 단계:** 업무 기록 체계. 전략 단계는 진행하지 않음.
- **작업 목적:** 프로젝트 최상위에 `history.md`를 두고, 끝난 작업만 시간순으로 남긴다.
- **활용한 MCP 및 도구:** 파일 검색, 기존 기록 읽기, 산출물 수정 시각 확인. MCP는 호출하지 않았다.
- **수행 내용:** 최상위 `history.md`가 없음을 확인했다. `reports/01_brand_analysis.md`, `history/instagram_ffmpeg_history.md`, `outputs/instagram/instagram_render_report.md`, `outputs/shotstack/history.md`와 산출물 시각을 기준으로 위 세 건을 옮겼다. 하위 기록 파일은 그대로 두었다.
- **주요 분석 결과:** 없음. 이번 항목은 기록 정리이며 새로운 마케팅 분석을 하지 않았다.
- **생성된 파일 및 URL:**
  - `history.md`
- **오류 및 미완료 사항:**
  - Business Problem Definition 단계의 별도 산출물은 아직 없다.
  - `profit_salesdata/EDIT_SELECT_실적데이터.xlsx`는 2026-11-29 16:36에 폴더에 있으나, 이 시점까지 분석하지 않았다. 완료로 적지 않는다.
  - Google Sheets, Google Forms, Meta Ads, Notion, Slack은 이번 기록 범위에서 사용하지 않았다.

---

## 2026-11-29 16:44 — 사업실적 데이터 구조·품질·기간별 CSV

- **작업 단계:** Business Problem Definition에 쓰기 위한 실적 데이터 정리. 전략 문안은 이 단계에서 쓰지 않음.
- **작업 목적:** `profit_salesdata/EDIT_SELECT_실적데이터.xlsx`의 시트 구조와 지표를 파악하고, 결측·중복·오류를 점검한 뒤 일별·월별·분기별 실적을 CSV로 둔다.
- **활용한 MCP 및 도구:** MCP는 호출하지 않았다. 시스템 파이썬에 pandas가 없어 `/tmp/xlsxvenv`에 pandas 3.1.1, openpyxl 3.1.5를 설치하고 읽기 전용으로 집계했다. 원본 xlsx는 열기만 했다.
- **수행 내용:** 시트 5개(안내, 대시보드, 일별실적, 월별실적, 분기별실적)의 열 26개와 안내 정의를 대조했다. 365일 날짜 연속, 결측, 중복, 정의식, 일별 합과 월·분기·대시보드 일치를 계산했다. 일별 365행, 월별 12행, 분기 4행을 `data/` CSV로 저장하고 원본 값과 다시 비교했다.
- **주요 분석 결과:**
  - 기간은 2025-11-01 ~ 2026-10-31. 분기는 달력 분기가 아니라 2025-11부터 3개월씩이다. Q2는 2026-02가 28일이라 89일이다.
  - 결측 0, 날짜·행 중복 0. 정의식과 시트 간 합계 차이 0. 수치 오류로 분리한 셀은 없다.
  - 연간 순매출 621,354,896원, 영업이익 127,232,568원, 영업이익률 20.48%, 방문자 368,009, 주문 6,915, 전환율 1.879%, 원가율 52.24%.
  - 2025-11 대비 2026-10은 방문자 +37.8%, 주문 −45.9%, 순매출 −52.9%, 영업이익 −97.2%. 10월 영업이익은 599,642원이고, 영업이익 음수일은 22일이며 그중 14일이 10월이다.
  - 안내 B1은 `실제 기업 실적`, 활용 행은 합성·실습용이다. 인건비 145,000원/일, 임차·시스템비 48,000원/일, 월 할인율이 8.0%에서 0.2%p씩 상승, 반품은 매일 1건 이상이다.
- **생성된 파일 및 URL:**
  - `data/일별실적.csv`
  - `data/월별실적.csv`
  - `data/분기별실적.csv`
  - `outputs/01_business_data_overview.md`
  - 안내 시트의 사이트: https://growthshop-psj.netlify.app/
- **오류 및 미완료 사항:** 원본 수정 없음. CSV 재대조 셀 차이 0. 원인 분석(광고·할인·상품 믹스)은 하지 않았다. 대시보드는 월별실적의 부분집합이라 별도 CSV로 만들지 않았다.

---

## 2026-11-29 16:46–16:52 — Google Sheets 사업실적

- **작업 단계:** 사업실적 데이터를 Google Sheets에 저장. 전략 문안은 쓰지 않음.
- **작업 목적:** `data/`의 일별·월별·분기별 CSV를 Daily_Performance, Monthly_Performance, Quarterly_Performance에 올리고, 건수와 합계가 원본과 같은지 확인한다.
- **활용한 MCP 및 도구:** Google Sheets MCP `gsheets_read_range`, `gsheets_update_range`. 탭 생성은 MCP에 없어 같은 서비스 계정의 Sheets API로 세 탭만 추가했다. 스프레드시트 ID는 `google-sheets-mcp` 기본값 `1RLpiM_OvL4tdGKkI0LYY5MxpZj-1-1M9sxtKAfhpYKo`다.
- **수행 내용:** 헤더 26열과 수치를 유지해 일별 365행, 월별 12행, 분기 4행을 썼다. 기간 열은 텍스트로 저장해 `2025-11`이 날짜로 바뀌지 않게 했다. 업로드 뒤 저장값과 CSV를 셀 단위로 비교하고, MCP로 기간 열과 월·분기 시트 전체를 다시 읽었다.
- **주요 분석 결과:**
  - 세 시트 모두 셀 불일치 0, 데이터 아래 잔여 행 0.
  - 합계 열 20개의 일·월·분기 합이 같다. 순매출 621,354,896원, 영업이익 127,232,568원, 방문자 368,009, 주문 6,915.
  - MCP가 돌려주는 화면값은 비율을 약 10자리로 반올림한다. 저장 수치는 CSV 부동소수점과 같고, 최대 절대차 0이다.
- **생성된 파일 및 URL:**
  - `outputs/02_google_sheets.md`
  - 스프레드시트: https://docs.google.com/spreadsheets/d/1RLpiM_OvL4tdGKkI0LYY5MxpZj-1-1M9sxtKAfhpYKo/edit
  - Daily_Performance: https://docs.google.com/spreadsheets/d/1RLpiM_OvL4tdGKkI0LYY5MxpZj-1-1M9sxtKAfhpYKo/edit#gid=1538777820
  - Monthly_Performance: https://docs.google.com/spreadsheets/d/1RLpiM_OvL4tdGKkI0LYY5MxpZj-1-1M9sxtKAfhpYKo/edit#gid=370825162
  - Quarterly_Performance: https://docs.google.com/spreadsheets/d/1RLpiM_OvL4tdGKkI0LYY5MxpZj-1-1M9sxtKAfhpYKo/edit#gid=631586657
- **오류 및 미완료 사항:** 첫 기록에서 2026-04-17 결제수수료가 4,138원으로 들어갔고, 2026-06-28~2026-09-15 80행이 비어 있었다. 둘 다 같은 MCP 도구로 고친 뒤 재검증했다. 최종 셀 차이는 0이다. 기존 8개 탭은 수정하지 않았다.

---

## 2026-12-06 11:56–12:02 — 사업실적 BigQuery 분석

- **작업 단계:** Business Problem Definition. 월·분기 실적과 이익 구조의 변화를 집계. 전략 문안은 쓰지 않음.
- **작업 목적:** 최근 1년 사업실적에서 매출·영업이익, 방문자·구매 전환율, 원가율·영업이익률, 광고비·판매관리비, 취소·반품률, Q1 대비 Q4 변화를 본다.
- **활용한 MCP 및 도구:** BigQuery MCP `list_datasets`, `list_tables`, `get_table_schema`, `preview_table`, `run_query`. Google Sheets MCP `gsheets_read_range`. 외부 테이블 조회가 Drive 자격 증명에서 막혀, 같은 서비스 계정으로 BigQuery load job을 실행해 네이티브 테이블을 만들었다. `dry_run_query`는 잡 메타데이터 조회로 실패했고 분석 수치에는 쓰지 않았다.
- **수행 내용:** 프로젝트 `growthmarketing-261122-psj`, 리전 US. `growth_marketing.daily_sales`는 Google Sheets `Daily_Performance!A:Z` 외부 테이블이고 조회가 거부됐다. `data/일별실적.csv` 365행을 `marketing_lab.daily_performance`에 적재했다. 정의식 차이 0을 확인한 뒤 `data/business_analysis.sql`의 기간 합계 쿼리를 MCP로 실행했다. 비율은 일별 비율의 평균이 아니라 분자 합 / 분모 합이다. 사업분기는 2025-11부터 3개월씩이다.
- **주요 분석 결과:**
  - 연간 순매출 621,354,896원, 영업이익 127,232,568원, 영업이익률 20.48%, 방문자 368,009, 주문 6,915, 전환율 1.879%, 원가율 52.24%, 취소·반품률 14.29%.
  - Q1 대비 Q4는 방문자 +26.3%, 주문 −38.4%, 전환율 2.592% → 1.265%, 순매출 −45.2%, 영업이익 −86.6%, 이익률 28.80% → 7.03%, 원가율 49.68% → 55.54%, 광고비 +28.8%, 판매관리비 −4.6%, 취소·반품률 10.88% → 18.41%.
  - 영업이익 감소 50,651,193원 = 순매출 감소 91,717,542원 − 매출원가 감소 39,036,326원 − 판매관리비 감소 2,030,023원. 적자 22일 중 21일이 Q4이고 14일이 2026-10이다.
- **생성된 파일 및 URL:**
  - `data/business_analysis.sql`
  - `outputs/03_business_analysis.md`
  - BigQuery `growthmarketing-261122-psj.marketing_lab.daily_performance` (365행)
  - 시트: https://docs.google.com/spreadsheets/d/1RLpiM_OvL4tdGKkI0LYY5MxpZj-1-1M9sxtKAfhpYKo/edit#gid=1538777820
  - 사이트: https://growthshop-psj.netlify.app/
- **오류 및 미완료 사항:** `growth_marketing.daily_sales`는 Drive 자격 증명이 없어 그대로 두었다. 분석은 네이티브 테이블로 완료했다. 2025-11-01과 2026-10-31은 시트 값과 일치한다. 광고·할인·상품 구성의 인과는 분리하지 않았다.

---

## 2026-12-06 12:36–12:38 — 사업실적 BigQuery 재집계

- **작업 단계:** Business Problem Definition. 월·분기 실적과 이익 구조의 변화를 다시 집계. 전략 문안은 쓰지 않음.
- **작업 목적:** 최근 1년 사업실적에서 매출·영업이익, 방문자·구매 전환율, 원가율·영업이익률, 광고비·판매관리비, 취소·반품률, Q1 대비 Q4 변화를 BigQuery에서 다시 확인한다.
- **활용한 MCP 및 도구:** BigQuery MCP `list_datasets`, `list_tables`, `get_table_schema`, `run_query`. Google Sheets MCP `gsheets_read_range`. `dry_run_query`, `create_table`, `insert_rows`는 호출하지 않았다.
- **수행 내용:** 프로젝트 `growthmarketing-261122-psj`, 리전 US. 데이터셋 4개 중 실적 테이블은 `growth_marketing.daily_sales`, `growth_marketing_261206.daily_sales`(둘 다 EXTERNAL), `marketing_lab.daily_performance`(TABLE, 365행)다. 외부 테이블 두 개는 Drive 자격 증명 거부로 조회가 거부됐다. 네이티브 테이블에서 정의식 점검과 연·월·분기 합계를 실행했다. 비율은 분자 합 / 분모 합이다. 사업분기는 2025-11부터 3개월씩이다. 시트 시작일·종료일과 분기 방문자·주문·순매출·광고비·판매관리비·영업이익을 BigQuery 합계와 비교했다.
- **주요 분석 결과:**
  - 정의식 차이 0, 365일, 2025-11-01~2026-10-31. 연간 순매출 621,354,896원, 영업이익 127,232,568원, 영업이익률 20.48%, 방문자 368,009, 주문 6,915, 전환율 1.879%, 원가율 52.24%, 취소·반품률 14.29%.
  - Q1 대비 Q4는 방문자 +26.3%, 주문 −38.4%, 전환율 2.592% → 1.265%, 순매출 −45.2%, 영업이익 −86.6%, 이익률 28.80% → 7.03%, 원가율 49.68% → 55.54%, 광고비 +28.8%, 판매관리비 −4.6%, 취소·반품률 10.88% → 18.41%.
  - 시트 분기 4행과 BigQuery 분기 합계는 같다. 2025-11-01 영업이익 678,129원, 2026-10-31 영업이익 121,399원.
- **생성된 파일 및 URL:**
  - `data/business_analysis.sql`
  - `outputs/03_business_analysis.md`
  - BigQuery `growthmarketing-261122-psj.marketing_lab.daily_performance` (365행, 이번 실행에서 다시 적재하지 않음)
  - 시트: https://docs.google.com/spreadsheets/d/1RLpiM_OvL4tdGKkI0LYY5MxpZj-1-1M9sxtKAfhpYKo/edit#gid=1538777820
  - 사이트: https://growthshop-psj.netlify.app/
- **오류 및 미완료 사항:** `growth_marketing.daily_sales`와 `growth_marketing_261206.daily_sales`는 Drive 자격 증명이 없어 조회하지 못했다. 외부 테이블은 수정하지 않았다. 광고·할인·상품 구성의 인과는 분리하지 않았다.
