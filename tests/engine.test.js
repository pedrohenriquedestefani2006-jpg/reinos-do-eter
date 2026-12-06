import test from "node:test";
import assert from "node:assert/strict";
import {freshState,heroPower,teamPower,normalizeState} from "../src/state.js";
import * as E from "../src/engine.js";
import {HEROES,ENEMIES,EQUIPMENT,CHAPTERS,BOSSES} from "../src/data.js";
import {weightedRarity,summon,summonOne,summonWithTickets,upgradeHero,equipHero,equipBest,startEncounter,battleTurn,claimVictory,upgradePet,petLevelCost,evolvePet,petEvolutionCost,petGrowthMultiplier,petBonuses} from "../src/engine.js";
test("catalog contains one hundred unique heroes across seven rarities",()=>{assert.equal(HEROES.length,100);assert.equal(new Set(HEROES.map(h=>h.id)).size,100);assert.deepEqual(new Set(HEROES.map(h=>h.rarity)),new Set(["Comum","Incomum","Raro","Épico","Lendário","Mítico","Secreto"]))});
test("fresh state starts with valid resources and team",()=>{const s=freshState();assert.equal(s.gems,500);assert.equal(s.team.length,4);assert.ok(teamPower(s)>0)});
test("rarity weights cover all outcomes including boundaries",()=>{assert.equal(weightedRarity(()=>0),"Comum");assert.equal(weightedRarity(()=>.99999),"Secreto")});
test("summon rejects invalid count and insufficient currency",()=>{const s=freshState();assert.throws(()=>summon(s,5),/Quantidade/);s.gems=0;assert.throws(()=>summon(s,1),/Cristais/);assert.equal(s.gems,0)});
test("summon deducts gems and duplicate increases stars",()=>{const s=freshState();const out=summon(s,1,()=>.99999);assert.equal(out.length,1);assert.equal(s.gems,400);const id=out[0].hero.id;const before=s.owned.find(h=>h.id===id)?.stars??0;summonOne(s,()=>.99999);assert.ok((s.owned.find(h=>h.id===id)?.stars??0)>=before)});
test("pity guarantees mythic or secret on summon 50 and resets",()=>{const s=freshState();s.pity=49;const result=summonOne(s,()=>0);assert.ok(["Mítico","Secreto"].includes(result.hero.rarity));assert.equal(s.pity,0)});
test("tickets pay for ticket summons and reject insufficient balance",()=>{const s=freshState();s.tickets=1;assert.equal(summonWithTickets(s,1,()=>0).length,1);assert.equal(s.tickets,0);assert.throws(()=>summonWithTickets(s,1),/Tickets insuficientes/)});
test("upgrade checks funds and increases level",()=>{const s=freshState();assert.throws(()=>{s.gold=0;upgradeHero(s,"golem")},/Ouro/);s.gold=100;upgradeHero(s,"golem");assert.equal(s.owned[0].level,2)});
test("team slots enforce ownership and four-hero capacity",()=>{const s=freshState();assert.throws(()=>equipHero(s,"phoenix"),/não desbloqueado/);s.owned.push({id:"aqua",level:1,stars:0},{id:"lion",level:1,stars:0});s.team=["golem","crimson","jade",null];assert.equal(equipHero(s,"aqua"),true);assert.throws(()=>equipHero(s,"lion"),/Equipe cheia/);assert.equal(equipHero(s,"aqua"),false)});
test("best team selects strongest owned heroes",()=>{const s=freshState();equipBest(s);assert.equal(s.team.length,4);assert.equal(s.team.filter(Boolean).length,3);assert.ok(heroPower(s.owned.find(h=>h.id===s.team[0]))>=heroPower(s.owned.find(h=>h.id===s.team[1])))});
test("battle victory grants rewards and advances story",()=>{const s=freshState();const b=startEncounter(s,"story");b.enemy.hp=1;const result=battleTurn(s,b,()=>0);assert.equal(result.won,true);const gold=s.gold;claimVictory(s,b);assert.ok(s.gold>gold);assert.equal(s.stage,2)});
test("critical hits apply an 8% chance and a 1.75x multiplier",()=>{const s=freshState(),b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;const values=[0,.99,0];let i=0;const result=battleTurn(s,b,()=>values[i++]??0);assert.equal(result.critical,true);assert.equal(result.damage,Math.round(teamPower(s)*.18*(1+petBonuses(s).damageBonus+teamSynergy(s).damageBonus+teamPassives(s).damageBonus)*1.75));const b2=startEncounter(s);b2.enemy.hp=b2.enemy.maxHp=100000;const safe=[0,.5,0];i=0;const normal=battleTurn(s,b2,()=>safe[i++]??0);assert.equal(normal.critical,false);assert.equal(normal.damage,Math.round(teamPower(s)*.18*(1+petBonuses(s).damageBonus+teamSynergy(s).damageBonus+teamPassives(s).damageBonus)));});
test("battle prevents attacks after end and empty teams",()=>{const s=freshState();const b=startEncounter(s);s.team=[null,null,null,null];assert.throws(()=>battleTurn(s,b),/Equipe vazia/)});

import {PETS} from "../src/data.js";
import {equipPet,unlockPet,useHeroSkill,usePetSkill,forgeEquipment,equipEquipment,unequipEquipment,teamSynergy,teamPassives,ascendHero,upgradeEquipment,equipmentUpgradeCost} from "../src/engine.js";
test("pet catalog and unlock/equip economy are valid",()=>{const s=freshState();assert.ok(PETS.length>=7);assert.equal(s.activePet,"wisp");assert.throws(()=>unlockPet(s,"drake"),/Ouro insuficiente/);s.gold=700;unlockPet(s,"fox");equipPet(s,"fox");assert.equal(s.activePet,"fox")});
test("hero active skill applies role effect and cooldown",()=>{const s=freshState();const b=startEncounter(s);const r=useHeroSkill(s,b);assert.ok(r.effect.length>0);assert.equal(b.skillCooldown,3);assert.throws(()=>useHeroSkill(s,b),/recarga/)});
test("pet passives apply the exact advertised damage and defense modifiers",()=>{const s=freshState();s.pets.push("drake");s.activePet="drake";const b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=10000;b.enemy.atk=1000;const result=battleTurn(s,b,()=>0);assert.equal(result.damage,Math.round(teamPower(s)*.18*1.14));s.pets.push("moss");s.activePet="moss";const b2=startEncounter(s);b2.enemy.hp=b2.enemy.maxHp=10000;b2.enemy.atk=1000;const result2=battleTurn(s,b2,()=>0);assert.ok(result2.incoming<result.incoming)});
test("oracle owl has both advertised combat bonuses",()=>{const owl=PETS.find(p=>p.id==="owl");assert.equal(owl.damageBonus,.03);assert.equal(owl.damageReduction,.03)});
test("battle initializes skill cooldown and guard state",()=>{const b=startEncounter(freshState());assert.equal(b.skillCooldown,0);assert.equal(b.guard,0)});

test("hero skill consumes a turn and the enemy retaliates",()=>{const s=freshState();const b=startEncounter(s);const before=b.teamHp;const r=useHeroSkill(s,b,()=>0);assert.equal(b.turn,1);assert.ok(r.incoming>0);assert.equal(b.teamHp,before-r.incoming+r.regenerated);assert.equal(b.skillCooldown,3)});
test("guard skill reduces the same-turn retaliation",()=>{const s=freshState();s.owned.push({id:"eter-013",level:1,stars:0});s.team=["eter-013",null,null,null];const b=startEncounter(s);const r=useHeroSkill(s,b,()=>0);const hero=HEROES.find(h=>h.id==="eter-013");assert.equal(r.hero.id,"eter-013");assert.equal(r.incoming,Math.round(b.enemy.atk*.75*(1-(.35+hero.skillPower*.3))*(1-teamPassives(s).damageReduction)));assert.equal(b.guard,0)});
test("victory rewards can only be claimed once",()=>{const s=freshState();const b=startEncounter(s);b.enemy.hp=1;assert.equal(battleTurn(s,b,()=>0).won,true);claimVictory(s,b);const gold=s.gold;assert.throws(()=>claimVictory(s,b),/já foi resgatada/);assert.equal(s.gold,gold)});
test("tower scales from the wave and advances exactly once on victory",()=>{const s=freshState();s.wave=5;const b=startEncounter(s,"tower");assert.ok(b.enemy.hp>ENEMIES[0].hp);b.enemy.hp=0;b.done=true;claimVictory(s,b);assert.equal(s.wave,6);assert.throws(()=>claimVictory(s,b),/já foi resgatada/)});
test("weaken effect reduces the next enemy strike and is consumed",()=>{const s=freshState();s.owned.push({id:"lion",level:1,stars:0});s.team=["lion",null,null,null];const b=startEncounter(s);b.enemy.hp=100000;const r=useHeroSkill(s,b,()=>0);assert.ok(r.incoming>0);assert.equal(b.weaken,0)});

test("save normalization clamps invalid values and removes unknown or duplicate heroes",()=>{const s=normalizeState({gems:-4,gold:"broken",level:0,pity:500,owned:[{id:"golem",level:-8,stars:99},{id:"golem",level:3,stars:1},{id:"not-a-hero",level:1,stars:0}],team:["golem","golem","not-a-hero"],pets:["fox","bad-pet","fox"],activePet:"bad-pet"});assert.equal(s.gems,0);assert.equal(s.gold,500);assert.equal(s.level,1);assert.equal(s.pity,49);assert.equal(s.owned.length,1);assert.equal(s.owned[0].level,1);assert.equal(s.owned[0].stars,5);assert.deepEqual(s.team,["golem",null,null,null]);assert.deepEqual(s.pets,["fox"]);assert.equal(s.activePet,"fox")});
test("save normalization preserves legacy saves and supplies new defaults",()=>{const s=normalizeState({gems:250,owned:[{id:"jade",level:2,stars:1}],team:["jade"]});assert.equal(s.gems,250);assert.equal(s.schemaVersion,9);assert.deepEqual(s.pets,["wisp"]);assert.equal(s.activePet,"wisp");assert.deepEqual(s.team,["jade",null,null,null])});
test("save normalization safely handles non-object payloads",()=>{assert.equal(normalizeState(null).gems,500);assert.equal(normalizeState([]).team.length,4);assert.equal(normalizeState("invalid").owned.length,3)});

test("equipment forging charges gold and blocks duplicate crafting",()=>{const s=freshState();const uid=forgeEquipment(s,"iron-sword");assert.equal(s.gold,320);assert.equal(s.equipment.length,1);assert.throws(()=>forgeEquipment(s,"iron-sword"),/já possui/);assert.ok(uid)});
test("equipment must be owned and is assigned to its correct slot",()=>{const s=freshState();assert.throws(()=>equipEquipment(s,"golem","missing"),/inventário/);const uid=forgeEquipment(s,"iron-sword");const def=equipEquipment(s,"golem",uid);assert.equal(def.slot,"weapon");assert.equal(s.equipped.golem.weapon,uid)});
test("one equipment instance cannot be assigned to two heroes",()=>{const s=freshState();const uid=forgeEquipment(s,"iron-sword");equipEquipment(s,"golem",uid);equipEquipment(s,"crimson",uid);assert.equal(s.equipped.golem.weapon,undefined);assert.equal(s.equipped.crimson.weapon,uid)});
test("equipment increases hero and team power and can be unequipped",()=>{const s=freshState();s.gold=2000;const before=teamPower(s),owned=s.owned[0];const uid=forgeEquipment(s,"astral-edge");equipEquipment(s,"golem",uid);assert.ok(teamPower(s)>before);assert.ok(heroPower(owned,s)>heroPower(owned));unequipEquipment(s,"golem","weapon");assert.equal(teamPower(s),before)});
test("role synergies activate at two matching heroes and affect battle",()=>{const s=freshState();let syn=teamSynergy(s);assert.equal(syn.damageReduction,.08);assert.equal(syn.damageBonus,0);s.owned.push({id:"lion",level:1,stars:0});s.team=["crimson","lion","golem","jade"];syn=teamSynergy(s);assert.equal(syn.damageBonus,.08);const b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;const result=battleTurn(s,b,()=>0);assert.equal(result.damage,Math.round(teamPower(s)*.18*(1+.04+syn.damageBonus)))});
test("save normalization validates equipment ownership and slot compatibility",()=>{const s=freshState();s.equipment=[{uid:"sword-1",itemId:"iron-sword",level:1},{uid:"bad",itemId:"fake",level:1}];s.equipped={golem:{weapon:"sword-1",armor:"sword-1",relic:"bad"},phoenix:{weapon:"sword-1"}};const n=normalizeState(s);assert.equal(n.equipment.length,1);assert.deepEqual(n.equipped,{golem:{weapon:"sword-1"}})});

test("hero ascension requires five stars and spends essence and gold",()=>{const s=freshState();s.owned[0].stars=4;s.gold=10000;s.essence=50;assert.throws(()=>ascendHero(s,"golem"),/cinco estrelas/);s.owned[0].stars=5;const before=heroPower(s.owned[0],s);const result=ascendHero(s,"golem");assert.equal(result.level,1);assert.equal(s.essence,45);assert.equal(s.gold,9000);assert.ok(heroPower(s.owned[0],s)>before)});
test("ascension enforces progressive costs and maximum level",()=>{const s=freshState();const h=s.owned[0];h.stars=5;s.gold=20000;s.essence=100;assert.equal(ascendHero(s,h.id).level,1);assert.equal(ascendHero(s,h.id).level,2);assert.equal(ascendHero(s,h.id).level,3);assert.throws(()=>ascendHero(s,h.id),/máxima/)});
test("ascension rejects insufficient essence and gold without spending either",()=>{const s=freshState();s.owned[0].stars=5;s.essence=4;s.gold=2000;assert.throws(()=>ascendHero(s,"golem"),/Essência insuficiente/);assert.equal(s.gold,2000);assert.equal(s.essence,4);s.essence=10;s.gold=0;assert.throws(()=>ascendHero(s,"golem"),/Ouro insuficiente/);assert.equal(s.essence,10)});
test("boss victories award ascension essence once",()=>{const s=freshState();const b=startEncounter(s,"boss");b.enemy.hp=0;b.done=true;claimVictory(s,b);assert.equal(s.essence,5);assert.throws(()=>claimVictory(s,b),/já foi resgatada/);assert.equal(s.essence,5)});
test("save normalization clamps ascension and essence",()=>{const s=normalizeState({essence:-5,owned:[{id:"golem",level:1,stars:5,ascension:99}],team:["golem"]});assert.equal(s.essence,0);assert.equal(s.owned[0].ascension,3)});

test("each of the seven pets has a distinct configured active skill",()=>{
 assert.equal(PETS.length,7);
 assert.equal(new Set(PETS.map(p=>p.skillType)).size,7);
 for(const pet of PETS){assert.ok(pet.skillName);assert.ok(pet.skillDescription);assert.ok(pet.skillType)}
});
test("pet blast skills deal their configured power-scaled damage and consume a turn",()=>{
 for(const id of ["wisp","drake"]){const s=freshState();s.pets.push(id);s.activePet=id;const b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;const result=usePetSkill(s,b,()=>0);const pet=PETS.find(p=>p.id===id);assert.equal(result.damage,Math.round(teamPower(s)*pet.skillPower));assert.equal(b.turn,1);assert.equal(b.petSkillCooldown,4);assert.ok(result.incoming>0)}
});
test("pet skill cooldown decreases on subsequent turns and blocks reuse",()=>{
 const s=freshState(),b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;usePetSkill(s,b,()=>0);assert.throws(()=>usePetSkill(s,b,()=>0),/recarga/);battleTurn(s,b,()=>0);assert.equal(b.petSkillCooldown,3)
});
test("moss guard and fox focus apply their active combat effects",()=>{
 const s=freshState();s.pets.push("moss");s.activePet="moss";let b=startEncounter(s);b.enemy.hp=100000;const guard=usePetSkill(s,b,()=>0);assert.match(guard.effect,/65%/);assert.equal(b.petGuard,0);
 s.pets.push("fox");s.activePet="fox";b=startEncounter(s);b.enemy.hp=100000;const focus=usePetSkill(s,b,()=>0);assert.match(focus.effect,/60%/);assert.equal(b.damageBoost,.6)
});
test("owl and voidling weaken enemy retaliation using their configured strength",()=>{
 const s=freshState();s.pets.push("owl");s.activePet="owl";let b=startEncounter(s);b.enemy.hp=100000;const owl=usePetSkill(s,b,()=>0);assert.match(owl.effect,/40%/);assert.equal(owl.incoming,Math.round(b.enemy.atk*.75*.6*(1-.05)));
 s.pets.push("voidling");s.activePet="voidling";b=startEncounter(s);b.enemy.hp=100000;const v=usePetSkill(s,b,()=>0);assert.match(v.effect,/25%/);assert.ok(v.damage>0)
});
test("celestial pet heals the team and all pet skills reject invalid ownership or battle states",()=>{
 const s=freshState();s.pets.push("celestial");s.activePet="celestial";const b=startEncounter(s);b.teamHp=50;b.enemy.atk=1;const result=usePetSkill(s,b,()=>0);assert.equal(b.teamHp,94+result.regenerated);assert.match(result.effect,/45%/);
 s.activePet="drake";b.petSkillCooldown=0;assert.throws(()=>usePetSkill(s,b),/desbloqueado/);b.done=true;assert.throws(()=>usePetSkill(s,b),/encerrada/)
});

test("equipment enhancement increases stats progressively without destroying the item",()=>{
 const s=freshState();s.gold=10000;const uid=forgeEquipment(s,"iron-sword");equipEquipment(s,"golem",uid);
 const before=heroPower(s.owned[0],s),gold=s.gold;const cost=equipmentUpgradeCost(s,uid);
 const result=upgradeEquipment(s,uid);assert.equal(result.level,2);assert.equal(s.equipment[0].uid,uid);assert.equal(s.equipment[0].itemId,"iron-sword");assert.equal(s.gold,gold-cost);assert.ok(heroPower(s.owned[0],s)>before)
});
test("equipment upgrade validates ownership, funds and max level without partial spending",()=>{
 const s=freshState();assert.throws(()=>equipmentUpgradeCost(s,"missing"),/inventário/);assert.throws(()=>upgradeEquipment(s,"missing"),/inventário/);
 const uid=forgeEquipment(s,"iron-sword");s.gold=0;const gold=s.gold;assert.throws(()=>upgradeEquipment(s,uid),/Ouro insuficiente/);assert.equal(s.gold,gold);assert.equal(s.equipment[0].level,1);
 s.gold=100000;for(let i=0;i<19;i++)upgradeEquipment(s,uid);assert.equal(s.equipment[0].level,20);assert.throws(()=>upgradeEquipment(s,uid),/máximo/);assert.equal(s.equipment[0].level,20)
});
test("equipment save migration clamps enhancement levels and keeps equipped references valid",()=>{
 const s=normalizeState({gold:1000,equipment:[{uid:"gear",itemId:"iron-sword",level:99},{uid:"bad",itemId:"unknown",level:7}],equipped:{golem:{weapon:"gear"}}});
 assert.equal(s.schemaVersion,9);assert.equal(s.equipment.length,1);assert.equal(s.equipment[0].level,20);assert.equal(s.equipped.golem.weapon,"gear")
});

test("all heroes receive a rarity-scaled passive with valid description",()=>{
 assert.equal(HEROES.length,100);for(const hero of HEROES){assert.ok(hero.passiveName);assert.ok(hero.passiveDescription);assert.ok(hero.passivePower>0);assert.ok(["vanguard","bulwark","renewal","fortune"].includes(hero.passiveType))}
});
test("team passives aggregate and cap damage, defense, regeneration and gold bonuses",()=>{
 const s=freshState();s.owned=[{id:"aqua",level:1},{id:"lion",level:1},{id:"eclipse",level:1},{id:"seraph",level:1}];s.team=["aqua","lion","eclipse","seraph"];
 const p=teamPassives(s);assert.ok(p.damageBonus>0);assert.ok(p.damageReduction>0);assert.ok(p.regeneration>0);assert.ok(p.rewardBonus>=0);assert.ok(p.active.length===4)
});
test("vanguard passive increases team damage and bulwark passive reduces retaliation",()=>{
 const s=freshState();s.owned=[{id:"aqua",level:1},{id:"lion",level:1}];s.team=["aqua","lion",null,null];
 const passive=teamPassives(s),b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=10;
 const result=battleTurn(s,b,()=>0);assert.equal(result.damage,Math.round(teamPower(s)*.18*(1+.04+teamSynergy(s).damageBonus+passive.damageBonus)));
 assert.ok(result.incoming<Math.round(b.enemy.atk*.75*(1-teamSynergy(s).damageReduction)))
});
test("renewal passive restores integrity after retaliation and fortune increases gold rewards",()=>{
 const s=freshState();s.owned=[{id:"golem",level:1},{id:"crimson",level:1},{id:"jade",level:1},{id:"aqua",level:1}];s.team=["golem","crimson","jade","aqua"];
 const p=teamPassives(s),b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=1;b.teamHp=50;
 const r=battleTurn(s,b,()=>0);assert.equal(r.regenerated,p.regeneration);assert.equal(b.teamHp,50-r.incoming+p.regeneration);
 const rewardState=freshState();rewardState.owned=[{id:"seraph",level:1}];rewardState.team=["seraph",null,null,null];
 const p2=teamPassives(rewardState);const win=startEncounter(rewardState);win.enemy.hp=0;win.done=true;const before=rewardState.gold;claimVictory(rewardState,win);assert.ok(p2.rewardBonus>0);assert.equal(rewardState.gold,before+Math.round((100+Math.round(teamPower(rewardState)*.1))*(1+p2.rewardBonus)))
});

test("renewal passive regenerates after hero and pet abilities too",()=>{
 const s=freshState();s.owned=[{id:"eclipse",level:1,stars:0}];s.team=["eclipse",null,null,null];
 const p=teamPassives(s);let b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=1;b.teamHp=50;
 const heroResult=useHeroSkill(s,b,()=>0);assert.equal(heroResult.regenerated,p.regeneration,JSON.stringify({p,hero:HEROES.find(h=>h.id==="eclipse"),heroResult,teamHp:b.teamHp}));
 s.pets.push("moss");s.activePet="moss";b=startEncounter(s);b.enemy.hp=100000;b.enemy.atk=1;b.teamHp=50;
 const petResult=usePetSkill(s,b,()=>0);assert.equal(petResult.regenerated,p.regeneration)
});

test("story campaign contains twelve ordered stages across three chapters",()=>{
 assert.equal(ENEMIES.length,12);assert.equal(CHAPTERS.length,3);assert.equal(ENEMIES[0].name,"Lobo do Crepúsculo");assert.equal(ENEMIES[11].name,"Orynth, Último dos Deuses")
});
test("story advances one unique enemy per victory and stops after the final stage",()=>{
 const s=freshState();for(let stage=1;stage<=ENEMIES.length;stage++){s.stage=stage;const b=startEncounter(s,"story");assert.equal(b.enemy.name,ENEMIES[stage-1].name);b.enemy.hp=0;b.done=true;claimVictory(s,b);assert.equal(s.stage,stage+1)}
 assert.throws(()=>startEncounter(s,"story"),/concluída/)
});
test("tower selects the next enemy on every wave instead of repeating the first",()=>{
 const s=freshState();for(let wave=0;wave<ENEMIES.length;wave++){s.wave=wave;const b=startEncounter(s,"tower");assert.equal(b.enemy.name,ENEMIES[wave].name)}
 s.wave=ENEMIES.length;assert.equal(startEncounter(s,"tower").enemy.name,ENEMIES.at(-1).name)
});
test("story rewards scale with chapter progress",()=>{
 const s=freshState();const initialGold=s.gold,first=startEncounter(s,"story");first.enemy.hp=0;first.done=true;claimVictory(s,first);const firstReward=s.gold-initialGold;
 s.gold=0;s.stage=8;const later=startEncounter(s,"story");later.enemy.hp=0;later.done=true;claimVictory(s,later);assert.ok(s.gold>firstReward)
});

test("all nine hero active skill types have rarity-scaled values and descriptions",()=>{
 const types=new Set(HEROES.map(h=>h.skillType));assert.deepEqual(types,new Set(["strike","weaken","drain","focus","heal","guard","execute","freeze","bleed"]));
 for(const hero of HEROES){assert.ok(hero.skillPower>=.55);assert.ok(hero.skillDescription)}
 assert.ok(HEROES.find(h=>h.rarity==="Secreto").skillPower>HEROES.find(h=>h.rarity==="Comum").skillPower)
});
test("hero active skills execute seven distinct mechanics",()=>{
 const cases=["strike","weaken","drain","focus","heal","guard","execute"];
 for(const kind of cases){
  const hero=HEROES.find(h=>h.skillType===kind),s=freshState();if(!s.owned.some(h=>h.id===hero.id))s.owned.push({id:hero.id,level:1,stars:0});
  s.team=[hero.id,null,null,null];const b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=1000;b.teamHp=50;
  const result=useHeroSkill(s,b,()=>0);assert.equal(result.hero.id,hero.id);assert.equal(b.turn,1);assert.equal(b.skillCooldown,3);assert.ok(result.effect.length>0);
  if(["strike","drain","execute"].includes(kind))assert.ok(result.damage>0);
  if(kind==="focus")assert.ok(b.damageBoost>0);
  if(kind==="weaken")assert.ok(result.incoming<b.enemy.atk)
 }
});
test("execute skill gains its conditional bonus against a weakened enemy",()=>{
 const hero=HEROES.find(h=>h.skillType==="execute"),s=freshState();if(!s.owned.some(h=>h.id===hero.id))s.owned.push({id:hero.id,level:1,stars:0});s.team=[hero.id,null,null,null];
 const b=startEncounter(s);b.enemy.hp=b.enemy.maxHp*.2;const result=useHeroSkill(s,b,()=>0);assert.match(result.effect,/execução fortalecida/)
});

test("boss roster has three sequentially unlocked encounters with unique rewards",()=>{
 const s=freshState();assert.equal(BOSSES.length,3);assert.throws(()=>startEncounter(s,"boss","void-matriarch"),/primeiro/);
 const first=startEncounter(s,"boss");assert.equal(first.bossId,"elder-dragon");first.enemy.hp=0;first.done=true;claimVictory(s,first);
 assert.ok(s.bossClears.includes("elder-dragon"));assert.equal(s.essence,5);assert.equal(s.gems,650);
 const second=startEncounter(s,"boss","void-matriarch");assert.equal(second.enemy.name,"Matriarca do Vazio");second.enemy.hp=0;second.done=true;claimVictory(s,second);
 assert.ok(s.bossClears.includes("void-matriarch"));assert.equal(s.essence,13);assert.equal(s.gems,760);
 const third=startEncounter(s,"boss","orynth");assert.equal(third.enemy.name,"Orynth, Último dos Deuses")
});
test("boss victories record unique unlocks and reject unknown boss identifiers",()=>{
 const s=freshState();assert.throws(()=>startEncounter(s,"boss","unknown"),/não encontrado/);
 const b=startEncounter(s,"boss");b.enemy.hp=0;b.done=true;claimVictory(s,b);assert.deepEqual(s.bossClears,["elder-dragon"]);
 const repeat=startEncounter(s,"boss");repeat.enemy.hp=0;repeat.done=true;claimVictory(s,repeat);assert.deepEqual(s.bossClears,["elder-dragon"]);assert.equal(s.bossWins,2)
});
test("save normalization preserves only unique known boss clears",()=>{
 const s=normalizeState({bossClears:["elder-dragon","bad","elder-dragon","orynth"]});
 assert.equal(s.schemaVersion,9);assert.deepEqual(s.bossClears,["elder-dragon","orynth"])
});

import {dungeonStatus,DUNGEON_DAILY_ENTRIES} from "../src/engine.js";
test("dungeon has five sequential floors, daily entry limits and persistent progression",()=>{
 const s=freshState();let status=dungeonStatus(s,"2026-12-05");assert.equal(status.remaining,DUNGEON_DAILY_ENTRIES);assert.equal(status.floor,1);
 for(let floor=1;floor<=5;floor++){
  const b=startEncounter(s,"dungeon",undefined,"2026-12-0"+(Math.ceil(floor/3)+4));assert.equal(b.floor,floor);assert.equal(b.enemy.name,["Cripta dos Ecos","Galeria das Lâminas","Santuário Partido","Ninho do Devorador","Coração do Abismo"][floor-1]);
  b.enemy.hp=0;b.done=true;claimVictory(s,b);assert.equal(s.dungeon.floor,floor+1);
 }
 assert.equal(dungeonStatus(s,"2026-12-06").completed,true);assert.throws(()=>startEncounter(s,"dungeon",undefined,"2026-12-06"),/concluída/);
});
test("dungeon daily entries reset by day and cannot be consumed when exhausted",()=>{
 const s=freshState();for(let i=0;i<DUNGEON_DAILY_ENTRIES;i++)startEncounter(s,"dungeon",undefined,"2026-12-05");
 assert.equal(dungeonStatus(s,"2026-12-05").remaining,0);assert.throws(()=>startEncounter(s,"dungeon",undefined,"2026-12-05"),/esgotadas/);
 assert.equal(dungeonStatus(s,"2026-12-06").remaining,DUNGEON_DAILY_ENTRIES);
});
test("dungeon rewards advance one floor and cannot be claimed twice",()=>{
 const s=freshState(),b=startEncounter(s,"dungeon"),gold=s.gold,gems=s.gems;b.enemy.hp=0;b.done=true;claimVictory(s,b);
 assert.equal(s.dungeon.floor,2);assert.ok(s.gold>gold);assert.ok(s.gems>gems);assert.throws(()=>claimVictory(s,b),/já foi resgatada/);
});
test("dungeon save migration sanitizes daily counters and floor bounds",()=>{
 const s=normalizeState({dungeon:{day:"2026-12-05",entries:99,floor:99}});
 assert.equal(s.schemaVersion,9);assert.equal(s.dungeon.entries,3);assert.equal(s.dungeon.floor,6);
});


test("pet training spends progressive gold and increases passive bonuses",()=>{
 const s=freshState();const before=petBonuses(s).damageBonus;assert.equal(petLevelCost(s,"wisp"),100);
 const result=upgradePet(s,"wisp");assert.equal(result.level,2);assert.equal(s.gold,400);assert.equal(s.petProgress.wisp.level,2);
 assert.ok(petBonuses(s).damageBonus>before);assert.equal(petGrowthMultiplier(s,"wisp"),1.025);
});
test("pet training rejects locked pets, insufficient gold and levels above 20",()=>{
 const s=freshState();assert.throws(()=>upgradePet(s,"drake"),/desbloqueado/);
 s.gold=0;assert.throws(()=>upgradePet(s,"wisp"),/Ouro insuficiente/);assert.equal(s.petProgress.wisp.level,1);
 s.gold=100000;for(let i=0;i<19;i++)upgradePet(s,"wisp");assert.equal(s.petProgress.wisp.level,20);assert.throws(()=>upgradePet(s,"wisp"),/máximo/);
});
test("pet evolution requires level 20 and spends gold plus pet essence",()=>{
 const s=freshState();assert.throws(()=>evolvePet(s,"wisp"),/nível 20/);
 s.gold=100000;s.petEssence=100;for(let i=0;i<19;i++)upgradePet(s,"wisp");
 assert.deepEqual(petEvolutionCost(s,"wisp"),{gold:500,essence:5});
 const result=evolvePet(s,"wisp");assert.equal(result.stars,1);assert.equal(s.petProgress.wisp.stars,1);assert.equal(s.petEssence,95);assert.ok(petGrowthMultiplier(s,"wisp")>1.5);
});
test("pet evolution enforces five-star cap and does not partially spend resources",()=>{
 const s=freshState();s.gold=100000;s.petEssence=100;for(let i=0;i<19;i++)upgradePet(s,"wisp");
 s.petEssence=0;assert.throws(()=>evolvePet(s,"wisp"),/Essência de mascote insuficiente/);assert.equal(s.gold,100000-19000);assert.equal(s.petProgress.wisp.stars,0);
 s.petEssence=100;for(let i=0;i<5;i++)evolvePet(s,"wisp");assert.equal(s.petProgress.wisp.stars,5);assert.throws(()=>evolvePet(s,"wisp"),/máxima/);
});
test("unlocking a pet initializes its saved progression",()=>{
 const s=freshState();unlockPet(s,"moss");assert.deepEqual(s.petProgress.moss,{level:1,stars:0});
});
test("pet skill damage scales with pet training and evolution",()=>{
 const s=freshState(),b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;const base=usePetSkill(s,b,()=>0).damage;
 s.petProgress.wisp.level=20;s.petProgress.wisp.stars=2;const stronger=startEncounter(s);stronger.enemy.hp=stronger.enemy.maxHp=100000;
 const advanced=usePetSkill(s,stronger,()=>0).damage;assert.ok(advanced>base);
});
test("pet essence is awarded only for successful dungeon clears",()=>{
 const s=freshState(),b=startEncounter(s,"dungeon");b.enemy.hp=0;b.done=true;claimVictory(s,b);assert.equal(s.petEssence,2);
});
test("pet progress normalization removes unknown entries and clamps level and stars",()=>{
 const s=normalizeState({petEssence:-3,pets:["wisp","fox"],petProgress:{wisp:{level:99,stars:99},fox:{level:-2,stars:-1},unknown:{level:8,stars:3}}});
 assert.equal(s.schemaVersion,9);assert.equal(s.petEssence,0);assert.deepEqual(s.petProgress,{wisp:{level:20,stars:5},fox:{level:1,stars:0}});
});

test("pet skill scaling respects combat caps at maximum level and evolution",()=>{
 const cases=[
  {id:"moss",expected:/85%/},
  {id:"fox",expected:/85%/},
  {id:"owl",expected:/65%/},
  {id:"celestial",expected:/80%/}
 ];
 for(const item of cases){
  const s=freshState();if(!s.pets.includes(item.id))s.pets.push(item.id);
  s.activePet=item.id;s.petProgress[item.id]={level:20,stars:5};
  const b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=1000;b.teamHp=item.id==="celestial"?0:50;
  const result=usePetSkill(s,b,()=>0);
  assert.match(result.effect,item.expected);
  assert.ok(result.incoming<750);
 }
});
test("pet growth keeps offensive skill scaling while capping support effects",()=>{
 const s=freshState();s.petProgress.wisp={level:20,stars:5};
 const base=teamPower(s),b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;
 const result=usePetSkill(s,b,()=>0);
 assert.equal(result.damage,Math.round(base*1.1*1.975));
});

test("drake siphon skill deals damage and restores team integrity with a hard cap",()=>{
 const s=freshState();s.pets.push("drake");s.activePet="drake";s.petProgress.drake={level:20,stars:5};
 const b=startEncounter(s);b.enemy.hp=1;b.enemy.maxHp=100000;b.enemy.atk=1;b.teamHp=20;
 const result=usePetSkill(s,b,()=>0);
 assert.ok(result.damage>0);assert.equal(b.teamHp,55+result.regenerated);
 assert.match(result.effect,/de dano e recuperou 35%/);
 const next=startEncounter(s);next.enemy.hp=1;next.enemy.maxHp=100000;next.enemy.atk=1;next.teamHp=90;
 const second=usePetSkill(s,next,()=>0);
 assert.match(second.effect,/recuperou 10%/);assert.equal(next.teamHp,100);
});


test("enemy heavy attacks are telegraphed and trigger every third player action",()=>{
 const s=freshState();const b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=10;
 const first=battleTurn(s,b,()=>0);assert.equal(first.specialAttack,false);assert.equal(b.enemyIntent,"normal");
 const second=battleTurn(s,b,()=>0);assert.equal(second.specialAttack,false);assert.equal(b.enemyIntent,"heavy");
 const third=battleTurn(s,b,()=>0);assert.equal(third.specialAttack,true);assert.equal(third.incoming,Math.round(10*.75*1.6*(1-E.petBonuses(s).damageReduction)*(1-E.teamSynergy(s).damageReduction)*(1-E.teamPassives(s).damageReduction)));
 assert.equal(b.enemyIntent,"normal");
});

test("bosses enter a persistent enrage phase at half health and telegraph their heavy strike",()=>{
 const s=freshState();const b=startEncounter(s,"boss");b.enemy.hp=b.enemy.maxHp*.49;b.enemy.atk=10;
 const result=battleTurn(s,b,()=>0);assert.equal(result.enraged,true);assert.equal(b.enraged,true);
 assert.equal(result.incoming,Math.round(10*.75*1.25*(1-E.petBonuses(s).damageReduction)*(1-E.teamSynergy(s).damageReduction)*(1-E.teamPassives(s).damageReduction)));
 const next=battleTurn(s,b,()=>0);assert.equal(next.enraged,true);
});

test("hero and pet skills also trigger the same scheduled enemy heavy attack",()=>{
 const {useHeroSkill,usePetSkill}=E;
 const s=freshState();const hero=HEROES.find(h=>h.skillType==="heal");s.owned.push({id:hero.id,level:1});s.team=[hero.id,null,null,null];
 let b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=10;
 useHeroSkill(s,b,()=>0);b.skillCooldown=0;useHeroSkill(s,b,()=>0);b.skillCooldown=0;const third=useHeroSkill(s,b,()=>0);assert.equal(third.specialAttack,true);
 s.pets=["moss"];s.activePet="moss";b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=10;b.teamHp=100;
 usePetSkill(s,b,()=>0);b.petSkillCooldown=0;usePetSkill(s,b,()=>0);b.petSkillCooldown=0;const petThird=usePetSkill(s,b,()=>0);assert.equal(petThird.specialAttack,true);
});


test("boss signature statuses apply on devastating strikes and expire after their duration",()=>{
 const cases=[["elder-dragon","burn",4,2],["void-matriarch","poison",3,3],["orynth","curse",2,2]];
 for(const [bossId,type,damage,turns] of cases){
  const s=freshState();if(bossId!=="elder-dragon")s.bossClears=["elder-dragon",...(bossId==="orynth"?["void-matriarch"]:[])];
  const b=startEncounter(s,"boss",bossId);b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=1;
  battleTurn(s,b,()=>0);battleTurn(s,b,()=>0);const special=battleTurn(s,b,()=>0);
  assert.equal(special.specialAttack,true);assert.equal(special.appliedStatus.type,type);assert.equal(b.teamEffects[0].turns,turns);
  const before=b.teamHp;b.kind="story";battleTurn(s,b,()=>0);assert.ok(Math.abs((before-b.teamHp)-(damage+b.lastEnemyAction.damage))<.02);
  assert.equal(b.teamEffects[0].turns,turns-1);
  for(let i=1;i<turns;i++)battleTurn(s,b,()=>0);
  assert.equal(b.teamEffects.some(effect=>effect.type===type),false);
 }
});

test("Orynth curse increases incoming attacks while active and status damage cannot exceed team integrity",()=>{
 const s=freshState();s.bossClears=["elder-dragon","void-matriarch"];const b=startEncounter(s,"boss","orynth");b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=10;
 b.teamEffects=[{type:"curse",label:"Maldição",damage:2,turns:2}];
 const cursed=battleTurn(s,b,()=>0);assert.equal(cursed.incoming,Math.round(10*1.15*.75*(1-E.petBonuses(s).damageReduction)*(1-E.teamSynergy(s).damageReduction)*(1-E.teamPassives(s).damageReduction)));
 b.teamHp=1;b.teamEffects=[{type:"burn",label:"Queimadura",damage:4,turns:2}];
 const lethal=battleTurn(s,b,()=>0);assert.equal(lethal.statusDamage,1);assert.equal(b.teamHp,0);assert.equal(b.done,true);assert.equal(lethal.won,false);
});


test("rejected skill actions do not consume or tick active status effects",()=>{
 const s=freshState(),b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=100000;
 b.teamEffects=[{type:"burn",label:"Queimadura",damage:4,turns:2}];b.skillCooldown=2;
 assert.throws(()=>E.useHeroSkill(s,b,()=>0),/recarga/);assert.equal(b.teamHp,100);assert.equal(b.teamEffects[0].turns,2);
 b.skillCooldown=0;b.petSkillCooldown=2;
 assert.throws(()=>E.usePetSkill(s,b,()=>0),/recarga/);assert.equal(b.teamHp,100);assert.equal(b.teamEffects[0].turns,2);
});

 
test("Storm freezes a normal enemy for exactly one retaliation and bosses resist control",()=>{
 const s=freshState();s.owned.push({id:"storm",level:1,stars:0});s.team=["storm",null,null,null];
 const normal=startEncounter(s);normal.enemy.hp=normal.enemy.maxHp=100000;normal.enemy.atk=10;
 const frozen=useHeroSkill(s,normal,()=>0);
 assert.match(frozen.effect,/Congelamento/);assert.equal(normal.enemyEffects.length,0);
 assert.equal(frozen.incoming,0);assert.equal(normal.lastEnemyAction.frozen,true);
 const bossState=freshState();bossState.owned.push({id:"storm",level:1,stars:0});bossState.team=["storm",null,null,null];
 const boss=startEncounter(bossState,"boss");boss.enemy.hp=boss.enemy.maxHp=100000;boss.enemy.atk=10;
 const resisted=useHeroSkill(bossState,boss,()=>0);
 assert.ok(resisted.incoming>0);assert.equal(boss.enemyEffects.length,0);assert.equal(boss.lastEnemyAction.controlResisted,true);
});
test("Crimson bleed deals capped percentage damage, expires, and is weaker on bosses",()=>{
 const s=freshState();s.owned.push({id:"crimson",level:1,stars:0});s.team=["crimson",null,null,null];
 const normal=startEncounter(s);normal.enemy.hp=normal.enemy.maxHp=100000;normal.enemy.atk=1;
 const applied=useHeroSkill(s,normal,()=>0);assert.match(applied.effect,/Sangramento/);
 assert.equal(normal.enemyEffects[0].turns,3);assert.equal(normal.enemyEffects[0].damage,4);
 const before=normal.enemy.hp;const tick=battleTurn(s,normal,()=>0);
 assert.equal(tick.enemyStatusDamage,4000);assert.equal(normal.enemy.hp,before-tick.damage-4000);
 for(let i=0;i<2;i++)battleTurn(s,normal,()=>0);
 assert.equal(normal.enemyEffects.length,0);
 const bossState=freshState();bossState.owned.push({id:"crimson",level:1,stars:0});bossState.team=["crimson",null,null,null];
 const boss=startEncounter(bossState,"boss");boss.enemy.hp=boss.enemy.maxHp=100000;boss.enemy.atk=1;
 useHeroSkill(bossState,boss,()=>0);assert.equal(boss.enemyEffects[0].damage,2);assert.equal(boss.enemyEffects[0].turns,2);
});
test("enemy bleed can defeat an enemy before the next action without causing extra retaliation",()=>{
 const s=freshState();s.owned.push({id:"crimson",level:1,stars:0});s.team=["crimson",null,null,null];
 const b=startEncounter(s);b.enemy.hp=b.enemy.maxHp=10000;b.enemy.atk=1;
 useHeroSkill(s,b,()=>0);b.enemy.hp=2;b.enemyEffects=[{type:"bleed",damage:4,turns:1}];
 const result=battleTurn(s,b,()=>0);assert.equal(result.enemyStatusVictory,true);assert.equal(b.enemy.hp,0);assert.equal(b.done,true);assert.equal(result.incoming,0);
});


test("World Boss records three daily attempts, damage score and one-time rewards",()=>{
 const s=freshState(),day="2026-12-05",gold=s.gold,gems=s.gems;
 let b=startEncounter(s,"worldBoss",undefined,day);
 assert.equal(b.kind,"worldBoss");assert.ok(b.enemy.maxHp>=1800);
 assert.equal(E.worldBossStatus(s,day).remaining,2);
 b.enemy.hp-=200;
 const reward=E.claimWorldBossAttempt(s,b);
 assert.equal(reward.damage,200);assert.equal(s.worldBoss.bestDamage,200);assert.equal(s.worldBoss.totalDamage,200);
 assert.equal(s.gold,gold+reward.gold);assert.equal(s.gems,gems+reward.gems);
 assert.throws(()=>E.claimWorldBossAttempt(s,b),/já foi resgatada/);
 b=startEncounter(s,"worldBoss",undefined,day);E.claimWorldBossAttempt(s,b);
 b=startEncounter(s,"worldBoss",undefined,day);E.claimWorldBossAttempt(s,b);
 assert.equal(E.worldBossStatus(s,day).remaining,0);
 assert.throws(()=>startEncounter(s,"worldBoss",undefined,day),/tentativas/);
 assert.equal(E.worldBossStatus(s,"2026-12-06").remaining,E.WORLD_BOSS_DAILY_ATTEMPTS);
});

test("World Boss victory grants top-tier rewards and increments daily defeats",()=>{
 const s=freshState(),day="2026-12-05";
 const b=startEncounter(s,"worldBoss",undefined,day);b.enemy.hp=0;b.done=true;
 const reward=E.claimWorldBossAttempt(s,b);
 assert.equal(reward.ratio,1);assert.equal(reward.essence,2);assert.equal(reward.petEssence,1);
 assert.equal(s.worldBoss.defeats,1);assert.equal(s.worldBoss.bestDamage,b.enemy.maxHp);
});

test("World Boss enters rage and applies corruption on its telegraphed strike",()=>{
 const s=freshState(),day="2026-12-05";
 const b=startEncounter(s,"worldBoss",undefined,day);b.enemy.hp=b.enemy.maxHp*.49;b.enemy.atk=10;
 battleTurn(s,b,()=>0);battleTurn(s,b,()=>0);const result=battleTurn(s,b,()=>0);
 assert.equal(result.enraged,true);assert.equal(result.specialAttack,true);
 assert.equal(result.appliedStatus.type,"corruption");assert.equal(b.teamEffects[0].turns,3);
});

test("World Boss rejects freeze control and daily score normalization clamps invalid data",()=>{
 const s=freshState();s.owned.push({id:"storm",level:1,stars:0});s.team=["storm",null,null,null];
 const b=startEncounter(s,"worldBoss",undefined,"2026-12-05");b.enemy.hp=b.enemy.maxHp=100000;b.enemy.atk=10;
 const result=E.useHeroSkill(s,b,()=>0);
 assert.ok(result.incoming>0);assert.equal(result.controlResisted,true);assert.equal(b.enemyEffects.length,0);
 const normalized=normalizeState({worldBoss:{day:"invalid",attempts:99,bestDamage:-5,totalDamage:20,defeats:3}});
 assert.equal(normalized.schemaVersion,9);assert.deepEqual(normalized.worldBoss,{day:"",attempts:3,bestDamage:0,totalDamage:20,defeats:3});
});
