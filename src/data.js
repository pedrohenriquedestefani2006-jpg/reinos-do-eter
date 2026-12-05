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
const PASSIVE_DEFS=[
 {type:"vanguard",name:"Fúria do Éter",description:"Aumenta o dano causado pela equipe."},
 {type:"bulwark",name:"Muralha Ancestral",description:"Reduz o dano recebido pela equipe."},
 {type:"renewal",name:"Pulso Vital",description:"Recupera integridade após cada turno."},
 {type:"fortune",name:"Bênção da Fortuna",description:"Aumenta o ouro recebido nas vitórias."}
];
HEROES.forEach((hero,index)=>{
 const rarityTier=["Comum","Incomum","Raro","Épico","Lendário","Mítico","Secreto"].indexOf(hero.rarity);
 hero.skillType=["strike","weaken","drain","focus","heal","guard","execute"][index%7];
 hero.skillPower=Number((.55+Math.max(0,rarityTier)*.09).toFixed(2));
 const skillDescriptions={strike:"Causa dano direto escalado pela raridade.",weaken:"Reduz o dano do próximo ataque inimigo.",drain:"Causa dano e converte parte dele em cura.",focus:"Fortalece o próximo ataque da equipe.",heal:"Recupera a integridade de toda a equipe.",guard:"Cria uma barreira contra o próximo golpe.",execute:"Causa dano elevado e bônus contra inimigos enfraquecidos."};
 if(hero.id==="storm"){hero.skillType="freeze";hero.skillDescription="Causa dano e congela inimigos comuns, impedindo seu próximo contra-ataque. Chefes resistem."}
 if(hero.id==="crimson"){hero.skillType="bleed";hero.skillDescription="Causa dano e provoca sangramento por 3 turnos (2 contra chefes)."}
 hero.skillDescription=hero.skillDescription??skillDescriptions[hero.skillType];
 const passive=PASSIVE_DEFS[index%PASSIVE_DEFS.length];
 hero.passiveType=passive.type;hero.passiveName=passive.name;
 hero.passivePower=Number((.02+Math.max(0,rarityTier)*.008).toFixed(3));
 hero.passiveDescription=passive.type==="vanguard"?passive.description+" +"+Math.round(hero.passivePower*100)+"%":passive.type==="bulwark"?passive.description+" "+Math.round(hero.passivePower*100)+"%":passive.type==="renewal"?passive.description+" "+Math.max(1,Math.round(hero.passivePower*40))+"% por turno":"+"+Math.round(hero.passivePower*100)+"% de ouro nas vitórias";
});
export const RARITIES=[["Comum",48],["Incomum",25],["Raro",15],["Épico",8],["Lendário",3],["Mítico",.9],["Secreto",.1]];
export const CHAPTERS=[
 {name:"As Brumas de Wisteria",subtitle:"O santuário esquecido",description:"Uma névoa antiga cobre as aldeias. Descubra quem despertou os guardiões adormecidos."},
 {name:"O Reino das Cinzas",subtitle:"A coroa em chamas",description:"Atravesse fortalezas destruídas e enfrente os generais que servem à chama eterna."},
 {name:"O Abismo do Éter",subtitle:"O último selo",description:"A realidade se rompe. Reúna sua equipe para enfrentar as entidades além do véu."}
];
export const ENEMIES=[
 {name:"Lobo do Crepúsculo",emoji:"🐺",hp:100,atk:9},
 {name:"Cavaleiro Oco",emoji:"🛡️",hp:200,atk:14},
 {name:"Bruxa das Cinzas",emoji:"🧙",hp:330,atk:20},
 {name:"Dragão de Wisteria",emoji:"🐉",hp:500,atk:27},
 {name:"Sentinela das Cinzas",emoji:"🔥",hp:700,atk:35},
 {name:"Aracnídea Carmesim",emoji:"🕷️",hp:930,atk:44},
 {name:"Colosso de Cristal",emoji:"💎",hp:1200,atk:54},
 {name:"Guardião Abissal",emoji:"🦑",hp:1500,atk:65},
 {name:"Rainha das Geadas",emoji:"❄️",hp:1850,atk:77},
 {name:"Leviatã Sombrio",emoji:"🌊",hp:2250,atk:90},
 {name:"Arauto do Vazio",emoji:"👁️",hp:2700,atk:104},
 {name:"Orynth, Último dos Deuses",emoji:"🌌",hp:3200,atk:120}
];

export const PETS=[
{id:"wisp",name:"Fagulha Etérea",emoji:"✨",rarity:"Comum",atk:4,hp:8,damageBonus:0.04,damageReduction:0,skillName:"Chama Etérea",skillType:"blast",skillPower:1.1,skillDescription:"Dispara uma chama que causa 110% do poder da equipe.",passive:"Aumenta o dano da equipe em 4%."},
{id:"moss",name:"Limo Guardião",emoji:"🐢",rarity:"Incomum",atk:2,hp:22,damageBonus:0,damageReduction:0.05,skillName:"Casulo Protetor",skillType:"guard",skillPower:0.65,skillDescription:"Reduz em 65% o próximo ataque recebido.",passive:"Reduz o dano recebido em 5%."},
{id:"fox",name:"Raposa Astral",emoji:"🦊",rarity:"Raro",atk:12,hp:10,damageBonus:0.08,damageReduction:0,skillName:"Instinto Astral",skillType:"focus",skillPower:0.6,skillDescription:"Fortalece o próximo ataque em 60%.",passive:"Aumenta o dano da equipe em 8%."},
{id:"owl",name:"Coruja Oracular",emoji:"🦉",rarity:"Épico",atk:8,hp:18,damageBonus:0.03,damageReduction:0.03,skillName:"Presságio",skillType:"weaken",skillPower:0.4,skillDescription:"Enfraquece o inimigo e reduz seu próximo ataque em 40%.",passive:"Aumenta o dano e reduz o dano recebido em 3%."},
{id:"drake",name:"Draco Rubro",emoji:"🐲",rarity:"Lendário",atk:22,hp:14,damageBonus:0.14,damageReduction:0,skillName:"Devorar Essência",skillType:"siphon",skillPower:1.5,skillDescription:"Causa 150% do poder da equipe em dano e recupera até 35% da integridade.",passive:"Aumenta o dano da equipe em 14%."},
{id:"celestial",name:"Cervo Celestial",emoji:"🦌",rarity:"Mítico",atk:14,hp:30,damageBonus:0,damageReduction:0.12,skillName:"Bênção Celestial",skillType:"heal",skillPower:45,skillDescription:"Recupera até 45% da integridade da equipe.",passive:"Reduz o dano recebido em 12%."},
{id:"voidling",name:"Filhote do Vazio",emoji:"👾",rarity:"Secreto",atk:30,hp:24,damageBonus:0.18,damageReduction:0.05,skillName:"Ruptura do Vazio",skillType:"void",skillPower:0.85,skillDescription:"Causa 85% do poder da equipe e enfraquece o próximo ataque inimigo.",passive:"Aumenta o dano em 18% e reduz dano recebido em 5%."}
];
export const EQUIPMENT=[
{id:"iron-sword",name:"Lâmina de Ferro",slot:"weapon",rarity:"Comum",atk:12,hp:0,cost:180,emoji:"⚔️",description:"+12 ATQ"},
{id:"ember-blade",name:"Espada das Brasas",slot:"weapon",rarity:"Raro",atk:28,hp:0,cost:650,emoji:"🔥",description:"+28 ATQ"},
{id:"astral-edge",name:"Fio Astral",slot:"weapon",rarity:"Épico",atk:48,hp:0,cost:1400,emoji:"✨",description:"+48 ATQ"},
{id:"traveler-mail",name:"Cota do Viajante",slot:"armor",rarity:"Comum",atk:0,hp:35,cost:180,emoji:"🛡️",description:"+35 PV"},
{id:"bastion-plate",name:"Armadura do Bastião",slot:"armor",rarity:"Raro",atk:0,hp:85,cost:650,emoji:"🏰",description:"+85 PV"},
{id:"celestial-aegis",name:"Égide Celestial",slot:"armor",rarity:"Épico",atk:0,hp:140,cost:1400,emoji:"💠",description:"+140 PV"},
{id:"lucky-charm",name:"Amuleto da Fortuna",slot:"relic",rarity:"Incomum",atk:8,hp:18,cost:350,emoji:"🍀",description:"+8 ATQ · +18 PV"},
{id:"moon-sigil",name:"Selo Lunar",slot:"relic",rarity:"Raro",atk:18,hp:35,cost:850,emoji:"🌙",description:"+18 ATQ · +35 PV"},
{id:"void-core",name:"Núcleo do Vazio",slot:"relic",rarity:"Lendário",atk:38,hp:65,cost:2200,emoji:"🔮",description:"+38 ATQ · +65 PV"}
];

export const BOSSES=[
 {id:"elder-dragon",name:"Dragão Ancião",emoji:"🐉",hp:1500,atk:42,goldMultiplier:2.2,gems:75,essence:5,description:"O antigo soberano das chamas protege o primeiro selo."},
 {id:"void-matriarch",name:"Matriarca do Vazio",emoji:"🕷️",hp:2600,atk:62,goldMultiplier:2.8,gems:110,essence:8,description:"Uma entidade que tece pesadelos entre as dimensões."},
 {id:"orynth",name:"Orynth, Último dos Deuses",emoji:"🌌",hp:4200,atk:88,goldMultiplier:3.5,gems:160,essence:12,description:"A divindade esquecida que ameaça apagar os reinos."}
];

export const WORLD_BOSS={
 id:"rift-colossus",
 name:"Colosso da Fenda",
 emoji:"🗿",
 description:"Uma criatura ancestral que emerge da fratura entre os reinos. Cada tentativa deixa uma marca no seu recorde.",
 hpMultiplier:3.2,
 attackMultiplier:.018
};

