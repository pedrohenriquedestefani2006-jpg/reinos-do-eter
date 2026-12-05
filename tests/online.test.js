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
