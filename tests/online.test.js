import test from "node:test";
import assert from "node:assert/strict";
import {onlineConfigured,initializeOnline,getOnlineSnapshot,onOnlineChange} from "../src/online.js";

test("online backend stays explicitly disabled until public Supabase credentials are configured",()=>{
 assert.equal(onlineConfigured(),false);
 const state=getOnlineSnapshot();
 assert.equal(state.configured,false);
 assert.equal(state.connected,false);
 assert.equal(state.user,null);
});
test("initialization without credentials never simulates an online connection",async()=>{
 const state=await initializeOnline();
 assert.equal(state.configured,false);
 assert.equal(state.connected,false);
 assert.match(state.error,/SUPABASE_URL/);
 assert.deepEqual(state.players,[]);
});
test("online state subscriptions receive the current non-connected state",async()=>{
 let latest=null;
 const unsubscribe=onOnlineChange(value=>{latest=value});
 await initializeOnline();
 assert.equal(latest.configured,false);
 assert.equal(latest.connected,false);
 unsubscribe();
});
