import {SUPABASE_URL,SUPABASE_ANON_KEY} from "./online-config.js";
let client=null,session=null,globalChannel=null,coopChannel=null,coopRefreshTimer=null;
let snapshot={configured:false,connected:false,user:null,players:[],rooms:[],room:null,coopBattle:null,error:""};
const listeners=new Set();
const emit=()=>listeners.forEach(fn=>{try{fn(getOnlineSnapshot())}catch{}});
const cleanName=value=>String(value??"").replace(/[<>]/g,"").trim().slice(0,20)||"Guardião";
export const roomPresenceId=room=>room?.room_id??room?.id??null;
export const getOnlineSnapshot=()=>({...snapshot,players:[...snapshot.players],rooms:[...snapshot.rooms],room:snapshot.room?{...snapshot.room}:null,user:snapshot.user?{id:snapshot.user.id,email:snapshot.user.email}:null});
export const onOnlineChange=fn=>{listeners.add(fn);return()=>listeners.delete(fn)};
export function onlineConfigured(){return Boolean(SUPABASE_URL&&SUPABASE_ANON_KEY&&/^https:\/\//.test(SUPABASE_URL))}
async function getClient(){
 if(!onlineConfigured())throw new Error("O serviço online ainda não foi configurado.");
 if(!client){
  const {createClient}=await import("https://esm.sh/@supabase/supabase-js@2.49.1");
  client=createClient(SUPABASE_URL,SUPABASE_ANON_KEY,{auth:{persistSession:true,autoRefreshToken:true,detectSessionInUrl:true}});
  const {data}=await client.auth.getSession();session=data.session;
  client.auth.onAuthStateChange((_event,next)=>{session=next;snapshot.user=next?.user??null;if(!next){snapshot.connected=false;snapshot.players=[];snapshot.room=null;if(globalChannel){globalChannel.unsubscribe();globalChannel=null}if(coopChannel){coopChannel.unsubscribe();coopChannel=null}if(coopRefreshTimer){clearInterval(coopRefreshTimer);coopRefreshTimer=null}snapshot.coopBattle=null}emit()});
 }
 return client;
}
const setError=error=>{snapshot.error=error?.message??String(error);emit()};
export async function initializeOnline(){
 snapshot.configured=onlineConfigured();
 if(!snapshot.configured){snapshot.error="Configure SUPABASE_URL e SUPABASE_ANON_KEY em src/online-config.js para ativar o servidor.";emit();return getOnlineSnapshot()}
 try{const c=await getClient();const {data}=await c.auth.getSession();session=data.session;snapshot.user=session?.user??null;snapshot.error="";if(session){await restoreMyRoom();await connectGlobalPresence();await refreshRooms();if(snapshot.room)await watchCoopBattle(snapshot.room.room_id??snapshot.room.id)}emit()}catch(error){setError(error)}
 return getOnlineSnapshot();
}
export async function signUp(email,password,displayName){
 const c=await getClient();const {data,error}=await c.auth.signUp({email:email.trim(),password,options:{data:{display_name:cleanName(displayName)},emailRedirectTo:window.location.origin+window.location.pathname}});
 if(error)throw error;if(data.session){session=data.session;snapshot.user=data.user;await restoreMyRoom();await connectGlobalPresence();if(snapshot.room)await watchCoopBattle(snapshot.room.room_id??snapshot.room.id)}
 snapshot.error=data.session?"":"Cadastro recebido. Confirme o e-mail antes de entrar.";emit();return data;
}
export async function signIn(email,password){
 const c=await getClient();const {data,error}=await c.auth.signInWithPassword({email:email.trim(),password});
 if(error)throw error;session=data.session;snapshot.user=data.user;await restoreMyRoom();await connectGlobalPresence();await refreshRooms();if(snapshot.room)await watchCoopBattle(snapshot.room.room_id??snapshot.room.id);emit();return data;
}
export async function signOut(){
 if(snapshot.room)await leaveRoom();
 const c=await getClient();if(globalChannel){await globalChannel.untrack();await globalChannel.unsubscribe();globalChannel=null}
 const {error}=await c.auth.signOut();if(error)throw error;session=null;snapshot.user=null;snapshot.connected=false;snapshot.players=[];snapshot.room=null;snapshot.coopBattle=null;emit();
}
async function connectGlobalPresence(){
 if(!client||!session?.user)return;
 if(globalChannel)await globalChannel.unsubscribe();
 globalChannel=client.channel("eter-global-lobby",{config:{presence:{key:session.user.id}}});
 globalChannel.on("presence",{event:"sync"},()=>{const all=globalChannel.presenceState();const seen=new Map();for(const values of Object.values(all))for(const item of values){if(item.user_id)seen.set(item.user_id,{id:item.user_id,name:cleanName(item.display_name),roomId:item.room_id??null})}snapshot.players=[...seen.values()];snapshot.connected=true;emit()});
 globalChannel.subscribe(async status=>{if(status==="SUBSCRIBED"){await globalChannel.track({user_id:session.user.id,display_name:cleanName(session.user.user_metadata?.display_name??session.user.email?.split("@")[0]),room_id:roomPresenceId(snapshot.room),online_at:new Date().toISOString()});snapshot.connected=true;emit()}else if(status==="CHANNEL_ERROR"||status==="TIMED_OUT"){snapshot.connected=false;emit()}});
}
export async function refreshRooms(){const c=await getClient();const {data,error}=await c.rpc("eter_list_open_rooms");if(error)throw error;snapshot.rooms=data??[];emit();return snapshot.rooms}
export async function restoreMyRoom(){
 const c=await getClient();
 if(!session?.user){snapshot.room=null;return null;}
 const {data,error}=await c.rpc("eter_get_my_room");
 if(error)throw error;
 snapshot.room=Array.isArray(data)?data[0]??null:data??null;
 emit();
 return snapshot.room;
}
function syncCoopRefreshTimer(roomId){
 if(snapshot.coopBattle?.status==="active"&&roomId&&!coopRefreshTimer){
  coopRefreshTimer=setInterval(()=>refreshCoopBattle(roomId).catch(setError),15000);
 }else if(snapshot.coopBattle?.status!=="active"&&coopRefreshTimer){
  clearInterval(coopRefreshTimer);coopRefreshTimer=null;
 }
}
async function watchCoopBattle(roomId){
 if(coopChannel){await coopChannel.unsubscribe();coopChannel=null}
 if(coopRefreshTimer){clearInterval(coopRefreshTimer);coopRefreshTimer=null}
 snapshot.coopBattle=null;
 if(!roomId||!client||!session?.user){emit();return null}
 await refreshCoopBattle(roomId);
 coopChannel=client.channel("eter-coop-battle-"+roomId)
  .on("postgres_changes",{event:"*",schema:"public",table:"eter_coop_battles",filter:"room_id=eq."+roomId},()=>{refreshCoopBattle(roomId).catch(setError)})
  .subscribe(status=>{if(status==="CHANNEL_ERROR"||status==="TIMED_OUT")setError("A conexão em tempo real da raid foi interrompida.")});
 syncCoopRefreshTimer(roomId);
 return snapshot.coopBattle;
}
export async function refreshCoopBattle(roomId=snapshot.room?.room_id??snapshot.room?.id){
 if(!roomId){snapshot.coopBattle=null;emit();return null}
 const c=await getClient();
 const {data,error}=await c.rpc("eter_get_coop_battle",{p_room_id:roomId});
 if(error)throw error;
 snapshot.coopBattle=data??null;
 syncCoopRefreshTimer(roomId);
 emit();return snapshot.coopBattle;
}
export async function startCoopBattle(roomId=snapshot.room?.room_id??snapshot.room?.id){
 if(!roomId)throw new Error("Entre em uma sala antes de iniciar a raid.");
 const c=await getClient();
 const {data,error}=await c.rpc("eter_start_coop_battle",{p_room_id:roomId});
 if(error)throw error;
 snapshot.coopBattle=data;syncCoopRefreshTimer(roomId);emit();return data;
}
export async function submitCoopAction(action){
 if(!snapshot.coopBattle?.id)throw new Error("Não há uma raid cooperativa ativa.");
 if(!["strike","guard"].includes(action))throw new Error("Ação cooperativa inválida.");
 const c=await getClient();
 const {data,error}=await c.rpc("eter_submit_coop_action",{p_battle_id:snapshot.coopBattle.id,p_action:action});
 if(error)throw error;
 snapshot.coopBattle=data;syncCoopRefreshTimer(snapshot.room?.room_id??snapshot.room?.id);emit();return data;
}
export async function createRoom(displayName){
 const c=await getClient();const {data,error}=await c.rpc("eter_create_room",{p_display_name:cleanName(displayName)});if(error)throw error;
 snapshot.room=Array.isArray(data)?data[0]:data;await refreshRooms();await watchCoopBattle(snapshot.room.room_id??snapshot.room.id);
 if(globalChannel)await globalChannel.track({user_id:session.user.id,display_name:cleanName(displayName),room_id:snapshot.room.room_id,online_at:new Date().toISOString()});emit();return snapshot.room;
}
export async function joinRoom(code,displayName){
 const c=await getClient();const {data,error}=await c.rpc("eter_join_room",{p_code:String(code).trim().toUpperCase(),p_display_name:cleanName(displayName)});if(error)throw error;
 snapshot.room=Array.isArray(data)?data[0]:data;await refreshRooms();await watchCoopBattle(snapshot.room.room_id??snapshot.room.id);
 if(globalChannel)await globalChannel.track({user_id:session.user.id,display_name:cleanName(displayName),room_id:snapshot.room.room_id,online_at:new Date().toISOString()});emit();return snapshot.room;
}
export async function leaveRoom(){
 if(!snapshot.room)return;const c=await getClient();const {error}=await c.rpc("eter_leave_room",{p_room_id:snapshot.room.room_id??snapshot.room.id});if(error)throw error;
 snapshot.room=null;if(coopChannel){await coopChannel.unsubscribe();coopChannel=null}if(coopRefreshTimer){clearInterval(coopRefreshTimer);coopRefreshTimer=null}snapshot.coopBattle=null;if(globalChannel)await globalChannel.track({user_id:session.user.id,display_name:cleanName(session.user.user_metadata?.display_name??session.user.email?.split("@")[0]),room_id:null,online_at:new Date().toISOString()});
 await refreshRooms();emit();
}


export async function syncPlayerSave(saveData){
 const c=await getClient();
 if(!session?.user)throw new Error("Entre na sua conta para salvar o progresso na nuvem.");
 if(!saveData||typeof saveData!=="object"||Array.isArray(saveData))throw new Error("Dados de progresso inválidos.");
 const payload=JSON.parse(JSON.stringify(saveData));
 const serialized=JSON.stringify(payload);
 if(new TextEncoder().encode(serialized).byteLength>240000)throw new Error("O progresso excede o limite seguro de armazenamento.");
 const updatedAt=new Date().toISOString();
 const {error}=await c.from("eter_player_saves").upsert({
  user_id:session.user.id,
  save_data:payload,
  schema_version:Number.isInteger(payload.schemaVersion)?payload.schemaVersion:1,
  updated_at:updatedAt
 },{onConflict:"user_id"});
 if(error)throw error;
 snapshot.error="";
 emit();
 return {updatedAt};
}

export async function loadPlayerSave(){
 const c=await getClient();
 if(!session?.user)throw new Error("Entre na sua conta para carregar o progresso da nuvem.");
 const {data,error}=await c.from("eter_player_saves")
  .select("save_data,schema_version,updated_at")
  .eq("user_id",session.user.id)
  .maybeSingle();
 if(error)throw error;
 if(!data)return null;
 if(!data.save_data||typeof data.save_data!=="object"||Array.isArray(data.save_data))throw new Error("O save da nuvem está inválido.");
 return {saveData:data.save_data,schemaVersion:data.schema_version,updatedAt:data.updated_at};
}
