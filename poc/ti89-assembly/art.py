"""Build TI-89 LCD assets from integer pixel art and export a title preview."""
import os
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "build"
FONT_PATH = Path(os.environ.get("NEOFIGHT_FONT_DIR", "/usr/share/fonts/truetype/dejavu"))

def font(size, face="SansMono-Bold"):
    return ImageFont.truetype(str(FONT_PATH / f"DejaVu{face}.ttf"), size)

def lettering(value, size, width, height):
    face = font(size, "Sans-BoldOblique")
    box = face.getbbox(value)
    mask = Image.new("L", (box[2]-box[0], box[3]-box[1]))
    ImageDraw.Draw(mask).text((-box[0], -box[1]), value, 255, font=face)
    return mask.resize((width,height), Image.Resampling.LANCZOS).point(lambda p: 255 if p >= 132 else 0)

def title():
    im = Image.new("L", (160,100), 3)
    d = ImageDraw.Draw(im)
    d.rectangle((2,2,157,97),outline=1)
    d.rectangle((5,5,154,94),outline=2)
    # Radial speed lines and inlaid lightning behind the wordmark.
    for x in range(-54,220,12):
        d.line((80,50,x,7),fill=2)
        d.line((80,50,x,92),fill=2)
    d.polygon([(109,6),(143,6),(119,32),(139,32),(86,78),(99,47),(80,47)],fill=1)
    d.line([(139,7),(114,34),(134,34),(89,73)],fill=0,width=1)
    d.polygon([(7,66),(27,45),(22,61),(37,61),(10,80),(17,67)],fill=2)
    for x,y in ((20,30),(147,23),(144,56),(23,75),(134,74),(36,13)):
        d.line((x-2,y,x+2,y),fill=0)
        d.line((x,y-2,x,y+2),fill=0)
    d.rectangle((18,9,82,17),fill=3)
    d.text((21,7),"TITAN / TI-89",fill=1,font=font(8))
    for mark,w,h,x,y in (("NEO",77,24,39,21),("FIGHTERS",132,22,13,47)):
        mask=lettering(mark,34,w,h)
        for dx,dy,shade in ((3,3,3),(-1,0,3),(1,0,3),(0,-1,3),(0,1,3),(1,1,2),(0,0,0)):
            im.paste(shade,(x+dx,y+dy),mask)
    d.rectangle((43,72,115,78),fill=3)
    d.text((50,70),"68K ARCADE POC",fill=1,font=font(7))
    d.rounded_rectangle((36,82,123,94),radius=3,fill=0,outline=2)
    d.text((47,81),"PRESS ENTER",fill=3,font=font(10))
    return im

def arena():
    im=Image.new("L",(160,100),0)
    d=ImageDraw.Draw(im)
    d.rectangle((0,0,159,99),outline=1)
    d.rectangle((3,10,70,17),outline=1)
    d.rectangle((89,10,156,17),outline=1)
    d.text((5,1),"YOU",fill=1,font=font(8))
    d.text((132,1),"CPU",fill=1,font=font(8))
    d.text((72,8),"VS",fill=1,font=font(10))
    d.line((1,20,158,20),fill=1)
    # Skyline using sparse stipple so the fighters read clearly.
    for x,w,h in [(2,12,13),(15,15,17),(31,11,10),(43,12,23),(56,21,15),(78,13,19),
                  (92,12,10),(105,14,21),(120,12,13),(133,14,17),(148,10,24)]:
        for y in range(73-h,74):
            for col in range(x,x+w):
                if (col+y*3)%7==0:
                    d.point((col,y),fill=1)
    d.line((1,76,158,76),fill=1)
    for x in range(8,160,12):
        d.line((x,77,x-3,80),fill=1)
    d.line((1,82,158,82),fill=1)
    d.text((5,82),"NEO",fill=1,font=font(8))
    d.text((5,90),"R1",fill=1,font=font(8))
    return im

def fighter(pose):
    facing_left = pose in ("cpu", "hit", "cpu_punch", "cpu_kick")
    pose = pose.removeprefix("cpu_")
    im=Image.new("L",(32,36),0)
    d=ImageDraw.Draw(im)
    # Value 0 is transparent. Values 1 and 2 are white and black.
    def limb(points,width=6):
        d.line(points,fill=2,width=width,joint="curve")
        d.line(points,fill=1,width=max(2,width-3),joint="curve")
    front, rear = ([(17,22),(23,26),(30,17)],[(14,23),(12,28),(9,34)]) if pose=="kick" else ([(17,23),(22,29),(25,34)],[(14,23),(12,29),(7,34)])
    limb(rear,6)
    limb(front,6)
    d.line((6,34,10,34),fill=2,width=2)
    if pose!="kick":
        d.line((24,34,29,34),fill=2,width=2)
    limb([(12,13),(7,17),(10,20)],5)
    d.polygon([(12,11),(20,11),(22,19),(19,25),(13,25),(10,19)],fill=2)
    d.polygon([(13,12),(18,12),(20,18),(18,23),(14,23),(12,18)],fill=1)
    d.line([(13,16),(18,18),(19,21)],fill=2,width=1)
    arm = {"punch":[(18,13),(23,14),(29,13)], "cast":[(18,13),(23,19),(28,17)],
           "kick":[(18,13),(21,16),(18,20)]}.get(pose,[(18,13),(22,17),(23,11)])
    limb(arm,5)
    hx = 16 if pose!="hit" else 13
    d.polygon([(hx-5,2),(hx+3,1),(hx+6,5),(hx+5,9),(hx+2,11),(hx-3,10),(hx-6,6)],fill=2)
    d.polygon([(hx-4,3),(hx+2,2),(hx+4,4),(hx+3,8),(hx-2,9),(hx-4,7)],fill=1)
    d.line((hx-1,5,hx+5,5),fill=2,width=2)
    d.point((hx+4,6),fill=1)
    if facing_left:
        im=ImageOps.mirror(im)
        d=ImageDraw.Draw(im)
        d.line((11,4,16,7),fill=2)
    return im

def packed(im, predicate):
    output=bytearray()
    for y in range(im.height):
        for x in range(0,im.width,8):
            output.append(sum((0x80>>i) for i in range(8) if predicate(im.getpixel((x+i,y)))))
    return bytes(output)

def sprite_bytes(im):
    output=bytearray()
    for y in range(im.height):
        row=im.crop((0,y,32,y+1))
        output += packed(row,lambda p:p>0)+packed(row,lambda p:p==2)
    return output

def glyphs():
    result=bytearray()
    # 5x7 upper-case font, packed as one byte per row. Game status uses this font.
    glyph_font=font(8)
    for code in range(32,91):
        im=Image.new("L",(5,7))
        ImageDraw.Draw(im).text((0,-2),chr(code),fill=255,font=glyph_font)
        result.extend(sum((0x80>>x) for x in range(5) if im.getpixel((x,y))>=105) for y in range(7))
    return result

def main():
    OUT.mkdir(exist_ok=True)
    opening=title()
    # Distribute the midtones across both planes. Their time-weighted density is
    # still one-third or two-thirds black. Either plane also reads as four tones
    # on an LCD whose contrast makes temporal blending hard to see.
    order = ((0,8,2,10),(12,4,14,6),(3,11,1,9),(15,7,13,5))
    for name, levels in (("light",(0,6,10,16)),("dark",(0,5,11,16))):
        plane = Image.new("L",opening.size)
        for y in range(opening.height):
            for x in range(opening.width):
                rank=order[y%4][x%4]
                if name=="dark":
                    rank=15-rank
                plane.putpixel((x,y),rank<levels[opening.getpixel((x,y))])
        (OUT/f"title-{name}.bin").write_bytes(packed(plane,bool))
    (OUT/"arena.bin").write_bytes(packed(arena(),bool))
    (OUT/"sprites.bin").write_bytes(b"".join(sprite_bytes(fighter(p)) for p in ("idle","punch","kick","cast","cpu","hit","cpu_punch","cpu_kick")))
    (OUT/"font.bin").write_bytes(glyphs())
    pixels=opening.point([255,180,90,0]+[0]*252)
    pixels.resize((640,400),Image.Resampling.NEAREST).save(OUT/"NEOFIGHT-title.png")

if __name__=="__main__":
    main()
