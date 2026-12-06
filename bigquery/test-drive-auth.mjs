import fs from "node:fs";
import { JWT, OAuth2Client } from "google-auth-library";

// =====================================
// 1. 기본 설정
// =====================================

const credentialsPath = "../google-sheets-mcp/credentials.json";

const credentials = JSON.parse(fs.readFileSync(credentialsPath, "utf8"));

const projectId = "growthmarketing-261122-psj";

const scopes = [
  "https://www.googleapis.com/auth/cloud-platform",
  "https://www.googleapis.com/auth/bigquery",
  "https://www.googleapis.com/auth/drive",
];

// =====================================
// 2. 인증 클라이언트 직접 생성
// =====================================

const authClient = new JWT({
  email: credentials.client_email,
  key: credentials.private_key,
  scopes,
});

// 자체 서명 JWT 방식 비활성화
authClient.useJWTAccessWithScope = false;

try {
  // =====================================
  // 3. OAuth Access Token 직접 발급
  // =====================================

  const tokenData = await authClient.authorize();
  const accessToken = tokenData.access_token;

  if (!accessToken) {
    throw new Error("Access Token 발급 실패");
  }

  console.log("STEP 1: Access Token 발급 성공");
  console.log("Service Account:", credentials.client_email);

  // =====================================
  // 4. 실제 발급된 Scope 확인
  // =====================================

  const oauthClient = new OAuth2Client();

  const tokenInfo = await oauthClient.getTokenInfo(accessToken);

  console.log("STEP 2: 실제 발급된 Scope");
  console.log(tokenInfo.scopes);

  // =====================================
  // 5. Google Drive API 직접 테스트
  // =====================================

  const driveResponse = await fetch(
    "https://www.googleapis.com/drive/v3/files?pageSize=5&fields=files(id,name,mimeType)",
    {
      headers: {
        Authorization: `Bearer ${accessToken}`,
      },
    },
  );

  console.log("STEP 3: Drive API 테스트");
  console.log("HTTP Status:", driveResponse.status);
  console.log(await driveResponse.json());

  // =====================================
  // 6. BigQuery REST API 직접 테스트
  // =====================================

  const query = `
    SELECT *
    FROM \`${projectId}.growth_marketing.daily_sales\`
    LIMIT 5
  `;

  const response = await fetch(
    `https://bigquery.googleapis.com/bigquery/v2/projects/${projectId}/queries`,
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${accessToken}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        query,
        useLegacySql: false,
        location: "US",
        timeoutMs: 200000,
      }),
    },
  );

  console.log("STEP 4: BigQuery REST API 테스트");
  console.log("HTTP Status:", response.status);

  const result = await response.json();

  console.log(JSON.stringify(result, null, 2));
} catch (error) {
  console.error("TEST FAILED:", error.message);
}
