const fs = require('fs')
const goc = process.argv[2]
const s = fs.readFileSync(goc + '/client/src/data/practiceContent.ts', 'utf8')
// Khối kết thúc ở dòng '};' / '];' CUỐI CÙNG trước khai báo top-level kế tiếp ('export ...'): mẫu mã trong chuỗi
// template cũng có dòng '};' ở cột 0, nên không lấy dòng đầu tiên gặp.
function lay (ten, dong) {
  const a = s.indexOf(ten); const a2 = s.indexOf('=', a) + 1
  const ke = s.indexOf('\nexport ', a2 + 1); const het = ke < 0 ? s.length : ke
  const a3 = s.lastIndexOf('\n' + dong, het) + 2
  return eval('(' + s.slice(a2, a3) + ')')
}
const texts = lay('const PRACTICE_TEXTS', '};')
const books = lay('export const OFFLINE_BOOKS', '];')
const q = x => "'" + x.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\$/g, '\\$').replace(/\n/g, '\\n') + "'"
let o = '// TỆP SINH TỰ ĐỘNG từ client/src/data/practiceContent.ts (bản web) - giữ đúng từng ký tự.\n// Đừng sửa tay: sửa nguồn rồi chạy `node app/tool/sinh-noi-dung.cjs .` ở gốc repo.\nlibrary;\n\n'
o += 'const vanBanLuyen = <String, Map<String, String>>{\n'
for (const [t, m] of Object.entries(texts)) { o += '  ' + q(t) + ': {\n'; for (const [d, v] of Object.entries(m)) o += '    ' + q(d) + ': ' + q(v) + ',\n'; o += '  },\n' }
o += '};\n\nclass Sach {\n  const Sach({required this.id, required this.ten, required this.tacGia, required this.moTa, required this.chuong});\n  final String id;\n  final String ten;\n  final String tacGia;\n  final String moTa;\n  final List<(String, String)> chuong;\n}\n\nconst dsSach = <Sach>[\n'
for (const bk of books) { o += '  Sach(\n    id: ' + q(bk.id) + ',\n    ten: ' + q(bk.title) + ',\n    tacGia: ' + q(bk.author) + ',\n    moTa: ' + q(bk.description) + ',\n    chuong: [\n'; for (const c of bk.chapters) o += '      (' + q(c.title) + ', ' + q(c.content) + '),\n'; o += '    ],\n  ),\n' }
o += '];\n'
fs.writeFileSync(goc + '/app/lib/loi/noi_dung_sinh.dart', o)
console.log(Object.keys(texts).join(','), books.length, o.length)
