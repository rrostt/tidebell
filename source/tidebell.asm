 processor 6502
 org $0801
 dc.b $0b,$08,$0a,$00,$9e,$32,$30,$36,$31,$00,0,0
; BASIC 10 SYS2061
src = $02
dest = $04
attr = $06
msg = $08
glyph = $0a
pos = $10
room = $11
hp = $12
flags = $13
ticks = $14
keys = $15
last = $16
edge = $17
px = $18
py = $19
step = $1a
delta = $1b
facing = $1c
slash = $1d
hurt = $1e
flute = $1f
note = $20
melody = $21
sound = $22
music = $23
beat = $24
tmp = $25
idx = $26
ink = $27
item = $28
active = $29
cool = $2a
boss = $2b
state = $2c
cell = $2d
delay = $2e
saved = $2f
ex = $30
ey = $34
vx = $38
vy = $3c
low = $40
high = $44
live = $48
block = $4c
dir = $4d
latch = $4e
counter = $4f
map = $c000
sid = $d400
; bits in flags: bay, reef shard, grotto, vault switch, vault shard,
; tower clear, final guardian defeated, reef clear.
start
 sei
 cld
 ldx #$ff
 txs
 lda #$7f
 sta $dc0d
 sta $dd0d
 lda $dc0d
 lda $dd0d
 lda #0
 sta $d011
 sta $d020
 sta $d021
 sta $d015
 sta $dc03
 lda #$ff
 sta $dc02
 sta $dc00
 lda $dd00
 and #$fc
 ora #2
 sta $dd00
 lda #$08
 sta $d018
 lda #$18
 sta $d016
 ldx #0
copytitle
 lda coverscreen,x
 sta $4000,x
 lda coverscreen+256,x
 sta $4100,x
 lda coverscreen+512,x
 sta $4200,x
 lda coverscreen+744,x
 sta $42e8,x
 lda covercolors,x
 sta $d800,x
 lda covercolors+256,x
 sta $d900,x
 lda covercolors+512,x
 sta $da00,x
 lda covercolors+744,x
 sta $dae8,x
 inx
 bne copytitle
 ldx #$50
 lda #0
cleanz
 sta $00,x
 dex
 cpx #$0f
 bne cleanz
 ldx #24
clearsid
 sta sid,x
 dex
 bpl clearsid
 lda #15
 sta sid+24
 lda #$09
 sta sid+5
 lda #$58
 sta sid+6
 lda #$28
 sta sid+12
 lda #$69
 sta sid+13
 lda #$18
 sta sid+19
 lda #$57
 sta sid+20
 lda #$3b
 sta $d011
titleloop
 jsr frame
 jsr tune
 lda keys
 and #16
 beq titleloop
newgame
 lda #0
 sta flags
 sta state
 sta room
 sta music
 sta beat
 sta step
 sta latch
 sta sid+11
 sta sid+18
 lda #103
 sta pos
 lda #5
 sta hp
 jsr enter
main
 jsr frame
 lda state
 beq playing
 jsr tune
 lda edge
 and #16
 beq main
 lda state
 cmp #2
 beq newgame
 lda #0
 sta state
 sta sid+11
 sta sid+18
 lda #5
 sta hp
 lda saved
 sta pos
 jsr enter
 jmp main
playing
 lda flute
 beq normal
 jsr playnote
 jmp main
normal
 jsr shimmer
 jsr motion
 lda flute
 bne main
 jsr battle
 jsr actors
 jmp main

; Wait for the bottom border and sample both inputs.
frame
 lda $d011
 bmi frame
waitr
 lda $d012
 cmp #249
 bne waitr
waitend
 lda $d012
 cmp #249
 beq waitend
 inc ticks
 lda sound
 beq silent
 dec sound
 bne silent
 lda #0
 sta sid+4
silent
 lda keys
 sta last
 lda #$ff
 sta $dc00
 lda $dc00
 eor #$ff
 and #31
 sta keys
 lda #$fd
 sta $dc00
 lda $dc01
 sta tmp
 and #2
 bne noW
 lda keys
 ora #1
 sta keys
noW
 lda tmp
 and #$20
 bne noS
 lda keys
 ora #2
 sta keys
noS
 lda tmp
 and #4
 bne noA
 lda keys
 ora #4
 sta keys
noA
 lda #$fb
 sta $dc00
 lda $dc01
 and #4
 bne noD
 lda keys
 ora #8
 sta keys
noD
 lda #$7f
 sta $dc00
 lda $dc01
 and #16
 bne noF
 lda keys
 ora #16
 sta keys
noF
 lda #$ff
 sta $dc00
 lda last
 eor #$ff
 and keys
 sta edge
 rts
; SID voice one for effects and flute. Y = pitch high byte.
ping
 lda #$09
 sta sid+5
 lda #$58
 sta sid+6
 lda #$10
 sta sid+4
 sty sid+1
 lda #$11
 sta sid+4
 lda #14
 sta sound
 rts
tune
 inc beat
 lda beat
 cmp #10
 bne tuneret
 lda #0
 sta beat
 ldx music
 lda #$10
 sta sid+11
 lda aria,x
 sta sid+8
 lda #$11
 sta sid+11
 txa
 and #3
 bne skipbass
 txa
 lsr
 lsr
 tay
 lda #$10
 sta sid+18
 lda bass,y
 sta sid+15
 lda #$11
 sta sid+18
skipbass
 inx
 txa
 and #31
 sta music
tuneret
 rts
aria
 dc.b 9,13,16,20,27,20,16,13,10,13,18,22,27,22,18,13
 dc.b 8,12,16,20,24,20,16,12,9,13,18,24,20,18,13,10
bass
 dc.b 4,4,5,5,3,3,4,4

; Tile blitter: X = map offset. Map and screen stay in sync.
draw
 stx cell
 lda pixlo,x
 sta dest
 lda pixhi,x
 sta dest+1
 lda scrlo,x
 sta attr
 lda scrhi,x
 sta attr+1
 lda map,x
 tax
 lda tilelo,x
 sta src
 lda tilehi,x
 sta src+1
 ldy #15
drawtop
 lda (src),y
 sta (dest),y
 dey
 bpl drawtop
 clc
 lda dest
 adc #$30
 sta dest
 lda dest+1
 adc #1
 sta dest+1
 ldy #31
drawbottom
 lda (src),y
 sta (dest),y
 dey
 cpy #15
 bne drawbottom
 lda attr
 sta dest
 lda attr+1
 clc
 adc #$98
 sta dest+1
 ldx #0
attrloop
 txa
 clc
 adc #32
 tay
 lda (src),y
 ldy celloffset,x
 sta (attr),y
 txa
 clc
 adc #36
 tay
 lda (src),y
 ldy celloffset,x
 sta (dest),y
 inx
 cpx #4
 bne attrloop
 ldx cell
 rts
celloffset
 dc.b 0,1,40,41
; Draw a single 4x8 glyph at dest, ink in high nibble.
put
 sec
 sbc #32
 ldy #0
 sty glyph+1
 asl
 rol glyph+1
 asl
 rol glyph+1
 asl
 rol glyph+1
 sta glyph
 lda glyph+1
 ora #$48
 sta glyph+1
 ldy #7
putloop
 lda (glyph),y
 sta (dest),y
 dey
 bpl putloop
 iny
 lda ink
 sta (attr),y
 inc attr
 bne putn
 inc attr+1
putn
 clc
 lda dest
 adc #8
 sta dest
 bcc putret
 inc dest+1
putret
 rts
line
 ldy #0
 lda (msg),y
 beq lineret
 jsr put
 inc msg
 bne line
 inc msg+1
 jmp line
lineret
 rts
hud
 lda #$40
 sta dest
 lda #$61
 sta dest+1
 lda #40
 sta attr
 lda #$40
 sta attr+1
 lda #$30
 sta ink
 lda #32
 jsr put
 ldx #0
life
 lda #$a0
 cpx hp
 bcc full
 lda #$b0
full
 sta ink
 lda #'@
 jsr put
 inx
 cpx #5
 bne life
 lda #32
 jsr put
 jsr space
 lda #$70
 sta ink
 ldx room
 lda nameslo,x
 sta msg
 lda nameshi,x
 sta msg+1
 jsr line
 lda #$30
 sta ink
 lda #<shards
 sta msg
 lda #>shards
 sta msg+1
 jsr line
 lda flags
 and #2
 jsr gem
 lda flags
 and #16
 jsr gem
 rts
gem
 beq dim
 lda #$70
 bne gemink
dim
 lda #$b0
gemink
 sta ink
 lda #'*
 jmp put
space
 lda #32
 jmp put
; Hints use the last row, above a black lower border.
hint
 lda hintslo,x
 sta msg
 lda hintshi,x
 sta msg+1
 lda #$c0
 sta dest
 lda #$7c
 sta dest+1
 lda #$98
 sta attr
 lda #$43
 sta attr+1
 lda #$30
 sta ink
 jsr line
padline
 lda attr
 cmp #$c0
 beq paddone
 jsr space
 jmp padline
paddone
 rts
status
 ldx room
 cpx #1
 bne checkreef
 lda flags
 and #18
 cmp #18
 bne showhint
 ldx #8
 jmp hint
checkreef
 cpx #2
 bne ordinary
 lda flags
 and #2
 bne ordinary
 lda flags
 and #128
 beq ordinary
 ldx #18
 jmp hint
ordinary
 lda flags
 and goal,x
 beq showhint
 txa
 clc
 adc #7
 tax
showhint
 jmp hint
goal
 dc.b 1,0,2,4,16,32,64

enter
 lda #0
 sta $d015
 sta $d011
 sta $d010
 sta $d01b
 sta step
 sta slash
 sta cool
 sta flute
 sta facing
 sta block
 sta latch
 sta sid+4
 sta sid+11
 sta sid+18
 lda #0
 sta hurt
 lda pos
 sta saved
 tax
 lda tilex,x
 sta px
 lda tiley,x
 sta py
 lda #0
 ldx #0
blank
 sta $6000,x
 sta $6100,x
 sta $6200,x
 sta $6300,x
 sta $7cc0,x
 sta $7e00,x
 sta $7e40,x
 sta $7d00,x
 inx
 bne blank
 ldx room
 lda roomslo,x
 sta src
 lda roomshi,x
 sta src+1
 ldy #199
copyroom
 lda (src),y
 sta map,y
 dey
 cpy #$ff
 bne copyroom
 jsr patchroom
 jsr spawn
 lda #0
 sta $51
 sta $52
 ldx #0
drawroom
 lda map,x
 cmp #6
 bne skipsea
 ldy $51
 txa
 sta $c100,y
 inc $51
skipsea
 jsr draw
 inx
 cpx #200
 bne drawroom
 jsr hud
 jsr status
 lda #$ff
 sta $d01c
 lda #2
 sta $d017
 sta $d01d
 lda #0
 sta $d025
 lda #1
 sta $d026
 lda #10
 sta $d027
 lda #3
 sta $d028
 lda #$3b
 sta $d011
 jsr actors
 rts
patchroom
 ldx room
 bne notbay
 lda flags
 and #1
 beq patchret
 lda #7
 sta map+90
 sta map+91
 sta map+92
 sta map+110
 sta map+111
 sta map+112
patchret
 rts
notbay
 cpx #1
 bne nothub
 lda flags
 and #18
 cmp #18
 bne patchret
 lda #0
 sta map+9
 sta map+10
 rts
nothub
 cpx #2
 bne notreef
 lda flags
 and #128
 beq patchret
 lda #0
 sta map+94
 sta map+114
 lda flags
 and #2
 beq patchret
 lda #0
 sta map+96
 rts
notreef
 cpx #3
 bne notpool
 lda flags
 and #4
 beq patchret
 lda #7
 ldx #4
buildbridge
 sta map+132,x
 sta map+152,x
 dex
 bpl buildbridge
 rts
notpool
 cpx #4
 bne notvault
 lda flags
 and #8
 beq patchret
 lda #3
 sta map+109
 sta map+95
 sta map+96
 lda #12
 sta map+69
 lda flags
 and #16
 beq patchret
 lda #3
 sta map+35
 rts
notvault
 cpx #5
 bne patchret2
 lda flags
 and #32
 beq patchret2
 lda #3
 sta map+9
 sta map+10
patchret2
 rts

; One tile takes eight updates. Transitions only occur through explicit exits.
motion
 lda step
 beq trywalk
 jmp moveone
trywalk
 lda keys
 and #15
 bne walking
 sta latch
 rts
walking
 ldx #0
walkdir
 lsr
 bcs founddir
 inx
 bne walkdir
founddir
 stx dir
 lda shift,x
 sta delta
 clc
 adc pos
 tax
 lda map,x
 cmp #12
 bne nopush
 jmp push
nopush
 cmp #14
 bcs walkok
 cmp #4
 bcc walkok
 cmp #7
 beq walkok
 cmp #9
 bcs walkok
 rts
walkok
 stx pos
 ldy dir
 cpy #2
 bcc vertical
 lda #2
 cpy #2
 beq setface
 lda #0
setface
 sta facing
vertical
 lda #8
 sta step
moveone
 ldx dir
 clc
 lda px
 adc dx,x
 sta px
 clc
 lda py
 adc dy,x
 sta py
 dec step
 beq landed
 rts
landed
 ldx pos
 lda tilex,x
 beq leavewest
 cmp #152
 beq leaveeast
 lda tiley,x
 beq leavenorth
 cmp #144
 beq leavesouth
 lda map,x
 cmp #9
 bne noaltar
 jmp altar
noaltar
 cmp #10
 beq takegem
 cmp #11
 beq heal
 rts
leavewest
 dec room
 lda pos
 clc
 adc #18
 jmp leave
leaveeast
 inc room
 lda pos
 sec
 sbc #18
 jmp leave
leavenorth
 ldx room
 lda north,x
 sta room
 lda pos
 clc
 adc #160
 jmp leave
leavesouth
 ldx room
 lda south,x
 sta room
 lda pos
 sec
 sbc #160
leave
 sta pos
 jmp enter
north
 dc.b 0,5,2,1,4,6,5
south
 dc.b 0,3,2,3,4,1,5
shift
 dc.b -20,20,-1,1
dx
 dc.b 0,0,-1,1
dy
 dc.b -2,2,0,0
takegem
 lda #2
 ldy room
 cpy #2
 beq setgem
 lda #16
setgem
 ora flags
 sta flags
 lda #5
 sta hp
 jsr status
 ldy #38
 jmp pickup
heal
 lda hp
 cmp #5
 bcs stay
 inc hp
 ldy #25
pickup
 jsr ping
 ldx pos
 lda #0
 ldy room
 cpy #3
 bcc refill
 lda #3
refill
 sta map,x
 jsr draw
 jmp hud
stay
 rts
push
 lda flags
 and #8
 bne stay
 stx block
 txa
 clc
 adc delta
 tay
 lda map,y
 cmp #13
 beq activate
 cmp #16
 beq pushok
 cmp #3
 beq pushok
 cmp #1
 bne stay
pushok
 lda #12
 sta map,y
 tya
 tax
 jsr draw
 lda #3
 ldx block
 sta map,x
 jsr draw
 ldy #4
 jsr ping
 ldx block
 jmp walkok
activate
 lda flags
 ora #8
 sta flags
 lda #3
 sta map,x
 jsr draw
 jsr patchroom
 ldx #69
 jsr draw
 ldx #95
 jsr draw
 ldx #96
 jsr draw
 ldy #32
 jsr ping
 ldx #17
 jsr hint
 ldx block
 jmp walkok
; Echo the engraved phrase. A wrong input rewinds just this phrase.
altar
 ldx room
 cpx #6
 bne earlyaltar
 lda flags
 and #64
 beq stayhere
 lda #2
 bne choose
earlyaltar
 lda flags
 and goal,x
 bne stayhere
 lda #0
 cpx #0
 beq choose
 lda #1
choose
 sta melody
 lda #0
 sta note
 sta slash
 lda #0
 sta hurt
 lda #1
 sta flute
 jsr actors
 jmp phrase
stayhere
 rts
phrase
 ldx #14
 jsr hint
 lda #$80
 sta dest
 lda #$7d
 sta dest+1
 lda #$b0
 sta attr
 lda #$43
 sta attr+1
 ldx melody
 lda offsets,x
 sta idx
 lda lengths,x
 sta counter
 ldx #0
phraseloop
 lda #$70
 cpx note
 bcs lit
 lda #$50
lit
 sta ink
 ldy idx
 lda notes,y
 tay
 lda arrows,y
 jsr put
 jsr space
 inc idx
 inx
 cpx counter
 bne phraseloop
 rts
playnote
 lda edge
 and #16
 beq trykey
 lda #0
 sta flute
 jmp status
trykey
 lda edge
 and #15
 beq stayhere
 ldx #0
findkey
 lsr
 bcs foundkey
 inx
 bne findkey
foundkey
 ldy pitches,x
 jsr ping
 ldy melody
 lda offsets,y
 clc
 adc note
 tay
 txa
 cmp notes,y
 beq correct
 lda #0
 sta note
 ldy #6
 jsr ping
 jmp phrase
correct
 inc note
 ldx melody
 lda note
 cmp lengths,x
 beq solved
 jmp phrase
solved
 lda #0
 sta flute
 ldy #41
 jsr ping
 cpx #2
 beq victory
 lda songflags,x
 ora flags
 sta flags
 lda saved
 pha
 jsr enter
 pla
 sta saved
 rts
victory
 lda #2
 sta state
 jsr finale
 ldx #16
 jmp hint
arrows
 dc.b "^_<>"
offsets
 dc.b 0,4,9
lengths
 dc.b 4,5,6
songflags
 dc.b 1,4
notes
 dc.b 2,0,3,1, 0,2,1,2,3, 1,2,0,3,0,1
pitches
 dc.b 24,12,16,20

; Three enemy slots. Bounds are in double pixels on X and pixels on Y.
spawn
 lda #0
 sta boss
 ldx #3
despawn
 sta live,x
 dex
 bpl despawn
 ldx room
 lda flags
 and cleared,x
 bne nospawn
 lda startslot,x
 bmi nospawn
 tay
 ldx #0
spawnloop
 lda mobx,y
 bmi nospawn
 sta ex,x
 lda moby,y
 sta ey,x
 lda mobdx,y
 sta vx,x
 lda mobdy,y
 sta vy,x
 lda moblow,y
 sta low,x
 lda mobhigh,y
 sta high,x
 lda #1
 sta live,x
 lda #8
 sta $d029,x
 iny
 inx
 cpx #3
 bne spawnloop
nospawn
 lda room
 cmp #6
 bne spawndone
 lda flags
 and #64
 bne spawndone
 lda #5
 sta boss
 lda #4
 sta $d029
 lda #7
 sta $d02a
 lda #0
 sta live+1
 lda #45
 sta delay
spawndone
 rts
cleared
 dc.b 0,0,128,0,0,32,64
startslot
 dc.b 255,255,0,4,255,6,10
mobx
 dc.b 16,56,96,255, 24,255, 48,72,104,255, 56,255
moby
 dc.b 64,32,80,0, 64,0, 64,48,96,0, 56,0
mobdx
 dc.b 1,0,0,0, 1,0, 1,0,-1,0, 1,0
mobdy
 dc.b 0,2,2,0, 0,0, 0,2,0,0, 0,0
moblow
 dc.b 8,16,32,0, 8,0, 40,16,40,0, 32,0
mobhigh
 dc.b 64,128,112,0, 96,0, 104,64,104,0, 120,0

battle
 lda state
 beq running
 rts
running
 lda hurt
 beq nohurt
 dec hurt
nohurt
 lda cool
 beq nocool
 dec cool
nocool
 lda slash
 beq attack
 dec slash
 jmp dofoes
attack
 lda keys
 and #16
 beq dofoes
 lda #24
 sta slash
 lda #$80
 sta sid+4
 lda #$02
 sta sid+5
 lda #$13
 sta sid+6
 lda #13
 sta sid+1
 lda #$81
 sta sid+4
 lda #4
 sta sound
dofoes
 lda boss
 beq startfoes
 jsr fireball
startfoes
 ldx #0
nextfoe
 lda live,x
 beq skipfoe
 lda boss
 beq patrol
 cpx #1
 beq collision
patrol
 lda ticks
 and #1
 bne collision
 lda vx,x
 beq movevert
 clc
 adc ex,x
 sta ex,x
 cmp low,x
 beq reversex
 cmp high,x
 bne collision
reversex
 lda #0
 sec
 sbc vx,x
 sta vx,x
 jmp collision
movevert
 clc
 lda ey,x
 adc vy,x
 sta ey,x
 cmp low,x
 beq reversey
 cmp high,x
 bne collision
reversey
 lda #0
 sec
 sbc vy,x
 sta vy,x
collision
 jsr collide
 lda state
 bne battledone
skipfoe
 inx
 cpx #3
 bne nextfoe
battledone
 rts
collide
 sec
 lda px
 sbc ex,x
 bcs xabs
 eor #255
 clc
 adc #1
xabs
 cmp #13
 bcs far
 sta tmp
 sec
 lda py
 sbc ey,x
 bcs yabs
 eor #255
 clc
 adc #1
yabs
 cmp #25
 bcs far
 sta item
 lda slash
 cmp #11
 bcs cutting
 jmp contact
cutting
 lda boss
 beq kill
 cpx #1
 beq killball
 lda cool
 bne far
 lda #32
 sta cool
 ldy #8
 jsr ping
 dec boss
 beq defeat
 lda boss
 clc
 adc #18
 tax
 jsr hint
 ldx #0
 rts
killball
 lda #0
 sta live+1
 ldy #30
 jmp ping
far
 rts
defeat
 lda #0
 sta live+1
kill
 lda #0
 sta live,x
 ldy #7
 jsr ping
 lda live
 ora live+1
 ora live+2
 bne far
 ldy room
 lda cleared,y
 beq far
 ora flags
 sta flags
 txa
 pha
 jsr patchroom
 lda room
 cmp #2
 bne towercheck
 ldx #94
 jsr draw
 ldx #114
 jsr draw
 ldx #18
 jsr hint
 jmp restored
towercheck
 cmp #5
 bne restatus
 ldx #9
 jsr draw
 ldx #10
 jsr draw
restatus
 jsr status
restored
 pla
 tax
 rts
contact
 lda tmp
 cmp #7
 bcs far
 lda item
 cmp #13
 bcs far
 lda hurt
 bne far
 lda #68
 sta hurt
 ldy #3
 jsr ping
 txa
 pha
 dec hp
 jsr hud
 lda hp
 bne survived
 lda #1
 sta state
 ldx #15
 jsr hint
survived
 pla
 tax
 rts
fireball
 dec delay
 bne chase
 lda #100
 sta delay
 lda #1
 sta live+1
 lda ex
 sta ex+1
 lda ey
 sta ey+1
chase
 lda ticks
 and #1
 bne ballret
 lda ex+1
 cmp px
 beq chasey
 bcc ballright
 dec ex+1
 jmp chasey
ballright
 inc ex+1
chasey
 lda ey+1
 cmp py
 beq ballret
 bcc balldown
 dec ey+1
 dec ey+1
 rts
balldown
 inc ey+1
 inc ey+1
ballret
 rts

; VIC sprite slots 0 and 1 belong to the sailor and the sword arc.
actors
 lda #0
 sta $d010
 sta active
 lda hurt
 and #4
 bne invisible
 inc active
invisible
 lda px
 ldx #0
 jsr spritex
 lda py
 clc
 adc #71
 sta $d001
 lda facing
 clc
 adc #16
 ldy step
 cpy #4
 bcc heroimage
 adc #0
heroimage
 sta $43f8
 lda slash
 cmp #11
 bcc showfoes
 lda active
 ora #2
 sta active
 lda px
 sec
 sbc #6
 ldx #1
 jsr spritex
 lda $d001
 sec
 sbc #10
 sta $d003
 lda slash
 lsr
 and #3
 ora #24
 sta $43f9
showfoes
 ldx #0
foepos
 lda live,x
 beq actorinc
 lda active
 ora mask+2,x
 sta active
 txa
 clc
 adc #2
 tay
 lda ex,x
 stx idx
 sty counter
 ldx counter
 jsr spritex
 ldx idx
 lda ey,x
 clc
 adc #71
 sta $d001,y
 lda ticks
 lsr
 lsr
 lsr
 and #1
 ora #20
 ldy boss
 beq enemyimage
 cpx #0
 bne ballimage
 ora #2
 pha
 lda cool
 and #4
 beq bosscolor
 lda #1
 bne tint
bosscolor
 lda #4
tint
 sta $d029
 pla
 jmp enemyimage
ballimage
 lda #28
enemyimage
 sta $43fa,x
actorinc
 inx
 cpx #3
 bne foepos
 lda active
 sta $d015
 rts
spritex
 clc
 adc #10
 asl
 bcc smallx
 pha
 lda $d010
 ora mask,x
 sta $d010
 pla
smallx
 pha
 txa
 asl
 tay
 pla
 sta $d000,y
 rts
mask
 dc.b 1,2,4,8,16

nameslo
 dc.b <n0,<n1,<n2,<n3,<n4,<n5,<n6
nameshi
 dc.b >n0,>n1,>n2,>n3,>n4,>n5,>n6
n0 dc.b "    LANTERN BAY    ",0
n1 dc.b "    SALT GARDEN    ",0
n2 dc.b "     CRAB REEF     ",0
n3 dc.b "    ECHO POOL      ",0
n4 dc.b "    SUNKEN LOCK    ",0
n5 dc.b "    TOWER STEPS    ",0
n6 dc.b "    BELL CHAMBER   ",0
shards dc.b " SHARDS  ",0
hintslo
 dc.b <h0,<h1,<h2,<h3,<h4,<h5,<h6,<h7,<h8,<h9,<h10,<h11,<h12,<h13,<h14,<h15,<h16,<h17,<h18,<h19,<h20,<h21,<h22
hintshi
 dc.b >h0,>h1,>h2,>h3,>h4,>h5,>h6,>h7,>h8,>h9,>h10,>h11,>h12,>h13,>h14,>h15,>h16,>h17,>h18,>h19,>h20,>h21,>h22
h0 dc.b " STEP ON THE BLUE NOTE TO RAISE A BRIDGE",0
h1 dc.b " SHARDS EAST AND SOUTH   TOWER NORTH",0
h2 dc.b " HOLD FIRE TO CUT DOWN ALL THREE CRABS",0
h3 dc.b " THE BLUE NOTE CALLS A PATH FROM BELOW",0
h4 dc.b " PUSH GOLD BOX TO RING   EXIT TO RESET",0
h5 dc.b " CLEAR THE STEPS TO OPEN THE CHAMBER",0
h6 dc.b " CUT THE WISP AND STRIKE THE WARDEN  5",0
h7 dc.b " CROSS EAST TO FIND THE TWO SHARDS",0
h8 dc.b " THE TOWER IS OPEN TO THE NORTH",0
h9 dc.b " REEF SHARD FOUND    GO WEST",0
h10 dc.b " CROSS EAST TO THE SUNKEN LOCK",0
h11 dc.b " LOCK SHARD FOUND   GO WEST THEN NORTH",0
h12 dc.b " CLIMB NORTH TO RING THE TIDEBELL",0
h13 dc.b " STEP ON THE NOTE TO RING THE TIDEBELL",0
h14 dc.b " FLUTE   TAP DIRECTIONS",0
h15 dc.b " LOST AT SEA    FIRE TO RETRY THIS ROOM",0
h16 dc.b " THE BELL SINGS!  YOU WIN   FIRE REPLAY",0
h17 dc.b " LOCK OPEN   TAKE THE SHARD",0
h18 dc.b " REEF OPEN   TAKE THE SHARD",0
h19 dc.b " WARDEN   ONE LAST STRIKE!",0
h20 dc.b " WARDEN   TWO STRIKES LEFT",0
h21 dc.b " WARDEN   THREE STRIKES LEFT",0
h22 dc.b " WARDEN   FOUR STRIKES LEFT",0

; Roll one wave crest each tick. Each byte holds four multicolor pixels.
shimmer
 lda $51
 beq dry
 ldy $52
 ldx $c100,y
 iny
 cpy $51
 bcc moresea
 ldy #0
moresea
 sty $52
 lda pixlo,x
 sta dest
 lda pixhi,x
 sta dest+1
 ldy #3
 lda (dest),y
 sta $53
 asl
 rol $53
 asl
 rol $53
 lda $53
 sta (dest),y
dry
 rts
; A golden bell fills the chamber after the final song.
finale
 lda #0
 sta $d015
 ldx #0
glow
 stx $53
 lda stars,x
 tax
 lda #20
 sta map,x
 jsr draw
 ldx $53
 inx
 cpx #8
 bne glow
 ldx #0
bellrow
 stx $53
 lda bellpos,x
 tay
 lda bellwidth,x
 sta $54
 tya
 tax
bellpart
 ldy $53
 lda bellcolor,y
 cpy #1
 bcc onecolor
 cpy #5
 bcs onecolor
 ldy $54
 cpy #1
 bne gleam
 lda #18
 bne onecolor
gleam
 cpy #3
 bne onecolor
 lda #19
onecolor
 sta map,x
 jsr draw
 inx
 dec $54
 bne bellpart
 ldx $53
 inx
 cpx #6
 bne bellrow
 rts
bellcolor
 dc.b 18,17,17,17,18,17
bellpos
 dc.b 49,68,87,107,126,149
bellwidth
 dc.b 2,4,6,6,8,2
stars
 dc.b 25,34,44,55,83,96,145,154
