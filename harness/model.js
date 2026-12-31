const rules = {
  rates: [1, 3, 15, 150, 3200, 131072, 10485760, 1610612736, 481036337152], birth: 10, radius: 18, wire: 15, day: 24,
  routes: [{name:'Archivo', distance:6, bonus:1}, {name:'Cantera', distance:8, bonus:5}],
  warning: 24, storm: 36, shield: 12, legs: [1,1,1.3,1.6,1,1.4,1.8,1.2,1.5,1.7], strideMs: 2600
}
// El saldo y los costes se mantienen en bytes enteros.
const byteUnits = ['B','KB','MB','GB','TB','PB','EB']
function formatBytes(amount) {
  if(amount<1000) return amount+' B'
  let unit=1, divisor=1000
  while(unit<byteUnits.length-1 && amount>=divisor*1000) {
    divisor*=1000
    unit++
  }
  const hundredths=Math.floor(amount/(divisor/100))
  const fraction=String(hundredths%100).padStart(2,'0').replace(/0+$/,'')
  return Math.floor(hundredths/100)+(fraction?','+fraction:'')+' '+byteUnits[unit]
}
function scenario(mode) {
  const s = {world:0, cycle:0, data:0, units:[4,0,0,0,0,0,0,0,0], pulse:true, cover:0, radius:3, route:null,
    tech:null, fragment:false, archive:false, trip:null, shield:false, leg:0,
    riders:[], log:[]}
  if (mode === 'edge') Object.assign(s,{world:2,tech:'clock',route:0,data:36,cycle:22})
  if (mode === 'end') Object.assign(s,{world:2,tech:'life',route:0,fragment:true,
    archive:true,radius:5,units:[2,1,1,0,0,0,0,260,0],data:60,cycle:40})
  return s
}
function record(s,msg) {
  s.log.unshift('Paso ' + s.cycle + ' · ' + msg)
  s.log.length = Math.min(6,s.log.length)
}
function income(s) {
  return 1 + s.units.reduce((sum,n,i)=>sum+n*rules.rates[i],0)
    + (s.route === null ? 0 : rules.routes[s.route].bonus)
}
function tolerance(s) {return s.tech === 'life' ? 7 : 4}
function frequency(s) {return s.tech === 'clock' ? 2 : 1}
function tick(s) {
  if(s.world !== 2) return
  s.cycle++
  s.data = Math.min(Number.MAX_SAFE_INTEGER, s.data + income(s))
  if(s.cycle === rules.warning) record(s,'Oru detecta una descarga en 12 pasos.')
  if(s.cycle === rules.storm) {
    if(!s.shield) s.data = Math.floor(s.data/2)
    record(s,s.shield ? 'Descarga desviada.' : 'Descarga. Se perdió la mitad de los datos.')
  }
  if(s.trip) {
    const t = s.trip
    t.pos += t.step
    if(t.pos === rules.routes[s.route].distance) t.step = -1
    if(t.pos > s.radius) t.exposed++
    if(t.exposed > tolerance(s)) {
      s.trip = null
      record(s,'Se apagó la señal del G0. Amplía el radio antes de repetir.')
    } else if(t.pos === 0) {
      s.trip = null
      s.units[0]++
      s.fragment = true
      record(s,'Dos pulsos. El G0 volvió con un fragmento humano.')
    }
  }
}
function goals(s) {
  return [s.archive, Boolean(s.tech && s.fragment), s.units[8]>=1 && s.units[7]>=4]
}
// Plan backwards from one target, using existing organisms before buying G0.
function planFusion(s,target) {
  const units=s.units.slice()
  units[target]++
  let needed=1
  for(let i=target;i>0;i--) {
    needed *= 2**i
    const used=Math.min(units[i-1],needed)
    units[i-1]-=used
    needed-=used
  }
  return {units,cost:needed*rules.birth}
}
function ride(s,random=Math.random) {
  if(s.world!==3 || s.leg>=rules.legs.length) return
  const terrain=rules.legs[s.leg++]
  const stress=terrain*(s.tech==='life' ? .87 : 1)*(s.cover ? .35 : 1)
  for(const r of s.riders) {
    if(r.fallen) continue
    // Only a rider already visibly failing can die on this stride.
    const danger=r.wear>=.55
    r.wear+=stress*(r.grade===8 ? .072:.115)*(.55+random()*.9)
    if(danger && random()<Math.min(.9,(.14+(r.wear-.55)*.5)*stress)) {
      r.fallen=s.leg
    }
  }
  if(s.cover) s.cover--
  if(s.riders.every(r=>r.fallen)) s.world=5
}
// Each action carries its availability and its effect for both the UI and manual scenarios.
function actions(s) {
  const list = []
  function add(label,ok,run,cost=0) {
    list.push({label:label+(cost?' · '+formatBytes(cost):''), enabled:Boolean(ok && s.data>=cost),
      run:()=>{s.data-=cost;run()}})
  }
  if(s.world===0) {
    if(s.fragment && !s.archive) add('Reconstruir memorias',true,()=>{
      s.archive=true;record(s,'Ivo restableció los vínculos del archivo humano.')
    })
    add(s.tech?'Entrar al laboratorio ↓':'Ejecutar Genezis ↓',true,()=>s.world=1)
  } else if(s.world===1) {
    add('Volver a la nave ↑',true,()=>s.world=0)
    add('Acelerar a 2 Hz',s.tech!=='clock',()=>s.tech='clock')
    add('Soporte vital · 7 pasos a 1 Hz',s.tech!=='life',()=>s.tech='life')
    add('Entrar en la colonia ↓',s.tech,()=>s.world=2)
  } else if(s.world===2) {
    add('Subir al laboratorio ↑',true,()=>s.world=1)
    add('Crear G0',true,()=>s.units[0]++,rules.birth)
    add('Radio +1',s.radius<8,()=>s.radius++,rules.radius)
    if(s.route===null) rules.routes.forEach((r,i)=>add(r.name+' · '+r.distance+' pasos · +'+formatBytes(r.bonus)+'/paso',true,()=>s.route=i,rules.wire))
    else if(!s.fragment && !s.trip) add('Enviar G0',s.units[0]>0,()=>{
      s.units[0]--;s.trip={pos:0,step:1,exposed:0}
    })
    for(let i=1;i<s.units.length;i++) {
      const n=2**i
      add(n+' G'+(i-1)+' → G'+i,s.units[i-1]>=n,()=>{
        s.units[i-1]-=n;s.units[i]++
        record(s,'G'+i+' conserva los pulsos de sus predecesores.')
      })
    }
    if(s.units.slice(2).some(Boolean) && !goals(s)[2]) {
      const highest=s.units.findLastIndex(n=>n>0)
      const target=highest===8 ? 7 : highest+1
      const plan=planFusion(s,target)
      if(plan.cost) add('Crear y fusionar en lote → G'+target,true,()=>{
        s.units=plan.units
      },plan.cost)
    }
    if(s.cycle>=rules.warning && s.cycle<rules.storm && !s.shield)
      add('Desviar descarga',true,()=>s.shield=true,rules.shield)
    add('Proponer la implosión y cruzar',goals(s).every(Boolean),()=>{
      s.world=3
      s.units[8]--;s.units[7]-=4
      s.riders=[7,7,8,7,7].map(grade=>({grade,wear:0,fallen:0}))
      record(s,'Cinco monturas sobre la placa madre. La señal del núcleo se desvanece.')
    })
  } else if(s.world===3) {
    if(s.leg<rules.legs.length) {
      if(s.pulse) add('Liberar el pulso de reserva',true,()=>{
        s.pulse=false;s.cover=2
      })
    } else add('Detonar dentro del radio',true,()=>{
      s.riders=[];s.world=4
      record(s,'El polvo cae hacia dentro. Ninguna señal Genezi.')
    })
  }
  return list
}
function act(s,index) {
  const a=actions(s)[index]
  if(a?.enabled) a.run()
}
