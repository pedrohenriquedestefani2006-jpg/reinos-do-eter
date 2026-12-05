import test from "node:test";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {HEROES} from "../src/data.js";

const atlas = await readFile(new URL("../assets/sprites/heroes.svg", import.meta.url), "utf8");
const ui = await readFile(new URL("../src/main.js", import.meta.url), "utf8");

test("atlas contém sprites pixel art para todos os cem heróis", () => {
  const ids = [...atlas.matchAll(/<symbol id="([^"]+)"/g)].map(match => match[1]);
  assert.equal(HEROES.length, 100);
  assert.equal(ids.length, 100);
  assert.equal(new Set(ids).size, 100);
  for (const hero of HEROES) {
    const sprite = "hero-" + hero.id;
    assert.ok(ids.includes(sprite), "sprite ausente para " + hero.name);
    const symbol = atlas.slice(atlas.indexOf('<symbol id="' + sprite + '"'), atlas.indexOf("</symbol>", atlas.indexOf('<symbol id="' + sprite + '"')));
    assert.ok((symbol.match(/<rect /g) ?? []).length >= 8 || symbol.includes('href="#base"'), sprite + " precisa ter silhueta e detalhes em pixels");
  }
});

test("a interface mapeia os cem heróis para o atlas, sem fallback de emoji", () => {
  const mapStart = ui.indexOf("const HERO_SPRITES={");
  assert.notEqual(mapStart, -1);
  const mapEnd = ui.indexOf("};", mapStart);
  const mapText = ui.slice(mapStart, mapEnd);
  const mappings = [...mapText.matchAll(/(?:"([a-z0-9-]+)"|([a-z0-9-]+)):"(hero-[a-z0-9-]+)"/g)];
  assert.equal(mappings.length, 100);
  for (const [, quotedId, plainId, spriteId] of mappings) {
    const heroId = quotedId || plainId;
    assert.ok(atlas.includes('<symbol id="' + spriteId + '"'));
    assert.ok(HEROES.some(hero => hero.id === heroId));
  }
  assert.ok(ui.includes('function heroArtMarkup(hero,size="medium")'));
  assert.ok(ui.includes("heroes.svg#'+sprite+"));
  assert.ok(!ui.includes("emoji-art '+size+'"));
});
