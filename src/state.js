import {HEROES} from "./data.js";
export const freshState=()=>({gems:500,gold:500,tickets:5,level:1,xp:0,owned:[{id:"golem",level:1,stars:0},{id:"crimson",level:1,stars:0},{id:"jade",level:1,stars:0}],team:["golem","crimson","jade",null],stage:1,clears:0,bossWins:0,wave:0,inventory:[],pity:0});
export function loadState(){try{const raw=localStorage.getItem("eter-save-v1");if(!raw)return freshState();const s={...freshState(),...JSON.parse(raw)};if(!Array.isArray(s.owned)||!Array.isArray(s.team))return freshState();s.team=s.team.slice(0,4);while(s.team.length<4)s.team.push(null);s.owned=s.owned.filter(h=>HEROES.some(x=>x.id===h.id));return s}catch{return freshState()}}
export function saveState(s){localStorage.setItem("eter-save-v1",JSON.stringify(s))}
export function heroPower(hero){const base=HEROES.find(h=>h.id===hero.id);if(!base)return 0;return Math.round((base.atk+base.hp)*(1+(hero.level-1)*.12)*(1+hero.stars*.18))}
export function teamPower(s){return s.team.reduce((n,id)=>{const h=s.owned.find(x=>x.id===id);return n+(h?heroPower(h):0)},0)}
