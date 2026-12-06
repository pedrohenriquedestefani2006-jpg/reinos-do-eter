import test from "node:test";
import assert from "node:assert/strict";
import {freshState,loadState,saveState,teamPower} from "../src/state.js";
import * as E from "../src/engine.js";
import {ENEMIES} from "../src/data.js";

function withLocalStorage(t,initial={}){
 const descriptor=Object.getOwnPropertyDescriptor(globalThis,"localStorage");
 const values=new Map(Object.entries(initial));
 Object.defineProperty(globalThis,"localStorage",{configurable:true,writable:true,value:{
  getItem:key=>values.has(key)?values.get(key):null,
  setItem:(key,value)=>values.set(key,String(value))
 }});
 t.after(()=>{if(descriptor)Object.defineProperty(globalThis,"localStorage",descriptor);else delete globalThis.localStorage});
 return values;
}

test("Tower starts at wave one and scales enemy health and attack on later waves",()=>{
 const s=freshState();
 const first=E.startEncounter(s,"tower");
 assert.equal(first.enemy.name,ENEMIES[0].name);
 assert.equal(first.enemy.hp,ENEMIES[0].hp);
 assert.equal(first.enemy.atk,ENEMIES[0].atk);
 s.wave=5;
 const later=E.startEncounter(s,"tower");
 assert.equal(later.enemy.name,ENEMIES[5].name);
 assert.equal(later.enemy.hp,ENEMIES[5].hp+5*65);
 assert.equal(later.enemy.atk,ENEMIES[5].atk+2);
 s.wave=12;
 const beyondRoster=E.startEncounter(s,"tower");
 assert.equal(beyondRoster.enemy.name,ENEMIES.at(-1).name);
 assert.equal(beyondRoster.enemy.hp,ENEMIES.at(-1).hp+12*65);
 assert.equal(beyondRoster.enemy.atk,ENEMIES.at(-1).atk+6);
});

test("Tower basic attack consumes a turn, resolves retaliation and ends cleanly on a kill",()=>{
 const s=freshState(),battle=E.startEncounter(s,"tower");
 battle.enemy.hp=1;
 const result=E.battleTurn(s,battle,()=>0);
 assert.equal(result.won,true);
 assert.equal(result.incoming,0);
 assert.equal(battle.done,true);
 assert.equal(battle.turn,1);
 assert.equal(battle.teamHp,100);
 assert.throws(()=>E.battleTurn(s,battle,()=>0),/encerrada/);
});

test("Tower hero skill applies its effect, spends a turn and enforces cooldown",()=>{
 const s=freshState(),battle=E.startEncounter(s,"tower");
 battle.enemy.hp=battle.enemy.maxHp=100000;
 const result=E.useHeroSkill(s,battle,()=>0);
 assert.ok(result.hero);
 assert.ok(result.effect.length>0);
 assert.equal(battle.turn,1);
 assert.equal(battle.skillCooldown,3);
 assert.ok(result.incoming>0);
 assert.throws(()=>E.useHeroSkill(s,battle,()=>0),/recarga/);
});

test("Tower pet skill applies its effect, spends a turn and enforces cooldown",()=>{
 const s=freshState(),battle=E.startEncounter(s,"tower");
 battle.enemy.hp=battle.enemy.maxHp=100000;
 const result=E.usePetSkill(s,battle,()=>0);
 assert.ok(result.pet);
 assert.ok(result.effect.length>0);
 assert.equal(battle.turn,1);
 assert.equal(battle.petSkillCooldown,4);
 assert.ok(result.incoming>0);
 assert.throws(()=>E.usePetSkill(s,battle,()=>0),/recarga/);
});

test("Tower loss grants no reward and does not advance the saved wave",()=>{
 const s=freshState(),battle=E.startEncounter(s,"tower");
 battle.enemy.hp=battle.enemy.maxHp=100000;
 battle.enemy.atk=10000;
 battle.teamHp=1;
 const before={gold:s.gold,gems:s.gems,xp:s.xp,clears:s.clears,wave:s.wave};
 const result=E.battleTurn(s,battle,()=>0);
 assert.equal(result.won,false);
 assert.equal(battle.done,true);
 assert.equal(s.gold,before.gold);
 assert.equal(s.gems,before.gems);
 assert.equal(s.xp,before.xp);
 assert.equal(s.clears,before.clears);
 assert.equal(s.wave,before.wave);
 assert.throws(()=>E.claimVictory(s,battle),/Vitória ainda não confirmada/);
});

test("Tower victory pays the expected scaled reward exactly once and advances one wave",()=>{
 const s=freshState();
 s.wave=5;
 const battle=E.startEncounter(s,"tower");
 battle.enemy.hp=0;
 battle.done=true;
 const before={gold:s.gold,gems:s.gems,xp:s.xp,clears:s.clears,wave:s.wave};
 const expectedGold=Math.round((100+Math.round(teamPower(s)*.1))*(1+Math.min(5,s.wave*.05))*(1+E.teamPassives(s).rewardBonus));
 E.claimVictory(s,battle);
 assert.equal(s.gold,before.gold+expectedGold);
 assert.equal(s.gems,before.gems+30);
 assert.equal(s.xp,before.xp+50);
 assert.equal(s.clears,before.clears+1);
 assert.equal(s.wave,before.wave+1);
 const after={gold:s.gold,gems:s.gems,xp:s.xp,clears:s.clears,wave:s.wave};
 assert.throws(()=>E.claimVictory(s,battle),/já foi resgatada/);
 assert.deepEqual({gold:s.gold,gems:s.gems,xp:s.xp,clears:s.clears,wave:s.wave},after);
});

test("Tower progress and rewards survive save, reload and a second reward cycle",t=>{
 const values=withLocalStorage(t);
 const s=freshState(),battle=E.startEncounter(s,"tower");
 battle.enemy.hp=0;battle.done=true;E.claimVictory(s,battle);saveState(s);
 const loaded=loadState();
 assert.equal(loaded.wave,1);
 assert.equal(loaded.clears,1);
 assert.equal(loaded.gold,s.gold);
 assert.equal(loaded.gems,s.gems);
 assert.equal(values.has("eter-save-v1"),true);
 const next=E.startEncounter(loaded,"tower");
 assert.equal(next.enemy.name,ENEMIES[1].name);
 next.enemy.hp=0;next.done=true;E.claimVictory(loaded,next);saveState(loaded);
 assert.equal(loadState().wave,2);
 assert.equal(loadState().clears,2);
});

test("A later save keeps the previous valid state as a recovery point",t=>{
 const values=withLocalStorage(t);
 const first=freshState();first.wave=7;first.gold=1777;saveState(first);
 const second=freshState();second.wave=8;second.gold=1888;saveState(second);
 const backup=JSON.parse(values.get("eter-save-v1-backup"));
 assert.equal(backup.wave,7);
 assert.equal(backup.gold,1777);
 assert.equal(loadState().wave,8);
});

test("A corrupted current save is preserved and the last valid backup is restored",t=>{
 const values=withLocalStorage(t);
 const good=freshState();good.wave=14;good.gold=2414;saveState(good);
 const newer=freshState();newer.wave=15;newer.gold=2515;saveState(newer);
 const lastGood=values.get("eter-save-v1-backup");
 values.set("eter-save-v1","{broken-save");
 const recovered=loadState();
 assert.equal(recovered.wave,14);
 assert.equal(recovered.gold,2414);
 assert.equal(values.get("eter-save-v1-corrupt-backup"),"{broken-save");
 assert.equal(values.get("eter-save-v1"),lastGood);
});

test("Missing current save also restores the last valid backup",t=>{
 const values=withLocalStorage(t);
 const first=freshState();first.wave=3;saveState(first);
 const second=freshState();second.wave=4;saveState(second);
 values.delete("eter-save-v1");
 assert.equal(loadState().wave,3);
 assert.equal(JSON.parse(values.get("eter-save-v1")).wave,3);
});
