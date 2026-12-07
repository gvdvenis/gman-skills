#!/usr/bin/env node
// Builds the review board: inlines run-record.json and its figures into the template,
// because Lavish's frame blocks fetch(). Usage: node build-board.mjs <run-record.json> <board.html>
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, resolve, extname } from 'node:path';

const [recordPath, outPath] = process.argv.slice(2);
if (!recordPath || !outPath) { console.error('usage: node build-board.mjs <run-record.json> <board.html>'); process.exit(2); }

const record = JSON.parse(readFileSync(recordPath, 'utf8'));
const base = dirname(resolve(recordPath));
const mime = { '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.gif': 'image/gif', '.webp': 'image/webp' };
const figs = {};
for (const list of ['items', 'decisions', 'rulingsTaken', 'questions', 'log'])
  for (const entry of record[list] ?? [])
    for (const { file } of entry.figures ?? []) {
      if (file in figs) continue;
      const ext = extname(file).toLowerCase(), path = resolve(base, file);
      if (ext === '.svg') figs[file] = readFileSync(path, 'utf8');
      else if (mime[ext]) figs[file] = 'data:' + mime[ext] + ';base64,' + readFileSync(path).toString('base64');
      else throw new Error(entry.id + ': figure type not supported: ' + file);
    }

// "<" escaped so no "</script>" inside the data can end its script tag.
const inline = v => JSON.stringify(v).replace(/</g, '\\u003c');
const template = readFileSync(new URL('../assets/board-template.html', import.meta.url), 'utf8');
const html = template.replace('__RUN_RECORD__', () => inline(record)).replace('__FIGS__', () => inline(figs));
if (html.includes('__RUN_RECORD__') || html.includes('__FIGS__')) throw new Error('template placeholder left over');
writeFileSync(outPath, html);
console.log(outPath + ': round ' + record.run.round + ', ' + Object.keys(figs).length + ' figures');
