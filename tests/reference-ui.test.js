import test from "node:test";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";

const root = new URL("../", import.meta.url);
const read = path => readFile(new URL(path, root), "utf8");
const [ui, css, heroAtlas, petAtlas, enemyAtlas, gearAtlas, scene] = await Promise.all([
  read("src/main.js"), read("styles.css"), read("assets/sprites/heroes.svg"),
  read("assets/sprites/pets.svg"), read("assets/sprites/monsters.svg"),
  read("assets/sprites/equipment.svg"), read("assets/scenes/wisteria-sanctuary.svg")
]);

test("home hub links story, tower, summon and boss systems without replacing Tower of Infinity", () => {
  assert.match(ui, /function renderHome\(\)/);
  assert.match(ui, /data-go="story"/);
  assert.match(ui, /data-go="tower"/);
  assert.match(ui, /data-go="summon"/);
  assert.match(ui, /data-go="boss"/);
  assert.match(ui, /if\(page==="tower"\)/);
  assert.match(ui, /data-fight="tower"/);
});

test("hero archive includes four team slots, searchable catalogue, rarity filters and a selected detail panel", () => {
  assert.match(ui, /function renderHeroArchive\(\)/);
  assert.match(ui, /data-select-hero=/);
  assert.match(ui, /id="hero-search"/);
  assert.match(ui, /data-hero-filter=/);
  assert.match(ui, /data-equip=/);
  assert.match(ui, /data-upgrade=/);
  assert.match(ui, /HEROES\.length/);
  assert.match(heroAtlas, /id="hero-phoenix"/);
});

test("summon screen exposes x1, x10, rarity odds and the existing pity counter", () => {
  assert.match(ui, /function renderSummon\(\)/);
  assert.match(ui, /data-summon="1"/);
  assert.match(ui, /data-summon="10"/);
  assert.match(ui, /GARANTIA MÍTICA OU SUPERIOR/);
  assert.match(ui, /"Secreto","0,1%"/);
});

test("pet collection uses unique pixel sprites while preserving unlock, equip, training and evolution actions", () => {
  assert.match(ui, /function renderPets\(\)/);
  for (const action of ["data-pet-unlock", "data-pet-equip", "data-pet-level", "data-pet-evolve"]) assert.ok(ui.includes(action));
  const petIds = [...petAtlas.matchAll(/<symbol id="(pet-[^"]+)"/g)].map(x => x[1]);
  assert.equal(petIds.length, 7);
});

test("enemy, boss and equipment icon atlases contain unique authored symbols", () => {
  const enemies = [...enemyAtlas.matchAll(/<symbol id="([^"]+)"/g)].map(x => x[1]);
  const gear = [...gearAtlas.matchAll(/<symbol id="([^"]+)"/g)].map(x => x[1]);
  assert.equal(enemies.length, 15);
  assert.equal(new Set(enemies).size, 15);
  assert.equal(gear.length, 9);
  assert.equal(new Set(gear).size, 9);
  assert.match(ui, /function enemyArtMarkup\(/);
  assert.match(ui, /function equipmentArtMarkup\(/);
});

test("Wisteria world scene and reference-grade visual components are integrated", () => {
  assert.match(scene, /Santuário de Wisteria/);
  assert.match(ui, /wisteria-sanctuary\.svg/);
  for (const cls of ["home-hero", "hero-browser", "hero-detail", "summon-feature", "pet-grid", "tower-feature"]) assert.ok(css.includes("." + cls), cls + " style missing");
});
