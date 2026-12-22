// Eteru 2026.12.14. Run from the project root. See ASSET_MANIFEST.md.
import { readFile, writeFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'
import { pathToFileURL } from 'node:url'
import { tmpdir } from 'node:os'

if (!process.argv[2]) throw Error('Usage: node tools/bake_magic.mjs <Eteru source root>')
const root=resolve(process.argv[2])
const from=file=>import(pathToFileURL(join(root,file)).href)
const api=await from('src/api/index.js')
const {createRenderer}=await from('mcp/render/browser.mjs')
const renderer=createRenderer({root,profiles:join(tmpdir(),'midnight-eteru')})
const cards=[
  [327,328,531,277,787,332,330,606], // weapon
  [703,904,853,101,852,817,903,611], // passive
  [409,462,501,548,766,701,626,604], // skill
  [443,474,958,75,763,954,628,603], // ultimate
  [442,479,536,343,786,714,636,610], // cast
  [408,454,507,514,752,705,637,476] // evolved pulse
]
const pairs=[
  458,520,452,412,459,521,629,468,524,634,612,455,517,607,
  627,784,419,761,814,751,526,768,710,84,757,965,141,609
]
const gd=await readFile('scripts/reactions.gd','utf8')
const elements=JSON.parse(gd.split('const PAIRS=')[1].split('const NAMES=')[0])
if (pairs.length!==elements.length) throw Error('Reaction count changed')
const palette=['ff601b','64dfff','c777ff','43ffbc','9353fc','ffd24b','92f02f','258bff']
  .map(hex=>hex.match(/../g).map(x=>parseInt(x,16)))
const size=96, count=10, renderSize=128
const scale=new Map([[501,.44],[526,.45],[409,.46],[958,.38],[474,.55],[603,.42],
  [609,.45],[459,.45],[628,.42],[634,.44],[903,.44],[443,.5],[548,.55],[101,.5],
  [452,1.15],[751,1],[768,.86],[757,.8],[784,.9],[141,.95],[536,.9],[954,.46]])
// Keep the pivot stationary across a clip. Frame the union of all sampled
// silhouettes, ignoring near-transparent bloom, then fit inside a padded tile.
async function bake(id,colors) {
  const {state:settings,resolved:doc}=await api.settings(await api.get(id))
  Object.assign(settings,{viewMode:'normal',shot:'fixed',scale:scale.get(id)??.61,
    shake:0,travel:0,platform:false,vignette:0,lensBlur:0,air:0,fringe:0,bloom:.12,density:.85})
  const times=Array.from({length:20},(_,i)=>settings.duration*(.025+i*.049))
  const samples=await renderer.render({settings,doc,times,width:renderSize,height:renderSize,transparent:true})
  let peak=0
  for (const f of samples) {
    f.mass=0
    for(let p=3;p<f.data.length;p+=4)f.mass+=f.data[p]
    peak=Math.max(peak,f.mass)
  }
  const motion=samples.filter(f=>f.mass>peak*.05)
  if(motion.length<3)throw Error('Too few visible frames for '+id)
  const frames=Array.from({length:count},(_,i)=>motion[Math.round(i*(motion.length-1)/(count-1))])
  let x0=renderSize,y0=renderSize,x1=0,y1=0
  for(const f of frames)for(let y=0;y<renderSize;y++)for(let x=0;x<renderSize;x++) {
    const p=4*(y*renderSize+x)
    if(f.data[p+3]<([468,814,548,101].includes(id)?118:32))continue
    x0=Math.min(x0,x);x1=Math.max(x1,x);y0=Math.min(y0,y);y1=Math.max(y1,y)
  }
  if(x1<x0)throw Error("No silhouette for "+id)
  const span=Math.max(x1-x0+1,y1-y0+1,32)
  const factor=span/(size-6)
  const [a,b]=colors.map(i=>palette[i])
  return frames.map(({data},i)=>{
    const tile=new Uint8Array(size*size*4)
    let mass=0
    for(let y=1;y<size-1;y++)for(let x=1;x<size-1;x++){
      const u=Math.round((x0+x1)/2+(x-47.5)*factor)
      const v=Math.round((y0+y1)/2+(y-47.5)*factor)
      if(u<0||v<0||u>=renderSize||v>=renderSize)continue
      const p=4*(v*renderSize+u), q=4*(y*size+x)
      const alpha=data[p+3]
      if(alpha<9)continue
      const light=Math.max(data[p],data[p+1],data[p+2])/255
      const mix=Math.min(1,Math.max(0,.5+(x-y)/52+.22*Math.sin(i*.6)))
      for(let j=0;j<3;j++){
        const tone=a[j]+(b[j]-a[j])*mix
        const value=tone*(.34+.66*light)+(255-tone)*light**5*.67
        tile[q+j]=Math.min(255,Math.round(value/8)*8)
      }
      tile[q+3]=Math.min(255,Math.round(alpha*1.45/12)*12)
      mass+=tile[q+3]
    }
    if(!mass)throw Error('Empty cell '+id+'/'+i)
    return tile
  })
}

async function sheet(name,ids,colors){
  const width=size*count,height=size*ids.length,data=new Uint8Array(width*height*4)
  for(const [row,id] of ids.entries()){
    const frames=await bake(id,colors[row])
    for(const [i,tile] of frames.entries())for(let y=0;y<size;y++)
      data.set(tile.subarray(y*size*4,(y+1)*size*4),((row*size+y)*width+i*size)*4)
    console.log(name,row,id)
  }
  await writeFile('fx/eteru_'+name+'.png',await api.encodePng({width,height,data}))
}
const extras={
  weather:[[110,5,0],[53,1,7],[64,3,1],[88,4,1],[70,0,5],[139,4,5],[63,7,1],[97,1,3],[487,4,7],[132,0,4]],
  foes:[
    [868,4,7],[869,0,4],[866,5,4],[314,0,5],[319,4,5],[304,4,0],[755,4,5],[865,5,4],
    [936,0,5],[773,1,4],[933,4,0],[937,0,4],[969,0,5],[970,0,5],[971,0,5],[744,3,5],
    [273,0,0],[296,0,5],[614,0,4],[734,3,5],[718,1,5],[966,5,0],[968,4,0],[522,0,5],
    [620,0,5],[641,4,0],[774,0,5],[457,1,7],[906,2,1],[903,6,3],[908,5,5],[924,4,2],
    [137,5,5],[130,1,3],[982,5,1],[986,5,4],[693,1,5],[797,4,0],[940,4,1],[283,5,0]
  ]
}
try {
  const extra=extras[process.argv[3]]
  if(extra)await sheet(process.argv[3],extra.map(x=>x[0]),extra.map(x=>x.slice(1)))
  for (const [name,ids] of [['cards',cards.slice(0,4).flat()],['casts',cards.slice(4).flat()],['pairs',pairs]]) {
    if(!process.argv[3]||process.argv[3]===name)
      await sheet(name,ids,name==='pairs'?elements:ids.map((_,i)=>[i%8,i%8]))
  }
} finally {
  await renderer.close()
}
