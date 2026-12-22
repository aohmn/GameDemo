# Rig3D Pro CLI Kit (Termux / Android & PC)

Chạy **100% Node.js thuần (0 npm dependencies)**, tối ưu cho điện thoại (Termux) và AI CLI.

## Cài trên điện thoại (Termux / Android)
```sh
pkg update && pkg install -y nodejs unzip
mkdir -p ~/rig3d-kit
unzip ~/storage/downloads/rig3d-cli-kit.zip -d ~/rig3d-kit
cd ~/rig3d-kit
node rig3d.mjs selftest
```

## Xuất 1 asset mới siêu gọn (ít tốn token)
1. Cho CLI đọc `SKILL.md`.
2. Chọn khung xương trong `rigs/` + clip rời trong `clips/` + viết 1 file `*.patch.json` ngắn gọn.
3. Chạy:
```sh
node assemble.mjs --rig rigs/fish.rig.json --clips-dir clips/fish --patch my_fish.patch.json --out my_fish.rig3d.json
node rig3d-doctor.mjs check my_fish.rig3d.json
node rig3d.mjs render my_fish.rig3d.json --masks --godot --json
```
Kết quả mặc định nằm gọn trong `./my_fish/` (`preview_8dir.png`, `preview_8dir_mask.png`, các file `.gif` hướng S/E, sheet `.png`, `atlas.png`, `rig3d.json`, `.tres`, `.tscn`, `.asset.json`).
