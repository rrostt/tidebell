from pathlib import Path
from d64 import DiskImage
image=Path('Tidebell.d64')
program=Path('Tidebell.prg').read_bytes()
DiskImage.create('d64',image,b'TIDEBELL',b'TB')
with DiskImage(image,'w') as disk:
    with disk.path(b'TIDEBELL').open('wb',ftype='PRG') as game:
        game.write(program)
with DiskImage(image) as disk:
    with disk.path(b'TIDEBELL').open('rb') as game:
        assert game.read()==program
print('Disk readback OK')
