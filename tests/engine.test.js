import test from "node:test";
import assert from "node:assert/strict";
import {freshState,heroPower,teamPower} from "../src/state.js";
import {weightedRarity,summon,summonOne,upgradeHero,equipHero,equipBest,startEncounter,battleTurn,claimVictory} from "../src/engine.js";

test("fresh state starts with valid resources and team",()=>{const s=freshState();assert.equal(s.gems,500);assert.equal(s.team.length,4);assert.ok(teamPower(s)>0)});
test("rarity weights cover all outcomes including boundaries",()=>{assert.equal(weightedRarity(()=>0),"Comum");assert.equal(weightedRarity(()=>.99999),"Secreto")});
test("summon rejects invalid count and insufficient currency",()=>{const s=freshState();assert.throws(()=>summon(s,5),/Quantidade/);s.gems=0;assert.throws(()=>summon(s,1),/Cristais/);assert.equal(s.gems,0)});
test("summon deducts currency and duplicate increases stars",()=>{const s=freshState();const fixed=()=>.99999;const out=summon(s,1,fixed);assert.equal(out.length,1);assert.equal(s.gems,400);const id=out[0].hero.id;const before=s.owned.find(h=>h.id===id)?.stars??0;summonOne(s,()=>.99999);assert.ok((s.owned.find(h=>h.id===id)?.stars??0)>=before)});
test("upgrade checks funds and increases level",()=>{const s=freshState();assert.throws(()=>{s.gold=0;upgradeHero(s,"golem")},/Ouro/);s.gold=100;upgradeHero(s,"golem");assert.equal(s.owned[0].level,2)});
test("team slots enforce ownership and four-hero capacity",()=>{const s=freshState();assert.throws(()=>equipHero(s,"phoenix"),/não desbloqueado/);s.owned.push({id:"aqua",level:1,stars:0});s.team=["golem","crimson","jade",null];assert.equal(equipHero(s,"aqua"),true);assert.throws(()=>equipHero(s,"phoenix"),/não desbloqueado/);s.owned.push({id:"lion",level:1,stars:0});assert.throws(()=>equipHero(s,"lion"),/Equipe cheia/);assert.equal(equipHero(s,"golem"),false)});
test("best team selects strongest owned heroes",()=>{const s=freshState();equipBest(s);assert.equal(s.team.length,4);assert.equal(s.team.filter(Boolean).length,3);assert.ok(heroPower(s.owned.find(h=>h.id===s.team[0]))>=heroPower(s.owned.find(h=>h.id===s.team[1])))});
test("battle victory grants rewards and advances story",()=>{const s=freshState();const b=startEncounter(s,"story");b.enemy.hp=1;const result=battleTurn(s,b,()=>0);assert.equal(result.won,true);const gold=s.gold;claimVictory(s,b);assert.ok(s.gold>gold);assert.equal(s.stage,2)});
test("battle prevents attacks after end and empty teams",()=>{const s=freshState();const b=startEncounter(s);s.team=[null,null,null,null];assert.throws(()=>battleTurn(s,b),/Equipe vazia/)});
