const pulsos = (() => {
  let ctx, bus, loop, ending
  const button = document.getElementById('sound')
  const heart = document.getElementById('heart')

  function silence() {
    clearInterval(loop)
    clearTimeout(ending)
    heart.pause()
    if (bus) bus.disconnect()
    if (ctx) {
      bus = ctx.createGain()
      bus.connect(ctx.destination)
    }
  }

  function pair(hz, volume, offset=0, gap=.21, pan=0) {
    const start = ctx.currentTime + offset
    for (const second of [false,true]) {
      const at = start + (second ? gap : 0)
      const osc = ctx.createOscillator()
      const env = ctx.createGain()
      const stereo = ctx.createStereoPanner()
      stereo.pan.value = pan
      osc.frequency.setValueAtTime(hz*(second ? 1.28 : 1),at)
      osc.frequency.exponentialRampToValueAtTime(hz*.48,at+.13)
      env.gain.setValueAtTime(0,at)
      env.gain.linearRampToValueAtTime(volume*(second ? .65 : 1),at+.009)
      env.gain.exponentialRampToValueAtTime(.0001,at+.17)
      osc.connect(env).connect(stereo).connect(bus)
      osc.start(at)
      osc.stop(at+.18)
    }
  }

  function play(state, event) {
    if (!ctx || button.ariaPressed!=='true' || document.hidden) return
    silence()
    if (event==='logo') {
      pair(176,.19)
      if (!matchMedia('(prefers-reduced-motion: reduce)').matches)
        document.querySelector('header b').animate([{opacity:.4},{opacity:1},{opacity:.4},{opacity:1},{opacity:1}],420)
    }
    if (event==='birth') pair(176,.18)
    if (event==='fusion') {
      pair(176,.11,0,.28,-.55)
      pair(222,.1,.13,.15,.55)
      pair(131,.18,.65)
    }
    if (event==='ride') {
      const chorus = () => state.riders.forEach((r,i)=>{
        if (r.fallen) return
        const weak = r.wear>=.55
        pair([142,167,112,190,211][i], weak ? .048 : .092,
          i*.035, weak ? .44 : .21, (i-2)*.36)
      })
      chorus()
      loop=setInterval(chorus,1300)
    }
    if (event==='ending') {
      heart.currentTime=0
      ending=setTimeout(()=>heart.play().catch(()=>{button.textContent='Reproducir latido'}),2200)
    }
  }

  button.onclick=()=>{
    if (!ctx) ctx=new AudioContext()
    ctx.resume()
    const on=button.ariaPressed!=='true' || button.textContent==='Reproducir latido'
    button.ariaPressed=String(on)
    button.textContent=on?'Silenciar':'Activar sonido'
    if (!on) silence()
    else if (s.world===4) heart.play().catch(()=>{button.textContent='Reproducir latido'})
    else play(s,s.world===3?'ride':'logo')
  }
  document.addEventListener('visibilitychange',()=>{
    if(document.hidden) silence()
    else if(s.world===3) play(s,'ride')
  })
  document.addEventListener('keydown',e=>{
    if(e.key.toLowerCase()==='m'&&!e.repeat&&!e.metaKey&&!e.ctrlKey&&!e.altKey) button.click()
  })
  return {play,silence}
})()
