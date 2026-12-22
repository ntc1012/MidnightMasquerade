// Render selected SunneV Eteru 2026.12.14 presets into one Godot atlas.
// Run from the game root with the unpacked Eteru source directory as argument.
import { resolve, join } from 'node:path'
import { pathToFileURL } from 'node:url'
import { tmpdir } from 'node:os'
import { writeFile } from 'node:fs/promises'

if (!process.argv[2]) throw Error('Usage: node tools/bake_eteru.mjs <Eteru source directory>')
const root = resolve(process.argv[2])
const from = file => import(pathToFileURL(join(root, file)).href)
const api = await from('src/api/index.js')
const { createRenderer } = await from('mcp/render/browser.mjs')
const renderer = createRenderer({root, profiles: join(tmpdir(), 'midnight-eteru')})

// Row order matches scripts/eteru.gd. Select a motion window, not the full
// cinematic duration. Boost low-alpha sparks for readability at 640 x 360.
// ID, projection scale, first and last normalized times, opacity gain.
const clips = [
  [251, 1.05, .025, .78, 1.1],
  [252, .77, .025, .82, 1.1],
  [256, .87, .04, .68, 1.1],
  [4033, .95, .09, .86, 1.6],
  [145, .69, .09, .56, 2.4],
  [286, .68, .04, .72, 1.45],
  [287, 0.88, .02, .76, 2.4],
  [317, 1.35, .26, .69, 1.6],
  [821, .85, .05, .64, 1.8],
  [320, 0.86, .01, .59, 2.4],
  [30, .68, .06, .68, 1.8],
  [259, .90, .02, .63, 1.8]
]
const size = 96, count = 10, width = size * count, height = size * clips.length
const data = new Uint8Array(width * height * 4)
try {
  for (const [row, [id, scale, start, end, gain]] of clips.entries()) {
    const {state: settings, resolved: doc} = await api.settings(await api.get(id))
    Object.assign(settings, {viewMode:'normal', shot:'fixed', scale, shake:0, travel:0,
      platform:false, vignette:0, lensBlur:0, air:0, fringe:0, bloom:.14, density:.85})
    const times = Array.from({length:count}, (_,i) =>
      settings.duration * (start + (end-start) * i / (count-1)))
    const frames = await renderer.render({settings,doc,times,width:size,height:size,transparent:true})
    if (frames.length !== count) throw Error('Incomplete render for ' + id)
    for (const [i, frame] of frames.entries()) {
      const pixels = frame.data
      let visible = 0
      for (let p = 3; p < pixels.length; p += 4) {
        const alpha = pixels[p] * gain
        pixels[p] = alpha < 10 ? 0 : Math.min(255,Math.round(alpha / 12)*12)
        if (pixels[p]) visible++
      }
      if (!visible) throw Error('Empty frame ' + id + '/' + i)
      for (let y=0; y<size; y++) {
        data.set(pixels.subarray(y*size*4,(y+1)*size*4),((row*size+y)*width+i*size)*4)
      }
    }
    console.log(id, settings.short)
  }
  await writeFile('fx/eteru_combat.png', await api.encodePng({width,height,data}))
} finally {
  await renderer.close()
}
