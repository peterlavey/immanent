function desert(s) {
  const progress=s.leg/rules.legs.length
  let art=`<defs>
  <linearGradient id="sky" x2="0" y2="1"><stop stop-color="#321c3a"/><stop offset=".56" stop-color="#ed7951"/><stop offset=".8" stop-color="#ffcd80"/></linearGradient>
  <radialGradient id="aura"><stop stop-color="#bffff4" stop-opacity=".9"/><stop offset="1" stop-color="#5efde0" stop-opacity="0"/></radialGradient>
  </defs><rect width="720" height="320" fill="url(#sky)"/>
  <circle cx="535" cy="131" r="70" fill="#ffe6a6"/>
  <g transform="translate(${-progress*250} 0)" fill="#6b3544">
  ${Array.from({length:18},(_,i)=>`<path d="M${i*18} 198v-91l10 -7v98Z"/>`).join('')}
  <path d="M580 189v-55l15 -8h88v65M740 190V95l10 -10h30v110"/>
  <path d="M882 210V65h34v145" fill="#331e32"/><path d="M899 65V0" stroke="#fffad6" stroke-width="4"/>
  </g>
  <path fill="#aa5140" d="M0 132Q155 221 357 165T720 160V320H0"/>
  <path fill="#e48a51" d="M0 198Q180 145 375 200T720 178V320H0"/>
  <path fill="#bd633f" d="M0 241Q340 186 720 231V320H0"/>
  <path fill="#693140" d="M0 263Q183 318 429 284T720 267V320H0"/>
  <g class="wind" stroke="#ffdb90" opacity=".55">
  ${Array.from({length:70},(_,i)=>`<path d="M${(i*97)%920} ${130+i*i%180}h${6+i%23}"/>`).join('')}</g>`
  for(const i of [0,4,1,3,2]){
    const r=s.riders[i],age=r.fallen?s.leg-r.fallen:0
    if(age>1) continue
    const weak=r.wear>=.55, tired=r.wear>=.32, lead=r.grade===8
    const x=64+i*109+progress*124-(weak?27:0)-age*140
    const y=[213,246,258,222,248][i]
    const size=lead?1.14:.91
    const glow=weak?'#ff713e':tired?'#ffdb86':'#bffff5'
    art+=`<g transform="translate(${x} ${y}) scale(${size})">
    <ellipse rx="49" ry="5" fill="#622638" opacity=".6"/>
    <g transform="translate(0 ${r.fallen?0:-26}) rotate(${r.fallen?75:0})">
    <g class="${r.fallen?'':'gallop'}">
    <g stroke="#241829" stroke-width="5" fill="none">
    <path class="legs" d="M-18 1L-26 11 -17 25M15 0L27 12 33 24"/>
    <path class="legs back" d="M-13 0L-12 12 -30 23M20 0L17 13 8 24"/></g>
    <path fill="#211426" d="M-49 -5L-25 -10H14L26 -29 44 -24 47 -16 34 -16 23 5 7 10 -20 7 -26 -5Z"/>
    <path fill="#744052" d="M-24 -8H12L4 1H-15Z"/>
    <g transform="rotate(${r.fallen?60:weak?37:tired?17:0})">
    <path d="M-12 -4L0 -37 14 -4M3 -27L24 -18" fill="#241729" stroke="#241729" stroke-width="4"/>
    ${lead?'<path d="M-16 -54L0 -43 14 -55 11 -34H-10Z" fill="#261a30"/>':''}
    <path d="M-13 -37L-5 -48 9 -45 14 -32 4 -22 -9 -26Z" fill="#22172b"/>
    ${r.fallen?'':`<g class="${weak?'failing':'beat'}" fill="${glow}">
    <circle cy="-35" r="${weak?4:tired?7:10}"/>
    <path d="M0 -27L-5 -11 4 -19" />
    ${weak?'':`<path stroke="${glow}" stroke-width="3" fill="none" d="M-7 -32Q-23 -14 -35 -28T-61 -23${tired?'':' M-10 -38Q-31 -22 -48 -39T-76 -35'}"/>`}
    </g>`}
    </g></g></g>
    ${weak||r.fallen?'<path fill="#ffc185" d="M-36 -49h4v4h-4zM-48 -58h3v3h-3zM-57 -46h5v5h-5z"/>':''}
    ${s.cover&&!r.fallen?'<circle cy="-50" r="70" fill="url(#aura)" opacity=".55"/>':''}
    </g>`
  }
  return art
}
