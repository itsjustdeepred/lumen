const vm = require('vm'),
  fs = require('fs'),
  assert = require('node:assert/strict');
let now = 0,
  id = 0,
  intervals = new Map(),
  timeouts = new Map();
const src = fs.readFileSync('shard/lumen/home.js', 'utf8');
const tile = {
  classList: {
    toggle(k, v) {
      this[k] = v;
    },
  },
  label: { style: {} },
  querySelector() {
    return this.label;
  },
};
let calls = 0;
const c = {
  window: { location: { search: '' } },
  api: () => Promise.resolve(),
  Date: { now: () => now },
  setInterval(f) {
    intervals.set(++id, f);
    return id;
  },
  clearInterval(i) {
    intervals.delete(i);
  },
  setTimeout(f, d) {
    timeouts.set(++id, { f, t: now + d });
    return id;
  },
  clearTimeout(i) {
    timeouts.delete(i);
  },
  S: { idle: false, state: { radio: { bufferSeconds: 10, stations: [{ url: 'demo' }, { url: 'two' }] } } },
  LANG: 'de',
  L: { R: { setUrl: '', gone: '', first: '', forgot: '', blocked: '', blockedOk: '', short: () => '' } },
  toast: () => {},
  $: () => ({}),
  document: { querySelectorAll: () => [tile] },
  Audio: class {
    constructor() {
      this.paused = true;
      this.currentTime = 0;
      this.readyState = 3;
      this.end = 0;
      this.buffered = { length: 1, start: () => 0, end: () => this.end };
    }
    pause() {
      this.paused = true;
    }
    load() {}
    removeAttribute() {}
    play() {
      calls++;
      this.paused = false;
      this.onplaying();
    }
  },
};
function advance(n = 1) {
  while (n--) {
    now += 250;
    for (let f of [...intervals.values()]) f();
    for (let [k, v] of timeouts)
      if (now >= v.t) {
        timeouts.delete(k);
        v.f();
      }
  }
}
vm.runInNewContext(src.slice(src.indexOf('var player = null'), src.indexOf('function radioRow(')), c);
c.tune(0);
let a = c.player.audio;
a.end = 2.2;
advance();
assert.equal(tile.label.textContent, '22%');
advance(6);
assert.equal(tile.label.textContent, '…');
advance(14);
assert.equal(calls, 1);
advance(12);
assert(!tile.classList.playing);
a.currentTime = 3;
advance();
assert(!c.player.ready);
a.currentTime += 0.25;
advance();
assert(!c.player.ready);
a.currentTime += 0.25;
advance();
assert(c.player.ready);
assert.equal(tile.label.textContent, 'LIVE');
advance(6);
assert(!c.player.ready);
a.currentTime += 0.5;
advance();
a.currentTime += 0.25;
advance();
assert(c.player.ready);
a.onwaiting();
assert(!c.player.ready);
a.end = a.currentTime + 11;
advance();
assert.equal(calls, 2);
assert(!c.player.ready);
c.tune(1);
a.onplaying();
assert(!c.player.ready);
c.stopRadio();
assert.equal(intervals.size, 0);
c.S.state.radio.bufferSeconds = 0;
c.tune(0);
assert.equal(calls, 3);
assert(!c.player.ready);
advance(81);
assert(!c.player);
assert.equal(intervals.size, 0);
console.log(
  'PASS 22%, fallback, early playing, time jump, LIVE, stall, recovery, refill, switching, zero, timeout',
);
c.S.state.radio.bufferSeconds = 10;
c.S.state.radio.strictBuffer = true;
c.tune(0);
c.player.audio.end = 2.2;
advance(28);
assert(c.player);
assert.equal(calls, 3);
advance(60);
assert(!c.player);
assert.equal(calls, 3);
console.log('PASS strict buffer refuses short preload');
