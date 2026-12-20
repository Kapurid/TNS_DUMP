# TNS_DUMP

Loader dan wrapper `saveinstance` ringan berbasis Luau/Lua dengan fitur **fallback URL** dan **cache lokal** (`TNS_cache/`).

> [!IMPORTANT]
> Proyek independen dan tidak resmi. Tidak berafiliasi dengan, didukung oleh, atau terhubung secara resmi dengan Roblox Corporation. "Luau" adalah merek dagang dari Roblox Corporation.

## Fitur

- **Auto Fallback**: Jika `RepoURL` gagal diakses, otomatis mencoba `BackupURL`.
- **Local Cache**: Menyimpan hasil unduhan ke folder `TNS_cache/` sehingga tetap bisa digunakan saat sumber online tidak tersedia.
- **Dukungan Luau & Lua**: Tersedia versi `saveinstance.luau` (disarankan) dan `saveinstance.lua` (untuk kompatibilitas executor lama).

## Loadstring

### Luau (Disarankan)

```lua
local Params = {
	RepoURL = "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/",
	BackupURL = "https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/",
	TNS = "saveinstance",
	Extension = ".luau",
	TNS_FOLDER = "TNS_cache/",
}
local Cache = Params.TNS_FOLDER .. Params.TNS .. Params.Extension
local function fetch(url)
	local ok, src = pcall(game.HttpGet, game, url .. Params.TNS .. Params.Extension, true)
	return ok and src and src ~= "" and loadstring(src, Params.TNS), src
end
local fn, src = fetch(Params.RepoURL)
if not fn and Params.BackupURL then
	fn, src = fetch(Params.BackupURL)
end
if fn then
	task.spawn(function()
		pcall(makefolder, Params.TNS_FOLDER)
		pcall(writefile, Cache, src)
	end)
else
	local ok, cached = pcall(readfile, Cache)
	fn = ok and cached and cached ~= "" and loadstring(cached, Params.TNS)
end
local synsaveinstance = assert(fn, "Failed to load " .. Params.TNS)()
local Options = {} -- Dokumentasi opsi tersedia di bagian Referensi di bawah
synsaveinstance(Options)
```

### Alternatif (Langsung dari File Repo)

Setelah repository ini di-upload ke GitHub, kamu juga bisa mengganti URL di bawah dengan username dan nama repo milikmu:

```lua
local synsaveinstance = loadstring(game:HttpGet("https://raw.githubusercontent.com/Kapurid/TNS_DUMP/main/saveinstance.luau", true))()
local Options = {}
synsaveinstance(Options)
```

## Referensi Opsi

Dokumentasi lengkap opsi `synsaveinstance(Options)`:
- [UniversalSynSaveInstance API Documentation](https://luau.github.io/UniversalSynSaveInstance/api/UniversalSynSaveInstance)
- [Documentation Mirror (Codeberg)](https://phoriah.codeberg.page/UniversalSynSaveInstance/api/UniversalSynSaveInstance)

## Struktur Folder

- `saveinstance.luau` — Loader versi Luau dengan cache lokal `TNS_cache/`.
- `saveinstance.lua` — Loader versi Lua dengan cache lokal `TNS_cache/`.
- `README.md` — Dokumentasi dan panduan penggunaan.

## Disclaimer

Proyek ini disediakan untuk keperluan pengembangan, debugging, pengarsipan, dan riset pada platform Roblox.

Pengguna bertanggung jawab penuh untuk memastikan penggunaan mematuhi semua aturan yang berlaku, termasuk Terms of Use Roblox. Pengelola tidak mendukung atau bertanggung jawab atas penyalahgunaan perangkat lunak ini.

## Credits & Attribution

Script inti `saveinstance` yang dimuat oleh wrapper ini berasal dari proyek upstream:
- `UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw`
- Berdasarkan [Roblox Format Specifications](https://github.com/RobloxAPI/spec/), [Rojo rbx-dom](https://github.com/rojo-rbx/rbx-dom), dan [Roblox Client Tracker](https://github.com/MaximumADHD/Roblox-Client-Tracker).
- Terima kasih kepada para kontributor asli: `@Anaminus`, `@Dekkonot`, `@LorekeeperZinnia`, `@mblouka`, dan `@Acrillis`.

*(Catatan: `TNS_DUMP` hanya menyediakan branding dan loader/cache wrapper, bukan klaim kepengarangan atas source code upstream UniversalSynSaveInstance.)*
