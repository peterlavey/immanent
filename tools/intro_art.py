"""Build the arcade artwork with Python 3 and its standard library."""
from pathlib import Path
import zlib
from struct import pack

OUT = Path(__file__).resolve().parents[1] / 'game' / 'intro'
def chunk(name,data):
    return pack('>I',len(data))+name+data+pack('>I',zlib.crc32(name+data))

class Art:
    def __init__(self,w,h):
        self.w,self.h = w,h
        self.p = bytearray(w*h*4)
    def dot(self,x,y,c):
        if 0<=x<self.w and 0<=y<self.h:
            i=(y*self.w+x)*4
            self.p[i:i+4]=bytes(c)
    def blit(self,image,x,y):
        for j in range(image.h):
            for k in range(image.w):
                i=(j*image.w+k)*4
                if image.p[i+3]:
                    self.dot(k+x,j+y,image.p[i:i+4])
    def save(self,name):
        step=self.w*4
        rows=b''.join(b'\0'+self.p[i:i+step] for i in range(0,len(self.p),step))
        (OUT/(name+'.png')).write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',pack('>IIBBBBB',self.w,self.h,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(rows,9))+chunk(b'IEND',b''))

# Hand-cut letter contours on a 16-unit grid.
paths={
 'I':(5,[(0,0),(5,0),(5,16),(0,16)]),
 'N':(16,[(0,16),(0,0),(5,0),(12,9),(12,0),(16,0),(16,16),(11,16),(4,7),(4,16)]),
 'M':(20,[(0,16),(0,0),(5,0),(10,7),(15,0),(20,0),(20,16),(16,16),(16,6),(10,14),(4,6),(4,16)]),
 'A':(18,[(0,16),(7,0),(11,0),(18,16),(13,16),(9,6),(5,16)]),
 'E':(14,[(0,0),(14,0),(14,4),(4,4),(4,6),(12,6),(12,10),(4,10),(4,12),(14,12),(14,16),(0,16)]),
 'T':(16,[(0,0),(16,0),(16,4),(10,4),(10,16),(6,16),(6,4),(0,4)])}
def logo():
    a=Art(492,68)
    mask=set()
    left=10
    for letter in 'INMANENT':
        width,points=paths[letter]
        for y in range(48):
            line=(y+.5)/3
            xs=sorted(x+(line-v)*(u-x)/(w-v) for (x,v),(u,w) in zip(points,points[1:]+points[:1]) if (v>line)!=(w>line))
            for l,h in zip(xs[::2],xs[1::2]):
                for x in range(round(l*3),round(h*3)):
                    mask.add((left+x,6+y))
        left+=width*3+12
    offset=(492-left+12)//2
    mask={(x+offset,y) for x,y in mask}
    for dx,dy,r,c in [(0,3,5,'030406'),(0,3,3,'814125'),(0,2,3,'1a2024'),(0,0,1,'4c606b')]:
        for x,y in mask:
            for i in range(-r,r+1):
                for j in range(-r+abs(i),r-abs(i)+1):
                    a.dot(x+dx+i,y+dy+j,(*bytes.fromhex(c),255))
    for x,y in mask:
        # Contoured enamel, with a two-pixel hatch at each shade transition.
        band = y+(x//2%2)*2
        tone = 'eee5cf' if band<19 else 'c9bfaa' if band<31 else '93958b' if band<43 else '697883'
        if y>35 and (x+y)%6<2: tone='465765'
        if (x,y-1) not in mask or (x-1,y) not in mask: tone='fff5df'
        if (x+2,y) not in mask: tone='303e47'
        a.dot(x,y,(*bytes.fromhex(tone),255))
    return a

if __name__=='__main__':
    import json
    (OUT/'contornos.json').write_text(json.dumps([paths[c] for c in 'INMANENT']))
    mark=logo()
    mark.save('inmanent')
    chars="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,-¿?!ÁÉÍÓÚÑ"
    rows="""0e11111f111111 1e11111e11111e 0f10101010100f 1e11111111111e
    1f10101e10101f 1f10101e101010 0f10101711110f 1111111f111111
    1f04040404041f 0702020212120c 11121418141211 1010101010101f
    111b1515111111 11191513111111 0e11111111110e 1e11111e101010
    0e11111115120d 1e11111e141211 0f10100e01011e 1f040404040404
    1111111111110e 11111111110a04 11111115151b11 11110a040a1111
    11110a04040404 1f01020408101f 0e11131519110e 040c040404040e
    0e11010204081f 1e01010601011e 02060a121f0202 1f101e0101011e
    0e10101e11110e 1f010204080808 0e11110e11110e 0e11110f01010e
    00000000000606 00000000060408 0000001f000000 0400040810110e
    0e110102040004 04040404040004""".split()
    atlas=Art(len(chars)*6,10)
    for i,c in enumerate(chars):
        base="AEIOUN"["ÁÉÍÓÚÑ".index(c)] if c in "ÁÉÍÓÚÑ" else c
        bits=[10,20,0] if c=='Ñ' else [2,4,0] if c!=base else [0]*3
        for y,row in enumerate(bits+list(bytes.fromhex(rows[chars.index(base)]))):
            for x in range(5):
                if row&(16>>x): atlas.dot(6*i+x,y,(255,255,255,255))
    atlas.save('letras')
