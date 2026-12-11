# hymt.vim

用 [`hymt`](https://github.com/Yunus4832/hymt) CLI 翻译 Vim 选区的插件。

在 Vim 弹窗中预览译文、显示并复制译文，或直接替换缓冲区中的文本。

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

在 Vim 中执行 `:help hymt` 即可查看插件帮助。手动安装时，将插件加入 `runtimepath` 后执行 `:helptags ALL` 生成帮助索引。

默认映射都在 `<leader>h` 下面。

小写键按配置的 `from` → `to` 翻译，大写键反向翻译。缺省语言对是英文和中文。

| 映射 | 普通模式 | 可视模式 |
| --- | --- | --- |
| `<leader>hl` / `<leader>hL` | 弹窗预览当前行 | 弹窗预览选区 |
| `<leader>hw` / `<leader>hW` | 弹窗预览光标下的词 | |
| `<leader>hy` / `<leader>hY` | 显示当前行的译文并复制到系统剪贴板 | 显示选区的译文并复制到系统剪贴板 |
| `<leader>hr` / `<leader>hR` | 用译文替换当前行 | 用译文替换选区，块选区按整行替换 |

复制映射优先使用 Vim 的系统剪贴板。终端 Vim 也可以通过 `wl-copy`、`xclip`、`xsel` 或 `pbcopy` 复制。译文同时会显示在消息区，可以用 `:messages` 回看。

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

### 弹窗预览

预览需要带 `+popupwin` 的 Vim。译文会显示在光标旁，原缓冲区内容保持原样。按 `Esc` 或移动光标可关闭弹窗。
较长的译文可以用 `PageUp` 和 `PageDown` 翻页。
支持 `getregion()` 的 Vim 可以预览块选区内的文本，旧版本会预览块选区覆盖的整行。

```vim
:HymtPreview English
:HymtPreviewWord 中文
:HymtPreviewVisual Japanese
:10,20HymtPreview English
```

`HymtPreviewVisual` 使用最近一次可视选区。也可以用 `:'<,'>HymtPreview` 预览选区覆盖的整行。

## 配置

双向映射读取 `hymt` CLI 的 `from` 和 `to`。优先级从高到低为 Vim 变量、`HYMT_FROM` 和 `HYMT_TO` 环境变量、CLI 配置文件、英文和中文的缺省值。反向翻译要求 `from` 为具体语言，例如 `English`。

```vim
let g:hymt_command = 'hymt'
let g:hymt_default_from = 'English'
let g:hymt_default_to = '中文'
```

需要使用支持 `--system-prompt` 的 `hymt` CLI。Vim 会传入自己的系统提示词，
要求保留文档注释标记、XML 标签和属性。可在 vimrc 中覆盖：

```vim
let g:hymt_system_prompt = '保留注释标记和 XML 标签，只输出译文。'
```

设置为空字符串时省略系统消息。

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
nmap <leader>p <Plug>(hymt-preview)
nmap <leader>P <Plug>(hymt-preview-word)
xmap <leader>p <Plug>(hymt-preview-visual)
nmap <leader>y <Plug>(hymt-copy-forward)
xmap <leader>Y <Plug>(hymt-copy-reverse)
```

可直接调用的函数：

```vim
call hymt#TranslateRange(1, 3, 'English')
call hymt#TranslateLine('中文')
call hymt#TranslateWord('English')
call hymt#TranslateVisual('')
call hymt#PreviewRange(1, 3, 'English')
call hymt#PreviewWord('中文')
call hymt#PreviewVisual('')
```

`hymt.vim` 会调用 `hymt` CLI 完成翻译，所以 CLI 的配置文件和
`HYMT_BASE_URL`、`HYMT_API_KEY`、`HYMT_MODEL` 等环境变量都会继续生效。
