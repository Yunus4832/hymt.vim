# hymt.vim

Vim plugin for translating selected text with the [`hymt`](https://github.com/Yunus4832/hymt) CLI.

It provides functions, commands, and default mappings that replace the current
line, current word, or selected text with translated text. The target language
defaults to Chinese.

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

Default mappings live under `<leader>h`.

| Mode | Mapping | Action |
| --- | --- | --- |
| Normal | `<leader>ht` | Translate current line to the default language |
| Normal | `<leader>hl` | Translate current line to the default language |
| Normal | `<leader>hL` | Translate current line to English |
| Normal | `<leader>hw` | Translate current word to the default language |
| Normal | `<leader>hW` | Translate current word to English |
| Normal | `<leader>hc` | Translate current line to Chinese |
| Normal | `<leader>he` | Translate current line to English |
| Visual | `<leader>ht` | Translate selection to the default language |
| Visual | `<leader>hs` | Translate selection to the default language |
| Visual | `<leader>hc` | Translate selection to Chinese |
| Visual | `<leader>he` | Translate selection to English |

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

## Configuration

```vim
let g:hymt_command = 'hymt'
let g:hymt_default_to = '中文'
```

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
```

Public functions:

```vim
call hymt#TranslateRange(1, 3, 'English')
call hymt#TranslateLine('中文')
call hymt#TranslateWord('English')
call hymt#TranslateVisual('')
```

`hymt.vim` delegates translation to the `hymt` CLI, so CLI config and
environment variables such as `HYMT_BASE_URL`, `HYMT_API_KEY`, and `HYMT_MODEL`
continue to work.
