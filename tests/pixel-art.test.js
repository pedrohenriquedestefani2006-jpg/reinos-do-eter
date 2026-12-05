import test from "node:test";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";

const atlas = await readFile(new URL("../assets/sprites/heroes.svg", import.meta.url), "utf8");
const ui = await readFile(new URL("../src/main.js", import.meta.url), "utf8");

test("atlas contém doze sprites originais em grade pixelada 32x32", () => {
  const symbols = [...atlas.matchAll(/<symbol id="([^"]+)" viewBox="0 0 32 32">([\\s\\S]*?)<\\/symbol>/g)];
  const ids = symbols.map(([, id]) => id);
  assert.equal(ids.length, 12);
  assert.equal(new Set(ids).size, 12);
  for (const [, id, body] of symbols) {
    assert.match(id, /^hero-/);
    assert.match(body, /<rect /);
    assert.ok((body.match(/<rect /g) ?? []).length >= 8, id + " precisa ter detalhes em pixels");
  }
});

test("cards dos heróis usam os doze sprites e mantêm fallback para os demais", () => {
  const mappingMatch = ui.match(/const HERO_SPRITES=\\{([^}]+)\\}/);
  assert.ok(mappingMatch, "mapa de sprites não encontrado na interface");
  const mappings = [...mappingMatch[1].matchAll(/(\\w+):"([^"]+)"/g)];
  assert.equal(mappings.length, 12);
  for (const [, heroId, spriteId] of mappings) {
    assert.match(atlas, new RegExp('<symbol id="' + spriteId + '"'));
    assert.ok(ui.includes(heroId + ':"' + spriteId + '"'));
  }
  assert.match(ui, /function heroArtMarkup\\(hero\\)/);
  assert.match(ui, /heroes\\.svg#\\$\\{sprite\\}/);
  assert.match(ui, /<div class="art">\\$\\{hero\\.emoji\\}<\\/div>/);
});
