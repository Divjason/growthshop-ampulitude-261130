from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

OUT = Path("/Users/admin/Downloads/growth-marketing-261115-master-2/outputs/instagram/_build")
FONT_DIR = Path("/Users/admin/Library/Fonts")
W, H = 1080, 1920
BOX = (70, 800, 1010, 1120)  # x0, y0, x1, y1 from top
MAX_W = 860

CARDS = [
    (
        "ov01.png",
        [
            ("Find your", "Pretendard-Medium.otf", 52, 255),
            ("everyday favorite.", "Pretendard-Bold.otf", 64, 255),
        ],
    ),
    (
        "ov02.png",
        [
            ("어디부터 봐야 할지", "Pretendard-Bold.otf", 54, 255),
            ("모를 때", "Pretendard-Bold.otf", 54, 255),
        ],
    ),
    (
        "ov03.png",
        [
            ("당신의 일상에 영감을 더하는", "Pretendard-Medium.otf", 42, 255),
            ("취향의 발견.", "Pretendard-Bold.otf", 58, 255),
        ],
    ),
    (
        "ov04.png",
        [
            ("CURATED COLLECTION", "Pretendard-Regular.otf", 34, 235),
            ("DISCOVER YOUR STYLE", "Pretendard-Bold.otf", 52, 255),
        ],
    ),
    (
        "ov05.png",
        [
            ("GrowthShop", "Pretendard-Bold.otf", 76, 255),
            ("growthshop-psj.netlify.app", "Pretendard-Regular.otf", 34, 255),
        ],
    ),
]


def fit_font(text: str, file_name: str, max_size: int) -> ImageFont.FreeTypeFont:
    size = max_size
    while size >= 22:
        font = ImageFont.truetype(str(FONT_DIR / file_name), size)
        bbox = font.getbbox(text)
        if bbox[2] - bbox[0] <= MAX_W:
            return font
        size -= 1
    return ImageFont.truetype(str(FONT_DIR / file_name), 22)


def render(name: str, lines: list[tuple[str, str, int, int]]) -> None:
    image = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(BOX, radius=28, fill=(0, 0, 0, 117))

    fitted = []
    for text, file_name, max_size, alpha in lines:
        font = fit_font(text, file_name, max_size)
        bbox = font.getbbox(text)
        fitted.append((text, font, bbox[2] - bbox[0], bbox[3] - bbox[1], alpha, file_name))

    gap = 22
    total = sum(item[3] for item in fitted) + gap * (len(fitted) - 1)
    box_cy = (BOX[1] + BOX[3]) / 2
    y = box_cy - total / 2

    for text, font, width, height, alpha, file_name in fitted:
        x = (W - width) / 2
        draw.text(
            (x, y),
            text,
            font=font,
            fill=(255, 255, 255, alpha),
            stroke_width=2,
            stroke_fill=(0, 0, 0, 160),
        )
        print(f"{name} | {text} | {file_name} {font.size}pt | width {width}")
        y += height + gap

    image.save(OUT / name)


for name, lines in CARDS:
    render(name, lines)
