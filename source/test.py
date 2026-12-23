"""Play the assembled binary using only joystick input. Requires py65."""
from py65.devices.mpu6502 import MPU
class Bus(bytearray):
    def __getitem__(self,key):
        if key==0xd012:
            self.odd=not self.odd
            return 249 if self.odd else 250
        if key==0xdc00:return 255-self.joy
        if key==0xdc01:return 255
        return super().__getitem__(key)
m=Bus(65536)
m.odd=False
m.joy=0
data=open('Tidebell.prg','rb').read()
m[2049:2049+len(data)-2]=data[2:]
cpu=MPU(memory=m,pc=2061)
sync=m.find(bytes.fromhex('ad11d030fbad12d0'))
assert sync>0
def tick(joy=0):
    m.joy=joy
    cpu.step()
    until=cpu.processorCycles+500000
    while cpu.pc!=sync:
        cpu.step()
        if cpu.processorCycles>until:raise RuntimeError(hex(cpu.pc))
def report(tag):
    print(tag,'room',m[17],'at',m[16]%20,m[16]//20,'hp',m[18],'flags',hex(m[19]),'foes',list(m[72:75]),'boss',m[43],'mode',m[31],m[44])
keys={'U':1,'D':2,'L':4,'R':8,'F':16,'W':0}
def walk(path):
    for token in path.split():
        command=token[0]
        if command=='!':
            for c in token[1:]:
                tick(keys[c])
                tick()
        else:
            count=int(token[1:] or 1)
            for _ in range(count*(8 if command in 'UDLR' else 1)):
                tick(keys[command] | (16 if command!='W' else 0))
        report(token)
tick()
tick(16)
tick()
walk('R5 U !LURD R11 D R18 R6 F150 D2 R5 U2 F140 R4 U L4 D3 L5 U2 L7 L9 D4 R2 D !ULDLR L2 D2 L8 D2 R18 R4 U R3 D R U2 D R6 U3 D3 L10 D L5 L17 U2 R8 U4 U4 U4 U3 F240 U5 U4 F600 U3 !DLURUD')
assert m[44]==2 and m[19]==255 and m[17]==6, 'Did not reach the ending'
tick()
tick(16)
assert m[44]==0 and m[18]==5 and m[17]==0 and m[19]==0, 'Replay failed'
print('Victory and replay OK')
# Play a wrong note, recover, then deliberately lose to the reef patrol.
tick()
walk('R5 U !D')
assert m[31] and m[32]==0
walk('!LURD R11 D')
for _ in range(24*8+1550):
    tick(8 if _<24*8 else 0)
    if m[44]:break
assert m[44]==1 and m[17]==2
tick()
tick(16)
assert m[44]==0 and m[17]==2 and m[16]==101 and m[18]==5 and m[19]==1
print('Wrong note and retry OK')
