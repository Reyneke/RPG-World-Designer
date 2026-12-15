// Extrahiert die "Influence"-Themen aus assets/pdf/PathFinder2Sided.doc.pdf
// und schreibt sie als `themes`-Feld in assets/data/cards.json (tarotDeck.cards).
//
// Hintergrund: Die PDF ist RC4-verschlüsselt (Standard-Sicherheits-Handler).
// Dieses Skript entschlüsselt die Inhaltsstreams, dekodiert FlateDecode/
// RunLengthDecode und liest die Textoperatoren (Tj) aus. Es verwendet nur
// Node-Standardmodule (fs, zlib, crypto) und hat keine externen Abhängigkeiten.
//
// Aufruf:  node tool/extract_tarot_themes.mjs

import { readFileSync, writeFileSync } from 'node:fs';
import { inflateSync } from 'node:zlib';
import { createHash } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = join(__dirname, '..');
const pdfPath = join(root, 'assets', 'pdf', 'PathFinder2Sided.doc.pdf');
const jsonPath = join(root, 'assets', 'data', 'cards.json');

// ---------------------------------------------------------------------------
// PDF-Dekodierung
// ---------------------------------------------------------------------------

function onlyHex(text) {
  let out = '';
  for (const ch of text) {
    if ((ch >= '0' && ch <= '9') || (ch >= 'A' && ch <= 'F') || (ch >= 'a' && ch <= 'f')) {
      out += ch;
    }
  }
  return out;
}

function rc4(key, data) {
  const S = [];
  for (let i = 0; i < 256; i++) S[i] = i;
  let j = 0;
  for (let i = 0; i < 256; i++) {
    j = (j + S[i] + key[i % key.length]) & 255;
    const t = S[i];
    S[i] = S[j];
    S[j] = t;
  }
  let i = 0;
  j = 0;
  const out = Buffer.from(data);
  for (let k = 0; k < out.length; k++) {
    i = (i + 1) & 255;
    j = (j + S[i]) & 255;
    const t = S[i];
    S[i] = S[j];
    S[j] = t;
    out[k] ^= S[(S[i] + S[j]) & 255];
  }
  return out;
}

function runLengthDecode(data) {
  const out = [];
  let i = 0;
  while (i < data.length) {
    const b = data[i++];
    if (b === 128) break;
    if (b < 128) {
      for (let k = 0; k <= b; k++) out.push(data[i++]);
    } else {
      const c = data[i++];
      for (let k = 0; k < 257 - b; k++) out.push(c);
    }
  }
  return Buffer.from(out);
}

function alnum(text) {
  let out = '';
  for (const ch of text) {
    if ((ch >= 'A' && ch <= 'Z') || (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9')) {
      out += ch;
    } else {
      break;
    }
  }
  return out;
}

function parseFilters(dict) {
  const res = [];
  const fp = dict.indexOf('/Filter');
  if (fp < 0) return res;
  const rest = dict.slice(fp + 7).trim();
  if (rest[0] === '[') {
    for (const p of rest.slice(1, rest.indexOf(']')).split('/')) {
      const a = alnum(p.trim());
      if (a) res.push(a);
    }
  } else {
    const a = alnum(rest.startsWith('/') ? rest.slice(1) : rest);
    if (a) res.push(a);
  }
  return res;
}

function decodeContentStreams(buf) {
  const s = buf.toString('latin1');

  const oi = s.indexOf('<', s.indexOf('/O <'));
  const O = Buffer.from(onlyHex(s.slice(oi + 1, s.indexOf('>', oi))), 'hex');
  const idi = s.indexOf('<', s.indexOf('/ID ['));
  const ID0 = Buffer.from(onlyHex(s.slice(idi + 1, s.indexOf('>', idi))), 'hex');
  const pbuf = Buffer.alloc(4);
  pbuf.writeInt32LE(-4, 0);
  const pad = Buffer.from(
    '28BF4E5E4E758A4164004E56FFFA01082E2E00B6D0683E802F0CA9FE6453697A',
    'hex',
  );
  const keylen = 5;
  const docKey = createHash('md5')
    .update(pad)
    .update(O)
    .update(pbuf)
    .update(ID0)
    .digest()
    .slice(0, keylen);

  const objRe = /[0-9]+ [0-9]+ obj/g;
  let m;
  const streams = [];
  while ((m = objRe.exec(s))) {
    const parts = m[0].split(' ');
    const objNum = parseInt(parts[0], 10);
    const gen = parseInt(parts[1], 10);
    const after = m.index + m[0].length;
    const streamPos = s.indexOf('stream', after);
    const endobjPos = s.indexOf('endobj', after);
    if (streamPos < 0 || (endobjPos >= 0 && streamPos > endobjPos)) continue;
    let b = streamPos + 6;
    if (s.charCodeAt(b) === 13) b++;
    if (s.charCodeAt(b) === 10) b++;
    const c = s.indexOf('endstream', b);
    if (c < 0) continue;
    const dict = s.slice(after, streamPos);
    const raw = buf.slice(b, c);

    const kb = Buffer.alloc(5);
    kb.writeUIntLE(objNum, 0, 3);
    kb.writeUIntLE(gen, 3, 2);
    const objKey = createHash('md5')
      .update(docKey)
      .update(kb)
      .digest()
      .slice(0, Math.min(keylen + 5, 16));

    let data = rc4(objKey, raw);
    const filters = parseFilters(dict);
    try {
      for (const f of filters) {
        if (f === 'FlateDecode') data = inflateSync(data);
        else if (f === 'RunLengthDecode') data = runLengthDecode(data);
      }
      streams.push(data.toString('latin1'));
    } catch {
      // Binär-/Fontstreams überspringen.
    }
    objRe.lastIndex = c + 9;
  }
  return streams;
}

const BS = String.fromCharCode(92);

function extractText(stream) {
  const res = [];
  let i = 0;
  const n = stream.length;
  while (i < n) {
    const ch = stream[i];
    if (ch === '(') {
      let j = i + 1;
      let depth = 1;
      let str = '';
      while (j < n && depth > 0) {
        const d = stream[j];
        if (d === BS) {
          j++;
          const e = stream[j];
          if (e === 'n') str += String.fromCharCode(10);
          else if (e === 'r') str += String.fromCharCode(13);
          else if (e === 't') str += String.fromCharCode(9);
          else if (e >= '0' && e <= '7') {
            let oct = '';
            for (let k = 0; k < 3; k++) {
              const f = stream[j];
              if (f >= '0' && f <= '7') {
                oct += f;
                j++;
              } else break;
            }
            j--;
            str += String.fromCharCode(parseInt(oct, 8));
          } else str += e;
          j++;
        } else if (d === '(') {
          depth++;
          str += '(';
          j++;
        } else if (d === ')') {
          depth--;
          if (depth > 0) str += ')';
          j++;
        } else {
          str += d;
          j++;
        }
      }
      let k = j;
      while (k < n) {
        const cc = stream.charCodeAt(k);
        if (cc === 32 || cc === 9 || cc === 13 || cc === 10) k++;
        else break;
      }
      if (stream.slice(k, k + 2) === 'Tj') res.push(str);
      i = j;
    } else {
      i++;
    }
  }
  return res;
}

function isNumberToken(t) {
  const s = t.trim();
  if (!s.endsWith('.')) return false;
  const body = s.slice(0, -1).trim();
  if (!body.length) return false;
  for (const ch of body) {
    if (ch < '0' || ch > '9') return false;
  }
  return true;
}

// ---------------------------------------------------------------------------
// Themen-Extraktion
// ---------------------------------------------------------------------------

function extractThemes(buf) {
  const tokens = [];
  for (const stream of decodeContentStreams(buf)) {
    if (stream.indexOf('Tj') >= 0) {
      for (const t of extractText(stream)) tokens.push(t);
    }
  }

  const cards = [];
  let cur = null;
  for (const t of tokens) {
    if (isNumberToken(t)) {
      cur = { value: parseInt(t.trim(), 10), toks: [] };
      cards.push(cur);
    }
    if (cur) cur.toks.push(t);
  }

  const themesByValue = new Map();
  for (const card of cards) {
    const full = card.toks.join('');
    const li = full.lastIndexOf('Influence:');
    let rest = li >= 0 ? full.slice(li + 'Influence:'.length) : '';
    rest = rest.trim();
    // Seitenzahl am Listenende entfernen (reine Ziffern).
    rest = rest.replace(/\s*\d+\s*$/, '');
    const themes = rest
      .split(',')
      .map((x) => x.trim())
      .filter((x) => x.length > 0)
      // PDF-Wortlaut "a Journey" (Karte 4) als Keyword normalisieren.
      .map((x) => (x.toLowerCase() === 'a journey' ? 'Journey' : x));
    themesByValue.set(card.value, themes);
  }
  return themesByValue;
}

// ---------------------------------------------------------------------------
// Merge in cards.json
// ---------------------------------------------------------------------------

const pdf = readFileSync(pdfPath);
const themesByValue = extractThemes(pdf);

const text = readFileSync(jsonPath, 'utf8');
const tarotJson = JSON.parse(text).tarotDeck.cards;

const lines = [];
const missing = [];
for (const entry of tarotJson) {
  const themes = themesByValue.get(entry.value);
  if (!themes || themes.length === 0) {
    missing.push(entry.value);
  }
  lines.push(
    `      { "value": ${entry.value}, "name": ${JSON.stringify(entry.name)}, "themes": ${JSON.stringify(themes ?? [])} }`,
  );
}

if (missing.length) {
  console.error('FEHLER: Keine Themen für Wertigkeiten:', missing.join(', '));
  process.exit(1);
}

if (themesByValue.size !== 83) {
  console.error('FEHLER: Erwartet 83 Karten, gefunden:', themesByValue.size);
  process.exit(1);
}

// Nur das "cards"-Array des tarotDeck ersetzen (dungeonDeck bleibt unberührt).
// Geschachtelte Klammern (themes-Arrays) werden über eine Tiefenzählung
// korrekt aufgelöst.
const anchor = text.indexOf('"tarotDeck"');
const cardsKey = text.indexOf('"cards"', anchor);
const open = text.indexOf('[', cardsKey);
let close = open;
let depth = 0;
for (let i = open; i < text.length; i++) {
  const ch = text[i];
  if (ch === '[') depth++;
  else if (ch === ']') {
    depth--;
    if (depth === 0) {
      close = i;
      break;
    }
  }
}
const inner = '\r\n' + lines.join(',\r\n') + '\r\n    ';
const merged = text.slice(0, open + 1) + inner + text.slice(close);

writeFileSync(jsonPath, merged, 'utf8');

// Verifikationsausgabe.
const distribution = {};
for (const [, themes] of themesByValue) {
  const n = themes.length;
  distribution[n] = (distribution[n] ?? 0) + 1;
}
console.log('Karten gesamt:', themesByValue.size);
console.log(
  'Themenverteilung:',
  Object.entries(distribution)
    .sort((a, b) => a[0] - b[0])
    .map(([n, c]) => `${n} Themen × ${c}`)
    .join(', '),
);
console.log('cards.json aktualisiert.');
