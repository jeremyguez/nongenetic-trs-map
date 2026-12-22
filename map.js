'use strict';
const el = id => document.getElementById(id);
const colors = {low:'#4a90e2', moderate:'#f4a261', high:'#e63946', other:'#6b7280'};
const labels = {low:'r < 0.10', moderate:'0.10 ≤ r ≤ 0.20', high:'r > 0.20', other:'Other measures'};
const active = new Set(Object.keys(colors));
const normalized = s => s.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();
const node = (tag, text, cls) => {
  const n = document.createElement(tag);
  if (cls) n.className = cls;
  if (text != null) n.textContent = text;
  return n;
};
const coord = d => [d.lat,d.lon];
function value(d) {
  if (d.ID===29) return 'ρ '+d.display_r+' (subgroup)';
  if (d.display_r != null) return d.corr.includes('≈') ? '≈'+d.display_r.toLocaleString('en-US', {minimumFractionDigits:2, maximumFractionDigits:8}) : String(d.display_r);
  if (d.type_of_measure==='Regression coefficient') return 'β '+d.corr.split(' ')[0];
  if (d.type_of_measure==='OLS slope') return 'b '+d.corr.split(' ')[0];
  if (d.type_of_measure==='Regression slope' && d.corr.includes('(')) {
    return 'b '+d.corr.match(/-?0[.]\d+/g).join(', ');
  }
  if (d.type_of_measure==='Regression slope') return d.corr;
  if (d.type_of_measure==='Regression estimates') return d.corr.replace(', ', '\n');
  if (d.type_of_measure==='Explained variance (R²)') return 'R² ≈ 2%';
  if (d.type_of_measure==='Cross-tabulation') return 'Cross-tab';
  return d.type_of_measure.includes('correlation')?'Other r':'Slopes';
}
function addEstimate(tip,d) {
  const entry = node('div',null,'entry');
  entry.append(node('strong',d.region),node('small',d.map_location,'location'),node('div',d.paper),node('small',d.type_of_measure),
    node('div',d.corr,'tooltip-values'));
  tip.append(entry);
}
function tooltip(marker,tip) {
  marker.bindTooltip(tip,{className:'record-tip'});
  // Keep long estimates readable near the edge of the viewport.
  marker.on('tooltipopen',e=>{
    const box=e.tooltip.getElement();
    box.style.top=box.style.left='0px';
    const rect=box.getBoundingClientRect();
    const bounds=el('map').getBoundingClientRect();
    const top=Math.max(6,Math.min(rect.top-bounds.top,bounds.height-rect.height-6));
    box.style.top=(top-rect.top+bounds.top)+'px';
    const left=Math.max(6,Math.min(rect.left-bounds.left,bounds.width-rect.width-6));
    box.style.left=(left-rect.left+bounds.left)+'px';
  });
}
let map, layer, records, matches, selected, nearby;
function home() {
  if (!map) return;
  const {x:width,y:height}=map.getSize();
  map.setView([22,12], Math.max(0, Math.floor(4*Math.log2(Math.min((width-40)/191,(height-40)/91)))/4), {animate:false});
}
function togglePanelSize(event) {
  const large=document.querySelector('.app').classList.toggle('expanded');
  for (const button of document.querySelectorAll('.panel-size')) {
    button.textContent=large?'A−':'A+';
    button.title=large?'Restore panel size':'Enlarge panel and text';
    button.setAttribute('aria-label',button.title);
  }
  if (map) map.invalidateSize({animate:false});
  if (event.currentTarget.closest('#detail')) {
    el('info').scrollTop+=el('detail').getBoundingClientRect().top-el('info').getBoundingClientRect().top-4;
  }
}
el('panel-size').onclick=togglePanelSize;
function display(d, fromList=false) {
  selected = d;
  const card = el('detail');
  card.hidden = !d;
  card.replaceChildren();
  if (!d) return;
  card.style.setProperty('--ink', colors[d.strength]);
  const title = node('div',null,'inline');
  const close = node('button','Close');
  close.onclick = clearDetail;
  const heading = node('h2');
  const url = typeof sources !== 'undefined' && sources[d.paper];
  if (url) {
    const link = node('a',null,'source');
    link.href=url;
    link.target='_blank';
    link.rel='noopener noreferrer';
    link.title='Open publication in a new tab';
    link.setAttribute('aria-label',d.paper+' (opens in a new tab)');
    // Keep the icon with the year when long citations wrap.
    const cut=d.paper.lastIndexOf(' ');
    const year=node('span',d.paper.slice(cut+1));
    year.insertAdjacentHTML('beforeend','<svg aria-hidden="true" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 3h7v7M21 3 10 14M10 5H5a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-5"/></svg>');
    link.append(d.paper.slice(0,cut)+' ',year);
    heading.append(link);
  } else heading.textContent=d.paper;
  const size = el('panel-size').cloneNode(true);
  size.removeAttribute('id');
  size.classList.add('resize');
  size.onclick=togglePanelSize;
  title.append(heading,size,close);
  card.append(title,node('strong',d.region),node('div',d.map_location,'help'),node('div',[d.dataset,d.period].filter(Boolean).join(' · '),'help'),
    node('p',d.pair+' · '+d.type_of_measure),node('p',d.corr,'estimate'),node('p','Sample: '+d.sampleSize),
    node('p',d.Notes,'help'),node('p','Used in figure: '+d.figures,'help'));
  if (fromList && map) map.setView(coord(d),Math.max(5,map.getZoom()),{animate:false});
  list();
  el('info').scrollTop = Math.max(0,card.getBoundingClientRect().top-el('info').getBoundingClientRect().top+el('info').scrollTop-4);
}
function clearDetail() {
  nearby = null;
  display(null);
  list();
  el('info').scrollTop = 0;
}
function list() {
  const data = nearby || matches;
  el('hits').textContent = data.length+' '+(nearby?'nearby ':'')+(data.length===1?'record':'records');
  el('all').hidden = !nearby;
  el('results').replaceChildren(...data.map(d => {
    const b = node('button',null,d===selected?'active':'');
    const label = node('span');
    label.append(node('strong',d.region),node('small',d.paper+(d.dataset?' · '+d.dataset:'')));
    b.append(node('span',null,'dot '+d.strength),label,node('em',value(d)));
    b.title = d.map_location+' · '+d.type_of_measure+' · '+d.corr;
    b.onclick = () => display(d,true);
    return b;
  }));
}
function draw() {
  if (!map) return;
  layer.clearLayers();
  const point = d => map.latLngToLayerPoint(coord(d));
  // Collapse only markers whose symbols would overlap at the current zoom.
  const groups = matches.map(d => ({center:point(d),items:[d]}));
  let merged;
  do {
    merged = false;
    for (let i=0;i<groups.length;i++) {
      const g=groups[i];
      for (let j=groups.length-1;j>i;j--) {
        const h=groups[j];
        const radius = q => q.items.length>1 ? 14 : 7;
        if (g.center.distanceTo(h.center) >= radius(g)+radius(h)+2) continue;
        g.center=g.center.multiplyBy(g.items.length).add(h.center.multiplyBy(h.items.length))
          .divideBy(g.items.length+h.items.length);
        g.items.push(...h.items);
        groups.splice(j,1);
        merged = true;
      }
    }
  } while (merged);
  for (const {center,items} of groups) {
    const d=items[0],tip=node('div');
    if (items.length===1) {
      const marker = L.circleMarker(coord(d),{
        radius:6,fillColor:colors[d.strength],fillOpacity:.95,color:'#fff',weight:1.4
      }).addTo(layer);
      addEstimate(tip,d);
      tooltip(marker,tip);
      marker.on('click',()=>{ nearby=null;display(d); });
    } else {
      let start=0;
      const segments=[];
      for(const key of Object.keys(colors)) {
        const n=items.filter(x=>x.strength===key).length;
        if(!n) continue;
        const end=start+360*n/items.length;
        segments.push(colors[key]+' '+start+'deg '+end+'deg');
        start=end;
      }
      const circle=node('div',null,'ring');
      circle.style.background='conic-gradient('+segments.join(',')+')';
      circle.append(node('span',items.length));
      const samePoint=items.every(item=>item.lat===d.lat && item.lon===d.lon);
      const pos=samePoint ? coord(d) : map.layerPointToLatLng(center);
      const icon=L.divIcon({className:'group-icon',html:circle,iconSize:[28,28]});
      const marker=L.marker(pos,{icon,alt:'Show '+items.length+' records'}).addTo(layer);
      const compact = items.length>3 || items.reduce((n,x)=>n+x.corr.length,0)>280;
      if (compact) {
        tip.append(node('strong',items.length+' records · click to explore'));
        if (samePoint) tip.append(node('small',d.map_location,'location'));
        for (const item of items.slice(0,5)) {
          tip.append(node('div',(samePoint ? item.paper : item.region)+' · '+value(item)));
        }
        if(items.length>5) tip.append(node('small','+ '+(items.length-5)+' more'));
      } else {
        for(const item of items) addEstimate(tip,item);
      }
      tooltip(marker,tip);
      marker.on('click',()=>{
        nearby=items; display(null); list();
        el('heading').scrollIntoView({block:'nearest'});
        el('info').scrollTop=el('heading').getBoundingClientRect().top-el('info').getBoundingClientRect().top+el('info').scrollTop;
        if (samePoint) {
          // Coincident studies stay together at every zoom level.
          if (map.getZoom()<5) map.setView(pos,5,{animate:false});
          return;
        }
        const bounds=L.latLngBounds(items.map(coord));
        map.fitBounds(bounds,{maxZoom:Math.max(6,map.getZoom()),padding:[32,32],animate:false});
      });
    }
  }
}
function filter() {
  const terms = normalized(el('search').value.trim()).split(/\s+/);
  const matching=records.filter(d=>terms.every(t=>d.search.includes(t)));
  // Prefer a publication year for author/year queries, keeping period-only searches available.
  const years=terms.filter(t=>/^\d{4}$/.test(t));
  const citations=years.length && terms.length>years.length
    ? matching.filter(d=>terms.every(t=>normalized(d.paper).includes(t))) : [];
  const found=citations.length ? citations : matching;
  matches=found.filter(d=>active.has(d.strength));
  for (const b of document.querySelectorAll('.legend button')) {
    b.setAttribute('aria-pressed',active.has(b.dataset.key));
    b.querySelector('b').textContent=found.filter(d=>d.strength===b.dataset.key).length;
  }
  el('count').textContent=matches.length+' / '+records.length+' records';
  clearDetail();
  draw();
}
async function init() {
  const response = await fetch('data.json',{cache:'no-cache'});
  if (!response.ok) throw Error('Data unavailable');
  records=await response.json();
  for (const d of records) d.search=normalized([d.region,d.map_location,d.paper,d.dataset,d.period,d.pair,d.type_of_measure].join(' '));
  records.sort((a,b)=>a.region.localeCompare(b.region,'en')||a.paper.localeCompare(b.paper,'en'));
  for (const [key,label] of Object.entries(labels)) {
    const b=node('button'); b.dataset.key=key;
    b.append(node('span',null,'dot '+key),node('span',label),node('b'));
    b.onclick=()=>{ if(active.has(key))active.delete(key);else active.add(key);filter(); };
    document.querySelector('.legend').append(b);
  }
  if (window.L) {
    map=L.map('map',{zoomSnap:.25,minZoom:0,maxZoom:12,worldCopyJump:false,maxBounds:[[-86,-191],[86,191]]});
    home();
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png',{
      noWrap:true,attribution:'&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap contributors</a>'
    }).addTo(map);
    layer=L.layerGroup().addTo(map);
    map.on('zoomend',draw);
  } else el('map').textContent='Map unavailable. Use the searchable records to explore the data.';
  el('search').oninput=filter;
  el('all').onclick=clearDetail;
  el('reset').onclick=()=>{el('search').value='';Object.keys(colors).forEach(k=>active.add(k));home();filter();};
  filter();
}
init().catch(error=>{el('hits').textContent='Unable to load records. Try the CSV download.';console.error(error);});
