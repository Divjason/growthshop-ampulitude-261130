import dotenv from "dotenv";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

import { BigQuery } from "@google-cloud/bigquery";
import { z } from "zod";

import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { JWT, OAuth2Client } from "google-auth-library";

// --------------------------------------------------
// 기본 설정
// --------------------------------------------------

dotenv.config();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const credentialsPath = path.resolve(
  __dirname,
  process.env.GOOGLE_APPLICATION_CREDENTIALS ||
    "/Users/admin/Downloads/growth-marketing-261115-master-2/google-sheets-mcp/credentials.json",
);

if (!fs.existsSync(credentialsPath)) {
  throw new Error(
    `credentials.json 파일을 찾을 수 없습니다: ${credentialsPath}`,
  );
}

const credentials = JSON.parse(fs.readFileSync(credentialsPath, "utf8"));

const projectId = process.env.GOOGLE_CLOUD_PROJECT || credentials.project_id;

const defaultLocation = process.env.BIGQUERY_LOCATION || "US";

// --------------------------------------------------
// BigQuery Client
// --------------------------------------------------

// --------------------------------------------------
// Google OAuth 인증 설정
// --------------------------------------------------

const scopes = [
  "https://www.googleapis.com/auth/cloud-platform",
  "https://www.googleapis.com/auth/bigquery",
  "https://www.googleapis.com/auth/drive",
];

// 1. 서비스 계정 인증 클라이언트 직접 생성
const authClient = new JWT({
  email: credentials.client_email,
  key: credentials.private_key,
  scopes,
});

// 2. 자체 서명 JWT Access 방식 비활성화
authClient.useJWTAccessWithScope = false;

// 3. OAuth Access Token 발급
const tokenData = await authClient.authorize();

if (!tokenData.access_token) {
  throw new Error("OAuth Access Token 발급 실패");
}

// 4. 실제 발급된 Scope 검증
const tokenInfo = await new OAuth2Client().getTokenInfo(tokenData.access_token);

if (!tokenInfo.scopes.includes("https://www.googleapis.com/auth/drive")) {
  throw new Error("Google Drive OAuth Scope 누락");
}

console.error("[AUTH] OAuth Access Token 발급 성공");
console.error("[AUTH] Service Account:", credentials.client_email);
console.error("[AUTH] Granted Scopes:", tokenInfo.scopes);

// --------------------------------------------------
// BigQuery Client
// --------------------------------------------------

const bigquery = new BigQuery({
  projectId,
  authClient,
});

// SDK 초기화 이후에도 자체 서명 방식 비활성화
authClient.useJWTAccessWithScope = false;

// --------------------------------------------------
// MCP Server
// --------------------------------------------------

const server = new McpServer({
  name: "google-bigquery-mcp",
  version: "1.0.0",
});

// --------------------------------------------------
// Utility
// --------------------------------------------------

function safeStringify(value) {
  return JSON.stringify(
    value,
    (key, val) => {
      if (typeof val === "bigint") {
        return val.toString();
      }

      return val;
    },
    2,
  );
}

function success(data) {
  return {
    content: [
      {
        type: "text",
        text: safeStringify(data),
      },
    ],
  };
}

function failure(error) {
  return {
    content: [
      {
        type: "text",
        text: safeStringify({
          error: true,
          message: error?.message || String(error),
          errors: error?.errors || null,
        }),
      },
    ],
    isError: true,
  };
}

function validateIdentifier(value, label) {
  if (!/^[A-Za-z0-9_-]+$/.test(value)) {
    throw new Error(
      `${label}에 허용되지 않은 문자가 포함되어 있습니다: ${value}`,
    );
  }

  return value;
}

function isReadOnlyQuery(sql) {
  const normalized = sql
    .replace(/--.*$/gm, "")
    .replace(/\/\*[\s\S]*?\*\//g, "")
    .trim()
    .toUpperCase();

  return normalized.startsWith("SELECT") || normalized.startsWith("WITH");
}

// ==================================================
// TOOL 1. Dataset 목록
// ==================================================

server.registerTool(
  "list_datasets",
  {
    title: "List BigQuery Datasets",
    description:
      "현재 Google Cloud Project에서 접근 가능한 BigQuery Dataset을 조회합니다.",
    inputSchema: {},
  },
  async () => {
    try {
      const [datasets] = await bigquery.getDatasets();

      const result = datasets.map((dataset) => ({
        id: dataset.id,
        projectId: dataset.projectId,
        fullId: `${dataset.projectId}.${dataset.id}`,
      }));

      return success({
        projectId,
        count: result.length,
        datasets: result,
      });
    } catch (error) {
      return failure(error);
    }
  },
);

// ==================================================
// TOOL 2. Table 목록
// ==================================================

server.registerTool(
  "list_tables",
  {
    title: "List BigQuery Tables",
    description:
      "특정 BigQuery Dataset에 존재하는 Table/View 목록을 조회합니다.",
    inputSchema: {
      dataset_id: z.string(),
    },
  },
  async ({ dataset_id }) => {
    try {
      validateIdentifier(dataset_id, "dataset_id");

      const [tables] = await bigquery.dataset(dataset_id).getTables();

      const result = [];

      for (const table of tables) {
        const [metadata] = await table.getMetadata();

        result.push({
          id: table.id,
          type: metadata.type,
          numRows: metadata.numRows,
          numBytes: metadata.numBytes,
          creationTime: metadata.creationTime,
          lastModifiedTime: metadata.lastModifiedTime,
        });
      }

      return success({
        datasetId: dataset_id,
        count: result.length,
        tables: result,
      });
    } catch (error) {
      return failure(error);
    }
  },
);

// ==================================================
// TOOL 3. Table Schema
// ==================================================

server.registerTool(
  "get_table_schema",
  {
    title: "Get BigQuery Table Schema",
    description:
      "BigQuery Table의 컬럼명, 데이터타입, Mode 및 nested field 구조를 조회합니다.",
    inputSchema: {
      dataset_id: z.string(),
      table_id: z.string(),
    },
  },
  async ({ dataset_id, table_id }) => {
    try {
      validateIdentifier(dataset_id, "dataset_id");
      validateIdentifier(table_id, "table_id");

      const table = bigquery.dataset(dataset_id).table(table_id);

      const [metadata] = await table.getMetadata();

      return success({
        projectId,
        datasetId: dataset_id,
        tableId: table_id,

        type: metadata.type,

        numRows: metadata.numRows,

        numBytes: metadata.numBytes,

        schema: metadata.schema,
      });
    } catch (error) {
      return failure(error);
    }
  },
);

// ==================================================
// TOOL 4. Table Preview
// ==================================================

server.registerTool(
  "preview_table",
  {
    title: "Preview BigQuery Table",
    description: "특정 BigQuery Table의 일부 행을 미리 조회합니다.",
    inputSchema: {
      dataset_id: z.string(),
      table_id: z.string(),
      limit: z.number().int().min(1).max(100).default(10),
    },
  },
  async ({ dataset_id, table_id, limit }) => {
    try {
      validateIdentifier(dataset_id, "dataset_id");
      validateIdentifier(table_id, "table_id");

      const sql = `
        SELECT *
        FROM \`${projectId}.${dataset_id}.${table_id}\`
        LIMIT ${limit}
      `;

      const [rows] = await bigquery.query({
        query: sql,
        location: defaultLocation,
        useLegacySql: false,
      });

      return success({
        datasetId: dataset_id,
        tableId: table_id,
        count: rows.length,
        rows,
      });
    } catch (error) {
      return failure(error);
    }
  },
);

// ==================================================
// TOOL 5. SQL Dry Run
// ==================================================

server.registerTool(
  "dry_run_query",
  {
    title: "Dry Run BigQuery SQL",
    description:
      "SQL을 실제 실행하지 않고 문법과 예상 스캔 데이터 용량을 검사합니다.",
    inputSchema: {
      sql: z.string().min(1),
      location: z.string().optional(),
    },
  },
  async ({ sql, location }) => {
    try {
      const [job] = await bigquery.createQueryJob({
        query: sql,
        location: location || defaultLocation,
        useLegacySql: false,
        dryRun: true,
      });

      const [metadata] = await job.getMetadata();

      const bytes = metadata.statistics?.query?.totalBytesProcessed || "0";

      return success({
        valid: true,
        totalBytesProcessed: bytes,
        estimatedMB: Number(bytes) / 1024 / 1024,
        estimatedGB: Number(bytes) / 1024 / 1024 / 1024,
      });
    } catch (error) {
      return failure(error);
    }
  },
);

// ==================================================
// TOOL 6. Read-only SQL Query
// ==================================================

server.registerTool(
  "run_query",
  {
    title: "Run BigQuery SQL",
    description:
      "SELECT 또는 WITH 기반의 읽기 전용 BigQuery Standard SQL을 실행합니다.",
    inputSchema: {
      sql: z.string().min(1),

      location: z.string().optional(),

      maximum_bytes_billed: z.string().optional(),
    },
  },
  async ({ sql, location, maximum_bytes_billed }) => {
    try {
      if (!isReadOnlyQuery(sql)) {
        throw new Error(
          "run_query는 안전을 위해 SELECT 또는 WITH 쿼리만 허용합니다.",
        );
      }

      const options = {
        query: sql,
        location: location || defaultLocation,
        useLegacySql: false,
      };

      if (maximum_bytes_billed) {
        options.maximumBytesBilled = maximum_bytes_billed;
      }

      const [rows] = await bigquery.query(options);

      return success({
        rowCount: rows.length,
        rows,
      });
    } catch (error) {
      return failure(error);
    }
  },
);

// ==================================================
// TOOL 7. Table 생성
// ==================================================

server.registerTool(
  "create_table",
  {
    title: "Create BigQuery Table",
    description: "지정된 Dataset에 새로운 BigQuery Table을 생성합니다.",
    inputSchema: {
      dataset_id: z.string(),

      table_id: z.string(),

      fields: z.array(
        z.object({
          name: z.string(),

          type: z.enum([
            "STRING",
            "INTEGER",
            "FLOAT",
            "NUMERIC",
            "BOOLEAN",
            "DATE",
            "DATETIME",
            "TIMESTAMP",
            "TIME",
            "JSON",
          ]),

          mode: z
            .enum(["NULLABLE", "REQUIRED", "REPEATED"])
            .default("NULLABLE"),
        }),
      ),
    },
  },
  async ({ dataset_id, table_id, fields }) => {
    try {
      validateIdentifier(dataset_id, "dataset_id");
      validateIdentifier(table_id, "table_id");

      const [table] = await bigquery.dataset(dataset_id).createTable(table_id, {
        schema: {
          fields,
        },
      });

      return success({
        message: "BigQuery Table이 생성되었습니다.",
        projectId,
        datasetId: dataset_id,
        tableId: table.id,
      });
    } catch (error) {
      return failure(error);
    }
  },
);

// ==================================================
// TOOL 8. Row Insert
// ==================================================

server.registerTool(
  "insert_rows",
  {
    title: "Insert BigQuery Rows",
    description: "BigQuery Table에 JSON 형태의 여러 Row를 추가합니다.",
    inputSchema: {
      dataset_id: z.string(),
      table_id: z.string(),

      rows: z.array(z.record(z.string(), z.any())).min(1),
    },
  },
  async ({ dataset_id, table_id, rows }) => {
    try {
      validateIdentifier(dataset_id, "dataset_id");
      validateIdentifier(table_id, "table_id");

      await bigquery.dataset(dataset_id).table(table_id).insert(rows);

      return success({
        message: "Rows가 추가되었습니다.",
        datasetId: dataset_id,
        tableId: table_id,
        insertedRows: rows.length,
      });
    } catch (error) {
      return failure(error);
    }
  },
);

// --------------------------------------------------
// 서버 실행
// --------------------------------------------------

async function main() {
  const transport = new StdioServerTransport();

  await server.connect(transport);

  console.error("BigQuery MCP Server started");
}

main().catch((error) => {
  console.error("Fatal Error:", error);
  process.exit(1);
});
