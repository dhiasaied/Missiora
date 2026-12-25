"""Draws the app icon, the notification icon and the launch mark.

    python tool/make_icons.py        (same needs as make_icon_font.py)

The icon is the "mark" of the icon family: an M whose valley holds the eyelet
of a luggage label, which also reads as a person with raised arms.
"""
import json
import pathlib
from PIL import Image, ImageDraw

from make_icon_font import ICONS, fat, rings, svg_path

ROOT = pathlib.Path(__file__).resolve().parent.parent
MAIN, ACCENT = (11, 79, 82, 255), (255, 196, 46, 255)
MARK = ICONS['mark'][0]
S = 2048


def draw(height, ground, ink=ACCENT):
    """The mark, [height] being the share of the canvas it takes."""
    im = Image.new('RGBA', (S, S), ground)
    d = ImageDraw.Draw(im)
    k = S * height / 20
    at = lambda ring: [((x - 12) * k + S / 2, (y - 12) * k + S / 2) for x, y in ring]
    hole = ground if ground[3] else (0, 0, 0, 0)
    d.polygon(at(MARK.exterior.coords), fill=ink)
    for inner in MARK.interiors:
        d.polygon(at(inner.coords), fill=hole)
    return im


def main():
    res = ROOT / 'android/app/src/main/res'
    full, front = draw(0.70, MAIN), draw(0.50, (0, 0, 0, 0))
    for name, k in {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}.items():
        folder = res / f'mipmap-{name}'
        full.resize((int(48 * k),) * 2, Image.LANCZOS).save(folder / 'ic_launcher.png')
        front.resize((int(108 * k),) * 2, Image.LANCZOS).save(folder / 'ic_launcher_foreground.png')

    def vector(size, colour, scale=1.0, view=24):
        off = view / 2 - 12 * scale
        return ('<?xml version="1.0" encoding="utf-8"?>\n<!-- Written by tool/make_icons.py -->\n'
                '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
                f'    android:width="{size}dp" android:height="{size}dp"\n'
                f'    android:viewportWidth="{view}" android:viewportHeight="{view}">\n'
                f'    <path android:fillColor="{colour}" android:fillType="evenOdd"\n'
                f'        android:pathData="{svg_path(MARK, scale, off, off)}"/>\n</vector>\n')

    for name, xml in {'ic_notification': vector(24, '#FFFFFFFF'),
                      'brand_mark': vector(112, '#FFFFC42E'),
                      # One colour, for Android's themed icons.
                      'ic_launcher_monochrome': vector(108, '#FFFFFFFF', 2.7, 108)}.items():
        (res / f'drawable/{name}.xml').write_text(xml, encoding='utf8', newline='\n')

    assets = ROOT / 'ios/Runner/Assets.xcassets'
    ios = assets / 'AppIcon.appiconset'
    for image in json.loads((ios / 'Contents.json').read_text())['images']:
        side = round(float(image['size'].split('x')[0]) * int(image['scale'][0]))
        full.convert('RGB').resize((side, side), Image.LANCZOS).save(ios / image['filename'])
    launch = draw(0.92, (0, 0, 0, 0))
    for k, name in enumerate(['LaunchImage', 'LaunchImage@2x', 'LaunchImage@3x'], 1):
        launch.resize((112 * k,) * 2, Image.LANCZOS).save(assets / f'LaunchImage.imageset/{name}.png')

    sheet = Image.new('RGB', (1000, 330), (238, 243, 243))
    x = 40
    for side in (256, 128, 72, 48, 32, 24, 16):
        icon, mask = full.resize((side, side), Image.LANCZOS), Image.new('L', (side * 4,) * 2, 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, side * 4, side * 4], side * 0.9, fill=255)
        sheet.paste(icon, (x, 290 - side), mask.resize((side, side), Image.LANCZOS))
        x += side + 36
    sheet.save(ROOT / 'docs/design/app-icon.png', optimize=True)


if __name__ == '__main__':
    main()
