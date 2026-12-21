from PIL import Image, ImageDraw, ImageFont

FONT_PATH = "IBM_VGA_9x16.otb"  # Or your .ttf file
OUTPUT_PATH = "ibm_vga_9x16.png"

CELL_W, CELL_H = 9, 16
COLS, ROWS = 16, 16
FONT_SIZE = 16
Y_OFFSET = 0          # Tweak by ±1 if metrics total != 16
TRANSPARENT_BG = True # False outputs white-on-black grayscale PNG

# CP437 graphical symbols for control slots 0x00-0x1F and 0x7F
LOW_GLYPHS = (
    " \u263a\u263b\u2665\u2666\u2663\u2660\u2022"      # 0x00-0x07
    "\u25d8\u25cb\u25d9\u2642\u2640\u266a\u266b\u263c"  # 0x08-0x0F
    "\u25ba\u25c4\u2195\u203c\u00b6\u00a7\u25ac\u21a8"  # 0x10-0x17
    "\u2191\u2193\u2192\u2190\u221f\u2194\u25b2\u25bc"  # 0x18-0x1F
)

def cp437_char(code: int) -> str:
    if code < 0x20:
        return LOW_GLYPHS[code]
    if code == 0x7F:
        return "\u2302"  # House (⌂)
    return bytes([code]).decode("cp437")

font = ImageFont.truetype(FONT_PATH, FONT_SIZE)
ascent, descent = font.getmetrics()
print(f"Loaded {FONT_PATH} (ascent={ascent}, descent={descent}, total={ascent + descent})")

# Render onto an 8-bit mask first so 1-bit fontmode produces zero fringing
mask = Image.new("L", (COLS * CELL_W, ROWS * CELL_H), 0)
draw = ImageDraw.Draw(mask)
draw.fontmode = "1"  # Disable anti-aliasing

for code in range(256):
    x = (code % COLS) * CELL_W
    y = (code // COLS) * CELL_H + Y_OFFSET
    draw.text((x, y), cp437_char(code), font=font, fill=255, anchor="la")

if TRANSPARENT_BG:
    out = Image.new("RGBA", mask.size, (255, 255, 255, 0))
    out.putalpha(mask)
else:
    out = mask

out.save(OUTPUT_PATH)
print(f"Saved {OUTPUT_PATH} ({out.width}x{out.height})")
