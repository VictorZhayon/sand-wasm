# sand.wasm

An interactive **falling-sand physics simulator** written in **[Blood](https://blood-lang.org/)** and compiled to freestanding **WebAssembly (`wasm32-unknown-unknown`)**.

- **0 GC pauses** — flat linear-memory grid allocated once via `blood_alloc`
- **0 `unsafe`** — pure safe Blood code
- **0 host imports** — instantiates with `new WebAssembly.Instance(mod, {})`
- **Refinement types** — `Material` (`0..=5`) and `BrushRadius` (`1..=12`) checked with `.check`
- **Property-based tests** — `std.Tape` verifies conservation & bounds invariants natively

## Files

| File | Purpose |
| :--- | :--- |
| `package.blood` | Standalone Blood package manifest (`ffi: ["sand_*"]`) |
| `sand.blood` | Simulation engine (Sand, Water, Stone, Wood, Fire) + `@export` Wasm ABI |
| `sand_tests.blood` | Native unit & `std.Tape` property-based tests |
| `build.sh` | Runs `blood check`, `blood test`, compiles `sand.wasm`, writes `wasm-meta.json` |
| `index.html` | Zero-dependency interactive frontend with FPS, particle count, and `.wasm` size badge |
| `vercel.json` | Explicit `application/wasm` MIME type & caching headers for Vercel |
| `.github/workflows/build-wasm.yml` | Builds & tests `sand.wasm` automatically on push via GitHub Actions |

## Build & Run on Ubuntu (WSL)

1. Install Blood and `wasm-ld`:
   ```bash
   sudo apt-get update && sudo apt-get install -y clang lld
   curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
   export PATH="$HOME/.blood/bin:$PATH"
   ```

2. Check, test, and compile `sand.wasm`:
   ```bash
   chmod +x ./build.sh
   ./build.sh
   ```
   This prints the exact raw and `gzip -9` byte sizes and writes `wasm-meta.json`.

3. Preview locally:
   ```bash
   python3 -m http.server 8000
   ```
   Open `http://localhost:8000`.

## Deploy to Vercel

1. Push this repository to GitHub (GitHub Actions will also compile `sand.wasm` and `wasm-meta.json` automatically).
2. Import the repo in Vercel — Framework Preset: **Other** (no build command needed; static root serves `index.html`, `sand.wasm`, and `wasm-meta.json`).

## Note on Pre-Alpha Blood

Blood is in early pre-alpha (`v0.0.24` as of Dec 2026) with frequent breaking changes between `0.0.x` releases. If a minor syntax tweak is needed on a newer Blood version, run `blood guide` or check the release `UPGRADE.md`.
