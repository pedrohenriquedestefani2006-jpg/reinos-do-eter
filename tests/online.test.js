import test from "node:test";
import assert from "node:assert/strict";
import {onlineConfigured,getOnlineSnapshot,onOnlineChange,syncPlayerSave,loadPlayerSave,roomPresenceId,restoreMyRoom,startCoopBattle,refreshCoopBattle,submitCoopAction} from "../src/online.js";
import {SUPABASE_URL,SUPABASE_ANON_KEY} from "../src/online-config.js";

test("online client has a valid public Supabase configuration",()=>{
 assert.equal(onlineConfigured(),true);
 assert.match(SUPABASE_URL,/^https:\/\/[a-z0-9-]+\.supabase\.co$/);
 assert.match(SUPABASE_ANON_KEY,/^sb_publishable_/);
 assert.doesNotMatch(SUPABASE_ANON_KEY,/service_role|secret/i);
});
test("configured backend starts disconnected until a real session and Realtime subscription exist",()=>{
 const state=getOnlineSnapshot();
 assert.equal(state.connected,false);
 assert.equal(state.user,null);
 assert.deepEqual(state.players,[]);
 assert.equal(state.room,null);
 assert.equal(state.coopBattle,null);
});
test("online state subscriptions return a safe unsubscribe function",()=>{
 let called=false;
 const unsubscribe=onOnlineChange(()=>{called=true});
 assert.equal(typeof unsubscribe,"function");
 unsubscribe();
 assert.equal(called,false);
});

test("cloud save API exposes explicit upload and restore operations",()=>{
 assert.equal(typeof syncPlayerSave,"function");
 assert.equal(typeof loadPlayerSave,"function");
 assert.equal(typeof restoreMyRoom,"function");
});

test("room presence uses the room id returned by RPC after reconnect",()=>{
 assert.equal(roomPresenceId({room_id:"room-123",room_code:"ABC123"}),"room-123");
 assert.equal(roomPresenceId({id:"legacy-room"}),"legacy-room");
 assert.equal(roomPresenceId(null),null);
});

test("cooperative raid API exposes server-backed start, refresh and action calls",()=>{
 assert.equal(typeof startCoopBattle,"function");
 assert.equal(typeof refreshCoopBattle,"function");
 assert.equal(typeof submitCoopAction,"function");
});

test("cooperative raid migration snapshots the party and resolves inactive turns",async()=>{
 const {readFile}=await import("node:fs/promises");
 const sql=await readFile(new URL("../supabase/migrations/20261205225100_snapshot_coop_participants_and_resolve_idle_rounds.sql",import.meta.url),"utf8");
 assert.match(sql,/create table public\.eter_coop_participants/i);
 assert.match(sql,/interval '60 seconds'/i);
 assert.match(sql,/values\(b\.id,b\.round_number,p\.user_id,'guard',0\)/i);
 assert.match(sql,/primary key \(battle_id,user_id\)/i);
});
test("cooperative raid polling is cleaned up when the raid ends or room is left",async()=>{
 const {readFile}=await import("node:fs/promises");
 const source=await readFile(new URL("../src/online.js",import.meta.url),"utf8");
 assert.match(source,/setInterval\(\(\)=>refreshCoopBattle\(roomId\)\.catch\(setError\),15000\)/);
 assert.match(source,/clearInterval\(coopRefreshTimer\)/);
});
