#!/usr/bin/env node
// Cổng kiểm của một repo trò chơi TsuGameLabs - chạy trước mỗi commit (hook) và trước phát hành.
// Không phụ thuộc gói ngoài. Thoát mã 1 nếu có lỗi.
//  1. Mọi tham chiếu cục bộ trong *.html của web/ trỏ tới tệp có thật (game chạy độc lập, không dựa host cũ).
//  2. Không còn đường dẫn tuyệt đối của host cũ (/games/, /css/, /js/, /-assets/) trong mã chạy.
//  3. Không tải tài nguyên từ máy chủ ngoài (CDN, analytics...) và không gọi http://localhost.
//  4. Mọi *.json trong web/ hợp lệ; web/_headers có Content-Security-Policy.
//  5. Tệp văn bản dùng LF; không có tệp bí mật (.env, *.pem, *.key...) bị đưa vào repo.
//  6. gitleaks quét bí mật (bắt buộc với --day-du; bỏ qua có cảnh báo nếu máy chưa cài).
// Dùng: node tools/kiem-tra.mjs [--day-du]
// TỆP ĐỒNG BỘ TỪ TsuGameLabs/game-kit (khung/) - sửa ở game-kit rồi chạy dong-bo-khung.
import { execFileSync, spawnSync } from 'node:child_process'
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs'
import { dirname, extname, join, relative, resolve } from 'node:path'

const dayDu = process.argv.includes('--day-du')
const GOC = process.cwd()
const WEB = join(GOC, 'web')
const loi = []
const canhBao = []
const BO_QUA = new Set(['node_modules', '.git', 'dist', 'coverage'])
const VAN_BAN = new Set(['.html', '.js', '.mjs', '.cjs', '.ts', '.tsx', '.css', '.json', '.md', '.svg', '.txt', '.yml', '.yaml', '.sh', ''])
// Tên miền được phép xuất hiện trong mã chạy (không phải tải tài nguyên): không gian tên XML/SVG.
const MIEN_CHO_PHEP = /^https?:\/\/(www\.)?w3\.org\//

function duyet (thuMuc, kq = []) {
  if (!existsSync(thuMuc)) return kq
  for (const ten of readdirSync(thuMuc)) {
    if (BO_QUA.has(ten)) continue
    const p = join(thuMuc, ten)
    statSync(p).isDirectory() ? duyet(p, kq) : kq.push(p)
  }
  return kq
}

const tepRepo = (() => {
  try { return execFileSync('git', ['ls-files', '-co', '--exclude-standard', '-z'], { encoding: 'utf8' }).split('\0').filter(Boolean).map(f => join(GOC, f)) } catch { return duyet(GOC) }
})()
const tepWeb = tepRepo.filter(f => f.startsWith(WEB + '/') && existsSync(f))
const r = f => relative(GOC, f)

if (!existsSync(WEB)) loi.push('thiếu thư mục web/ (gốc phục vụ của trò chơi)')

// 1 + 2 + 3
for (const f of tepWeb) {
  const duoi = extname(f).toLowerCase()
  if (!['.html', '.js', '.mjs', '.css'].includes(duoi)) continue
  const nd = readFileSync(f, 'utf8')
  const laBanBuild = /[\\/]assets[\\/][^\\/]+-[A-Za-z0-9_-]{8}\.(js|css)$/.test(f)
  for (const m of nd.matchAll(/["'(`]\/(games|css|js|-assets)\/[^"'`)\s]*/g)) loi.push(`${r(f)}: đường dẫn host cũ ${m[0].slice(1)}`)
  for (const m of nd.matchAll(/https?:\/\/[^\s"'`)<>\\]+/g)) {
    const url = m[0]
    if (MIEN_CHO_PHEP.test(url)) continue
    if (/^https?:\/\/(localhost|127\.0\.0\.1)/.test(url)) { loi.push(`${r(f)}: gọi máy dev ${url}`); continue }
    // Bản build (vendor bundle) chứa nhiều URL tài liệu / giấy phép trong chuỗi - chỉ cảnh báo.
    if (laBanBuild) canhBao.push(`${r(f)}: URL ngoài trong bản build ${url}`)
    else if (/<(script|link|img|iframe|source|video|audio)[^>]+(src|href)=["']https?:/i.test(nd) || /(import|fetch)\s*\(?\s*["'`]https?:/.test(nd) || /url\(\s*["']?https?:/.test(nd)) loi.push(`${r(f)}: tải tài nguyên ngoài ${url}`)
    else canhBao.push(`${r(f)}: có URL ngoài ${url}`)
  }
  if (duoi === '.html') {
    for (const m of nd.matchAll(/\s(?:src|href)=["']([^"'#]+)["']/g)) {
      const ref = m[1].split('?')[0]
      if (/^(data:|blob:|mailto:|tel:|javascript:|https?:|\/\/)/.test(ref) || ref === '' || ref.startsWith('{')) continue
      const dich = ref.startsWith('/') ? join(WEB, ref) : resolve(dirname(f), ref)
      if (!existsSync(dich)) loi.push(`${r(f)}: tham chiếu không tồn tại ${m[1]}`)
    }
  }
}

// 4
for (const f of tepWeb.filter(f => f.endsWith('.json'))) {
  try { JSON.parse(readFileSync(f, 'utf8')) } catch (e) { loi.push(`${r(f)}: JSON hỏng (${e.message})`) }
}
const headers = join(WEB, '_headers')
if (!existsSync(headers) || !/Content-Security-Policy:/.test(readFileSync(headers, 'utf8'))) loi.push('web/_headers thiếu Content-Security-Policy')
else if (/^\s*Content-Security-Policy:.*unsafe-eval/m.test(readFileSync(headers, 'utf8'))) loi.push('web/_headers: CSP không được có unsafe-eval')

// 5
for (const f of tepRepo) {
  const ten = f.split('/').pop()
  if (/^\.env(\..*)?$/.test(ten) && ten !== '.env.example') loi.push(`${r(f)}: tệp môi trường không được commit`)
  if (/\.(pem|key|p12|pfx|jks|keystore)$/i.test(ten)) loi.push(`${r(f)}: tệp khoá/chứng chỉ không được commit`)
  if (!existsSync(f) || !VAN_BAN.has(extname(f).toLowerCase()) || ten.endsWith('.bat') || statSync(f).size > 2_000_000) continue
  if (readFileSync(f).includes(13)) loi.push(`${r(f)}: có ký tự CR (dùng LF)`)
}

// 6
const coGitleaks = spawnSync('gitleaks', ['version'], { encoding: 'utf8' }).status === 0
if (coGitleaks) {
  // Lịch sử commit + thay đổi chưa commit (kể cả đã stage). Không quét node_modules.
  const coCommit = spawnSync('git', ['rev-parse', '--verify', '-q', 'HEAD'], { encoding: 'utf8' }).status === 0
  // 'dir web' bắt cả tệp chưa track (repo mới, trước lần git add đầu tiên).
  const luot = [['dir', WEB], ['git', '--pre-commit', '--staged'], ['git', '--pre-commit']]
  if (coCommit) luot.push(['git'])
  for (const thamSo of luot) {
    const dich = thamSo[0] === 'dir' ? [] : [GOC]
    const kq = spawnSync('gitleaks', [...thamSo, '--no-banner', '--redact', '-v', ...dich], { encoding: 'utf8' })
    if (kq.status !== 0) { loi.push(`gitleaks (${thamSo.join(' ')}) phát hiện bí mật:\n` + (kq.stdout || kq.stderr).split('\n').slice(0, 30).join('\n')); break }
  }
} else (dayDu ? loi : canhBao).push('chưa cài gitleaks - không quét được bí mật')

for (const c of [...new Set(canhBao)].slice(0, 20)) console.warn('CẢNH BÁO  ' + c)
if (loi.length) {
  for (const l of [...new Set(loi)]) console.error('LỖI  ' + l)
  console.error(`\nkiem-tra: ${loi.length} lỗi`)
  process.exit(1)
}
console.log(`kiem-tra: đạt (${tepWeb.length} tệp web, ${canhBao.length} cảnh báo)`)
