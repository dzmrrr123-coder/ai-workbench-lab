import test from "node:test";
import assert from "node:assert/strict";
import { formatIndoDate } from "../src/indo-date.js";

test("format tanggal standar", () => {
  assert.equal(formatIndoDate("2026-10-01"), "1 Oktober 2026");
});

test("format tanpa nol di depan & semua bulan", () => {
  assert.equal(formatIndoDate("2026-01-05"), "5 Januari 2026");
  assert.equal(formatIndoDate("2026-08-17"), "17 Agustus 2026");
  assert.equal(formatIndoDate("2026-02-28"), "28 Februari 2026");
});

test("tanggal kabisat valid", () => {
  assert.equal(formatIndoDate("2024-02-29"), "29 Februari 2024");
});

test("tolak format salah", () => {
  assert.throws(() => formatIndoDate("01-10-2026"), /YYYY-MM-DD/);
  assert.throws(() => formatIndoDate("2026/10/01"), /YYYY-MM-DD/);
});

test("tolak tanggal kalender fiktif", () => {
  assert.throws(() => formatIndoDate("2026-02-30"), /invalid calendar date/);
  assert.throws(() => formatIndoDate("2026-13-01"), /invalid month/);
  assert.throws(() => formatIndoDate("2023-02-29"), /invalid calendar date/);
});
