const POSITIONS=[
 [10,20],[22,39],[33,17],[40,34],
 [51,17],[62,35],[72,19],[82,43],
 [88,61],[72,73],[54,80],[35,70]
];
const SPRITES=["enemy-wolf","enemy-knight","enemy-witch","enemy-dragon","enemy-sentinel","enemy-spider","enemy-colossus","enemy-abyssal","enemy-queen","enemy-leviathan","enemy-herald","enemy-orynth"];
const CHAPTER_THEMES=["WISTERIA · FLORESTA DAS BRUMAS","CINZAS · CITADELA RUBRA","ÉTER · FRATURA DO VAZIO"];
const esc=value=>String(value).replace(/[&<>"']/g,char=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[char]));
export function renderWorldMap({stage,enemies,chapters}){
 const current=Math.min(12,Math.max(1,stage));
 const nodes=enemies.map((enemy,index)=>{
  const [x,y]=POSITIONS[index],number=index+1,cleared=number<stage,active=number===stage,chapter=Math.floor(index/4);
  const cls=cleared?"map-node cleared":active?"map-node current":"map-node locked";
  const icon='<svg viewBox="0 0 32 32" aria-hidden="true"><use href="./assets/sprites/monsters.svg#'+SPRITES[index]+'"></use></svg>';
  const content='<span class="map-node-top"><span>FASE '+String(number).padStart(2,"0")+'</span><b>'+(cleared?"✓":active?"▶":"🔒")+'</b></span>'+icon+'<strong>'+esc(enemy.name)+'</strong>';
  return '<'+(active?'button class="'+cls+'" data-fight="story"':'div class="'+cls+'"')+' style="--map-x:'+x+'%;--map-y:'+y+'%" '+(active?'aria-label="Iniciar fase '+number+': '+esc(enemy.name)+'"':'aria-label="Fase '+number+': '+esc(enemy.name)+(cleared?', concluída':', bloqueada')+'"')+'>'+content+(active?'<small>DISPONÍVEL</small>':cleared?'<small>CONCLUÍDA</small>':'<small>BLOQUEADA</small>')+'</'+(active?'button':'div')+'>';
 }).join("");
 const route=POSITIONS.map(([x,y])=>(x*10)+","+(y*6.5)).join(" ");
 const chapterCards=chapters.map((chapter,index)=>{
  const start=index*4,end=start+4,done=Math.max(0,Math.min(4,stage-1-start));
  return '<article class="map-chapter chapter-'+index+'"><span>CAPÍTULO 0'+(index+1)+'</span><b>'+esc(chapter.name)+'</b><small>'+done+'/4 MARCOS CONCLUÍDOS</small></article>';
 }).join("");
 return '<section class="overworld-section" aria-label="Mapa interativo da campanha"><div class="overworld-heading"><div><span class="eyebrow">MUNDO CONHECIDO · ROTA DA CAMPANHA</span><h2>MAPA DOS REINOS</h2><p>Explore as regiões do Éter. Cada marco revela um encontro da jornada.</p></div><div class="map-compass">✦<small>N</small></div></div><div class="overworld-frame"><img class="overworld-art" src="./assets/maps/eter-overworld.svg" alt="Mapa pixel art com as regiões de Wisteria, Reino das Cinzas, Geleiras e Fenda do Éter"><svg class="overworld-route" viewBox="0 0 1000 650" preserveAspectRatio="none" aria-hidden="true"><polyline points="'+route+'" fill="none" stroke="#f5d77b" stroke-width="7" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="3 15" opacity=".9"/></svg>'+nodes+'<div class="map-legend"><span><i class="legend-dot done"></i> CONCLUÍDO</span><span><i class="legend-dot active"></i> PRÓXIMO</span><span><i class="legend-dot locked"></i> BLOQUEADO</span></div></div><div class="map-chapters">'+chapterCards+'</div><div class="map-current-objective"><span class="objective-emblem">⚔</span><div><small>PRÓXIMO OBJETIVO</small><b>'+(stage>12?"A campanha principal foi concluída":esc(enemies[stage-1]?.name??"Encontro desconhecido"))+'</b><p>'+(stage>12?"Explore a Torre do Infinito e os desafios dos chefes.":esc(chapters[Math.floor((stage-1)/4)]?.subtitle??""))+'</p></div>'+(stage<=12?'<button class="gold-button" data-fight="story">INICIAR BATALHA ›</button>':'<span class="map-complete">✦ CONCLUÍDA</span>')+'</div></section>';
}
