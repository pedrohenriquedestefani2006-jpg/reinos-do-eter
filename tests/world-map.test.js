import test from "node:test";
import assert from "node:assert/strict";
import {renderWorldMap} from "../src/world-map.js";

const enemies=Array.from({length:12},(_,i)=>({name:"Guardião "+(i+1),hp:100+i,atk:10+i}));
const chapters=[
 {name:"As Brumas de Wisteria",subtitle:"O santuário esquecido"},
 {name:"O Reino das Cinzas",subtitle:"A coroa em chamas"},
 {name:"O Abismo do Éter",subtitle:"O último selo"}
];

test("mapa apresenta os 12 encontros da campanha",()=>{
 const html=renderWorldMap({stage:1,enemies,chapters});
 for(let i=1;i<=12;i++)assert.match(html,new RegExp("FASE "+String(i).padStart(2,"0")));
 assert.equal((html.match(/class="map-node /g)||[]).length,12);
});

test("somente a fase atual inicia combate; fases futuras ficam bloqueadas",()=>{
 const html=renderWorldMap({stage:5,enemies,chapters});
 assert.equal((html.match(/data-fight="story"/g)||[]).length,2);
 assert.match(html,/FASE 05/);
 assert.match(html,/aria-label="Fase 6: Guardião 6, bloqueada"/);
 assert.match(html,/aria-label="Fase 4: Guardião 4, concluída"/);
});

test("mapa preserva a rota e os três capítulos",()=>{
 const html=renderWorldMap({stage:9,enemies,chapters});
 assert.match(html,/eter-overworld\.svg/);
 assert.match(html,/overworld-route/);
 for(const chapter of chapters)assert.ok(html.includes(chapter.name));
});

test("campanha concluída não oferece iniciar fase",()=>{
 const html=renderWorldMap({stage:13,enemies,chapters});
 assert.match(html,/A campanha principal foi concluída/);
 assert.equal((html.match(/data-fight="story"/g)||[]).length,0);
 assert.match(html,/map-complete/);
});
