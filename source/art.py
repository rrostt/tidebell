"""TIDEBELL • build VIC-II multicolor bitmaps, sprites and map data."""
from random import Random
from collections import Counter
import math
r=Random(81)
out=[]
def table(label,data):
    data=list(data)
    out.append(label)
    for i in range(0,len(data),24):
        out.append(' dc.b '+','.join('$%02x'%(n&255) for n in data[i:i+24]))
def ptrs(name,values):
    table(name+'lo',values); table(name+'hi',[v>>8 for v in values])
def world():
    maps=[
    [
    '########~~~~~~~#####',
    '##,,....~~~~~..,.,##',
    '#,..f..,,~~~~.....,#',
    '#..##.....~~~..#...#',
    '#.....f.@.~~~....f..',
    '#..,......~~~..#...,',
    '#..,#..,..~~~.....,#',
    '#.f....f..~~~~..f.##',
    '##..,,...~~~~~~~.,##',
    '######~~~~~~~~~~####'],
    [
    '#########GG#########',
    '##,f.....,,.....f.##',
    '#...##........##...#',
    '#.f.~~...ff...~~.f.#',
    '....~~........~~....',
    '........,....,......',
    '#.,....##..##....,.#',
    '#..##....H.....##..#',
    '##.##.f......f.##.##',
    '#########..#########'],
    [
    '~~~~~#######~~~~~~~~',
    '~~~.,..f....,~~~~~~~',
    '~~..,....##...#,,.~~',
    '~..##....~~...#...~~',
    '....,....~~...G.$.~~',
    '.........~~...G...~~',
    '~..##....~~...#...~~',
    '~~,...f.....,.#.,~~~',
    '~~~.,.....H.,~#~~~~~',
    '~~~~~###############'],
    [
    '%%%%%%%%%..%%%%%%%%%',
    '%%......,....%%...%%',
    '%..~~..%%..@....H..%',
    '%..~~..%%..........%',
    '%.....,.......%%%%%%',
    '%.%%%%%%%%%.~~~~~..%',
    '%.....,.....~~~~~...',
    '%.....%%....~~~~~...',
    '%%..H.%%...~~~~~~..%',
    '%%%%%%%%%%%~~~~~~%%%'],
    [
    '%%%%%%%%%%%%%%%%%%%%',
    '%%....%.....%.....%%',
    '%.....%.....%..$...%',
    '%..%..%..O..%......%',
    '%..%........%%%GG%%%',
    '%..%.....P.......,.%',
    '......%.....%......%',
    '......%.....%..H...%',
    '%%....%.....%.....%%',
    '%%%%%%%%%%%%%%%%%%%%'],
    [
    '%%%%%%%%%GG%%%%%%%%%',
    '%....,........,....%',
    '%..%%..%....%..%%..%',
    '%..~~..%....%..~~..%',
    '%..~~..........~~..%',
    '%..~~...%..%...~~..%',
    '%......,....,......%',
    '%..%%..%....%..%%..%',
    '%..H...%....%...H..%',
    '%%%%%%%%%..%%%%%%%%%'],
    [
    '%%%%%%%%%%%%%%%%%%%%',
    '%%~~....%@%.....~~%%',
    '%~~..............~~%',
    '%.....,......,.....%',
    '%..%............%..%',
    '%..%............%..%',
    '%.....,......,.....%',
    '%~~..............~~%',
    '%%~~.H........H.~~%%',
    '%%%%%%%%%..%%%%%%%%%']]
    for i,rows in enumerate(maps):
        assert all(len(s)==20 for s in rows),rows
        m=''.join(rows)
        gen=Random(i+1)
        m=''.join(gen.choice('..gh') if a=='.' and i<3 else gen.choice('ii:') if a=='.' else a for a in m)
        table('room'+str(i),[ids[a] if a!='.' or i<3 else ids[':'] for a in m])
    for prefix in '<>':
        out.append('rooms'+('lo' if prefix=='<' else 'hi')+' dc.b '+','.join(prefix+'room'+str(i) for i in range(7)))
def bits(row):
    return sum(c<<(6-2*i) for i,c in enumerate(row))
def encode(pic):
    b=[];s=[];c=[]
    for y in range(0,len(pic),8):
        for x in range(0,len(pic[0]),4):
            q=[row[x:x+4] for row in pic[y:y+8]]
            cols=Counter(a for row in q for a in row if a)
            pal=[0]+[k for k,n in cols.most_common(3)]
            pal+=[0]*(4-len(pal))
            s.append(pal[1]*16+pal[2]); c.append(pal[3])
            for row in q:
                b.append(bits([pal.index(k) if k in pal else 1 for k in row]))
    return b,s,c
font={
'A':'25755','B':'65656','C':'34443','D':'65556','E':'74647','F':'74644',
'G':'34553','H':'55755','I':'72227','J':'11152','K':'55655','L':'44447',
'M':'57755','N':'65755','O':'25552','P':'65644','Q':'25573','R':'65655',
'S':'34216','T':'72222','U':'55553','V':'55552','W':'55775','X':'55255',
'Y':'55222','Z':'71247',' ':'00000','!':'22202','-':'00700','.':'00002',
'0':'75557','1':'26227','2':'71247','3':'71216','4':'55711','5':'74616',
'6':'64757','7':'71122','8':'75757','9':'75713','/':'11244','?':'61202',
'<':'24742','>':'21712','^':'25722','_':'22752','+':'02720','*':'25752',
'=':'07070',"'":'22000','[':'64446',']':'31113','@':'57772',':':'02020'}
def glyph(ch):
    return [0]+[bits([1 if (int(v)&n) else 0 for n in [4,2,1,8]]) for v in font.get(ch,'00000')] +[0,0]
def title():
    p=[[0]*160 for i in range(200)]
    def dot(x,y,c):
        if 0<=x<160 and 0<=y<200:p[y][x]=c
    def box(x,y,w,h,c):
        for j in range(y,y+h):
            for i in range(x,x+w):dot(i,j,c)
    def oval(x,y,w,h,c):
        for j in range(-h,h+1):
            t=round(w*math.sqrt(max(0,1-(j/h)**2)))
            box(x-t,y+j,2*t+1,1,c)
    def txt(s,y,c):
        for k,ch in enumerate(s):
            for j,a in enumerate(font[ch]):
                for i in range(3):
                    if int(a)&(4>>i):dot(80-len(s)*2+4*k+i,y+j,c)
    for j in range(16,123):
        v=6 if j<85 else 14 if j<108 else 3
        for i in range(160):
            if j<64 and (i+j)%2 and j<48 or j<32:continue
            dot(i,j,v)
    for i in range(94):
        x=r.randrange(1,159); y=r.randrange(5,89)
        dot(x,y,r.choice([14,3,1]))
        if i%14==0:
            box(x-1,y,3,1,3);box(x,y-2,1,5,3);dot(x,y,1)
    oval(94,90,17,34,7)
    for j in range(68,119):
        if j in [75,76,92,93,94,105,106,108,113]:box(82,j,30,1,10)
    for x,y,w in [(1,81,39),(23,94,20),(125,73,28),(110,99,51),(38,68,16)]:
        for i in range(6):
            oval(x+r.randrange(w),y,r.randrange(2,10),r.randrange(2,8),14)
        box(x-7,y+2,w+13,3,6)
    for x in range(160):
        h=int(9+7*math.sin(x/6)+6*math.sin(x/11)+r.randrange(4))
        box(x,124-h,1,h,6)
    for y in range(124,159):
        box(0,y,160,1,6 if y<148 else 0)
        for k in range(16):
            box(r.randrange(160),y,r.randrange(1,9),1,r.choice([0,14,3] if y<144 else [0,6]))
        if y%3:box(91-r.randrange(11),y,r.randrange(4,17),1,7 if y<143 else 10)
    for x in range(36,111):
        d=abs(x-74)
        h=max(1,int(31-d*.92+3*math.sin(x*.71)+r.randrange(4)))
        box(x,129-h,1,h,0)
        if x%3!=0:box(x,130-h,1,r.randint(1,max(2,h//2)),6)
        box(x,128-h,1,2,5)
    def pine(x,y,h):
        box(x,y-h,1,h+3,0)
        for j in range(h-2):
            w=int((j%7*.35+j*.1)*h/30)
            box(x-w,y-h+j,2*w+1,1,0)
    for x,y,h in [(46,120,21),(56,110,28),(62,108,18),(88,113,24),(96,120,17),(106,127,11)]:pine(x,y,h)
    # Bell tower
    box(68,76,13,31,0);box(69,91,5,12,6);box(79,89,2,12,8)
    box(72,73,6,14,7);box(73,76,4,8,0);box(72,82,6,2,0)
    box(66,86,17,3,0);box(68,89,13,1,8)
    box(74,54,1,17,0);box(75,55,6,4,2);box(78,56,5,2,10)
    for j in range(14):
        w=int(j*.65)
        box(74-w,60+j,w*2+1,1,0)
        if w>2:box(74+w-2,60+j,2,1,2)
    for x,y in [(72,94),(76,95),(77,101)]:box(x,y,1,3,7)
    for x,y in [(113,86),(118,81),(43,75)]:
        for k in range(5):dot(x+k,y-abs(k-2),0)
    for flip in [False,True]:
        for x in range(36):
            h=int(26-x*.75+2*math.cos(x)+r.randrange(3))
            box(159-x if flip else x,154-h,1,h,0)
        for x in [3,9,16,24]:pine(159-x if flip else x,132+x//2,60-x*2)
    # Large carved lettering
    logo=['1111111 11111 1111100 111111 1111100 111111 110000 110000',
          '1011101 01110 0110110 011001 0110110 011001 010000 010000',
          '0011100 01110 0110011 011010 0110110 011010 010000 010000',
          '0011100 01110 0110011 011110 0111100 011110 010000 010000',
          '0011100 01110 0110011 011010 0110110 011010 010000 010000',
          '0011100 01110 0110110 011001 0110011 011001 010001 010001',
          '0111110 11111 1111100 111111 1111110 111111 111111 111111']
    logo=[row.replace(' ','00') for row in logo]
    for j in range(14,52):
        box(10,j,140,1,0)
    def mark(dx,dy,shade):
        for j,row in enumerate(logo):
            for i,v in enumerate(row):
                if v=='1':
                    for k in range(4):
                        col=shade if shade is not None else (1 if j<2 else 7 if j<5 else 10)
                        box(80-len(row)+i*2+dx,18+j*4+k+dy,2,1,col)
    for dx in [-1,0,1]:
        for dy in [-2,1,3,5]:mark(dx,dy,0)
    mark(0,2,9);mark(0,0,None)
    txt('THE DROWNED SPIRE',5,3)
    txt('FIRE TO BEGIN',164,7)
    txt('WASD + SPACE   /   JOYSTICK 2',180,3)
    txt('MOVE TO PLAY   -   HOLD FIRE TO CUT',191,14)
    return encode(p)
tiles={
'.': ['cccccccc','cccccccc','cccccccc','cccccccc','cccccccc','cccccccc','cfcfccfc','cccccccc','cccccccc','cccccccc','cccccccc','cccccccc','cccccccc','cccccccc','ccbccccc','cccccccc'],
',':['cccccccc','ccc5cccc','c55c5ccc','cc5ccccc','cccccccc','cccccccc','cccccccc','cccccccc','ccccccfc','cccccccc','cccccccc','cccccccc','cccccccc','cccc5cc5','ccccc55c','cccccccc'],
'f':['cccccccc','ccccc5cc','ccc55ccc','cccccccc','cccccccc','c1cccccc','171ccccc','c1cccaac','c5ccaaac','555cca5c','ccccc55c','cccccccc','cccccccc','cccccccc','cccccccc','cccccccc'],
':':['bbbbbbbb','bbbcbbbb','bcbbbbbb','bbbbbbbb','bbbbbbbb','bbbbbbbb','bbbbbbbb','bbbbbbbb','bbbbbbbb','bbbbbbbb','bbbbbbbb','bbbbbbcb','bbbbbbbb','bbbbbbbb','bbbbbbbb','bbbbbbbb'],
'#':['00050000','005d5500','05dd5d50','05d55550','5d555550','55550550','05500500','505d0550','05d55550','55505555','05005050','00000000','00088000','00098000','00999900','00000000'],
'%':['0cccccc0','0fffffc0','0cccbcc0','0ccccbc0','0cccccc0','0bbbbbb0','00000000','00000000','ccc00ccc','ffc00fff','bcc00ccc','ccc00cbc','ccc00bcc','bbb00bbb','00000000','00000000'],
'~':['66666666','66666666','666e3666','66e66ee6','66666666','66666666','66666666','66666666','66666666','e666666e','6ee666e6','66666666','66666666','66666666','66666666','66666666'],
'+':['00000000','87777778','98889889','98888889','08889880','98888889','99999999','00000000','87777778','98889889','98888889','08889880','98888889','99999999','00000000','00000000'],
'G':['08800880','07700770','07700770','08800880','08800880','88888888','77777777','88800888','08800880','08800880','08800880','08800880','08800880','08800880','08800880','00000000'],
'@':['00000000','00033000','003ee300','03e00e30','0e011110','0e010010','0e010010','0e010010','001100e0','01110ee0','011103e0','00100e30','0eeeeee0','03333330','0eeeeee0','00000000'],
'$':['00000000','00077000','00711700','00711700','07117770','07117770','77117778','71177788','77777888','07777880','07777880','00778800','00778800','00088000','00000000','00000000'],
'H':['bbbbbbbb','bbbbbbbb','bbbbbbbb','baa0baa0','a11aa1aa','a1aaaaaa','aaaaaaaa','aaaaaaaa','0aaaaaa0','baaaaaab','b0aaaa0b','bbaaaabb','bb0aa0bb','bbbaabbb','bbb00bbb','bbbbbbbb'],
'P':['00000000','07777770','07888880','07800880','07077080','07077080','07800880','07888880','08888880','09999990','08888880','09999990','08888880','09999990','00000000','00000000'],
'O':['bbbbbbbb','bbbbbbbb','b777777b','b700007b','b700007b','b700007b','b700007b','b700007b','b700007b','b700007b','b700007b','b700007b','b777777b','bbbbbbbb','bbbbbbbb','bbbbbbbb']}
# A few variants break up the grass and dungeon floor.
for sym in ['.',',','f']:
    tiles[sym]=[a.replace('c','5').replace('b','d').replace('f','d') for a in tiles[sym]]
tiles['.']=['55555555']*16
tiles[',']=['55555555']*4+['555555d5','55555d55','55555555']+['55555555']*6+['5d555555','55d55555','55555555']
tiles['f']=['55555555']*3+['555555d5','55155555','51715555','55155555','55d55aa5','5555a7a5','55555a55','55555d55']+['55555555']*5
tiles['g']=['55555555']*5+['555d5555','55d55555','55555555']+['55555555']*8
tiles['h']=['55555555']*9+['555555d5','5555d5d5','55555d55']+['55555555']*4
tiles['i']=['bbbbbbbb']*16
tiles['j']=['77777777']*16
tiles['k']=['88888888']*16
tiles['l']=['77777117']*16
tiles['m']=['00000000']*2+['00001000','00001000','00001000','00011100','00117110','01177711','00117110','00011100','00001000','00001000','00001000']+['00000000']*3
ids={k:i for i,k in enumerate(tiles)}
def assets():
    out.append(' org $4400')
    # Multicolor sprites. 1 = black, 2 = local color, 3 = ivory
    hero=[
    '....11......','...1221.....','....122111..','...11222221.','..1222223221','..1222222221','..1111111111','..133133131.','..133133131.','..133333331.','...1333331..','..12222221..','11222222211.','12213222131.','12113333311.','.1.1222221..','...1111111..','...131.131..','..1111.1111.']
    crab=['............','............','............','............','............','.21......12.','121.1..1.121','121131131121','111131131111','.1122222211.','..12222221..','.1221111221.','121222222121','111111111111','1.11....11.1','..1......1..']
    foe=['.....11.....','..1.1221.1..','.1211221121.','.1222222221.','..12322321..','.1222222221.','.1111111111.','..13311331..','..11311311..','...111111...','.1122222211.','122233332221','121223322121','111222222111','..12211221..','..12211221..','.1221..1221.','.1111..1111.']
    def sprite(rows):
        a=[]
        for row in rows:
            assert len(row)==12,row
            for i in range(0,12,4):a.append(bits([int(k) if k!='.' else 0 for k in row[i:i+4]]))
        table('',a+[0]*(64-len(a)))
    for flip in [0,1]:
        for walk in [0,1]:
            q=hero[:]
            if walk:q=q[:17]+['...131..11..','...111......']
            sprite([s[::-1] if flip else s for s in q])
    sprite(crab);sprite([s[::-1] for s in crab[:14]]+['.1.1....1.1.','.1........1.'])
    sprite(foe);sprite(foe[:16]+['..121..121..','..111..111..'])
    for k in range(4):
        rows=[]
        for y in range(21):
            line=''
            for x in range(12):
                dx,dy=(x-5.5)*2,y-10
                a=(math.atan2(dy,dx)-k*math.pi/2)%(math.pi*2)
                d=math.hypot(dx,dy)
                line+=('3' if d>9 else '2') if 7+a*.45<d<10.8 and a<3.6 else '.'
            rows.append(line)
        sprite(rows)
    sprite(['............']*5+['.....22.....','....2332....','...233332...','...233332...','...233332...','....2332....','.....22.....'])
    out.append(' org $4800')
    table('chars',sum([glyph(chr(i)) for i in range(32,96)],[]))
    for k,rows in tiles.items():
        b,s,c=encode([[int(v,16) for v in row] for row in rows])
        assert len(b)==32
        table('tile'+str(ids[k]),b+s+c)
    ptrs('tile',[0x4a00+40*i for i in range(len(tiles))])
    pos=[((i//20)*2+3)*40+(i%20)*2 for i in range(200)]
    ptrs('pix',[0x6000+8*i for i in pos]);ptrs('scr',[0x4000+i for i in pos])
    table('tilex',[i%20*8 for i in range(200)]);table('tiley',[i//20*16 for i in range(200)])
    world()
    print(ids)
    b,s,c=title()
    out.append(' org $6000')
    table('cover',b)
    out.append(' org $8000')
    table('covercolors',c)
    out.append(' org $8400')
    table('coverscreen',s)
    open('assets.inc','w').write('\n'.join(out)+'\n')
if __name__=='__main__':assets()
