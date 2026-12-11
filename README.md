# hymt.vim

Vim plugin for translating selected text with the [`hymt`](https://github.com/Yunus4832/hymt) CLI.

Preview translations in a Vim popup, display and copy them, or replace text in the buffer.

## Requirements

- Vim 8.0+
- The [`hymt`](https://github.com/Yunus4832/hymt) CLI installed and available in `PATH`
- A configured translation backend for `hymt`, such as a local Hy-MT2 deployment
  or another OpenAI-compatible LLM API

Install the CLI:

```bash
cargo install --git https://github.com/Yunus4832/hymt
```

Then configure `hymt` before using this plugin. Installing the CLI alone is not
enough: `hymt` needs a reachable OpenAI-compatible `/v1/chat/completions`
endpoint, API key, and model configuration.

For local Hy-MT2 deployment, see the upstream guide:

- [Local Hy-MT2 with llama.cpp](https://github.com/Yunus4832/hymt/blob/main/docs/local-hymt2-llama-cpp.md)

For an existing LLM API, create or edit the `hymt` config:

```bash
hymt init
```

Default config path:

```text
~/.config/hymt/config.toml
```

Example config:

```toml
base_url = "http://127.0.0.1:8000/v1"
api_key = "local-hymt2"
model = "tencent/Hy-MT2-1.8B-GGUF"

from = "English"
to = "中文"
```

Before using the Vim plugin, verify the CLI works in your shell:

```bash
echo "Hello world." | hymt
```

This plugin does not implement translation by itself. It delegates all
translation work to the configured `hymt` CLI project.

## Install

With vim-plug:

```vim
Plug 'Yunus4832/hymt.vim'
```

Or during local development:

```vim
Plug '~/Desktop/code/hymt.vim'
```

## Usage

Open `:help hymt` in Vim for the plugin help. For a manual installation, generate
the help tags with `:helptags ALL` after adding the plugin to `runtimepath`.

Default mappings live under `<leader>h`.

Lowercase keys translate from the configured `from` language to `to`. Uppercase keys reverse the direction. The default pair is English and Chinese.

| Mapping | Normal mode | Visual mode |
| --- | --- | --- |
| `<leader>hl` / `<leader>hL` | Preview translation of the current line | Preview translation of the selection |
| `<leader>hw` / `<leader>hW` | Preview translation of the word under the cursor | |
| `<leader>hy` / `<leader>hY` | Display the current line's translation and copy it to the system clipboard | Display the selection's translation and copy it to the system clipboard |
| `<leader>hr` / `<leader>hR` | Replace the current line with its translation | Replace the selection with its translation, using whole lines in Visual Block mode |

Copy mappings use Vim's system clipboard when available. Terminal Vim can also use `wl-copy`, `xclip`, `xsel`, or `pbcopy`. The displayed translation is available in `:messages`.

You can also run the command manually:

```vim
:'<,'>Hymt
:'<,'>Hymt English
:'<,'>Hymt Japanese
:HymtLine English
:HymtWord 中文
:HymtVisual English
```

You can also translate a line range:

```vim
:10,20Hymt English
```

### Popup preview

Preview requires Vim with `+popupwin`. The translation appears near the cursor
and leaves the original buffer intact. Press `Esc` or move the cursor to close it.
Use `PageUp` and `PageDown` to scroll longer translations.
Vim builds with `getregion()` preview the selected columns in Visual Block mode.
Older builds preview the full lines spanned by the block.

```vim
:HymtPreview English
:HymtPreviewWord 中文
:HymtPreviewVisual Japanese
:10,20HymtPreview English
```

`HymtPreviewVisual` uses the most recent Visual selection. Use
`:'<,'>HymtPreview` to preview all lines spanned by a selection.

## Configuration

The bidirectional mappings use the CLI's `from` and `to` settings. Vim variables take precedence, followed by `HYMT_FROM` and `HYMT_TO`, the CLI config file, and the English and Chinese defaults. Reverse translation requires a specific `from` language, such as `English`.

```vim
let g:hymt_command = 'hymt'
let g:hymt_default_from = 'English'
let g:hymt_default_to = '中文'
```

Use a `hymt` CLI build that supports `--system-prompt`. Vim passes its own
system prompt, which preserves documentation comment delimiters and XML tags
and attributes. To override it, set `g:hymt_system_prompt` in your vimrc:

```vim
let g:hymt_system_prompt = 'Preserve comment markers and XML tags. Output only the translation.'
```

Set it to an empty string to omit the system message.

Disable default mappings:

```vim
let g:hymt_no_default_mappings = 1
```

Prefer mapping the `<Plug>` targets:

```vim
nmap <leader>l <Plug>(hymt-line)
nmap <leader>w <Plug>(hymt-word)
nmap <leader>e <Plug>(hymt-line-to-english)
nmap <leader>c <Plug>(hymt-line-to-chinese)
xmap <leader>t <Plug>(hymt-visual)
xmap <leader>e <Plug>(hymt-visual-to-english)
xmap <leader>c <Plug>(hymt-visual-to-chinese)
nmap <leader>p <Plug>(hymt-preview)
nmap <leader>P <Plug>(hymt-preview-word)
xmap <leader>p <Plug>(hymt-preview-visual)
nmap <leader>y <Plug>(hymt-copy-forward)
xmap <leader>Y <Plug>(hymt-copy-reverse)
```

Public functions:

```vim
call hymt#TranslateRange(1, 3, 'English')
call hymt#TranslateLine('中文')
call hymt#TranslateWord('English')
call hymt#TranslateVisual('')
call hymt#PreviewRange(1, 3, 'English')
call hymt#PreviewWord('中文')
call hymt#PreviewVisual('')
```

`hymt.vim` delegates translation to the `hymt` CLI, so CLI config and
environment variables such as `HYMT_BASE_URL`, `HYMT_API_KEY`, and `HYMT_MODEL`
continue to work.
