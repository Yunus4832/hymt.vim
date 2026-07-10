# hymt.vim

用 [`hymt`](https://github.com/Yunus4832/hymt) CLI 翻译 Vim 选区的插件。

插件提供函数、命令和默认按键映射，会用译文替换当前行、当前词或选中的文本。目标语言默认是中文。

## 依赖

- Vim 8.0+
- 已安装 [`hymt`](https://github.com/Yunus4832/hymt) CLI，并且 `hymt` 命令在 `PATH` 中
- 已经为 `hymt` 配置好可用的翻译后端，例如本地 Hy-MT2 部署，或者其他
  OpenAI-compatible LLM API

先安装 CLI：

```bash
cargo install --git https://github.com/Yunus4832/hymt
```

然后先配置 `hymt`。只安装 CLI 还不能直接翻译：`hymt` 需要一个可访问的
OpenAI-compatible `/v1/chat/completions` endpoint、API key 和 model 配置。

如果使用本地 Hy-MT2 部署，请参考上游文档：

- [使用 llama.cpp 本地运行 Hy-MT2](https://github.com/Yunus4832/hymt/blob/main/docs/local-hymt2-llama-cpp.zh-CN.md)

如果使用已有的 LLM API，可以创建或编辑 `hymt` 配置：

```bash
hymt init
```

默认配置路径：

```text
~/.config/hymt/config.toml
```

配置示例：

```toml
base_url = "http://127.0.0.1:8000/v1"
api_key = "local-hymt2"
model = "tencent/Hy-MT2-1.8B-GGUF"

from = "English"
to = "中文"
```

使用 Vim 插件前，建议先在终端确认 CLI 可以正常翻译：

```bash
echo "Hello world." | hymt
```

这个插件本身不实现翻译逻辑，所有翻译能力都依赖已经配置好的 `hymt` CLI 项目。

## 安装

使用 vim-plug：

```vim
Plug 'Yunus4832/hymt.vim'
```

本地开发时也可以：

```vim
Plug '~/Desktop/code/hymt.vim'
```

## 使用

默认映射都在 `<leader>h` 下面。

| 模式 | 映射 | 行为 |
| --- | --- | --- |
| Normal | `<leader>ht` | 翻译当前行到默认语言 |
| Normal | `<leader>hl` | 翻译当前行到默认语言 |
| Normal | `<leader>hL` | 翻译当前行到英文 |
| Normal | `<leader>hw` | 翻译当前词到默认语言 |
| Normal | `<leader>hW` | 翻译当前词到英文 |
| Normal | `<leader>hc` | 翻译当前行到中文 |
| Normal | `<leader>he` | 翻译当前行到英文 |
| Visual | `<leader>ht` | 翻译选区到默认语言 |
| Visual | `<leader>hs` | 翻译选区到默认语言 |
| Visual | `<leader>hc` | 翻译选区到中文 |
| Visual | `<leader>he` | 翻译选区到英文 |

也可以手动执行命令：

```vim
:'<,'>Hymt
:'<,'>Hymt English
:'<,'>Hymt Japanese
:HymtLine English
:HymtWord 中文
:HymtVisual English
```

也可以翻译行范围：

```vim
:10,20Hymt English
```

## 配置

```vim
let g:hymt_command = 'hymt'
let g:hymt_default_to = '中文'
```

如果不想启用默认按键映射：

```vim
let g:hymt_no_default_mappings = 1
```

推荐改为映射 `<Plug>` 入口：

```vim
nmap <leader>l <Plug>(hymt-line)
nmap <leader>w <Plug>(hymt-word)
nmap <leader>e <Plug>(hymt-line-to-english)
nmap <leader>c <Plug>(hymt-line-to-chinese)
xmap <leader>t <Plug>(hymt-visual)
xmap <leader>e <Plug>(hymt-visual-to-english)
xmap <leader>c <Plug>(hymt-visual-to-chinese)
```

可直接调用的函数：

```vim
call hymt#TranslateRange(1, 3, 'English')
call hymt#TranslateLine('中文')
call hymt#TranslateWord('English')
call hymt#TranslateVisual('')
```

`hymt.vim` 会调用 `hymt` CLI 完成翻译，所以 CLI 的配置文件和
`HYMT_BASE_URL`、`HYMT_API_KEY`、`HYMT_MODEL` 等环境变量都会继续生效。
