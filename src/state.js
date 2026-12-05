import {HEROES,PETS} from "./data.js";

export const freshState=()=>({
 schemaVersion:2,
 pets:["wisp"],activePet:"wisp",gems:500,gold:500,tickets:5,level:1,xp:0,
 owned:[{id:"golem",level:1,stars:0},{id:"crimson",level:1,stars:0},{id:"jade",level:1,stars:0}],
 team:["golem","crimson","jade",null],stage:1,clears:0,bossWins:0,wave:0,inventory:[],pity:0
});

const integer=(value,fallback,min=0,max=2147483647)=>{
 const n=Number(value);
 return Number.isFinite(n)?Math.min(max,Math.max(min,Math.floor(n))):fallback;
};

export function normalizeState(raw){
 const base=freshState();
 if(!raw||typeof raw!=="object"||Array.isArray(raw))return base;
 const s={...base,...raw,schemaVersion:2};
 for(const key of ["gems","gold","tickets","xp","clears","bossWins","wave"])
  s[key]=integer(s[key],base[key]);
 for(const key of ["level","stage"])
  s[key]=integer(s[key],base[key],1,1000000);
 s.pity=integer(s.pity,0,0,49);

 const validOwned=new Map();
 if(Array.isArray(s.owned)){
  for(const hero of s.owned){
   if(!hero||!HEROES.some(item=>item.id===hero.id)||validOwned.has(hero.id))continue;
   validOwned.set(hero.id,{
    id:hero.id,
    level:integer(hero.level,1,1,10000),
    stars:integer(hero.stars,0,0,5)
   });
  }
 }
 s.owned=[...validOwned.values()];

 const ownedIds=new Set(s.owned.map(hero=>hero.id));
 const usedTeamIds=new Set();
 const requestedTeam=Array.isArray(s.team)?s.team:[...base.team];
 s.team=requestedTeam.slice(0,4).map(id=>{
  if(!id||!ownedIds.has(id)||usedTeamIds.has(id))return null;
  usedTeamIds.add(id);return id;
 });
 while(s.team.length<4)s.team.push(null);

 const petIds=new Set(PETS.map(pet=>pet.id));
 s.pets=[...new Set((Array.isArray(s.pets)?s.pets:base.pets).filter(id=>petIds.has(id)))];
 if(!s.pets.length)s.pets=["wisp"];
 if(!petIds.has(s.activePet)||!s.pets.includes(s.activePet))s.activePet=s.pets[0];
 s.inventory=Array.isArray(s.inventory)?s.inventory:[];
 return s;
}

export function loadState(){
 try{
  const raw=localStorage.getItem("eter-save-v1");
  return raw?normalizeState(JSON.parse(raw)):freshState();
 }catch{return freshState()}
}
export function saveState(s){localStorage.setItem("eter-save-v1",JSON.stringify(normalizeState(s)))}
export function heroPower(hero){
 const base=HEROES.find(h=>h.id===hero.id);
 if(!base)return 0;
 return Math.round((base.atk+base.hp)*(1+(hero.level-1)*.12)*(1+hero.stars*.18));
}
export function teamPower(s){
 return s.team.reduce((total,id)=>{
  const hero=s.owned.find(item=>item.id===id);
  return total+(hero?heroPower(hero):0);
 },0);
}
