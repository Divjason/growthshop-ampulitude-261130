
from pathlib import Path
import pandas as pd
import plotly.express as px
from mcp.server import MCPServer

# 1. 프로젝트 공유 폴더
BASE_DIR = Path(__file__).resolve().parent
INPUT_DIR = BASE_DIR / "inputs"
OUTPUT_DIR = BASE_DIR / "outputs"

INPUT_DIR.mkdir(exist_ok=True)
OUTPUT_DIR.mkdir(exist_ok=True)

# 2. Plotly MCP 서버 생성
mcp = MCPServer("Plotly MCP")


# 3. 안전한 파일 경로 생성
def safe_path(filename: str, output: bool = False):
    root = OUTPUT_DIR if output else INPUT_DIR

    if not filename or Path(filename).name != filename:
        raise ValueError("파일명만 입력하세요.")

    path = (root / filename).resolve()

    if not path.is_relative_to(root.resolve()):
        raise ValueError("허용되지 않은 파일 경로입니다.")

    return path


# 4. 차트 저장 함수
def save_chart(fig, output_name: str,
               save_png: bool = True) -> dict:

    if not output_name.endswith(".html"):
        raise ValueError("차트 파일명은 .html로 끝나야 합니다.")

    html_path = safe_path(output_name, output=True)

    # 인터랙티브 HTML 차트 저장
    fig.write_html(str(html_path), include_plotlyjs=True)

    result = {"html": str(html_path)}

    # PNG 이미지 추가 저장
    if save_png:
        png_name = Path(output_name).stem + ".png"
        png_path = safe_path(png_name, output=True)

        try:
            fig.write_image(str(png_path), width=1200, height=700)
            result["png"] = str(png_path)
        except Exception as exc:
            result["png_error"] = str(exc)

    return result


# 5. 차트 생성 MCP Tool
@mcp.tool()
def create_chart(
    filename: str,
    x_column: str,
    y_column: str,
    chart_type: str = "bar",
    title: str = "Data Visualization",
    output_name: str = "chart.html",
    from_outputs: bool = True,
    save_png: bool = True
) -> dict:
    """
    CSV 데이터로 bar, line, scatter, pie 차트를 생성하고
    outputs 폴더에 HTML 및 PNG 파일로 저장합니다.
    """

    path = safe_path(filename, output=from_outputs)
    df = pd.read_csv(path)

    # 6. 컬럼 존재 여부 확인
    for column in [x_column, y_column]:
        if column not in df.columns:
            raise ValueError(f"존재하지 않는 컬럼: {column}")

    # 7. 차트 유형별 생성
    if chart_type == "bar":
        fig = px.bar(
            df, x=x_column, y=y_column, title=title
        )

    elif chart_type == "line":
        fig = px.line(
            df, x=x_column, y=y_column, title=title
        )

    elif chart_type == "scatter":
        fig = px.scatter(
            df, x=x_column, y=y_column, title=title
        )

    elif chart_type == "pie":
        fig = px.pie(
            df, names=x_column, values=y_column, title=title
        )

    else:
        raise ValueError(
            "chart_type은 bar, line, scatter, pie 중 하나여야 합니다."
        )

    # 8. 차트 레이아웃 설정
    fig.update_layout(
        template="plotly_white",
        font=dict(size=14),
        title_x=0.5
    )

    # 9. 결과물 저장
    result = save_chart(fig, output_name, save_png)

    return {
        "source": str(path),
        "chart_type": chart_type,
        "title": title,
        "files": result
    }


# 10. MCP 서버 실행
if __name__ == "__main__":
    mcp.run(transport="stdio")
