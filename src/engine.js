import {HEROES,RARITIES,ENEMIES,PETS,EQUIPMENT,BOSSES,WORLD_BOSS} from "./data.js";
import {heroPower,teamPower} from "./state.js";

export function weightedRarity(rng=Math.random){let roll=rng()*100;for(const [name,weight] of RARITIES){roll-=weight;if(roll<0)return name}return "Comum"}
function rollRarity(s,rng){if((s.pity??0)>=49){const roll=rng()*100;return roll<90?"Mítico":"Secreto"}return weightedRarity(rng)}
export function summonOne(s,rng=Math.random){const rarity=rollRarity(s,rng);const candidates=HEROES.filter(h=>h.rarity===rarity);if(!candidates.length)throw new Error("Não há heróis cadastrados para esta raridade");const hero=candidates[Math.min(candidates.length-1,Math.floor(rng()*candidates.length))];if(rarity==="Mítico"||rarity==="Secreto")s.pity=0;else s.pity=(s.pity??0)+1;const owned=s.owned.find(h=>h.id===hero.id);if(owned){if(owned.stars<5)owned.stars++;else {s.gems+=50;s.essence=(s.essence??0)+1;}return {hero,duplicate:true,rarity}}s.owned.push({id:hero.id,level:1,stars:0});return {hero,duplicate:false,rarity}}
export function summon(s,count=1,rng=Math.random){if(![1,10].includes(count))throw new Error("Quantidade de invocações inválida");const cost=count===1?100:900;if(s.gems<cost)throw new Error("Cristais insuficientes");s.gems-=cost;return Array.from({length:count},()=>summonOne(s,rng))}
export function summonWithTickets(s,count=1,rng=Math.random){if(![1,10].includes(count))throw new Error("Quantidade de invocações inválida");if((s.tickets??0)<count)throw new Error("Tickets insuficientes");s.tickets-=count;return Array.from({length:count},()=>summonOne(s,rng))}
export function upgradeHero(s,id){const h=s.owned.find(x=>x.id===id);if(!h)throw new Error("Herói não encontrado");const cost=h.level*100;if(s.gold<cost)throw new Error("Ouro insuficiente");s.gold-=cost;h.level++;return cost}
export function equipHero(s,id){if(!s.owned.some(h=>h.id===id))throw new Error("Herói não desbloqueado");if(s.team.includes(id)){s.team[s.team.indexOf(id)]=null;return false}const slot=s.team.indexOf(null);if(slot<0)throw new Error("Equipe cheia");s.team[slot]=id;return true}
export function equipBest(s){s.team=s.owned.slice().sort((a,b)=>heroPower(b,s)-heroPower(a,s)).slice(0,4).map(h=>h.id);while(s.team.length<4)s.team.push(null)}
const DUNGEON_FLOORS=[
 {name:"Cripta dos Ecos",emoji:"🪦",hp:650,atk:22,gold:180,gems:15},
 {name:"Galeria das Lâminas",emoji:"⚔️",hp:950,atk:30,gold:240,gems:20},
 {name:"Santuário Partido",emoji:"🏛️",hp:1350,atk:40,gold:320,gems:25},
 {name:"Ninho do Devorador",emoji:"🦂",hp:1850,atk:52,gold:430,gems:35},
 {name:"Coração do Abismo",emoji:"🕳️",hp:2500,atk:66,gold:600,gems:50}
];
export const DUNGEON_DAILY_ENTRIES=3;
function localDayKey(){const d=new Date();return [d.getFullYear(),String(d.getMonth()+1).padStart(2,"0"),String(d.getDate()).padStart(2,"0")].join("-")}
export const WORLD_BOSS_DAILY_ATTEMPTS=3;
export function worldBossStatus(s,dayKey=localDayKey()){
 const current=s.worldBoss&&s.worldBoss.day===dayKey?s.worldBoss:{day:dayKey,attempts:0,bestDamage:0,totalDamage:0,defeats:0};
 return {day:dayKey,attempts:current.attempts,remaining:Math.max(0,WORLD_BOSS_DAILY_ATTEMPTS-current.attempts),bestDamage:current.bestDamage,totalDamage:current.totalDamage,defeats:current.defeats,maxAttempts:WORLD_BOSS_DAILY_ATTEMPTS};
}
export function dungeonStatus(s,dayKey=localDayKey()){const d=s.dungeon&&s.dungeon.day===dayKey?s.dungeon:{day:dayKey,entries:0,floor:s.dungeon?.floor??1};return {day:d.day,entries:d.entries,floor:d.floor,remaining:Math.max(0,DUNGEON_DAILY_ENTRIES-d.entries),completed:d.floor>DUNGEON_FLOORS.length,maxFloors:DUNGEON_FLOORS.length}}
export function startEncounter(s,kind="story",bossId="elder-dragon",dayKey=localDayKey()){
 if(kind==="worldBoss"){
  const status=worldBossStatus(s,dayKey);
  if(status.remaining<=0)throw new Error("Suas três tentativas do Chefe Mundial já foram usadas hoje.");
  const power=teamPower(s);if(power<=0)throw new Error("Equipe vazia: equipe ao menos um herói");
  const hp=Math.max(1800,Math.round(power*WORLD_BOSS.hpMultiplier));
  const atk=Math.max(8,Math.round(power*WORLD_BOSS.attackMultiplier));
  s.worldBoss={day:status.day,attempts:status.attempts+1,bestDamage:status.bestDamage,totalDamage:status.totalDamage,defeats:status.defeats};
  const pet=PETS.find(p=>p.id===s.activePet);
  return {kind,bossId:WORLD_BOSS.id,worldBossDay:status.day,enemy:{name:WORLD_BOSS.name,emoji:WORLD_BOSS.emoji,hp,maxHp:hp,atk},teamHp:100,turn:0,done:false,enraged:false,enemyIntent:"normal",lastEnemyAction:null,teamEffects:[],enemyEffects:[],skillCooldown:0,petSkillCooldown:0,guard:0,petGuard:0,damageBoost:0,weaken:0,petId:pet?.id??null,rewardClaimed:false};
 }

 if(kind==="dungeon"){
  const status=dungeonStatus(s,dayKey);if(status.remaining<=0)throw new Error("Entradas diárias esgotadas. Volte amanhã.");if(status.completed)throw new Error("Masmorra concluída. Aguarde a próxima rotação.");
  const floor=DUNGEON_FLOORS[status.floor-1];s.dungeon={day:status.day,entries:status.entries+1,floor:status.floor};
  const pet=PETS.find(p=>p.id===s.activePet);
  return {kind,floor:status.floor,enemy:{name:floor.name,emoji:floor.emoji,hp:floor.hp,maxHp:floor.hp,atk:floor.atk},teamHp:100,turn:0,done:false,enraged:false,enemyIntent:"normal",lastEnemyAction:null,teamEffects:[],enemyEffects:[],skillCooldown:0,petSkillCooldown:0,guard:0,petGuard:0,damageBoost:0,weaken:0,petId:pet?.id??null,rewardClaimed:false};
 }
 if(kind==="boss"){
  const bossIndex=BOSSES.findIndex(boss=>boss.id===bossId);if(bossIndex<0)throw new Error("Chefe não encontrado");
  if(bossIndex>0&&!s.bossClears?.includes(BOSSES[bossIndex-1].id))throw new Error("Derrote "+BOSSES[bossIndex-1].name+" primeiro");
  const boss=BOSSES[bossIndex],pet=PETS.find(p=>p.id===s.activePet);
  return {kind,bossId,enemy:{name:boss.name,emoji:boss.emoji,hp:boss.hp,maxHp:boss.hp,atk:boss.atk},teamHp:100,turn:0,done:false,enraged:false,enemyIntent:"normal",lastEnemyAction:null,teamEffects:[],enemyEffects:[],skillCooldown:0,petSkillCooldown:0,guard:0,petGuard:0,damageBoost:0,weaken:0,petId:pet?.id??null,rewardClaimed:false};
 }
 if(kind==="story"&&s.stage>ENEMIES.length)throw new Error("A campanha principal já foi concluída");
 const progress=kind==="tower"?s.wave:s.stage;
 const idx=kind==="tower"?Math.min(ENEMIES.length-1,Math.max(0,progress)):Math.max(0,Math.min(ENEMIES.length-1,progress-1)),e=ENEMIES[idx];
 const pet=PETS.find(p=>p.id===s.activePet),scale=kind==="tower"?Math.max(0,s.wave):Math.max(0,s.stage-1);
 return {kind,enemy:{...e,hp:e.hp+scale*65,maxHp:e.hp+scale*65,atk:e.atk+Math.floor(scale/2)},teamHp:100,turn:0,done:false,enraged:false,enemyIntent:"normal",lastEnemyAction:null,teamEffects:[],enemyEffects:[],skillCooldown:0,guard:0,damageBoost:0,weaken:0,petId:pet?.id??null,rewardClaimed:false};
}
function enemyTurn(s,b,rng=Math.random){
 if(b.enemy.hp<=0){b.done=true;b.lastEnemyAction=null;return 0}
 const freeze=(b.enemyEffects??[]).find(effect=>effect.type==="freeze"&&effect.turns>0);
 if(freeze){
  b.enemyEffects=b.enemyEffects.filter(effect=>effect!==freeze);
  if(b.kind!=="boss"&&b.kind!=="worldBoss"){
   b.guard=0;b.petGuard=0;b.weaken=0;b.petWeaken=.25;
   b.lastEnemyAction={special:false,enraged:false,damage:0,frozen:true};
   b.enemyIntent=(b.turn+1)%3===0?"heavy":"normal";
   return 0;
  }
  freeze.turns=0;b.enemyEffects=b.enemyEffects.filter(effect=>effect.turns>0);
 }
 const petBonus=petBonuses(s),synergy=teamSynergy(s),passive=teamPassives(s);
 if((b.kind==="boss"||b.kind==="worldBoss")&&!b.enraged&&b.enemy.hp<=b.enemy.maxHp*.5)b.enraged=true;
 const special=b.turn>0&&b.turn%3===0;
 const phaseMultiplier=(b.kind==="boss"||b.kind==="worldBoss")&&b.enraged?1.25:1;
 const specialMultiplier=special?1.6:1;
 const attackPower=b.enemy.atk*(b.weaken>0?1-(b.petWeaken??.25):1)*phaseMultiplier*specialMultiplier;
 const cursed=(b.teamEffects??[]).some(effect=>effect.type==="curse"&&effect.turns>0);
 const incoming=Math.max(1,Math.round(attackPower*(cursed?1.15:1)*(.75+rng()*.5)*(1-(petBonus.damageReduction))*(1-synergy.damageReduction)*(1-passive.damageReduction)*(1-(b.guard??0))*(1-(b.petGuard??0))));
 b.guard=0;b.petGuard=0;b.weaken=0;b.petWeaken=.25;b.teamHp=Math.max(0,b.teamHp-incoming);
 let appliedStatus=null;
 if(special&&(b.kind==="boss"||b.kind==="worldBoss")){
  const signatures={"elder-dragon":{type:"burn",label:"Queimadura",damage:4,turns:2,description:"chamas queimam 4% da integridade por turno"},"void-matriarch":{type:"poison",label:"Veneno",damage:3,turns:3,description:"veneno causa 3% de dano por turno"},"orynth":{type:"curse",label:"Maldição",damage:2,turns:2,description:"maldição causa 2% por turno e aumenta dano recebido em 15%"},"rift-colossus":{type:"corruption",label:"Corrupção",damage:2,turns:3,description:"corrupção drena 2% da integridade por turno"}};
  const signature=signatures[b.bossId];
  if(signature){b.teamEffects??=[];const existing=b.teamEffects.find(effect=>effect.type===signature.type);if(existing){existing.turns=Math.max(existing.turns,signature.turns);existing.damage=signature.damage}else b.teamEffects.push({...signature});appliedStatus={...signature};}
 }
 b.lastEnemyAction={special,enraged:(b.kind==="boss"||b.kind==="worldBoss")&&b.enraged,damage:incoming,appliedStatus,controlResisted:!!freeze};
 b.enemyIntent=(b.turn+1)%3===0?"heavy":"normal";
 if(b.teamHp===0)b.done=true;
 return incoming;
}
function tickTeamEffects(b){
 let total=0;const active=[];
 for(const effect of b.teamEffects??[]){
  const damage=Math.min(b.teamHp,Math.max(0,effect.damage??0));
  b.teamHp=Math.max(0,b.teamHp-damage);total+=damage;effect.turns--;
  if(effect.turns>0)active.push(effect);
 }
 b.teamEffects=active;if(total>0&&b.teamHp<=0)b.done=true;
 return total;
}
function tickEnemyEffects(b){
 let total=0;const active=[];
 for(const effect of b.enemyEffects??[]){
  if(effect.type==="bleed"){
   const damage=Math.min(b.enemy.hp,Math.max(0,Math.round((effect.damage??0)*b.enemy.maxHp/100)));
   b.enemy.hp=Math.max(0,b.enemy.hp-damage);total+=damage;
  }
  effect.turns--;
  if(effect.turns>0)active.push(effect);
 }
 b.enemyEffects=active;if(b.enemy.hp<=0&&total>0)b.done=true;
 return total;
}
function applyEnemyEffect(b,effect){
 b.enemyEffects??=[];
 const existing=b.enemyEffects.find(item=>item.type===effect.type);
 if(existing){existing.turns=Math.max(existing.turns,effect.turns);existing.damage=Math.max(existing.damage??0,effect.damage??0)}
 else b.enemyEffects.push({...effect});
 return {...effect};
}
function advanceTurn(b){b.turn++;b.skillCooldown=Math.max(0,(b.skillCooldown??0)-1);b.petSkillCooldown=Math.max(0,(b.petSkillCooldown??0)-1)}
function restorePassive(s,b){const amount=b.teamHp>0?Math.min(teamPassives(s).regeneration,100-b.teamHp):0;b.teamHp+=amount;return amount;}
export const CRITICAL_HIT_CHANCE=.08;
export const CRITICAL_HIT_MULTIPLIER=1.75;
export function battleTurn(s,b,rng=Math.random){
 if(b.done)throw new Error("Batalha encerrada");
 const power=teamPower(s);if(power<=0)throw new Error("Equipe vazia: equipe ao menos um herói");
 const statusDamage=tickTeamEffects(b);if(b.done)return {won:false,damage:0,incoming:0,regenerated:0,critical:false,statusDamage,statusDefeat:true};const enemyStatusDamage=tickEnemyEffects(b);if(b.done)return {won:true,damage:0,incoming:0,regenerated:0,critical:false,statusDamage,enemyStatusDamage,enemyStatusVictory:true};
 const petBonus=petBonuses(s),synergy=teamSynergy(s),passive=teamPassives(s);
 const baseDamage=(power*.18+rng()*power*.07)*(1+petBonus.damageBonus+synergy.damageBonus+passive.damageBonus)*(1+(b.damageBoost??0));
  const critical=rng()>1-CRITICAL_HIT_CHANCE;
  const damage=Math.max(1,Math.round(baseDamage*(critical?CRITICAL_HIT_MULTIPLIER:1)));
 b.damageBoost=0;b.enemy.hp=Math.max(0,b.enemy.hp-damage);advanceTurn(b);
 const incoming=b.enemy.hp>0?enemyTurn(s,b,rng):0;
 const regenerated=restorePassive(s,b);
 if(b.enemy.hp===0)b.done=true;
 return {won:b.enemy.hp===0?true:b.teamHp===0?false:null,damage,incoming,regenerated,critical,specialAttack:!!b.lastEnemyAction?.special,enraged:!!b.lastEnemyAction?.enraged,appliedStatus:b.lastEnemyAction?.appliedStatus??null,statusDamage,enemyStatusDamage,frozen:!!b.lastEnemyAction?.frozen,controlResisted:!!b.lastEnemyAction?.controlResisted};
}
export function claimWorldBossAttempt(s,b){
 if(b?.kind!=="worldBoss")throw new Error("Encontro não é um Chefe Mundial");
 if(b.rewardClaimed)throw new Error("Recompensa desta tentativa já foi resgatada");
 const day=b.worldBossDay??localDayKey();
 const record=s.worldBoss&&s.worldBoss.day===day?s.worldBoss:null;
 if(!record||record.attempts<1)throw new Error("Tentativa do Chefe Mundial não registrada");
 const maxHp=Math.max(1,b.enemy.maxHp),damage=Math.max(0,Math.min(maxHp,maxHp-b.enemy.hp)),ratio=damage/maxHp;
 const gold=Math.round(80+damage*.04),gems=Math.round(5+ratio*30);
 const essence=ratio>=.75?2:ratio>=.4?1:0,petEssence=ratio>=.35?1:0;
 s.gold+=gold;s.gems+=gems;s.essence=(s.essence??0)+essence;s.petEssence=(s.petEssence??0)+petEssence;
 s.xp=(s.xp??0)+Math.round(25+ratio*50);
 s.worldBoss={...record,bestDamage:Math.max(record.bestDamage,damage),totalDamage:record.totalDamage+damage,defeats:record.defeats+(b.enemy.hp<=0?1:0)};
 while(s.xp>=s.level*100){s.xp-=s.level*100;s.level++;s.gems+=75}
 b.rewardClaimed=true;b.done=true;
 return {damage,ratio,gold,gems,essence,petEssence,remaining:Math.max(0,WORLD_BOSS_DAILY_ATTEMPTS-record.attempts),defeated:b.enemy.hp<=0};
}

export function claimVictory(s,b){
 if(!b.done||b.enemy.hp>0)throw new Error("Vitória ainda não confirmada");
 if(b.rewardClaimed)throw new Error("Recompensa desta batalha já foi resgatada");
 b.rewardClaimed=true;
 const bossReward=b.kind==="boss"?BOSSES.find(boss=>boss.id===b.bossId):null;
 const dungeonFloor=b.kind==="dungeon"?DUNGEON_FLOORS[(b.floor??1)-1]:null;
 const progressionBonus=b.kind==="tower"?1+Math.min(5,s.wave*.05):b.kind==="boss"?(bossReward?.goldMultiplier??2):b.kind==="story"?1+Math.max(0,s.stage-1)*.08:b.kind==="dungeon"?1+(b.floor??1)*.12:1;
 const multiplier=progressionBonus*(1+teamPassives(s).rewardBonus);
 s.gold+=Math.round((dungeonFloor?.gold??(100+Math.round(teamPower(s)*.1)))*multiplier);
 s.gems+=b.kind==="boss"?(bossReward?.gems??75):b.kind==="dungeon"?(dungeonFloor?.gems??15):30;s.xp+=b.kind==="boss"?100:b.kind==="dungeon"?35+(b.floor??1)*10:50;if(b.kind==="dungeon")s.petEssence=(s.petEssence??0)+1+(b.floor??1);s.clears++;
 if(b.kind==="story")s.stage=Math.min(ENEMIES.length+1,s.stage+1);
 if(b.kind==="tower")s.wave++;
 if(b.kind==="dungeon")s.dungeon.floor=Math.min(DUNGEON_FLOORS.length+1,(s.dungeon.floor??1)+1);
 if(b.kind==="boss"){s.bossWins++;if(b.bossId&&!s.bossClears.includes(b.bossId))s.bossClears.push(b.bossId);s.essence=(s.essence??0)+(bossReward?.essence??5);}
 while(s.xp>=s.level*100){s.xp-=s.level*100;s.level++;s.gems+=75}
}

export function petGrowthMultiplier(s,id=s.activePet){const p=s.petProgress?.[id]??{level:1,stars:0};return 1+Math.max(0,p.level-1)*.025+p.stars*.1}
export function petBonuses(s){const pet=PETS.find(p=>p.id===s.activePet);if(!pet||!s.pets.includes(pet.id))return {damageBonus:0,damageReduction:0};const scale=petGrowthMultiplier(s,pet.id);return {damageBonus:(pet.damageBonus??0)*scale,damageReduction:(pet.damageReduction??0)*scale}}
export function petLevelCost(s,id=s.activePet){const p=s.petProgress?.[id];if(!p||!s.pets.includes(id))throw new Error("Mascote não desbloqueado");if(p.level>=20)throw new Error("Mascote já está no nível máximo");return 100*p.level}
export function upgradePet(s,id=s.activePet){const p=s.petProgress?.[id];const cost=petLevelCost(s,id);if(s.gold<cost)throw new Error("Ouro insuficiente: necessário "+cost);s.gold-=cost;p.level++;return {level:p.level,cost}}
export function petEvolutionCost(s,id=s.activePet){const p=s.petProgress?.[id];if(!p||!s.pets.includes(id))throw new Error("Mascote não desbloqueado");if(p.level<20)throw new Error("O mascote precisa estar no nível 20 para evoluir");if(p.stars>=5)throw new Error("Mascote já está na evolução máxima");return {gold:500*(p.stars+1),essence:5*(p.stars+1)}}
export function evolvePet(s,id=s.activePet){const p=s.petProgress?.[id],cost=petEvolutionCost(s,id);if(s.gold<cost.gold)throw new Error("Ouro insuficiente: necessário "+cost.gold);if((s.petEssence??0)<cost.essence)throw new Error("Essência de mascote insuficiente: necessário "+cost.essence);s.gold-=cost.gold;s.petEssence-=cost.essence;p.stars++;return {stars:p.stars,...cost}}
export function unlockPet(s,id){const pet=PETS.find(p=>p.id===id);if(!pet)throw new Error("Mascote não encontrado");if(s.pets.includes(id))throw new Error("Você já possui este mascote");const cost=pet.rarity==="Comum"?150:pet.rarity==="Incomum"?300:pet.rarity==="Raro"?600:pet.rarity==="Épico"?1200:pet.rarity==="Lendário"?2500:pet.rarity==="Mítico"?5000:10000;if(s.gold<cost)throw new Error("Ouro insuficiente");s.gold-=cost;s.pets.push(id);s.petProgress??={};s.petProgress[id]={level:1,stars:0};return cost}
export function equipPet(s,id){if(!s.pets.includes(id)||!PETS.some(p=>p.id===id))throw new Error("Mascote não desbloqueado");s.activePet=id;return id}
export function useHeroSkill(s,b,rng=Math.random){
 if(b.done)throw new Error("Batalha encerrada");
 if(!b.enemy||!Number.isFinite(b.enemy.hp)||!Number.isFinite(b.teamHp))throw new Error("Estado de batalha inválido");
 if((b.skillCooldown??0)>0)throw new Error("Habilidade em recarga: "+b.skillCooldown+" turno(s)");
 const id=s.team.find(Boolean),owned=s.owned.find(h=>h.id===id),hero=HEROES.find(h=>h.id===id);
 if(!owned||!hero)throw new Error("Equipe um herói para usar habilidade");
 const statusDamage=tickTeamEffects(b);if(b.done)return {hero:null,effect:"efeitos de status derrotaram a equipe",damage:0,incoming:0,regenerated:0,won:false,lost:true,statusDamage,statusDefeat:true};const enemyStatusDamage=tickEnemyEffects(b);if(b.done)return {hero:null,effect:"sangramento derrotou o inimigo",damage:0,incoming:0,regenerated:0,won:true,lost:false,statusDamage,enemyStatusDamage,enemyStatusVictory:true};
 const kind=hero.skillType??"strike",power=hero.skillPower??.7;
 let effect,damage=0;
 if(kind==="heal"){
  const before=b.teamHp,amount=Math.round(16+power*18);
  b.teamHp=Math.min(100,b.teamHp+Math.round(amount*(1+teamSynergy(s).healingBonus)));
  effect="cura de "+(b.teamHp-before)+"%";
 }else if(kind==="guard"){
  const reduction=Math.min(.72,.35+power*.3);b.guard=reduction;
  effect="barreira reduz o próximo golpe em "+Math.round(reduction*100)+"%";
 }else if(kind==="weaken"){
  const reduction=Math.min(.6,.2+power*.3);b.weaken=1;b.petWeaken=reduction;
  effect="enfraquece o próximo ataque inimigo em "+Math.round(reduction*100)+"%";
 }else if(kind==="drain"){
  damage=Math.max(1,Math.round((hero.atk+heroPower(owned,s)*.25)*(.35+power*.25)));
  b.enemy.hp=Math.max(0,b.enemy.hp-damage);
  const healed=Math.min(22,Math.ceil(damage*.08));b.teamHp=Math.min(100,b.teamHp+healed);
  effect=damage+" de dano e "+healed+"% de cura";
 }else if(kind==="focus"){
  b.damageBoost=Math.min(.85,.25+power*.5);effect="próximo ataque recebe +"+Math.round(b.damageBoost*100)+"% de dano";
 }else if(kind==="execute"){
  const base=.5+power*.4,multiplier=base*(b.enemy.hp<=b.enemy.maxHp*.3?1.5:1);
  damage=Math.max(1,Math.round((hero.atk+heroPower(owned,s)*.25)*multiplier));
  b.enemy.hp=Math.max(0,b.enemy.hp-damage);effect=damage+" de dano"+(multiplier>base?" · execução fortalecida":"");
 }else if(kind==="freeze"||kind==="bleed"){
  damage=Math.max(1,Math.round((hero.atk+heroPower(owned,s)*.25)*(.45+power*.35)));
  b.enemy.hp=Math.max(0,b.enemy.hp-damage);
  if(kind==="freeze"){
   const applied=applyEnemyEffect(b,{type:"freeze",label:"Congelamento",turns:1,description:"impede a próxima ação de inimigos comuns"});
   effect=damage+" de dano · "+applied.label+" por 1 ação"+(b.kind==="boss"?" (chefes resistem ao controle)":"");
  }else{
   const turns=b.kind==="boss"?2:3,bleedDamage=b.kind==="boss"?2:4;
   const applied=applyEnemyEffect(b,{type:"bleed",label:"Sangramento",damage:bleedDamage,turns,description:"causa "+bleedDamage+"% da vida máxima por turno"});
   effect=damage+" de dano · "+applied.label+" ("+bleedDamage+"% PV/turno por "+turns+" turnos)";
  }
 }else{
  damage=Math.max(1,Math.round((hero.atk+heroPower(owned,s)*.25)*(.45+power*.35)));
  b.enemy.hp=Math.max(0,b.enemy.hp-damage);effect=damage+" de dano";
 }
 advanceTurn(b);b.skillCooldown=3;
 const incoming=b.enemy.hp>0?enemyTurn(s,b,rng):0;
 const regenerated=restorePassive(s,b);
 if(b.enemy.hp===0)b.done=true;
 return {hero,effect,damage,incoming,regenerated,won:b.enemy.hp===0,lost:b.teamHp===0,specialAttack:!!b.lastEnemyAction?.special,enraged:!!b.lastEnemyAction?.enraged,appliedStatus:b.lastEnemyAction?.appliedStatus??null,statusDamage,enemyStatusDamage,frozen:!!b.lastEnemyAction?.frozen,controlResisted:!!b.lastEnemyAction?.controlResisted};
}

export function teamPassives(s){
 const totals={damageBonus:0,damageReduction:0,regeneration:0,rewardBonus:0,active:[]};
 for(const id of s.team){
  const hero=HEROES.find(item=>item.id===id);if(!hero?.passiveType)continue;
  const power=Number(hero.passivePower)||0;totals.active.push({hero:hero.name,name:hero.passiveName,description:hero.passiveDescription});
  if(hero.passiveType==="vanguard")totals.damageBonus+=power;
  else if(hero.passiveType==="bulwark")totals.damageReduction+=power;
  else if(hero.passiveType==="renewal")totals.regeneration+=Math.max(1,Math.round(power*40))/100;
  else if(hero.passiveType==="fortune")totals.rewardBonus+=power;
 }
 totals.damageBonus=Math.min(.24,totals.damageBonus);
 totals.damageReduction=Math.min(.18,totals.damageReduction);
 totals.regeneration=Math.min(6,totals.regeneration);
 totals.rewardBonus=Math.min(.4,totals.rewardBonus);
 return totals;
}
export function teamSynergy(s){
 const roles={Ataque:0,Defesa:0,Suporte:0};
 for(const id of s.team){const hero=HEROES.find(h=>h.id===id);if(hero&&roles[hero.role]!==undefined)roles[hero.role]++}
 return {roles,damageBonus:roles.Ataque>=2?.08:0,damageReduction:roles.Defesa>=2?.08:0,healingBonus:roles.Suporte>=2?.15:0,
 label:[roles.Ataque>=2?"Vanguarda (+8% dano)":null,roles.Defesa>=2?"Fortaleza (-8% dano recebido)":null,roles.Suporte>=2?"Conclave (+15% cura)":null].filter(Boolean)};
}
export function forgeEquipment(s,itemId){
 const def=EQUIPMENT.find(item=>item.id===itemId);if(!def)throw new Error("Equipamento não encontrado");
 if(s.equipment.some(item=>item.itemId===itemId))throw new Error("Você já possui este equipamento");
 if(s.gold<def.cost)throw new Error("Ouro insuficiente");
 s.gold-=def.cost;const uid=itemId+"-"+Date.now().toString(36)+"-"+Math.random().toString(36).slice(2,7);
 s.equipment.push({uid,itemId,level:1});return uid;
}
export function equipmentUpgradeCost(s,uid){
 const item=s.equipment.find(gear=>gear.uid===uid);if(!item)throw new Error("Equipamento não está no inventário");
 const def=EQUIPMENT.find(gear=>gear.id===item.itemId);if(!def)throw new Error("Equipamento inválido");
 if(item.level>=20)throw new Error("Equipamento já está no nível máximo");
 return Math.max(1,Math.round(def.cost*(.65+(item.level-1)*.35)));
}
export function upgradeEquipment(s,uid){
 const item=s.equipment.find(gear=>gear.uid===uid);if(!item)throw new Error("Equipamento não está no inventário");
 const cost=equipmentUpgradeCost(s,uid);
 if(s.gold<cost)throw new Error("Ouro insuficiente: necessário "+cost);
 s.gold-=cost;item.level++;return {level:item.level,cost,item};
}
export function equipEquipment(s,heroId,uid){
 if(!s.owned.some(hero=>hero.id===heroId))throw new Error("Herói não desbloqueado");
 const item=s.equipment.find(gear=>gear.uid===uid);if(!item)throw new Error("Equipamento não está no inventário");
 const def=EQUIPMENT.find(gear=>gear.id===item.itemId);if(!def)throw new Error("Equipamento inválido");
 if(!s.equipped[heroId])s.equipped[heroId]={};
 for(const slots of Object.values(s.equipped)){if(slots[def.slot]===uid)delete slots[def.slot]}
 s.equipped[heroId][def.slot]=uid;return def;
}
export function unequipEquipment(s,heroId,slot){
 if(!["weapon","armor","relic"].includes(slot))throw new Error("Espaço inválido");
 if(!s.equipped[heroId]?.[slot])throw new Error("Nenhum item equipado nesse espaço");
 const uid=s.equipped[heroId][slot];delete s.equipped[heroId][slot];return uid;
}

export function ascendHero(s,id){
 const hero=s.owned.find(item=>item.id===id);if(!hero)throw new Error("Herói não encontrado");
 const level=hero.ascension??0;if(hero.stars<5)throw new Error("O herói precisa alcançar cinco estrelas");
 if(level>=3)throw new Error("Ascensão máxima alcançada");
 const essenceCost=[5,10,20][level],goldCost=[1000,2500,5000][level];
 if((s.essence??0)<essenceCost)throw new Error("Essência insuficiente: necessário "+essenceCost);
 if(s.gold<goldCost)throw new Error("Ouro insuficiente: necessário "+goldCost);
 s.essence-=essenceCost;s.gold-=goldCost;hero.ascension=level+1;return {level:hero.ascension,essenceCost,goldCost};
}

export function usePetSkill(s,b,rng=Math.random){
 if(b.done)throw new Error("Batalha encerrada");
 if(!b.enemy||!Number.isFinite(b.enemy.hp)||!Number.isFinite(b.teamHp))throw new Error("Estado de batalha inválido");
 if((b.petSkillCooldown??0)>0)throw new Error("Habilidade do mascote em recarga: "+b.petSkillCooldown+" turno(s)");
 const pet=PETS.find(item=>item.id===s.activePet);
 if(!pet||!s.pets.includes(pet.id))throw new Error("Equipe um mascote desbloqueado");
 const growth=petGrowthMultiplier(s,pet.id),skillPower=pet.skillPower*growth,power=teamPower(s);if(power<=0)throw new Error("Equipe vazia: equipe ao menos um herói");
 const statusDamage=tickTeamEffects(b);if(b.done)return {pet:null,effect:"efeitos de status derrotaram a equipe",damage:0,incoming:0,regenerated:0,won:false,lost:true,statusDamage,statusDefeat:true};const enemyStatusDamage=tickEnemyEffects(b);if(b.done)return {pet:null,effect:"sangramento derrotou o inimigo",damage:0,incoming:0,regenerated:0,won:true,lost:false,statusDamage,enemyStatusDamage,enemyStatusVictory:true};
 let damage=0,effect="";
 if(pet.skillType==="blast"||pet.skillType==="void"){
  damage=Math.max(1,Math.round(power*skillPower));
  b.enemy.hp=Math.max(0,b.enemy.hp-damage);
  effect=damage+" de dano";
  if(pet.skillType==="void"){b.weaken=1;effect+=" e próximo ataque inimigo enfraquecido em 25%"}
 }else if(pet.skillType==="siphon"){
  damage=Math.max(1,Math.round(power*skillPower));
  b.enemy.hp=Math.max(0,b.enemy.hp-damage);
  const before=b.teamHp,healing=Math.min(35,18*growth);
  b.teamHp=Math.min(100,b.teamHp+healing);
  effect=damage+" de dano e recuperou "+(b.teamHp-before)+"% de integridade";
 }else if(pet.skillType==="guard"){
  const reduction=Math.min(.85,skillPower);b.petGuard=reduction;effect="próximo ataque reduzido em "+Math.round(reduction*100)+"%";
 }else if(pet.skillType==="focus"){
  const boost=Math.min(.85,skillPower);b.damageBoost=boost;effect="próximo ataque fortalecido em "+Math.round(boost*100)+"%";
 }else if(pet.skillType==="weaken"){
  const reduction=Math.min(.65,skillPower);b.weaken=1;b.petWeaken=reduction;effect="próximo ataque inimigo enfraquecido em "+Math.round(reduction*100)+"%";
 }else if(pet.skillType==="heal"){
  const before=b.teamHp,healing=Math.min(80,skillPower);b.teamHp=Math.min(100,b.teamHp+healing);effect="recuperou "+(b.teamHp-before)+"% de integridade";
 }else throw new Error("Habilidade do mascote inválida");
 advanceTurn(b);b.petSkillCooldown=4;
 const incoming=b.enemy.hp>0?enemyTurn(s,b,rng):0;
 const regenerated=restorePassive(s,b);
 if(b.enemy.hp===0)b.done=true;
 return {pet,effect,damage,incoming,regenerated,won:b.enemy.hp===0,lost:b.teamHp===0,specialAttack:!!b.lastEnemyAction?.special,enraged:!!b.lastEnemyAction?.enraged,appliedStatus:b.lastEnemyAction?.appliedStatus??null,statusDamage,enemyStatusDamage,frozen:!!b.lastEnemyAction?.frozen,controlResisted:!!b.lastEnemyAction?.controlResisted};
}
