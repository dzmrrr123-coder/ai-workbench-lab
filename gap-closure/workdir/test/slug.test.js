import test from "node:test";
import assert from "node:assert/strict";
import { slugify } from "../src/slug.js";

test("slug dasar: lowercase + spasi jadi dash", () => {
  assert.equal(slugify("Halo Dunia"), "halo-dunia");
});

test("slug rapikan spasi & tanda baca berlebih", () => {
  assert.equal(slugify("  Tulis  Laporan!! 2026  "), "tulis-laporan-2026");
});

test("slug strip diakritik", () => {
  assert.equal(slugify("Beli Susù Énak"), "beli-susu-enak");
});

test("slug tolak judul kosong", () => {
  assert.throws(() => slugify("   "), /non-empty string/);
});

test("slug tolak judul tanpa alfanumerik", () => {
  assert.throws(() => slugify("!!!"), /alphanumeric/);
});
