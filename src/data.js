export const HEROES=[
{id:"aqua",name:"Aqua, Deusa da Maré",emoji:"🌊",rarity:"Mítico",atk:145,hp:120,role:"Suporte",skill:"Maré Restauradora"},
{id:"lion",name:"Leoa Carmesim",emoji:"🦁",rarity:"Lendário",atk:165,hp:100,role:"Ataque",skill:"Rugido Solar"},
{id:"eclipse",name:"Guardião do Eclipse",emoji:"🌘",rarity:"Épico",atk:110,hp:145,role:"Defesa",skill:"Manto Crepuscular"},
{id:"seraph",name:"Serafim Solar",emoji:"🪽",rarity:"Lendário",atk:130,hp:130,role:"Suporte",skill:"Luz Restauradora"},
{id:"druid",name:"Druida Ancestral",emoji:"🌿",rarity:"Raro",atk:90,hp:100,role:"Suporte",skill:"Raízes Vivas"},
{id:"storm",name:"Mago da Tempestade",emoji:"⚡",rarity:"Épico",atk:125,hp:90,role:"Ataque",skill:"Raio em Cadeia"},
{id:"crimson",name:"Cavaleiro Carmesim",emoji:"🔥",rarity:"Raro",atk:105,hp:110,role:"Ataque",skill:"Corte Incandescente"},
{id:"jade",name:"Monge de Jade",emoji:"🐉",rarity:"Incomum",atk:70,hp:125,role:"Defesa",skill:"Postura do Dragão"},
{id:"ninja",name:"Ninja Fantasma",emoji:"🥷",rarity:"Épico",atk:135,hp:75,role:"Ataque",skill:"Lâmina Sombria"},
{id:"skeleton",name:"Rei Esqueleto",emoji:"💀",rarity:"Mítico",atk:180,hp:155,role:"Ataque",skill:"Exército Ósseo"},
{id:"phoenix",name:"Fênix Celestial",emoji:"🦅",rarity:"Secreto",atk:230,hp:190,role:"Suporte",skill:"Renascimento"},
{id:"golem",name:"Golem de Pedra",emoji:"🗿",rarity:"Comum",atk:45,hp:160,role:"Defesa",skill:"Punho Sísmico"}
];

const EXTRA_HERO_NAMES=["Ayla, Guardiã das Fontes","Brann, Martelo do Norte","Celia, Tecelã de Névoa","Darian, Lança Verde","Eira, Oráculo Lunar","Fen, Caçador de Ruínas","Galen, Escudo de Bronze","Hana, Dançarina das Folhas","Ivar, Vigia das Montanhas","Juno, Arqueira do Vale","Kael, Aprendiz Rúnico","Liora, Curandeira do Bosque","Marek, Duelista Errante","Nara, Voz dos Rios","Orin, Ferreiro das Estrelas","Petra, Sentinela de Cristal","Quin, Batedor das Dunas","Rhea, Sacerdotisa das Marés","Soren, Lobo Cinzento","Talia, Guardiã das Abelhas","Ulric, Cavaleiro do Carvalho","Vanya, Feiticeira do Gelo","Wren, Mensageiro Alado","Xara, Espadachim Rubra","Yuri, Monge do Trovão","Zarek, Corsário Abissal","Aeris, Cantora dos Ventos","Borin, Quebra-Muralhas","Cindra, Bruxa das Brasas","Delya, Dançarina das Sombras","Eron, Lanceiro Solar","Fiora, Dama das Rosas","Grom, Guardião de Granito","Helia, Sacerdotisa Dourada","Ione, Caçadora de Espíritos","Jarek, Carrasco do Pântano","Kira, Lâmina da Aurora","Lukan, Domador de Feras","Mira, Ilusionista Azul","Nox, Vigia do Crepúsculo","Odel, Druida das Cinzas","Pyria, Fênix Menor","Rurik, Rei sem Trono","Syl, Arqueira Espectral","Toren, Guardião do Portal","Uma, Alquimista Verde","Vex, Ladino Carmesim","Walda, Mãe das Raízes","Yara, Oráculo das Conchas","Zion, Cavaleiro do Vento","Arden, Senhor das Tempestades","Belora, Rainha das Geadas","Caelum, Arauto Celeste","Draz, General Dracônico","Evelune, Dama do Eclipse","Falkor, Dragão de Prata","Griselda, Bruxa do Abismo","Hadrian, Rei de Ferro","Isolde, Lâmina Estelar","Jin, Mestre dos Sete Selos","Kassia, Imperatriz das Chamas","Lazhar, Profeta das Areias","Maelis, Rainha das Marés","Nerion, Leviatã Desperto","Oriana, Deusa das Flores","Pyrrhus, Titã Vulcânico","Quorra, Senhora dos Raios","Ravena, Soberana Noturna","Solenne, Anjo do Alvorecer","Thalos, Colosso do Mar","Umbra, Devoradora de Luz","Vaelor, Dragão do Vazio","Wystan, Rei das Tempestades","Xyra, Imperatriz Astral","Ysolde, Guardiã do Tempo","Zephar, Senhor dos Ventos","Atheon, Primeiro Guardião","Nymera, Coração do Éter","Orynth, Último dos Deuses","Seraphyne, Estrela Imortal","Vhalor, Rei do Nada","Elyndra, Origem dos Mundos","Kaorith, Dragão Primordial","Azharel, Soberano do Infinito","Vaelith, Guardião do Primeiro Sol","Morganna, Tecelã do Destino","Eryndor, Coração das Estrelas","Zorath, Abismo Encarnado"];
const EXTRA_RARITY=(i)=>i<20?"Comum":i<38?"Incomum":i<54?"Raro":i<68?"Épico":i<80?"Lendário":i<86?"Mítico":"Secreto";
const EXTRA_EMOJI=["🪄","🛡️","🌙","🏹","❄️","🔥","⚔️","🌿","🐺","✨","🐲","💠"];
const EXTRA_HEROES=EXTRA_HERO_NAMES.map((name,i)=>{const rarity=EXTRA_RARITY(i);const tier=["Comum","Incomum","Raro","Épico","Lendário","Mítico","Secreto"].indexOf(rarity);const roles=["Ataque","Defesa","Suporte"];return {id:"eter-"+String(i+13).padStart(3,"0"),name,emoji:EXTRA_EMOJI[i%EXTRA_EMOJI.length],rarity,atk:45+tier*28+(i%7)*4,hp:70+tier*31+((i*3)%9)*5,role:roles[i%3],skill:["Golpe Rúnico","Barreira Astral","Pulso Elemental","Lança do Destino","Cântico Restaurador","Vórtice Arcano"][i%6]};});
HEROES.push(...EXTRA_HEROES);
HEROES.forEach((hero,index)=>{hero.skillType=["strike","weaken","drain","focus"][index%4]});
export const RARITIES=[["Comum",48],["Incomum",25],["Raro",15],["Épico",8],["Lendário",3],["Mítico",.9],["Secreto",.1]];
export const ENEMIES=[{name:"Lobo do Crepúsculo",emoji:"🐺",hp:100,atk:9},{name:"Cavaleiro Oco",emoji:"🛡️",hp:180,atk:15},{name:"Bruxa das Cinzas",emoji:"🧙",hp:280,atk:22},{name:"Dragão de Wisteria",emoji:"🐉",hp:480,atk:30}];

export const PETS=[
{id:"wisp",name:"Fagulha Etérea",emoji:"✨",rarity:"Comum",atk:4,hp:8,damageBonus:0.04,damageReduction:0,passive:"Aumenta o dano da equipe em 4%."},
{id:"moss",name:"Limo Guardião",emoji:"🐢",rarity:"Incomum",atk:2,hp:22,damageBonus:0,damageReduction:0.05,passive:"Reduz o dano recebido em 5%."},
{id:"fox",name:"Raposa Astral",emoji:"🦊",rarity:"Raro",atk:12,hp:10,damageBonus:0.08,damageReduction:0,passive:"Aumenta o dano da equipe em 8%."},
{id:"owl",name:"Coruja Oracular",emoji:"🦉",rarity:"Épico",atk:8,hp:18,damageBonus:0.03,damageReduction:0.03,passive:"Aumenta o dano e reduz o dano recebido em 3%."},
{id:"drake",name:"Draco Rubro",emoji:"🐲",rarity:"Lendário",atk:22,hp:14,damageBonus:0.14,damageReduction:0,passive:"Aumenta o dano da equipe em 14%."},
{id:"celestial",name:"Cervo Celestial",emoji:"🦌",rarity:"Mítico",atk:14,hp:30,damageBonus:0,damageReduction:0.12,passive:"Reduz o dano recebido em 12%."},
{id:"voidling",name:"Filhote do Vazio",emoji:"👾",rarity:"Secreto",atk:30,hp:24,damageBonus:0.18,damageReduction:0.05,passive:"Aumenta o dano em 18% e reduz dano recebido em 5%."}
];