" standard vim options
hi clear
set autoindent            " always set autoindenting on
set backspace=2           " allow backspacing over everything in insert mode
set cindent               " c code indenting
set diffopt=filler,iwhite " keep files synced and ignore whitespace
set foldlevel=0           " show contents of all folds
set foldcolumn=0
set foldmethod=indent     " use indent unless overridden
set guioptions-=m         " remove menu from the gui
set guioptions-=t         " remove toolbar
set hidden                " hide buffers instead of closing
set history=50            " keep 50 lines of command line history
set ignorecase            " do case insensitive matching
set incsearch             " incremental search
set laststatus=2          " always have status bar
set linebreak             " this displays long lines as wrapped at word boundries
set matchtime=10          " time to flash the brack with showmatch
set nobackup              " don't keep a backup file
set nocompatible          " use vim defaults (much better!)
set nofen                 " disable folds
set notimeout             " i like to be pokey
set ttimeout              " timeout on key-codes
set ttimeoutlen=100       " timeout on key-codes after 100ms
set ruler                 " the ruler on the bottom is useful
set scrolloff=1           " dont let the curser get too close to the edge
set showcmd               " show (partial) command in status line.
set showmatch             " show matching brackets.
set textwidth=0           " don't wrap words by default
set textwidth=80          " this wraps a line with a break when you reach 80 chars
set virtualedit=block     " let blocks be in virutal edit mode
set wildmenu              " this is used with wildmode(full) to cycle options
set autoread
set hlsearch
set noswapfile
set autowrite
set nowrap
set nornu
set inccommand=nosplit
set signcolumn=number
syntax enable

" tab settings
set tabstop=4
set expandtab
set shiftwidth=4
set softtabstop=4

"Longer Set options
"set cscopequickfix=s-,c-,d-,i-,t-,e-,g-,f-   " useful for cscope in quickfix
set listchars=tab:>-,trail:-                 " prefix tabs with a > and trails with -
set tags+=./.tags;/,./tags;/                 " set ctags
set wildmode=list:longest,full               " list all options, match to the longest

set path+=.,..,../..,../../..,../../../..,/usr/include

" Suffixes that get lower priority when doing tab completion for filenames.
" These are files I am not likely to want to edit or read.
set suffixes=.bak,~,.swp,.o,.info,.aux,.log,.dvi,.bbl,.blg,.brf,.cb,.ind,.idx,.ilg,.inx,.out,.toc,.class,.test.js

" viminfo options
" read/write a .viminfo file, don't store more than
" 50 lines of registers
set viminfo='20,\"50

"Set variables for plugins to use

"vimspell variables
"don't automatically spell check!
let spell_auto_type=""

" Modern tag/symbol navigation alternatives:
" Use :Telescope lsp_document_symbols for document outline
" Use :Telescope lsp_workspace_symbols for workspace symbols
" Use g0 for LSP document symbols, gW for workspace symbols
" Use <c-q> for file finder, <c-f> for live grep

" LargeFile.vim settings
" don't run syntax and other expensive things on files larger than NUM megs
let g:LargeFile = 100

"Turn on filetype plugins to automagically
"Grab commands for particular filetypes.
"Grabbed from $VIM/ftplugin
filetype plugin on
filetype indent on

"map \e to edit a file from the directory of the current buffer
if has("unix")
  nmap <leader>e :e <c-r>=expand("%:p:h") . "/"<cr>
else
  nmap <leader>,e :e <c-r>=expand("%:p:h") . "\\"<cr>
endif

"When editing a file, make screen display the name of the file you are editing
"Enabled by default. Either unlet variable or set to 0 in your .vimrc to disable.
let g:EnvImprovement_SetTitleEnabled = 1
let g:airline#extensions#branch#vcs_checks = []
function! SetTitle()
  if exists("g:EnvImprovement_SetTitleEnabled") && g:EnvImprovement_SetTitleEnabled && $TERM =~ "^screen"
    let l:title = 'vi: ' . expand('%:t')

    if (l:title != 'vi: __Tag_List__')
      let l:truncTitle = strpart(l:title, 0, 15)
      silent exe '!echo -e -n "\033k' . l:truncTitle . '\033\\"'
    endif
  endif
endfunction

" Run it every time we change buffers
autocmd BufEnter,BufFilePost * call SetTitle()

"Automatically delete trailing whitespace on write for specified filetypes
" grab the file list from the variable g:EnvImprovement_DeleteWsFiletypes
" the variable should be of type list
function! DeleteTrailingWhitespace()
  let l:EnvImprovement_SaveCursor = getpos('.')
  %s/\s\+$//e
  call setpos('.', l:EnvImprovement_SaveCursor)
endfunction

if exists("g:EnvImprovement_DeleteWsFiletypes") && !empty(g:EnvImprovement_DeleteWsFiletypes)
  let filetypeString = join(g:EnvImprovement_DeleteWsFiletypes, ',')
  execute 'autocmd FileType ' . filetypeString  . ' autocmd BufWritePre <buffer> :call DeleteTrailingWhitespace()'
endif

" Bootstrap lazy.nvim
lua << EOF
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Setup lazy.nvim
require("lazy").setup({
  -- File management
  "tpope/vim-vinegar",
  "preservim/nerdtree",
  
  -- Mason and LSP (optimized for performance)
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    config = function()
      require("mason").setup({
        ui = {
          icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗"
          }
        }
      })
      -- Add Mason bin directory to PATH
      local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
      vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
    end
  },
  
  {
    "williamboman/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason.nvim" },
    opts = {
      ensure_installed = {
        "lua_ls",
        "ts_ls", 
        "bashls",
        "jsonls",
        "gopls",
      },
      automatic_installation = false, -- Disable for performance
    }
  },
  
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-lspconfig.nvim", "cmp-nvim-lsp" },
    config = function()
      -- Get capabilities with fallback
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local has_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      if has_cmp then
        capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
      end
      
      -- Common on_attach function
      local on_attach = function(client, bufnr)
        vim.api.nvim_buf_set_option(bufnr, 'omnifunc', 'v:lua.vim.lsp.omnifunc')
      end
      
      -- Setup ts_ls (TypeScript)
      vim.lsp.config('ts_ls', {
        cmd = { 'typescript-language-server', '--stdio' },
        root_markers = { 'tsconfig.json', 'package.json', 'jsconfig.json', '.git' },
        capabilities = capabilities,
        on_attach = on_attach,
      })
      
      -- Setup lua_ls (Lua)
      vim.lsp.config('lua_ls', {
        cmd = { 'lua-language-server' },
        root_markers = { '.luarc.json', '.luarc.jsonc', '.luacheckrc', '.stylua.toml', 'stylua.toml', 'selene.toml', 'selene.yml', '.git' },
        capabilities = capabilities,
        on_attach = on_attach,
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = {
              library = vim.api.nvim_get_runtime_file("", true),
              checkThirdParty = false,
            },
            telemetry = { enable = false },
          },
        },
      })
      
      -- Setup pyright (Python)
      vim.lsp.config('pyright', {
        cmd = { 'pyright-langserver', '--stdio' },
        root_markers = { 'pyrightconfig.json', 'pyproject.toml', 'setup.py', 'setup.cfg', 'requirements.txt', 'Pipfile', '.git' },
        capabilities = capabilities,
        on_attach = on_attach,
        settings = {
          python = {
            analysis = {
              typeCheckingMode = "basic",
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
            },
          },
        },
      })
      
      -- Setup bashls (Bash)
      vim.lsp.config('bashls', {
        cmd = { 'bash-language-server', 'start' },
        root_markers = { '.git' },
        capabilities = capabilities,
        on_attach = on_attach,
      })
      
      -- Setup jsonls (JSON)
      vim.lsp.config('jsonls', {
        cmd = { 'vscode-json-language-server', '--stdio' },
        root_markers = { '.git' },
        capabilities = capabilities,
        on_attach = on_attach,
      })
      
      -- Setup gopls (Go)
      vim.lsp.config('gopls', {
        cmd = { 'gopls' },
        root_markers = { 'go.mod', 'go.work', '.git' },
        capabilities = capabilities,
        on_attach = on_attach,
        settings = {
          gopls = {
            analyses = {
              unusedparams = true,
              shadow = true,
            },
            staticcheck = true,
            gofumpt = true,
          },
        },
      })
      
      -- Enable the configured servers for buffers
      vim.api.nvim_create_autocmd('FileType', {
        pattern = { 'typescript', 'javascript', 'typescriptreact', 'javascriptreact', 'typescript.tsx', 'javascript.jsx' },
        callback = function(args)
          vim.lsp.enable('ts_ls')
        end,
      })
      
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'lua',
        callback = function(args)
          vim.lsp.enable('lua_ls')
        end,
      })
      
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'python',
        callback = function(args)
          vim.lsp.enable('pyright')
        end,
      })
      
      vim.api.nvim_create_autocmd('FileType', {
        pattern = { 'sh', 'bash' },
        callback = function(args)
          vim.lsp.enable('bashls')
        end,
      })
      
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'json',
        callback = function(args)
          vim.lsp.enable('jsonls')
        end,
      })
      
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'go',
        callback = function(args)
          vim.lsp.enable('gopls')
        end,
      })
    end
  },
  
  -- Completion (lazy loaded for performance)
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-nvim-lsp", 
      "hrsh7th/cmp-path",
      "hrsh7th/vim-vsnip",
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        sources = {
          { name = "nvim_lsp" },
          { name = "path" },
          { name = "buffer" },
        },
        snippet = {
          expand = function(args)
            vim.fn["vsnip#anonymous"](args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<c-x><c-o>"] = cmp.mapping.complete(),
          ["<c-space>"] = cmp.mapping.complete(),
          ["<up>"] = cmp.mapping.select_prev_item(),
          ["<down>"] = cmp.mapping.select_next_item(),
          ["<cr>"] = cmp.mapping.confirm({ select = true }),
          ["<c-e>"] = cmp.mapping.close(),
        }),
      })
    end
  },
  
  -- Snippet engine (lazy loaded)
  {
    "hrsh7th/vim-vsnip",
    event = "InsertEnter",
  },

  -- Treesitter (lazy loaded for performance)
  {
    "nvim-treesitter/nvim-treesitter",
    event = { "BufReadPost", "BufNewFile" },
    build = ":TSUpdate",
    config = function()

      require'nvim-treesitter.configs'.setup {
        ignore_install = { "ipkg" },
        ensure_installed = { "bash", "c", "cpp", "css", "go", "html", "javascript", "json", "lua", "python", "rust", "typescript" },
        highlight = {
          enable = true,
          additional_vim_regex_highlighting = false,
          disable = disable_function,
        },
        ensure_installed = "all",
        indent = { enable = true },
        incremental_selection = {
          enable = true,
          keymaps = {
            init_selection = "=",
            node_incremental = "=",
            node_decremental = "-",
            scope_incremental = "+",
          },
        },
        textobjects = {
          enable = true,
          select = {
            enable = true,
            keymaps = {
              ["ib"] = "@block.inner",
              ["ab"] = "@block.outer",
              ["ic"] = "@class.inner",
              ["ac"] = "@class.outer",
              ["id"] = "@conditional.inner",
              ["ad"] = "@conditional.outer",
              ["if"] = "@function.inner",
              ["af"] = "@function.outer",
              ["ia"] = "@parameter.inner",
              ["aa"] = "@parameter.outer",
            },
          },
          move = {
            enable = true,
            goto_next_start = { ["]m"] = "@function.outer", ["]]"] = "@class.outer" },
            goto_next_end = { ["]M"] = "@function.outer", ["]["] = "@class.outer" },
            goto_previous_start = { ["[m"] = "@function.outer", ["[["] = "@class.outer" },
            goto_previous_end = { ["[M"] = "@function.outer", ["[]"] = "@class.outer" },
          },
          swap = {
            enable = true,
            swap_next = {
              ["ta"] = "@parameter.inner",
              ["tf"] = "@function.outer",
              ["tb"] = "@block.outer",
            },
            swap_previous = {
              ["tA"] = "@parameter.inner",
              ["tF"] = "@function.outer",
              ["tB"] = "@block.outer",
            },
          },
        },
      }
    end
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    config = function()
      require("treesitter-context").setup({
        enable = true,
        throttle = true,
        max_lines = 0,
        patterns = {
          default = {
            "class",
            "function",
            "method",
          },
        },
      })
    end
  },

  -- Telescope
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require('telescope').setup({
        defaults = {
          mappings = {
            i = {
              ["<C-u>"] = false,
              ["<C-d>"] = false,
            },
          },
        },
      })
    end
  },

  -- Git
  "tpope/vim-fugitive",

  -- Editing enhancements
  "tpope/vim-surround",
  "scrooloose/nerdcommenter",

  -- UI
  "vim-airline/vim-airline",
  "mhinz/vim-startify",

  -- Command line enhancement
  "gelguy/wilder.nvim",

  -- Fuzzy finder
  {
    "junegunn/fzf",
    build = ":call fzf#install()"
  },
  "junegunn/fzf.vim",

  -- LSP enhancements
  {
    "https://git.sr.ht/~whynothugo/lsp_lines.nvim",
    config = function()
      require("lsp_lines").setup()
      vim.diagnostic.config({
        virtual_text = false,
      })
      -- Ensure diagnostics are enabled by default
      vim.diagnostic.enable()
    end
  },

  -- Symbol outline (modern taglist replacement)
  {
    "stevearc/aerial.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons"
    },
    config = function()
      require("aerial").setup({
        backends = { "lsp", "treesitter", "markdown", "asciidoc", "man" },
        layout = {
          max_width = { 40, 0.2 },
          width = nil,
          min_width = 10,
          win_opts = {},
          default_direction = "prefer_right",
          placement = "window",
          preserve_equality = false,
        },
        attach_mode = "window",
        close_automatic_events = {},
        keymaps = {
          ["?"] = "actions.show_help",
          ["g?"] = "actions.show_help",
          ["<CR>"] = "actions.jump",
          ["<2-LeftMouse>"] = "actions.jump",
          ["<C-v>"] = "actions.jump_vsplit",
          ["<C-s>"] = "actions.jump_split",
          ["p"] = "actions.scroll",
          ["<C-j>"] = "actions.down_and_scroll",
          ["<C-k>"] = "actions.up_and_scroll",
          ["{"] = "actions.prev",
          ["}"] = "actions.next",
          ["[["] = "actions.prev_up",
          ["]]"] = "actions.next_up",
          ["q"] = "actions.close",
          ["o"] = "actions.tree_toggle",
          ["za"] = "actions.tree_toggle",
          ["O"] = "actions.tree_toggle_recursive",
          ["zA"] = "actions.tree_toggle_recursive",
          ["l"] = "actions.tree_open",
          ["zo"] = "actions.tree_open",
          ["L"] = "actions.tree_open_recursive",
          ["zO"] = "actions.tree_open_recursive",
          ["h"] = "actions.tree_close",
          ["zc"] = "actions.tree_close",
          ["H"] = "actions.tree_close_recursive",
          ["zC"] = "actions.tree_close_recursive",
          ["zr"] = "actions.tree_increase_fold_level",
          ["zR"] = "actions.tree_open_all",
          ["zm"] = "actions.tree_decrease_fold_level",
          ["zM"] = "actions.tree_close_all",
          ["zx"] = "actions.tree_sync_folds",
          ["zX"] = "actions.tree_sync_folds",
        },
        lazy_load = true,
        disable_max_lines = 10000,
        disable_max_size = 2000000,
        filter_kind = {
          "Class",
          "Constructor",
          "Enum",
          "Function",
          "Interface",
          "Module",
          "Method",
          "Struct",
        },
        highlight_mode = "split_width",
        highlight_closest = true,
        highlight_on_hover = false,
        highlight_on_jump = 300,
        icons = {},
        ignore = {
          unlisted_buffers = false,
          diff_windows = true,
          filetypes = {},
          buftypes = "special",
          wintypes = "special",
        },
        manage_folds = false,
        link_folds_to_tree = false,
        link_tree_to_folds = true,
        nerd_font = "auto",
        on_attach = function(bufnr)
          vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
          vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
        end,
        on_first_symbols = function(bufnr) end,
        open_automatic = false,
        post_jump_cmd = "normal! zz",
        post_parse_symbol = function(bufnr, item, ctx)
          return true
        end,
        post_add_all_symbols = function(bufnr, items, ctx)
          return items
        end,
        show_guides = false,
        float = {
          border = "rounded",
          relative = "cursor",
          max_height = 0.9,
          height = nil,
          min_height = { 8, 0.1 },
        },
        lsp = {
          diagnostics_trigger_update = true,
          update_when_errors = true,
          update_delay = 300,
          priority = {
            pyright = 10,
          },
        },
        treesitter = {
          update_delay = 300,
        },
        markdown = {
          update_delay = 300,
        },
        asciidoc = {
          update_delay = 300,
        },
        man = {
          update_delay = 300,
        },
      })
    end
  },

  -- Games
  "vim-scripts/TeTrIs.vim",
})
EOF

" Required:
filetype plugin indent on
syntax enable

" plugin settings
"""""""""""""""""""""
" vim closetag
let g:closetag_filenames = "*.html,*.xhtml,*.phtml,*.erb,*.jsx,*.tsx,*.js"
"let g:closetag_shortcut = '>'

" <TAB>: completion.
inoremap <expr><TAB>  pumvisible() ? "\<C-n>" : "\<TAB>"

" nerdtree
nnoremap <C-S-e> :NERDTreeToggle<CR>

" wilder nvim
" Key bindings can be changed, see below
call wilder#setup({'modes': [':', '/', '?']})

"typescript vim
augroup tsx
  au!
  autocmd BufNewFile,BufRead *.tsx   set syntax=typescript
augroup END

" mappings
nnoremap <silent> gd          <cmd>lua vim.lsp.buf.declaration()<cr>
nnoremap <silent> <c-]>       <cmd>lua vim.lsp.buf.definition()<cr>
nnoremap <silent> <leader>dt  <cmd>lua vim.diagnostic.enable(not vim.diagnostic.is_enabled())<cr>
nnoremap <silent> <space>     <cmd>lua vim.lsp.buf.hover()<cr>
nnoremap <silent> gD          <cmd>lua vim.lsp.buf.implementation()<cr>
nnoremap <silent> 1gD         <cmd>lua vim.lsp.buf.type_definition()<cr>
nnoremap <silent> gr          <cmd>lua vim.lsp.buf.references()<cr>
nnoremap <silent> gn          <cmd>lua vim.lsp.buf.rename()<cr>
nnoremap <silent> g0          <cmd>lua vim.lsp.buf.document_symbol()<cr>
nnoremap <silent> gW          <cmd>lua vim.lsp.buf.workspace_symbol()<cr>
nnoremap <silent> ga          <cmd>lua vim.lsp.buf.code_action()<cr>
vnoremap <silent> ga          :<c-u>lua vim.lsp.buf.range_code_action()<cr>
nnoremap <silent> <c-e>       <cmd>lua vim.diagnostic.open_float()<cr>
nnoremap <silent> H           <cmd>lua vim.diagnostic.goto_prev()<cr>
nnoremap <silent> L           <cmd>lua vim.diagnostic.goto_next()<cr>
inoremap <silent> <c-s>       <cmd>lua vim.lsp.buf.signature_help()<cr>
" Aerial keybindings (replacement for taglist)
nnoremap <silent> <leader>to  :AerialToggle<CR>
nnoremap <silent> <leader>tc  :AerialClose<CR>

" Telescope keybindings for navigation
nnoremap <silent> <leader>tq  <cmd>Telescope find_files<cr>
nnoremap <silent> <leader>tf  <cmd>Telescope live_grep<cr>
nnoremap <silent> <leader>ts  <cmd>Telescope lsp_document_symbols<CR>
nnoremap <silent> <leader>tw  <cmd>Telescope lsp_workspace_symbols<CR>

" Mason keybindings for LSP server management
nnoremap <silent> <leader>mm  <cmd>Mason<CR>
nnoremap <silent> <leader>ml  <cmd>MasonLog<CR>
nnoremap <silent> <leader>mu  <cmd>MasonUpdate<CR>

" LSP management commands
nnoremap <silent> <leader>li  <cmd>LspInfo<CR>
nnoremap <silent> <leader>lr  <cmd>LspRestart<CR>

" Custom command to open config file in new vsplit
command! Config vsplit ~/.config/nvim/init.vim

" auto format
augroup lspAutoFormat
  autocmd!
  autocmd BufWritePre *.ts lua vim.lsp.buf.format()
augroup END

" completion
set completeopt=menuone,noselect
set shortmess=filnxtToOFAc

" lightline
"let g:lightline = {
      "\ 'component_function': {
      "\   'filename': 'LightlineFilename',
      "\ }
      "\ }

"function! LightlineFilename()
  "let root = fnamemodify(get(b:, 'git_dir'), ':h')
  "let path = expand('%:p')
  "if path[:len(root)-1] ==# root
    "return path[len(root)+1:]
  "endif
  "return expand('%')
  "endfunction

" FzF
"set rtp+=~/.fzf
set rtp+=/usr/local/opt/fzf
map <C-p> :Files .<CR>
"""""""""""""""""""""

" colorscheme, term colours, hidden chars and font
colorscheme darkblue
set notermguicolors
augroup filetype javascript syntax=javascript
  hi Normal ctermbg=None ctermfg=White
  hi Constant ctermfg=None
  hi DiagnosticError ctermfg=yellow
  hi StatusLine ctermbg=none cterm=bold ctermfg=LightGrey
  hi Search ctermbg=White ctermfg=Black
  hi Visual ctermbg=Black ctermfg=White
  hi Comment ctermfg=255 ctermbg=240
  hi Special ctermfg=LightBlue
  hi IncSearch ctermbg=Black ctermfg=White
  hi CursorLineNr ctermfg=LightGrey
  hi LineNr ctermfg=DarkGrey
  hi Operator ctermfg=Yellow
  hi Error ctermfg=Red
  hi Boolean ctermfg=Red
  hi Type ctermfg=170
  hi NonText ctermfg=White
  hi ErrorMsg ctermbg=Red ctermfg=White
  hi PmenuThumb ctermbg=15 ctermfg=Black
  hi ModeMsg ctermfg=White
  hi Normal guibg=NONE ctermbg=NONE
  highlight ExtraWhitespace ctermbg=red
  match ExtraWhitespace /\s\+$/
  set guifont=Consolas:h10
  set listchars=tab:>\ ,eol:¬,trail:.
  set statusline=%<\ %f\ %m%r%y%w%=%l\/%-6L\ %3c

  " language specific
  hi jsImport ctermfg=LightGrey
  hi jsFrom ctermfg=LightGrey
  hi jsModuleAs ctermfg=LightGrey
  hi jsExport ctermfg=LightBlue
  hi jsThis ctermbg=None ctermfg=White
  hi jsReturn ctermfg=Yellow
  hi jsNull ctermfg=Red

  " line numbering
  set number
  "set number relativenumber
  "autocmd InsertEnter * set rnu
  "autocmd InsertEnter * set nornu
  "autocmd WinEnter * set rnu
  "autocmd WinLeave * set nornu

  " text bubbling
  nmap <S-k> ddkP
  nmap <S-j> ddp
  vmap <S-k> xkP`[V`]
  vmap <S-j> xp`[V`]

  " key bindings
  " tagbar
  "nnoremap <C-S>    :TagbarToggle<CR>
  " tabs
  nnoremap <S-tab>    :tabprevious<CR>
  nnoremap <tab>    :tabnext<CR>
  nnoremap <C-t>    :tabnew<CR>
  " stop highlighting for :hlsearch
  nnoremap <C-S-a>    :noh<CR>
  :set mouse=a
  autocmd BufEnter * :syntax sync fromstart
