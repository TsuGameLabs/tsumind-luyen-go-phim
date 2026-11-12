#!/usr/bin/env node
// Chép bản build client/dist -> web/ (gốc phục vụ). Giữ web/_headers; xoá web/assets cũ để không còn tệp băm mồ côi.
// Riêng repo luyen-go-phim (không thuộc khung đồng bộ).
import { cpSync, existsSync, rmSync } from 'node:fs'
const DIST = 'client/dist'
if (!existsSync(`${DIST}/index.html`)) { console.error('Chưa có client/dist/index.html - chạy build client trước.'); process.exit(1) }
rmSync('web/assets', { recursive: true, force: true })
cpSync(DIST, 'web', { recursive: true, filter: src => !src.endsWith('/_headers') })
console.log('chep-ban-build: đã chép client/dist -> web/')
