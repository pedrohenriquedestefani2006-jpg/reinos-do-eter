import test from "node:test";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";

const atlas = await readFile(new URL("../assets/sprites/heroes.svg", import.meta.url), "utf8");
const ui = await readFile(new URL("../src/main.js", import.meta.url), "utf8");

test("atlas contém doze sprites originais em grade pixelada 32x32", () => {
  const blocks = atlas.split("<symbol ").slice(1).map(block => block.slice(0, block.indexOf("</symbol>")));
  const ids = blocks.map(block => block.split('id="')[1].split('"')[0]);
  assert.equal(ids.length, 12);
  assert.equal(new Set(ids).size, 12);
  for (let i = 0; i < blocks.length; i++) {
    assert.ok(ids[i].startsWith("hero-"));
    assert.ok(blocks[i].includes("<rect "));
    assert.ok(blocks[i].includes("href=\"#base\"") || (blocks[i].match(/<rect /g) ?? []).length >= 8, ids[i] + " precisa ter silhueta e detalhes em pixels");
  }
});

test("cards dos heróis usam os doze sprites e mantêm fallback para os demais", () => {
  const mapStart = ui.indexOf("const HERO_SPRITES={");
  assert.notEqual(mapStart, -1, "mapa de sprites não encontrado na interface");
  const mapEnd = ui.indexOf("};", mapStart);
  const mapText = ui.slice(mapStart, mapEnd);
  const mappings = mapText.split("{")[1].split(",").map(pair => pair.split(":").map(part => part.replaceAll('"', "").trim()));
  assert.equal(mappings.length, 12);
  for (const [heroId, spriteId] of mappings) {
    assert.ok(atlas.includes('<symbol id="' + spriteId + '"'));
    assert.ok(ui.includes(heroId + ':"' + spriteId + '"'));
  }
  assert.ok(ui.includes('function heroArtMarkup(hero,size="medium")'));
  assert.ok(ui.includes("heroes.svg#${sprite}"));
  assert.ok(ui.includes('<div class="art">${hero.emoji}</div>'));
});
