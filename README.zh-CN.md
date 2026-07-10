# hymt.vim

用 [`hymt`](https://github.com/Yunus4832/hymt) CLI 翻译 Vim 选区的插件。

插件提供函数、命令和默认按键映射，会用译文替换当前行、当前词或选中的文本。目标语言默认是中文。

## 依赖

- Vim 8.0+
- 已安装 [`hymt`](https://github.com/Yunus4832/hymt) CLI，并且 `hymt` 命令在 `PATH` 中

先安装 CLI：

```bash
cargo install --git https://github.com/Yunus4832/hymt
```

这个插件本身不实现翻译逻辑，所有翻译能力都依赖 `hymt` CLI 项目。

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
