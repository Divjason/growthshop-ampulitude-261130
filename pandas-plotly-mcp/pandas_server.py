
from pathlib import Path
import pandas as pd
from mcp.server import MCPServer

# 1. 현재 파일이 위치한 프로젝트 루트
BASE_DIR = Path(__file__).resolve().parent

# 2. 두 MCP 서버가 공유하는 입출력 폴더
INPUT_DIR = BASE_DIR / "inputs"
OUTPUT_DIR = BASE_DIR / "outputs"

INPUT_DIR.mkdir(exist_ok=True)
OUTPUT_DIR.mkdir(exist_ok=True)

# 3. Pandas MCP 서버 생성
mcp = MCPServer("Pandas MCP")


# 4. 허용된 공유 폴더 내 파일 경로만 반환
def safe_path(filename: str, output: bool = False):
    root = OUTPUT_DIR if output else INPUT_DIR

    # 파일명에 절대경로나 상위 디렉터리 이동 금지
    if not filename or Path(filename).name != filename:
        raise ValueError("파일명만 입력하세요.")

    path = (root / filename).resolve()

    if not path.is_relative_to(root.resolve()):
        raise ValueError("허용되지 않은 파일 경로입니다.")

    return path


# 5. CSV 파일 목록 확인
@mcp.tool()
def list_csv_files() -> dict:
    """inputs와 outputs 폴더의 CSV 파일 목록 조회"""
    return {
        "inputs": sorted(p.name for p in INPUT_DIR.glob("*.csv")),
        "outputs": sorted(p.name for p in OUTPUT_DIR.glob("*.csv"))
    }


# 6. CSV 파일 미리보기
@mcp.tool()
def preview_csv(filename: str, rows: int = 5,
                from_outputs: bool = False) -> dict:
    """CSV 파일의 상위 데이터, 컬럼, 결측값 확인"""
    root = OUTPUT_DIR if from_outputs else INPUT_DIR
    path = safe_path(filename, from_outputs)

    df = pd.read_csv(path)

    return {
        "file": str(path),
        "total_rows": len(df),
        "columns": df.columns.tolist(),
        "dtypes": df.dtypes.astype(str).to_dict(),
        "missing": df.isna().sum().to_dict(),
        "preview": df.head(max(1, min(rows, 100)))
                     .to_json(orient="records", force_ascii=False)
    }


# 7. 결측값 제거 후 CSV 저장
@mcp.tool()
def drop_missing_rows(filename: str,
                      output_filename: str) -> dict:
    """결측값이 포함된 행을 제거하여 outputs에 저장"""
    source = safe_path(filename)
    target = safe_path(output_filename, output=True)

    df = pd.read_csv(source)
    original_rows = len(df)

    cleaned = df.dropna()
    cleaned.to_csv(target, index=False, encoding="utf-8-sig")

    return {
        "original_rows": original_rows,
        "remaining_rows": len(cleaned),
        "removed_rows": original_rows - len(cleaned),
        "saved_to": str(target)
    }


# 8. 그룹별 집계
@mcp.tool()
def group_aggregate(
    filename: str,
    group_column: str,
    value_column: str,
    operation: str = "sum",
    output_filename: str = "aggregated.csv",
    from_outputs: bool = False
) -> dict:
    """그룹별 sum, mean, count, min, max 집계 후 CSV 저장"""

    allowed = {"sum", "mean", "count", "min", "max"}

    if operation not in allowed:
        raise ValueError(f"지원 연산: {sorted(allowed)}")

    df = pd.read_csv(safe_path(filename, from_outputs))

    for column in [group_column, value_column]:
        if column not in df.columns:
            raise ValueError(f"존재하지 않는 컬럼: {column}")

    result = (
        df.groupby(group_column, dropna=False)[value_column]
          .agg(operation)
          .reset_index()
    )

    target = safe_path(output_filename, output=True)
    result.to_csv(target, index=False, encoding="utf-8-sig")

    return {
        "operation": operation,
        "rows": len(result),
        "saved_to": str(target),
        "preview": result.head(20).to_dict(orient="records")
    }


# 9. MCP 서버 실행
if __name__ == "__main__":
    mcp.run(transport="stdio")
