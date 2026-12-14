#!/usr/bin/env node
// Tests for the logic of Gladsheim Desktop that does not need Plasma:
// the sun times (contents/code/solar.js) and the palette table
// (contents/code/palettes.js). Run from the repo root:
//
//   node tests/desktop-logic-test.js
//
// The QML files need Plasma; they are checked with qmllint (see docs/desktop-wallpaper.md).
"use strict";
const assert = require("assert");
const fs = require("fs");
const path = require("path");
const vm = require("vm");

const CODE = path.join(__dirname, "..", "wallpaper", "org.gladsheim.desktop", "contents", "code");

// The .pragma line is QML-only; drop it and evaluate the file in its own context.
function load(name) {
    const src = fs.readFileSync(path.join(CODE, name), "utf8").replace(/^\.pragma.*$/m, "");
    const ctx = {};
    vm.runInNewContext(src, ctx, { filename: name });
    return ctx;
}

const solar = load("solar.js");
const palettes = load("palettes.js");

const tests = [];
const test = (name, fn) => tests.push({ name, fn });

// Local calendar dates, so the tests give the same answer in any time zone.
const hoursUtc = (d) => d.getUTCHours() + d.getUTCMinutes() / 60;
const inWindow = (d, fromH, toH) => hoursUtc(d) >= fromH && hoursUtc(d) <= toH;

test("Vienna, midsummer: sunrise about 02:54 UTC, sunset about 18:58 UTC", () => {
    const s = solar.sunTimes(new Date(2026, 5, 21, 12), 48.21, 16.37);
    assert.ok(inWindow(s.rise, 2.75, 3.05), `rise ${s.rise.toISOString()}`);
    assert.ok(inWindow(s.set, 18.8, 19.1), `set ${s.set.toISOString()}`);
    assert.strictEqual(s.polar, null);
});

test("Vienna, midwinter: sunrise about 06:42 UTC, sunset about 15:02 UTC", () => {
    const s = solar.sunTimes(new Date(2026, 11, 21, 12), 48.21, 16.37);
    assert.ok(inWindow(s.rise, 6.55, 6.85), `rise ${s.rise.toISOString()}`);
    assert.ok(inWindow(s.set, 14.9, 15.2), `set ${s.set.toISOString()}`);
});

test("Equator at the equinox: about 12 hours of daylight", () => {
    const s = solar.sunTimes(new Date(2026, 2, 20, 12), 0, 0);
    const hours = (s.set - s.rise) / 3600000;
    assert.ok(Math.abs(hours - 12.1) < 0.15, `day length ${hours}`);
});

test("Tromsø: polar night in December, midnight sun in June", () => {
    const dec = solar.sunTimes(new Date(2026, 11, 21, 12), 69.65, 18.96);
    const jun = solar.sunTimes(new Date(2026, 5, 21, 12), 69.65, 18.96);
    assert.strictEqual(dec.polar, "night");
    assert.strictEqual(dec.rise, null);
    assert.strictEqual(jun.polar, "day");
    assert.strictEqual(jun.set, null);
    assert.strictEqual(solar.isNight(new Date(2026, 11, 21, 12), dec), true);
    assert.strictEqual(solar.isNight(new Date(2026, 5, 21, 0), jun), false);
});

test("isNight: dark just before sunrise and just after sunset, light between", () => {
    const when = new Date(2026, 5, 21, 12);
    const s = solar.sunTimes(when, 48.21, 16.37);
    const minute = 60000;
    assert.strictEqual(solar.isNight(new Date(s.rise.getTime() - minute), s), true);
    assert.strictEqual(solar.isNight(new Date(s.rise.getTime() + minute), s), false);
    assert.strictEqual(solar.isNight(new Date(s.set.getTime() - minute), s), false);
    assert.strictEqual(solar.isNight(new Date(s.set.getTime() + minute), s), true);
});

test("sunrise is before sunset on every day of the year (Vienna)", () => {
    for (let day = 1; day <= 365; day += 7) {
        const d = new Date(2026, 0, day, 12);
        const s = solar.sunTimes(d, 48.21, 16.37);
        assert.ok(s.rise < s.set, `day ${day}`);
    }
});

test("palettes: seven slugs in the cycle order, each with a valid accent per mode", () => {
    assert.deepStrictEqual(Array.from(palettes.SLUGS),
        ["gladsheim", "ember", "moss", "glacier", "bloodmoon", "copper", "aurora"]);
    assert.strictEqual(palettes.PALETTES.length, 7);
    for (const p of palettes.PALETTES) {
        assert.ok(palettes.SLUGS.includes(p.slug), p.slug);
        assert.match(p.accentDark, /^#[0-9A-Fa-f]{6}$/);
        assert.match(p.accentLight, /^#[0-9A-Fa-f]{6}$/);
    }
});

test("palettes: find() returns the entry, null for an unknown slug", () => {
    assert.strictEqual(palettes.find("ember").accentDark, "#F97316");
    assert.strictEqual(palettes.find("nope"), null);
    assert.strictEqual(palettes.DEFAULT_SLUG, "gladsheim");
});

let failed = 0;
for (const t of tests) {
    try {
        t.fn();
        console.log(`ok   ${t.name}`);
    } catch (err) {
        failed += 1;
        console.log(`FAIL ${t.name}\n     ${err.message}`);
    }
}
console.log(`\n${tests.length - failed} of ${tests.length} passed`);
process.exit(failed ? 1 : 0);
