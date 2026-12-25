"""Bütün sahneleri üretip uygulamaya yerleştirir (app/assets/scenes).

  python tool/scenes/build.py [--raw KLASÖR]   # bpy ve pillow gerekir

Gece sahneleri app/assets/scenes, aydınlık sabah sahneleri (render.py --day)
bunun day/ klasörüne yazılır; kadraj ve kareler ikisinde aynıdır.
Dinlenme sahnesi WIDE kat geniştir (ana sayfa); demleme ekranı ortasını gösterir,
dökme sahnesi ve kareler dar kadrajdadır.

Her yöntem için dinlenme sahnesi, dökmeli yöntemlerde su dökme sahnesi ve
kahvenin seviyesini gösteren FRAMES kare. Kareler sahnenin yalnız REGIONS
içindeki parçasıdır; kenarları yumuşatılır ki tam sahnenin üstüne dikişsiz
otursun. REGIONS, app/lib/ui/brew_scene.dart ile aynı olmalıdır (test).
"""
import argparse, os, pathlib, subprocess, sys
from PIL import Image, ImageDraw, ImageFilter
HERE = pathlib.Path(__file__).parent; OUT = HERE.parent.parent / "app/assets/scenes"
FRAMES = 8; WIDE = 1.35; BASE_FILL = .8
REGIONS = {
    "v60": (.24, .42, .88, .68), "chemex": (.18, .42, .84, .69), "espresso": (.30, .34, .84, .66),
    "frenchPress": (.22, .34, .82, .68), "aeropress": (.26, .08, .76, .50), "dripMachine": (.20, .37, .88, .68),
    "coldBrew": (.18, .38, .82, .69), "turkish": (.15, .30, .80, .47),
}
METHODS = [*REGIONS, "mokaPot"]; POUR = ("v60", "chemex", "espresso")
ap = argparse.ArgumentParser(); ap.add_argument("--raw", default="raw"); A = ap.parse_args()
raw = pathlib.Path(A.raw); raw.mkdir(exist_ok=True, parents=True); (OUT/"day").mkdir(exist_ok=True, parents=True)
def render(m, name, *args, day=False):
    if day: name, args = "day_"+name, (*args, "--day")
    p = raw / f"{name}.png"
    if not p.exists():
        tmp = raw / f"tmp_{name}.png"
        subprocess.run([sys.executable, str(HERE / "render.py"), m, str(tmp.resolve()), *args], check=True, stdout=subprocess.DEVNULL)
        os.replace(tmp, p)
    return Image.open(p).convert("RGB")
SIZE = ("--width", "864", "--spp", "40")
def thumb(im, m, out):
    """Liste satırı için kare küçük resim."""
    w = im.width; side = round(w/WIDE); cy = int(im.height*.43); x = (w-side)//2
    im.crop((x, cy-side//2, x+side, cy+side//2)).resize((192, 192), Image.LANCZOS).save(out / f"{m}_thumb.webp", quality=90, method=6)
def base(m, day=False):
    out = OUT/"day" if day else OUT
    im = render(m, m+"_wide", "--fill", str(BASE_FILL), *SIZE, "--wide", str(WIDE), day=day); im.save(out / f"{m}.webp", quality=92, method=6); thumb(im, m, out)
    if m in POUR: render(m, m+"_pour", "--fill", str(BASE_FILL), "--pour", *SIZE, day=day).save(out / f"{m}_pour.webp", quality=92, method=6)
    print(m, "gündüz" if day else "gece", flush=True)
def frames(m, day=False):
    out = OUT/"day" if day else OUT; box = REGIONS[m]
    for i in range(FRAMES):
        im = render(m, f"{m}_{i}", "--fill", str(round(i/(FRAMES-1), 3)), *SIZE, "--region", ",".join(map(str, box)), *(["--pour"] if m == "espresso" else []), day=day)
        a = Image.new("L", im.size, 0); ImageDraw.Draw(a).rectangle((18, 18, im.width-19, im.height-19), fill=255)
        im.putalpha(a.filter(ImageFilter.GaussianBlur(8))); im.save(out / f"{m}_{i}.webp", quality=90, method=6)
    print(m, "kareler", "gündüz" if day else "gece", flush=True)
def icon():
    """iOS ve Android uygulama simgesi, bütün boyutlar."""
    im = render("icon", "icon", "--width", "1024", "--spp", "64")
    root = HERE.parent.parent / "app"
    for f in (root / "ios/Runner/Assets.xcassets/AppIcon.appiconset").glob("Icon-App-*.png"):
        pt, k = f.stem.removeprefix("Icon-App-").split("@"); n = round(float(pt.split("x")[0])*int(k[0]))
        im.resize((n, n), Image.LANCZOS).save(f)
    for d, n in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        im.resize((n, n), Image.LANCZOS).save(root / f"android/app/src/main/res/mipmap-{d}/ic_launcher.png")
for day in (False, True):
    for m in METHODS: base(m, day)
    for m in REGIONS: frames(m, day)
icon()
