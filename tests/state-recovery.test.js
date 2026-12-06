import test from "node:test";
import assert from "node:assert/strict";
import {loadState} from "../src/state.js";

function withLocalStorage(t,initial={}){
 const descriptor=Object.getOwnPropertyDescriptor(globalThis,"localStorage");
 const values=new Map(Object.entries(initial));
 Object.defineProperty(globalThis,"localStorage",{configurable:true,writable:true,value:{
  getItem:key=>values.has(key)?values.get(key):null,
  setItem:(key,value)=>values.set(key,String(value))
 }});
 t.after(()=>{
  if(descriptor)Object.defineProperty(globalThis,"localStorage",descriptor);
  else delete globalThis.localStorage;
 });
 return values;
}

test("corrupt local save is preserved before safe defaults are returned",t=>{
 const raw="{invalid-json";
 const values=withLocalStorage(t,{"eter-save-v1":raw});
 const state=loadState();
 assert.equal(state.gold,500);
 assert.equal(values.get("eter-save-v1-corrupt-backup"),raw);
 assert.equal(values.get("eter-save-v1"),raw);
});

test("first corrupt-save backup is not overwritten by a later failed load",t=>{
 const first="{first-corruption";
 const values=withLocalStorage(t,{"eter-save-v1":first,"eter-save-v1-corrupt-backup":"older-backup"});
 loadState();
 assert.equal(values.get("eter-save-v1-corrupt-backup"),"older-backup");
});

test("valid local save loads normally without creating a corruption backup",t=>{
 const values=withLocalStorage(t,{"eter-save-v1":JSON.stringify({gold:1234,gems:321})});
 const state=loadState();
 assert.equal(state.gold,1234);
 assert.equal(state.gems,321);
 assert.equal(values.has("eter-save-v1-corrupt-backup"),false);
});
