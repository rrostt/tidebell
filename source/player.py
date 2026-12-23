"""Generate the optional offline browser runner. The PRG is embedded unchanged."""
import base64
from pathlib import Path
from py65.devices.mpu6502 import MPU
code=Path('Tidebell.prg').read_bytes()
modes={'imm':'pc++','zpg':'m[pc++]','abs':'word()','abx':'word()+x','aby':'word()+y','zpx':'(m[pc++]+x)&255','zpy':'(m[pc++]+y)&255','iny':'indirect()+y'}
ops={'LDA':'a=nz(V)','LDX':'x=nz(V)','LDY':'y=nz(V)','LDY':'y=nz(V)','TAX':'x=nz(a)','TAY':'y=nz(a)','TXA':'a=nz(x)','TYA':'a=nz(y)','TXS':'sp=x','PHA':'push(a)','PLA':'a=nz(pop())','INC':'m[i]=nz(m[i]+1)','DEC':'m[i]=nz(m[i]-1)','STA':'m[i]=a','STX':'m[i]=x','STY':'m[i]=y','INX':'x=nz(x+1)','INY':'y=nz(y+1)','DEX':'x=nz(x-1)','DEY':'y=nz(y-1)','CLC':'c=0','SEC':'c=1','AND':'a=nz(a&V)','ORA':'a=nz(a|V)','EOR':'a=nz(a^V)','ADC':'adc(V)','SBC':'adc(V^255)','CPX':'compare(x,V)','CPY':'compare(y,V)','CMP':'compare(a,V)','JMP':'pc=i','JSR':'push((pc-1)>>8);push(pc-1);pc=i','RTS':'pc=pop()+256*pop()+1','SEI':'','CLD':''}
for k,v in [('BPL','!n'),('BMI','n'),('BEQ','z'),('BNE','!z'),('BCS','c'),('BCC','!c')]:ops[k]='branch('+v+')'
cases=[]
for i,(op,mode) in enumerate(MPU.disassemble):
    if op in ['ASL','ROL','LSR']:
        arg='a' if mode=='acc' else 'm[i]'
        action=arg+'='+op.lower()+'('+arg+')'
    elif op in ops: action=ops[op].replace('V','read(i)')
    else:continue
    if mode in modes:action='i='+modes[mode]+';'+action
    elif mode not in ['acc','imp','rel']:continue
    cases.append('case '+str(i)+':'+action+';break;')
html=Path('player.template').read_text().replace('##PRG##',base64.b64encode(code).decode()).replace('##OPS##','\n'.join(cases)).replace('##SYNC##',str(code.index(bytes.fromhex('ad11d030fbad12d0'))+2047))
Path('Tidebell.html').write_text(html)
