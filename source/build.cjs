const fs=require("fs"),dasm=require("dasm").default;
const r=dasm(fs.readFileSync("tidebell.asm","utf8")+"\n"+fs.readFileSync("assets.inc","utf8"),{quick:true});
if(!r.success){console.error(r.output);process.exit(1)}
fs.writeFileSync('Tidebell.prg',r.data);
console.log('Wrote',r.data.length,'bytes');
