# สรุปการปรับแต่ง Neovim Config

วันที่เริ่ม: 1 ธันวาคม 2026
อัปเดตล่าสุด: 29 ธันวาคม 2026

สรุปงานที่ทำในเซสชันนี้ทั้งหมด เพื่อให้ config ใช้งานได้ครบขึ้นและลดความซ้ำซ้อนของ plugin

---

## 1. colorbuddy / Highlight

- ย้ายโค้ด colorbuddy ออกจาก `init.lua` ไปไว้ที่ `lua/config/colorbuddy.lua`
- กำหนด highlight:
  - `visual` → `colors.none`, `colors.none`, `styles.reverse`
  - `BlinkCmpMenuSelection` → `colors.none`, `colors.none`, `styles.reverse`
  - ทำให้บรรทัดที่เลือกใน blink.cmp เป็น reverse เหมือน visual mode
- เพิ่ม autocmd `ColorScheme` เพื่อให้ highlight ทั้งสองคงอยู่เมื่อเปลี่ยน colorscheme
- `init.lua` เรียกใช้งานด้วย `require("config.colorbuddy")` เป็นบรรทัดสุดท้าย

ไฟล์ที่เกี่ยวข้อง:

- `init.lua`
- `lua/config/colorbuddy.lua` (ไฟล์ใหม่)

---

## 2. Options (`lua/config/options.lua`)

เพิ่มค่าเหล่านี้:

| Option          | ค่า          |
| --------------- | ----------- |
| `undofile`      | `true`      |
| `ignorecase`    | `true`      |
| `smartcase`     | `true`      |
| `scrolloff`     | `8`         |
| `sidescrolloff` | `8`         |
| `splitright`    | `true`      |
| `splitbelow`    | `true`      |
| `updatetime`    | `250`       |
| `mouse`         | `"a"`       |
| `confirm`       | `true`      |
| `winborder`     | `"rounded"` |

`clipboard = "unnamedplus"` จะถูกเปิดอัตโนมัติเมื่อพบ clipboard provider (`wl-copy`, `xclip` หรือ `xsel`)

---

## 3. LSP (`lua/plugins/lspconfig.lua`)

### เปิดใช้งาน server ที่ติดตั้งไว้แล้ว

เพิ่มใน `vim.lsp.enable`:

- `html`
- `cssls`
- `tailwindcss`
- `vtsls`
- `bashls`

### เพิ่ม server ใหม่ผ่าน Mason

เพิ่มใน `ensure_installed` และ `vim.lsp.enable`:

- `pyright` (Python)
- `gopls` (Go)
- `rust_analyzer` (Rust)
- `jsonls` (JSON)
- `yamlls` (YAML)

ติดตั้งเสร็จเรียบร้อยแล้วด้วย `:MasonToolsInstallSync`

### Arduino

สร้างไฟล์ config ให้แล้ว:

```bash
arduino-cli config init
# → ~/.arduino15/arduino-cli.yaml
```

---

## 4. Treesitter (`lua/plugins/ui.lua`)

เพิ่ม parser:

- `lua`
- `cpp`
- `markdown`
- `markdown_inline`
- `toml`

ติดตั้ง parser ทั้งหมดเรียบร้อยแล้ว (ไฟล์ `.so` อยู่ใน `~/.local/share/nvim/site/parser/`)

---

## 5. ลดความซ้ำซ้อนของ Plugin

- ลบ `mini.icons` ออกจาก `lua/core/plugins-list.lua`
- ลบ `require("mini.icons").setup({})` ออกจาก `lua/plugins/ui.lua`
  - ใช้ `nvim-web-devicons` ตัวเดียว เพราะ bufferline/lualine เรียกใช้ก่อน mini.icons จะ mock
- ปิด `snacks.notifier` ใน `lua/plugins/editor.lua` และ `noice` notify
  - ใช้ `vim.notify` ของ Neovim โดยตรง (noice เก็บไว้แค่ LSP progress)

---

## 6. Keymaps (`lua/config/keymaps.lua`)

เพิ่ม keymap:

| Keymap       | การทำงาน                      |
| ------------ | ----------------------------- |
| `<leader>ft` | ค้นหา TODO comments            |
| `<leader>cf` | Format buffer (normal/visual) |
| `<leader>cd` | แสดง diagnostics ของบรรทัด     |
| `<leader>xx` | เปิด/ปิด Trouble diagnostics    |
| `<leader>xs` | เปิด/ปิด Trouble symbols        |
| `<leader>bd` | ลบ buffer                     |
| `<leader>bo` | ปิด buffer อื่นทั้งหมด             |
| `<leader>tt` | เปิด/ปิด terminal (snacks)      |

### Gitsigns (`lua/plugins/ui.lua`)

เพิ่ม keymap หลัง `gitsigns.setup`:

| Keymap       | การทำงาน     |
| ------------ | ------------ |
| `]h`         | hunk ถัดไป    |
| `[h`         | hunk ก่อนหน้า  |
| `<leader>hs` | stage hunk   |
| `<leader>hr` | reset hunk   |
| `<leader>hp` | preview hunk |
| `<leader>hb` | blame line   |
| `<leader>hd` | diff this    |

---

## 7. Formatters (`lua/plugins/editor.lua`)

เพิ่มการ format on save สำหรับ:

- `javascriptreact`
- `typescriptreact`
- `css`
- `scss`
- `html`
- `json`
- `jsonc`
- `yaml`
- `markdown`
- `cpp`
- `go` (`gofmt`)
- `rust` (`rustfmt`)

ใช้ `prettierd`/`prettier` เป็นหลัก, `clang-format` สำหรับ C/C++, `stylua` สำหรับ Lua, `black`/`isort` สำหรับ Python

---

## 8. Which-key (`lua/plugins/ui.lua`)

เพิ่ม group label:

- `<leader>c` → Code
- `<leader>b` → Buffer
- `<leader>t` → Terminal
- `<leader>h` → Git hunk
- `<leader>x` → Trouble

---

## 9. การตรวจสอบ

ทดสอบโหลด config ด้วย `nvim --headless` แล้วไม่มี error:

```text
loaded ok
winborder=rounded
scrolloff=8
smartcase=true
cf=<Lua ...>
tt=<Lua ...>
]h=<Lua ...>
TodoTelescope=2
Trouble=2
parser lua=1
```

ตรวจสอบ highlight แล้ว:

```text
Visual                 bg=nil fg=nil reverse=true
BlinkCmpMenuSelection  bg=nil fg=nil reverse=true
```

ตรวจสอบ Mason binary แล้ว มีครบ:

```text
gopls
pyright-langserver
rust-analyzer
vscode-json-language-server
yaml-language-server
```

---

## 10. Keymaps สำหรับ VS Code (`lua/config/vscode.lua`)

เพิ่ม keymap ให้เหมือน `lua/config/keymaps.lua` แต่เรียกใช้คำสั่งของ VS Code ผ่าน `vim.fn.VSCodeNotify()`:

| Keymap | คำสั่ง VS Code |
| --- | --- |
| `<leader>e` | `workbench.view.explorer` |
| `<leader>lg` | `workbench.view.scm` |
| `<leader>?` | `workbench.action.openGlobalKeybindings` |
| `<leader>ff` | `workbench.action.quickOpen` |
| `<leader>fg` | `workbench.action.findInFiles` |
| `<leader>fb` | `workbench.action.showAllEditors` |
| `<leader>fh` | `workbench.action.showCommands` |
| `<leader>fd` / `<leader>fD` | `workbench.actions.view.problems` |
| `<leader>fc` | `workbench.action.selectTheme` |
| `<leader>ft` | `workbench.action.findInFiles` |
| `sv` | `workbench.action.splitEditor` |
| `ss` | `workbench.action.splitEditorOrthogonal` |
| `<S-h>` / `<S-l>` | `workbench.action.previousEditor` / `nextEditor` |
| `<C-h/j/k/l>` | `workbench.action.focus{Left,Below,Above,Right}Group` |
| `<C-Up/Down/Left/Right>` | `workbench.action.increase/decreaseView{Height,Width}` |
| `]t` / `[t` | `editor.action.marker.next` / `prev` |
| `<leader>cf` | `editor.action.formatDocument` (normal) / `formatSelection` (visual) |
| `<leader>cd` | `editor.action.showHover` |
| `<leader>xx` | `workbench.actions.view.problems` |
| `<leader>xs` | `workbench.action.gotoSymbol` |
| `<leader>bd` | `workbench.action.closeActiveEditor` |
| `<leader>bo` | `workbench.action.closeOtherEditors` |
| `<leader>tt` | `workbench.action.terminal.toggleTerminal` |

หมายเหตุ: `mapleader` และ `maplocalleader` ถูกตั้งในไฟล์นี้ด้วย เพราะ branch ของ VS Code
จะ return ก่อนโหลด `config.options`

---

## 11. Blink.cmp (`lua/plugins/utils.lua`)

ลบขอบ (border) ของ blink.cmp โดยกำหนดเป็น `"none"`:

```lua
completion = {
	documentation = {
		auto_show = true,
		window = { border = "none" },
	},
	menu = {
		border = "none",
		-- ...
	},
}
```

- `completion.menu.border = "none"` → ไม่มีขอบที่เมนู completion
- `completion.documentation.window.border = "none"` → ไม่มีขอบที่หน้าต่าง documentation

หมายเหตุ: ก่อนหน้านี้ blink.cmp รับค่า border จาก `vim.o.winborder = "rounded"` โดยอัตโนมัติ
(Neovim 0.11+) การตั้งค่าใน blink.cmp จะ override ค่า global เฉพาะของ blink.cmp เท่านั้น

---

## 12. Statusline แทน lualine (`lua/plugins/ui.lua`, `lua/core/plugins-list.lua`)

- ลบ plugin `nvim-lualine/lualine.nvim` ออกจาก `lua/core/plugins-list.lua`
- ลบ config lualine และ helper functions ที่เกี่ยวข้องออกจาก `lua/plugins/ui.lua`
- เปลี่ยนมาใช้ statusline แบบ minimal ของ Neovim:

```lua
-- minimal statusline: filename + git branch
local function git_branch()
	local branch = vim.b.gitsigns_head
	if branch == nil or branch == "" then
		return ""
	end
	return branch
end

_G.NvimStatuslineGitBranch = git_branch

vim.o.statusline = "%<%t %=%{v:lua.NvimStatuslineGitBranch()}"
```

แสดงเฉพาะ:
- ชื่อไฟล์ (`%t`) ด้านซ้าย
- git branch (`vim.b.gitsigns_head`) ด้านขวา

หมายเหตุ: branch มาจาก gitsigns จึงจะแสดงเมื่อ gitsigns ทำงานกับ buffer นั้น ๆ

> หมายเหตุ: statusline minimal นี้ถูกแทนที่ด้วย lualine ในหัวข้อ 14

---

## 13. Noice.nvim แบบ minimal (`lua/plugins/ui.lua`, `lua/plugins/editor.lua`)

ปรับ `noice.nvim` ให้ทำหน้าที่แค่แสดงสถานะ **LSP progress** เท่านั้น และคืน cmdline/messages/popupmenu ให้ Neovim ทำงานแบบเดิม:

```lua
require("noice").setup({
	cmdline = { enabled = false },
	messages = { enabled = false },
	popupmenu = { enabled = false },
	notify = { enabled = false },
	lsp = {
		progress = { enabled = true },
		hover = { enabled = false },
		signature = { enabled = false },
		message = { enabled = false },
	},
})
```

- ปิด cmdline popup + format/icon ทั้งหมด → ใช้ cmdline พื้นฐานของ Neovim ที่บรรทัดล่างสุด
- ปิด messages/popupmenu/notify → ไม่ใช้ `vim.ui_attach` และไม่ override `vim.notify`
  (`snacks.notifier` ยังปิดอยู่ จึงใช้ `vim.notify` ของ Neovim โดยตรง)
- เปิดเฉพาะ `lsp.progress` → แสดง mini progress (เช่น `indexing (42%) ... Loading`
  และเครื่องหมาย `✓` เมื่อโหลดเสร็จ)
- ปิด hover, signature และ LSP message ของ noice ที่เหลือทั้งหมด

ตรวจสอบแล้ว:
- ใน tmux พิมพ์ `:echo "hello"` แล้ว cmdline แสดงที่บรรทัดล่างสุดเหมือน Neovim ปกติ
- จำลอง event `LspProgress` แล้วขึ้น progress mini มุมขวาล่าง และขึ้น `✓` ตอนจบ
- `nvim --headless` โหลด config ได้โดยไม่มี error

---

## 14. lualine สไตล์ LazyVim + folder + branch icons (`lua/core/plugins-list.lua`, `lua/plugins/ui.lua`, `lua/config/options.lua`)

- เพิ่ม `nvim-lualine/lualine.nvim` กลับเข้า `lua/core/plugins-list.lua`
- ลบ statusline minimal เดิมใน `lua/plugins/ui.lua` แล้วใช้ lualine เป็นหลัก
- ปรับ layout ให้ใกล้เคียง LazyVim แต่ไม่รก:

| Section | เนื้อหา |
| --- | --- |
| `lualine_a` | mode |
| `lualine_b` | git branch พร้อม icon `` |
| `lualine_c` | folder root พร้อม icon ``, diagnostics, filetype icon, relative path |
| `lualine_x` | git diff (ดึงจาก `vim.b.gitsigns_status_dict`) |
| `lualine_y` | progress + location |
| `lualine_z` | นาฬิกา ` HH:MM` |

จุดสำคัญ:
- `theme = "auto"` → ใช้สีจาก colorscheme ที่ใช้อยู่ (`tokyonight-night`) และอัปเดตเมื่อเปลี่ยน colorscheme
- `pretty_path()` แบบ LazyVim → แสดง path แบบ relative กับ project root/cwd, ตัดเหลือ 3 ส่วนเมื่อยาวเกิน, ชื่อไฟล์เป็น bold, แสดง `●` เมื่อ modified และไอคอนล็อกเมื่อ readonly
- `root_dir()` → แสดงชื่อโฟลเดอร์โปรเจกต์/โฟลเดอร์ไฟล์พร้อม icon `` สี `Special`
- `branch` ใช้ icon ``
- `diff` ใช้ข้อมูลจาก gitsigns จึงไม่ต้องรัน `git diff` เพิ่ม
- diagnostics และ diff แสดงเฉพาะเมื่อมีข้อมูล (ไม่โชว์ 0)
- `disabled_filetypes` ปิด statusline ใน dashboard/alpha ฯลฯ
- ซ่อนทุก component เมื่อไม่มีชื่อไฟล์ (`has_file`) และเพิ่ม `vim.opt.shortmess:append("I")` ใน `lua/config/options.lua` → หน้าแรก Neovim เป็นหน้าโล่ง

ตัวอย่าง statusline:

```text
 NORMAL   config1   nvim   lua/config/options.lua    5  2  Top 1:1   14:00
```

ตรวจสอบแล้ว:
- เปิด `lua/config/options.lua` แสดง folder ` nvim`, path `lua/config/options.lua`, branch ` config1`, diff และเวลา
- หน้าแรกของ Neovim ไม่มีข้อความ intro หรือ statusline (หน้าโล่ง)
- `nvim --headless` โหลด config ได้ไม่มี error (`theme=auto`, `icons=true`)
- `:messages` ไม่มี error หลังเปิดไฟล์และรอ LSP โหลด

---

## 15. สิ่งที่ยังค้างอยู่

### Clipboard

เครื่องเป็น Wayland แต่ยังไม่มี clipboard provider และไม่สามารถติดตั้งได้เพราะ `sudo` ต้องใส่รหัสผ่าน

รันคำสั่งนี้เองเพื่อเปิดใช้งาน clipboard:

```bash
sudo pacman -S wl-clipboard
```

หลังติดตั้งแล้ว `clipboard = "unnamedplus"` จะถูกเปิดให้อัตโนมัติเมื่อเปิด Neovim ครั้งถัดไป

### ตัวเลือกเพิ่มเติมในอนาคต

- `jdtls` สำหรับ Java
- `bashls` เปิดแล้ว แต่สามารถปรับ settings เพิ่มได้
- เพิ่ม keymap สำหรับ Oil แบบ floating
- เพิ่ม session management (เช่น auto-session / persistence.nvim)

---

## ไฟล์ที่แก้ไขในเซสชันนี้

```text
init.lua
lua/config/colorbuddy.lua        (ใหม่)
lua/config/options.lua
lua/config/keymaps.lua
lua/config/vscode.lua
lua/core/plugins-list.lua
lua/plugins/editor.lua
lua/plugins/lspconfig.lua
lua/plugins/ui.lua
lua/plugins/utils.lua
SUMMARY.md                       (ใหม่)
```
