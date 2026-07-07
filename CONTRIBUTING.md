# Contributing to Zero11

Thanks for wanting to improve Zero11! 🦞

## 🧭 Project Scope

Zero11 is a **script-only** Win11 builder — no binaries, no modified ISOs.
Core value: *zero-junk + AI-ready* (OpenClaw pre-wired, CN/INTL dual templates).

Please keep PRs aligned with this scope — if you want to add a new IM channel
or a CN/INTL software entry, great; if you want to add a new bloat-removal
pattern, discuss in an Issue first (we try to stay compatible across Home/Pro/Enterprise).

## 📂 What to Touch (and What Not)

### ✅ Welcome PRs
- `src/Urls.template.cn.txt` / `src/Urls.template.intl.txt`
  - Update software download URLs (when vendor changes them)
  - Update SHA256 placeholders (if vendor released new version)
  - Add new CN/INTL software entries (follow existing key naming: `Prefix_Url` / `Prefix_SHA256`)
- `guides/OpenClaw-Setup.*.md`
  - Fix typos, clarify WS setup steps, add new IM examples
- `.gitignore`, `README.md` (non-breaking improvements)

### ⚠️ Discuss First (via Issue)
- `src/Build.ps1` logic changes (SKU export, DISM steps, $OEM$ layout)
- `src/Get-Software.ps1` logic changes (parser, DualSource, NpmGlobal)
- New Appx/feature removal patterns (must test on Pro + Enterprise)

### ❌ Won't Merge
- Anything that bundles `.exe`/`.msi`/`.iso`/`.wim`/`.esd`
- TPM/Secure Boot/Microsoft Account bypass logic (use Rufus, not us)
- Region-restricted IM configs (e.g. Telegram — compliance risk)

## 🔧 PR Guidelines

1. **One logical change per PR** — don't mix "update WeChat URL" + "refactor Build.ps1" together.
2. **For URL/SHA256 updates**, include in the PR description:
   - Where you got the new URL (vendor download page link)
   - How you verified SHA256 (`Get-FileHash xxx.exe -Algorithm SHA256`)
3. **Test** (if touching scripts):
   - At minimum: run `Build.ps1` against a real Win11 ISO → ensure WIM exports + mounts + unmounts clean
   - If touching `Get-Software.ps1`: test the parser against both `.txt` templates
4. **Follow existing style** in `.ps1` files:
   - UTF-8 with BOM for `.ps1`
   - Tab indent, no trailing whitespace
   - Comments in English for `src/`, Chinese OK in `guides/*.cn.md`

## 🐛 Bug Reports

Open an Issue with:
- Which script / step failed
- Win11 SKU + ISO version (e.g. "23H2 Pro")
- Error message (screenshot or copy-paste)
- Whether `Urls.txt` had real SHA256 or still `PASTE_*` placeholder

---

Thanks again — Tom (Tomzero-git)
