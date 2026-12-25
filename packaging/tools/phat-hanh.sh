#!/usr/bin/env bash
# Phát hành bản cài máy tính lên repo CÔNG KHAI chỉ chứa Releases (mã nguồn vẫn private) - ADR-0001 tsumind-game-kit,
# phương án A của phiếu linux-packages 20261112-01. PACKAGING.md mục 7: repo private chạy các bước bằng script cục bộ.
#
#   packaging/tools/phat-hanh.sh <run-id>          # chạy thử: tải, kiểm SHA-256, liệt kê - KHÔNG công bố
#   packaging/tools/phat-hanh.sh <run-id> --that   # đồng bộ repo công khai + tạo Release v<version>
#
# <run-id>: lượt chạy THÀNH CÔNG của workflow "Bản cài máy tính" (desktop.yml) trên main, đúng commit cần phát hành.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
RUN="${1:?thiếu <run-id> của workflow desktop.yml}"
THAT="${2:-}"
SRC=TsuGameLabs/tsumind-luyen-go-phim
PUB=$(node -p "require('./packaging/package.json').release.repo")
V=$(node -p "require('./src-tauri/tauri.conf.json').version")
[ "$V" = "$(sed -n 's/^version = "\(.*\)"/\1/p' src-tauri/Cargo.toml)" ] || { echo "LỖI phiên bản tauri.conf.json khác Cargo.toml"; exit 1; }
TAG="v$V"

run=$(gh run view "$RUN" -R "$SRC" --json conclusion,headBranch,headSha,workflowName -q '[.conclusion,.headBranch,.headSha,.workflowName]|join(" ")')
read -r ket nhanh sha ten <<<"$run"
[ "$ket" = success ] || { echo "LỖI lượt chạy $RUN: $ket"; exit 1; }
[ "$nhanh" = main ] || { echo "LỖI lượt chạy $RUN trên nhánh $nhanh, phải là main"; exit 1; }
echo "Lượt chạy $RUN ($ten) commit $sha -> $PUB $TAG"

T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
gh run download "$RUN" -R "$SRC" -D "$T/tai" -n luyen-go-phim-linux -n luyen-go-phim-windows
mkdir -p "$T/phat"
for d in "$T"/tai/*/; do
  (cd "$d" && sha256sum -c --strict SHA256SUMS-*) || { echo "LỖI SHA-256 trong $d"; exit 1; }
  find "$d" -type f ! -name 'SHA256SUMS-*' -exec cp {} "$T/phat/" \;
done
# Mọi tệp khai báo trong assets phải có mặt (trừ nền tảng chưa phát hành).
for f in $(node -p "Object.values(require('./packaging/package.json').assets).map(a=>a.file.replace('{version}','$V')).join(' ')"); do
  [ -f "$T/phat/$f" ] || { echo "LỖI thiếu $f"; exit 1; }
done
(cd "$T/phat" && sha256sum -- * > SHA256SUMS.txt && cat SHA256SUMS.txt)
tar -tzf "$T/phat/tsumind-luyen-go-phim-$V-linux-x86-64.tar.gz"

if [ "$THAT" != --that ]; then echo "CHẠY THỬ: thêm --that để công bố."; exit 0; fi
[ "$(gh api user -q .login)" ] || exit 1
gh release view "$TAG" -R "$PUB" >/dev/null 2>&1 && { echo "LỖI $PUB đã có $TAG - tăng phiên bản (VERSIONING.md)"; exit 1; }

# Đồng bộ nội dung repo công khai: README, LICENSE, manifest (nguồn sự thật ở repo private này).
gh repo clone "$PUB" "$T/pub" -- -q
# Repo công khai: chỉ dùng danh tính noreply của repo này (không lộ email cá nhân).
git -C "$T/pub" config user.name "$(git config user.name)"
git -C "$T/pub" config user.email "$(git config user.email)"
case "$(git config user.email)" in *@users.noreply.github.com) ;; *) echo "LỖI email git không phải noreply"; exit 1;; esac
cp packaging/cong-khai/README.md "$T/pub/README.md"
cp LICENSE "$T/pub/LICENSE"
mkdir -p "$T/pub/packaging" && cp packaging/package.json "$T/pub/packaging/package.json"
( cd "$T/pub" && git add -A && if ! git diff --cached --quiet; then
    git commit -q -m "chore: đồng bộ từ $SRC@${sha:0:7} ($TAG)"; git push -q origin HEAD; fi )

gh release create "$TAG" -R "$PUB" --target main --title "Luyện Gõ Phím $V" \
  --notes "Bản cài máy tính Luyện Gõ Phím $V (build từ commit \`${sha:0:7}\`, lượt chạy CI $RUN). Kiểm tệp tải về: \`sha256sum -c SHA256SUMS.txt --ignore-missing\`. Windows chưa ký Authenticode nên SmartScreen có thể cảnh báo - hãy kiểm SHA-256. App Android và giới thiệu: https://game.tsumind.com/luyen-go-phim/" \
  "$T"/phat/*
echo "Đã phát hành: https://github.com/$PUB/releases/tag/$TAG"
