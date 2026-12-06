import {HEROES,PETS,EQUIPMENT,BOSSES} from "./data.js";

export const freshState=()=>({
 schemaVersion:9,dungeon:{day:"",entries:0,floor:1},worldBoss:{day:"",attempts:0,bestDamage:0,totalDamage:0,defeats:0},bossClears:[],pets:["wisp"],activePet:"wisp",petEssence:0,petProgress:{wisp:{level:1,stars:0}},gems:500,gold:500,tickets:5,essence:0,level:1,xp:0,
 owned:[{id:"golem",level:1,stars:0},{id:"crimson",level:1,stars:0},{id:"jade",level:1,stars:0}],
 equipment:[],equipped:{},team:["golem","crimson","jade",null],stage:1,clears:0,bossWins:0,wave:0,inventory:[],pity:0
});
const integer=(value,fallback,min=0,max=2147483647)=>{
 const n=Number(value);return Number.isFinite(n)?Math.min(max,Math.max(min,Math.floor(n))):fallback;
};
export function normalizeState(raw){
 const base=freshState();if(!raw||typeof raw!=="object"||Array.isArray(raw))return base;
 const s={...base,...raw,schemaVersion:9};
 for(const key of ["gems","gold","tickets","essence","petEssence","xp","clears","bossWins","wave"])s[key]=integer(s[key],base[key]);
 for(const key of ["level","stage"])s[key]=integer(s[key],base[key],1,1000000);
 s.pity=integer(s.pity,0,0,49);
 const dungeon=raw.dungeon&&typeof raw.dungeon==="object"?raw.dungeon:base.dungeon;
 s.dungeon={day:typeof dungeon.day==="string"&&/^\\d{4}-\\d{2}-\\d{2}$/.test(dungeon.day)?dungeon.day:"",entries:integer(dungeon.entries,0,0,3),floor:integer(dungeon.floor,1,1,6)};
 const worldBoss=raw.worldBoss&&typeof raw.worldBoss==="object"?raw.worldBoss:base.worldBoss;
 s.worldBoss={day:typeof worldBoss.day==="string"&&/^\\d{4}-\\d{2}-\\d{2}$/.test(worldBoss.day)?worldBoss.day:"",attempts:integer(worldBoss.attempts,0,0,3),bestDamage:integer(worldBoss.bestDamage,0,0,1000000000),totalDamage:integer(worldBoss.totalDamage,0,0,1000000000000),defeats:integer(worldBoss.defeats,0,0,1000000)};
 const bossIds=new Set(BOSSES.map(boss=>boss.id));s.bossClears=[...new Set((Array.isArray(s.bossClears)?s.bossClears:[]).filter(id=>bossIds.has(id)))];
 const validOwned=new Map();
 if(Array.isArray(s.owned))for(const hero of s.owned){
  if(!hero||!HEROES.some(item=>item.id===hero.id)||validOwned.has(hero.id))continue;
  validOwned.set(hero.id,{id:hero.id,level:integer(hero.level,1,1,10000),stars:integer(hero.stars,0,0,5),ascension:integer(hero.ascension,0,0,3)});
 }
 s.owned=[...validOwned.values()];
 const ownedIds=new Set(s.owned.map(hero=>hero.id)),usedTeamIds=new Set();
 const requestedTeam=Array.isArray(s.team)?s.team:[...base.team];
 s.team=requestedTeam.slice(0,4).map(id=>{if(!id||!ownedIds.has(id)||usedTeamIds.has(id))return null;usedTeamIds.add(id);return id});
 while(s.team.length<4)s.team.push(null);
 const petIds=new Set(PETS.map(pet=>pet.id));
 s.pets=[...new Set((Array.isArray(s.pets)?s.pets:base.pets).filter(id=>petIds.has(id)))];
 if(!s.pets.length)s.pets=["wisp"];
 const petProgress={};
 for(const id of s.pets){const p=raw.petProgress&&typeof raw.petProgress==="object"?raw.petProgress[id]:null;petProgress[id]={level:integer(p?.level,1,1,20),stars:integer(p?.stars,0,0,5)};}
 s.petProgress=petProgress;
 if(!petIds.has(s.activePet)||!s.pets.includes(s.activePet))s.activePet=s.pets[0];
 s.inventory=Array.isArray(s.inventory)?s.inventory:[];
 const validGear=new Set(EQUIPMENT.map(item=>item.id));
 s.equipment=Array.isArray(s.equipment)?s.equipment.filter(item=>item&&validGear.has(item.itemId)&&typeof item.uid==="string").map(item=>({uid:item.uid,itemId:item.itemId,level:integer(item.level,1,1,20)})):[];
 const equipped={};
 if(s.equipped&&typeof s.equipped==="object"&&!Array.isArray(s.equipped)){
  for(const [heroId,slots] of Object.entries(s.equipped)){
   if(!ownedIds.has(heroId)||!slots||typeof slots!=="object")continue;
   const validSlots={};
   for(const slot of ["weapon","armor","relic"]){
    const uid=slots[slot],gear=s.equipment.find(item=>item.uid===uid),def=gear&&EQUIPMENT.find(item=>item.id===gear.itemId);
    if(gear&&def?.slot===slot)validSlots[slot]=uid;
   }
   if(Object.keys(validSlots).length)equipped[heroId]=validSlots;
  }
 }
 const usedGear=new Set();
 for(const slots of Object.values(equipped))for(const slot of Object.keys(slots)){const uid=slots[slot];if(usedGear.has(uid))delete slots[slot];else usedGear.add(uid)}
 s.equipped=equipped;return s;
}

const SAVE_KEY="eter-save-v1";
const BACKUP_KEY="eter-save-v1-backup";
const CORRUPT_BACKUP_KEY="eter-save-v1-corrupt-backup";

function preserveCorruptSave(raw){
 if(typeof raw!=="string")return;
 try{if(localStorage.getItem(CORRUPT_BACKUP_KEY)===null)localStorage.setItem(CORRUPT_BACKUP_KEY,raw)}catch{}
}

function restoreLastGoodSave(){
 try{
  const backup=localStorage.getItem(BACKUP_KEY);
  if(!backup)return null;
  const restored=normalizeState(JSON.parse(backup));
  try{localStorage.setItem(SAVE_KEY,JSON.stringify(restored))}catch{}
  return restored;
 }catch{return null}
}

export function loadState(){
 let raw=null;
 try{
  raw=localStorage.getItem(SAVE_KEY);
  if(raw!==null){
   try{return normalizeState(JSON.parse(raw))}
   catch{preserveCorruptSave(raw);return restoreLastGoodSave()??freshState()}
  }
  return restoreLastGoodSave()??freshState();
 }catch{
  preserveCorruptSave(raw);
  return restoreLastGoodSave()??freshState();
 }
}

export function saveState(s){
 const serialized=JSON.stringify(normalizeState(s));
 try{
  const current=localStorage.getItem(SAVE_KEY);
  if(current!==null){
   try{
    const previous=normalizeState(JSON.parse(current));
    localStorage.setItem(BACKUP_KEY,JSON.stringify(previous));
   }catch{}
  }
 }catch{}
 localStorage.setItem(SAVE_KEY,serialized);
}

export function heroPower(hero,state){
 const base=HEROES.find(h=>h.id===hero.id);if(!base)return 0;
 const gear=state?.equipped?.[hero.id]??{};
 const bonus=Object.values(gear).map(uid=>state.equipment.find(item=>item.uid===uid)).filter(Boolean).reduce((sum,item)=>{const def=EQUIPMENT.find(x=>x.id===item.itemId);return sum+(def?(def.atk+def.hp)*(1+Math.max(0,item.level-1)*.12):0)},0);
 return Math.round((base.atk+base.hp+bonus)*(1+(hero.level-1)*.12)*(1+hero.stars*.18)*(1+(hero.ascension??0)*.12));
}
export function teamPower(s){return s.team.reduce((total,id)=>{const hero=s.owned.find(item=>item.id===id);return total+(hero?heroPower(hero,s):0)},0)}
