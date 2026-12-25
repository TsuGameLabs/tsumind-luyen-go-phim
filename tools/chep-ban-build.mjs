#!/usr/bin/env node
// Chép bản build client/dist -> desktop-web/ (bản SPA cho vỏ máy tính Tauri, `frontendDist: ../desktop-web`).
// web/ đã gỡ (ADR-0003 game-kit): trang giới thiệu ở https://game.tsumind.com/luyen-go-phim/.
// Giữ desktop-web/_headers (CSP cho `npm run dev`, khớp CSP trong src-tauri/tauri.conf.json);
// xoá desktop-web/assets cũ để không còn tệp băm mồ côi. Riêng repo luyen-go-phim (không thuộc khung đồng bộ).
import { cpSync, existsSync, rmSync } from 'node:fs'
const DIST = 'client/dist'
const DICH = 'desktop-web'
if (!existsSync(`${DIST}/index.html`)) { console.error('Chưa có client/dist/index.html - chạy build client trước.'); process.exit(1) }
rmSync(`${DICH}/assets`, { recursive: true, force: true })
cpSync(DIST, DICH, { recursive: true, filter: src => !src.endsWith('/_headers') })
console.log(`chep-ban-build: đã chép ${DIST} -> ${DICH}/`)
