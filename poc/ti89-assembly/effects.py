"""Render small transparent effect cels, then encode their horizontal runs."""
from math import sin, pi
from PIL import Image, ImageDraw
from pathlib import Path

OUT = Path(__file__).resolve().parent / "build"

def cel(width, height, painter, frame):
    im = Image.new("L", (width, height))
    painter(ImageDraw.Draw(im), frame)
    return im

def anti(d, n):
    for side, x in enumerate((5, 44)):
        pts = [(x+round(4*sin(y*.23+n*.9+side*pi)),y) for y in range(0,43,2)]
        d.line(pts,2,4)
        d.line(pts,1,1)
        for y in range(4+n%3,43,8):
            d.point((x+(-7 if side==0 else 7),y),2)

def zap(d,n):
    tip=17+(n%3)*3
    pts=[(27,0),(16+n%2*4,9),(24,10),(10,23),(21,24),(tip,37),(9,47)]
    d.line(pts,2,5)
    d.line(pts,1,1)
    d.line([(16,11),(9,15),(10,20),(2,27)],2,1)
    d.line([(17,25),(32,28),(27,35),(38,40)],2,1)
    d.line([(18,31),(16,34),(6,39)],2,1)
    d.line([(12,25),(3,23)],2,1)

def burst(d,n):
    radius=(8,12,17,20,16)[n]
    x,y=22,22
    pts=[]
    for i in range(20):
        angle=i*pi/10
        r=radius if i%2==0 else radius*.44
        pts.append((round(x+r*sin(angle+pi/2)),round(y+r*sin(angle))))
    d.polygon(pts,2)
    if n<4:
        d.ellipse((x-radius//3,y-radius//3,x+radius//3,y+radius//3),1)
    for i in range(4):
        xx=(2,40,5,38)[i]; yy=(7,6,36,39)[i]
        d.line((xx,yy,xx+2,yy+2),2)

def orb(d,n):
    r=(4,6,8,10,12)[n]
    d.ellipse((14-r,14-r,14+r,14+r),2)
    d.ellipse((16-r,16-r,12+r,12+r),1)
    d.ellipse((13,13,15,15),2)
    for i in range(6):
        a=(i/3+n/18)*pi
        x=round(14+13*sin(a)); y=round(14+13*sin(a+pi/2))
        d.point((x,y),2)

def hydra(d,n):
    for i,direction in enumerate((-1,0,1)):
        x=22+n*7-(4 if i==1 else 0)
        y=28+direction*(19-3*n)
        tail=[(max(0,x-24),27+direction*(9+n%3)),(x-13,y-direction*4),(x-6,y)]
        d.line(tail,2,4)
        d.line(tail,1,1)
        d.polygon([(x-10,y-3),(x-7,y-8),(x-3,y-5),(x+3,y-6),(x+10,y-3),
                   (x+7,y),(x+11,y+3),(x+5,y+4),(x+2,y+2),(x-5,y+6)],2)
        d.point((x+2,y-3),1)
        d.line((x+5,y+1,x+8,y+1),1)

def flames(d,n):
    for i in range(5):
        x=8+i*8
        h=min(42,8+n*6+(i*11+n*7)%12)
        if i in (0,4): h=h*3//4
        sway=(i*3+n*5)%11-5
        d.polygon([(x-7,46),(x-6,45-h//3),(x-1,46-h//2),(x+sway,46-h),
                   (x+4,45-h//2),(x+8,43-h//3),(x+7,46)],2)
        d.polygon([(x-3,45),(x-1,46-h//3),(x+sway//2+1,44-h*2//3),
                   (x+3,45-h//3),(x+5,45)],1)
        if n>1: d.point((x+sway+1,max(0,41-h)),2)

def ash(d,n):
    d.polygon([(3,24),(10,22),(15,23),(21,19),(25,21),(30,20),(36,24),(42,25),(36,26),(5,26)],2)
    d.line((15,23,23,22,28,23),1)
    for i in range(8):
        x=(i*11+3+n*2)%40+2
        y=17-(i*7+n*2)%16
        d.point((x,y),2)

def dust(d,n):
    for i in range(14):
        dx=(i*11+n*3)%43
        dy=(i*7+n*2)%11
        d.point((dx,dy),2)
        if i%4==0: d.line((dx,dy,dx+2,dy),2)

def slash(d,n):
    dy=n*2
    d.polygon([(0,35+dy),(18,26+dy),(47,13+dy),(59,7+dy),(49,20+dy),(20,31+dy)],2)
    d.line([(0,35+dy),(23,27+dy),(52,14+dy)],1,2)
    for x,y in ((4,29),(20,34),(32,19),(46,25),(58,13)):
        d.line((x,y+dy,x+2,y+dy-2),2)

PATTERNS = (
    ("anti",52,43,anti,5), ("zap",42,49,zap,4), ("burst",45,45,burst,5),
    ("orb",29,29,orb,5), ("hydra",75,56,hydra,6), ("flames",51,47,flames,7),
    ("ash",44,27,ash,4), ("dust",46,12,dust,4), ("slash",61,48,slash,3),
)

def encode(im):
    data=bytearray()
    for y in range(im.height):
        runs=bytearray()
        count=previous_end=x=0
        while x<im.width:
            ink=im.getpixel((x,y))
            start=x
            x+=1
            while x<im.width and im.getpixel((x,y))==ink:
                x+=1
            if not ink:
                continue
            count+=1
            length=x-start
            gap=start-previous_end
            black=int(ink==2)
            # Short runs fit in one byte. FF introduces absolute X and length.
            short=(gap<<4)|(black<<3)|(length-1)
            if gap<=15 and length<=8 and short!=255:
                runs.append(short)
            else:
                runs.extend((255,start,length|(black<<7)))
            previous_end=x
        if count:
            data.extend((y,count))
            data.extend(runs)
    data.append(255)
    return data

def build():
    OUT.mkdir(exist_ok=True)
    output=[]
    for name,width,height,painter,frames in PATTERNS:
        base=f"{name}_art"
        output.append("        .even")
        output.append(base+":")
        output.append("        .word "+",".join(f"{base}_{i}-{base}" for i in range(frames)))
        for i in range(frames):
            output.append(f"{base}_{i}:")
            data=encode(cel(width,height,painter,i))
            for start in range(0,len(data),20):
                output.append("        .byte "+",".join(map(str,data[start:start+20])))
    (OUT/"effects.inc").write_text("\n".join(output)+"\n")

if __name__=="__main__":
    build()
