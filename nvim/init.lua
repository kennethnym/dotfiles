function init_lazy_nvim()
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
	require("lazy").setup(PLUGINS, {
		rocks = { enabled = false },
	})
end

function define_keymaps()
	vim.api.nvim_set_keymap("n", "J", "10j", { noremap = true, silent = true })

	-- space+f to open telescope browser in normal mode
	vim.api.nvim_set_keymap("n", "<space>f", ":NvimTreeToggle<CR>", { noremap = true })

	-- space+l to open lazy plugin mgr in normal mode
	vim.api.nvim_set_keymap("n", "<space>l", ":Lazy home<CR>", { noremap = true })

	vim.api.nvim_set_keymap("n", "<space>t", ":FloatermToggle<CR>", { noremap = true })

	-- keymap for nvim-lspconfig
	-- Global mappings.
	-- See `:help vim.diagnostic.*` for documentation on any of the below functions
	vim.keymap.set("n", "<space>e", vim.diagnostic.open_float)
	vim.keymap.set("n", "<space>q", vim.diagnostic.setloclist)

	-- Use LspAttach autocommand to only map the following keys
	-- after the language server attaches to the current buffer
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("UserLspConfig", {}),
		callback = function(ev)
			-- Enable completion triggered by <c-x><c-o>
			vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc"

			-- Buffer local mappings.
			-- See `:help vim.lsp.*` for documentation on any of the below functions
			local opts = { buffer = ev.buf }
			vim.keymap.set("n", "<space>D", vim.lsp.buf.declaration, opts)
			vim.keymap.set("n", "<space>d", vim.lsp.buf.definition, opts)
			vim.keymap.set({ "n", "v" }, "<space>a", vim.lsp.buf.code_action, opts)
			vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
			vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
			vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, opts)
			vim.keymap.set("n", "<space>wa", vim.lsp.buf.add_workspace_folder, opts)
			vim.keymap.set("n", "<space>wr", vim.lsp.buf.remove_workspace_folder, opts)
			vim.keymap.set("n", "<space>wl", function()
				print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
			end, opts)
			vim.keymap.set("n", "<space>r", vim.lsp.buf.rename, opts)
			vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)

			vim.keymap.set("n", "<space>h", ":ClangdSwitchSourceHeader<CR>", { noremap = true })
		end,
	})

	local builtin = require("telescope.builtin")
	vim.keymap.set("n", "<space>F", builtin.find_files, {})
	vim.keymap.set("n", "<space>g", builtin.live_grep, {})
	vim.keymap.set("n", "<space>b", builtin.buffers, {})
	vim.keymap.set("n", "<space>u", builtin.lsp_references, {})

	local conform = require("conform")
	vim.keymap.set("n", "<space>=", function()
		conform.format({ timeout_ms = 2000, lsp_fallback = true })
	end, { noremap = true, silent = true })
end

function define_vscode_keymaps()
	local vscode = require("vscode")

	local function action(command)
		return function()
			vscode.action(command)
		end
	end

	vim.api.nvim_set_keymap("n", "J", "10j", { noremap = true, silent = true })
	vim.keymap.set("n", "<space>e", action("editor.action.showHover"))
	vim.keymap.set("n", "<space>d", action("editor.action.revealDefinition"))
	vim.keymap.set("n", "<space>F", action("workbench.action.quickOpen"))
	vim.keymap.set("n", "<space>f", action("workbench.view.explorer"))
	vim.keymap.set("n", "<space>r", action("editor.action.rename"))
	vim.keymap.set("n", "<space>g", action("workbench.action.findInFiles"))
	vim.keymap.set("n", "[d", action("editor.action.marker.prevInFiles"))
	vim.keymap.set("n", "]d", action("editor.action.marker.nextInFiles"))
	vim.keymap.set("n", "<Esc>", action("workbench.action.closeSidebar"))
end

function setup_plugins()
	require("nvim-treesitter").install({
		"c",
		"lua",
		"vim",
		"vimdoc",
	})

	require("no-neck-pain").setup({
		width = 120,
		fallbackOnBufferDelete = true,
		autocmds = {
			enableOnVimEnter = "safe", -- Defer splits until Lazy has closed its popup.
			reloadOnColorSchemeChange = true,
		},
	})

	require("nvim-tree").setup({
		disable_netrw = false,
		hijack_netrw = true,
		respect_buf_cwd = true,
		sync_root_with_cwd = true,
		filters = { dotfiles = false, custom = { "^.git$" } },
		view = {
			relativenumber = true,
			signcolumn = "no",
			float = {
				enable = true,
				open_win_config = function()
					local screen_w = vim.opt.columns:get()
					local screen_h = vim.opt.lines:get() - vim.opt.cmdheight:get()
					local window_w = screen_w * 0.5
					local window_h = screen_h * 0.5
					local window_w_int = math.floor(window_w)
					local window_h_int = math.floor(window_h)
					local center_x = (screen_w - window_w) / 2
					local center_y = ((vim.opt.lines:get() - window_h) / 2) - vim.opt.cmdheight:get()
					return {
						border = "rounded",
						relative = "editor",
						row = center_y,
						col = center_x,
						width = window_w_int,
						height = window_h_int,
					}
				end,
			},
			width = function()
				return math.floor(vim.opt.columns:get() * 0.5)
			end,
		},
	})

	local telescope = require("telescope")
	telescope.setup({
		defaults = {
			file_ignore_patterns = { "node_modules" },
		},

		extensions = {
			["ui-select"] = {
				require("telescope.themes").get_dropdown({}),

				-- pseudo code / specification for writing custom displays, like the one
				-- for "codeactions"
				-- specific_opts = {
				--   [kind] = {
				--     make_indexed = function(items) -> indexed_items, width,
				--     make_displayer = function(widths) -> displayer
				--     make_display = function(displayer) -> function(e)
				--     make_ordinal = function(e) -> string
				--   },
				--   -- for example to disable the custom builtin "codeactions" display
				--      do the following
				--   codeactions = false,
				-- }
			},
		},
	})
	telescope.load_extension("ui-select")

	require("nvim-web-devicons").setup()

	local lsps = {
		lua_ls = {
			settings = {
				Lua = {
					diagnostics = {
						globals = { "vim" },
					},
					completion = {
						callSnippet = "Replace",
					},
					-- You can toggle below to ignore Lua_LS's noisy missing-fields warnings
					-- diagnostics = { disable = { 'missing-fields' } },
				},
			},
		},

		dartls = {
			cmd = { "dart", "language-server", "--protocol=lsp" },
		},

		vtsls = {
			settings = {
				typescript = {
					updateImportsOnFileMove = "prompt",
					preferences = {
						preferTypeOnlyAutoImports = true,
						useAliasesForRenames = false,
						renameShorthandProperties = false,
					},
				},
			},
		},

		clangd = {
			cmd = { "clangd", "--background-index", "--clang-tidy" },
		},
	}

	for lsp_name, config in pairs(lsps) do
		vim.lsp.config[lsp_name] = config
	end

	require("lualine").setup({
		options = {
			theme = "auto",
			icons_enabled = true,
			component_separators = "",
			section_separators = { left = "", right = "" },
			disabled_filetypes = {
				statusline = {},
				winbar = {},
			},
			ignore_focus = {},
			always_divide_middle = true,
			globalstatus = true,
			refresh = {
				statusline = 1000,
				tabline = 1000,
				winbar = 1000,
			},
		},
		sections = {
			lualine_a = { "mode" },
			lualine_b = { "branch", "diff" },
			lualine_c = {},
			lualine_x = {},
			lualine_y = { "os.date('%a %b %d %H:%M')" },
			lualine_z = {},
		},
		inactive_sections = {
			lualine_a = {},
			lualine_b = {},
			lualine_c = {},
			lualine_x = { "location" },
			lualine_y = {},
			lualine_z = {},
		},
		tabline = {},
		winbar = {
			lualine_a = {},
			lualine_b = {
				{
					"filename",
					path = 1,
				},
			},
			lualine_c = {},
			lualine_x = { "searchcount", "encoding", "diagnostics" },
			lualine_y = { "filetype" },
			lualine_z = {},
		},
		inactive_winbar = {},
		extensions = {},
	})

	local conform = require("conform")
	conform.setup({
		-- Pick the first formatter that exists on disk (or in node_modules/.bin if you use that)
		-- for filetypes where you list multiple options.
		formatters_by_ft = {
			rust = { "rustfmt" },
			lua = { "stylua" },
			c = { "clang_format" },
			cpp = { "clang_format" },
			dart = { "dart_format" },
			python = { "black" },
			go = { "goimports" },

			-- sqlfmt reads stdin, outputs formatted sql
			sql = { "sqlfmt" },

			nix = { "nixpkgs_fmt" },

			-- Astro: prefer prettier with astro parser, with biome/oxfmt fallback if you want:
			astro = { "prettier_astro", "biome", "oxfmt", stop_after_first = true },
		},

		formatters = {
			-- Biome builtin works for JS/TS/JSON; this is optional unless you want overrides.
			biome = {
				command = "biome",
				args = { "format", "--stdin-file-path", "$FILENAME" },
				stdin = true,
			},

			-- oxfmt usually formats files (no stdin). Conform will run it on the file path.
			oxfmt = {
				command = "oxfmt",
				args = { "--write", "$FILENAME" },
				stdin = false,
			},

			-- Prettier for Astro (explicit parser). Uses stdin.
			prettier_astro = {
				command = "prettier",
				args = { "--stdin-filepath", "$FILENAME", "--parser", "astro" },
				stdin = true,
			},

			sqlfmt = {
				command = "sqlfmt",
				args = { "-" },
				stdin = true,
			},
		},
	})

	require("gitsigns").setup({
		signs = {
			add = { text = "┃" },
			change = { text = "┃" },
			delete = { text = "_" },
			topdelete = { text = "‾" },
			changedelete = { text = "~" },
			untracked = { text = "┆" },
		},
		on_attach = function(bufnr)
			local gitsigns = require("gitsigns")

			local function map(mode, l, r, opts)
				opts = opts or {}
				opts.buffer = bufnr
				vim.keymap.set(mode, l, r, opts)
			end

			-- Navigation
			map("n", "]h", function()
				if vim.wo.diff then
					vim.cmd.normal({ "]h", bang = true })
				else
					gitsigns.nav_hunk("next")
				end
			end)

			map("n", "[h", function()
				if vim.wo.diff then
					vim.cmd.normal({ "[h", bang = true })
				else
					gitsigns.nav_hunk("prev")
				end
			end)

			map("n", "<space>hr", gitsigns.reset_hunk)
			map("n", "<space>hp", gitsigns.preview_hunk)
		end,
	})
end

function config_vim()
	local default_tabwidth = 2
	local override_tabwidth = {
		cpp = 4,
		go = 4,
	}

	-- allow per directory .nvim.lua execution
	vim.o.exrc = true

	local function sync_theme()
		local light = vim.o.background == "light"
		if vim.fn.has("mac") == 1 then
			light = vim.fn.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }):match("Dark") == nil
		elseif vim.fn.executable("gsettings") == 1 then
			local mode = vim.fn.system({ "gsettings", "get", "org.gnome.desktop.interface", "color-scheme" })
			if vim.v.shell_error == 0 then
				light = not mode:match("prefer%-dark")
			end
		end

		local scheme = light and "dayfox" or "nightfox"
		if vim.g.colors_name ~= scheme then
			vim.cmd.colorscheme(scheme)
			for _, group in ipairs({ "Normal", "NormalNC", "NormalFloat", "SignColumn" }) do
				vim.api.nvim_set_hl(0, group, { bg = "none" })
			end
		end
	end
	sync_theme()
	vim.api.nvim_create_autocmd("FocusGained", { callback = sync_theme })

	vim.opt.tabstop = default_tabwidth
	vim.opt.shiftwidth = default_tabwidth
	vim.opt.number = true
	vim.opt.relativenumber = true
	vim.opt.laststatus = 3
	vim.opt.pumheight = 10
	vim.opt.scrolloff = 10
	vim.opt.listchars = {}
	vim.opt.termguicolors = true

	vim.o.guifont = "CommitMono Nerd Font:h14"
	vim.o.winborder = "bold"

	vim.g.neovide_floating_shadow = false
	vim.g.neovide_position_animation_length = 0
	vim.g.neovide_cursor_animation_length = 0.00
	vim.g.neovide_cursor_trail_size = 0
	vim.g.neovide_cursor_animate_in_insert_mode = false
	vim.g.neovide_cursor_animate_command_line = false
	vim.g.neovide_scroll_animation_far_lines = 0
	vim.g.neovide_scroll_animation_length = 0.00

	vim.diagnostic.config({ jump = { float = true } })

	vim.filetype.add({
		extension = {
			typ = "typst",
		},

		filename = {
			["Dockerfile"] = "dockerfile",
			["docker-compose.yml"] = "yaml.docker-compose",
			["docker-compose.yaml"] = "yaml.docker-compose",
			["compose.yml"] = "yaml.docker-compose",
			["compose.yaml"] = "yaml.docker-compose",
		},

		pattern = {
			["Dockerfile.*"] = "dockerfile",
			["docker%-compose%b..yml"] = "yaml.docker-compose",
			["compose%b..yml"] = "yaml.docker-compose",
		},
	})

	local augroup = vim.api.nvim_create_augroup
	local autocmd = vim.api.nvim_create_autocmd

	local conform = require("conform")

	augroup("__formatter__", { clear = true })
	autocmd("BufWritePre", {
		group = "__formatter__",
		callback = function(args)
			conform.format({
				bufnr = args.buf,
				timeout_ms = 2000,
				lsp_fallback = true,
			})
		end,
	})
	augroup("__indentation__", { clear = true })

	autocmd("FileType", {
		group = "__indentation__",
		callback = function(opts)
			local filetype = vim.bo[opts.buf].filetype
			if override_tabwidth[filetype] ~= nil then
				vim.opt.tabstop = override_tabwidth[filetype]
				vim.opt.shiftwidth = override_tabwidth[filetype]
			end
		end,
	})

	autocmd("FileType", {
		group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
		pattern = {
			"c",
			"lua",
			"vim",
			"help",
			"typescript",
		},
		callback = function(args)
			vim.treesitter.start() -- highlighting
		end,
	})

	vim.diagnostic.config({
		virtual_text = false,
		update_in_insert = true,
	})
	local signs = { Error = "󰅚 ", Warn = "󰀪 ", Hint = "󰌶 ", Info = " " }
	for type, icon in pairs(signs) do
		local hl = "DiagnosticSign" .. type
		vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
	end
end

PLUGINS = {
	{ "EdenEast/nightfox.nvim", priority = 1000 },
	{ "shortcuts/no-neck-pain.nvim" },
	{ "nvim-tree/nvim-web-devicons" },
	{ "nvim-tree/nvim-tree.lua" },
	{ "nvim-lualine/lualine.nvim" },
	{
		"mason-org/mason-lspconfig.nvim",
		opts = {
			automatic_enable = true,
		},
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"neovim/nvim-lspconfig",
		},
	},
	{ "neovim/nvim-lspconfig" },
	{ "onsails/lspkind.nvim" },
	{
		"saghen/blink.cmp",
		-- optional: provides snippets for the snippet source
		dependencies = { "rafamadriz/friendly-snippets" },

		-- use a release tag to download pre-built binaries
		version = "1.*",
		-- AND/OR build from source
		-- build = 'cargo build --release',
		-- If you use nix, you can build from source with:
		-- build = 'nix run .#build-plugin',

		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			-- 'default' (recommended) for mappings similar to built-in completions (C-y to accept)
			-- 'super-tab' for mappings similar to vscode (tab to accept)
			-- 'enter' for enter to accept
			-- 'none' for no mappings
			--
			-- All presets have the following mappings:
			-- C-space: Open menu or open docs if already open
			-- C-n/C-p or Up/Down: Select next/previous item
			-- C-e: Hide menu
			-- C-k: Toggle signature help (if signature.enabled = true)
			--
			-- See :h blink-cmp-config-keymap for defining your own keymap
			keymap = {
				preset = "default",

				["<CR>"] = { "accept", "fallback" },
			},

			appearance = {
				-- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
				-- Adjusts spacing to ensure icons are aligned
				nerd_font_variant = "mono",
			},

			-- (Default) Only show the documentation popup when manually triggered
			completion = { documentation = { auto_show = false } },

			-- Default list of enabled providers defined so that you can extend it
			-- elsewhere in your config, without redefining it, due to `opts_extend`
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
			},

			-- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
			-- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
			-- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
			--
			-- See the fuzzy documentation for more information
			fuzzy = { implementation = "prefer_rust_with_warning" },

			completion = {
				list = {
					selection = {
						preselect = true,
						auto_insert = false,
					},
				},
			},
		},
		opts_extend = { "sources.default" },
	},
	{ "stevearc/conform.nvim" },
	{
		"L3MON4D3/LuaSnip",
		-- install jsregexp (optional!).
		build = "make install_jsregexp",
	},
	{ "voldikss/vim-floaterm" },
	{
		"nvim-telescope/telescope.nvim",
		tag = "v0.2.1",
		dependencies = { "nvim-lua/plenary.nvim" },
	},
	{ "nvim-telescope/telescope-ui-select.nvim" },
	{ "lewis6991/gitsigns.nvim" },
	{
		"nvim-treesitter/nvim-treesitter",
		dependencies = { "neovim-treesitter/treesitter-parser-registry" },
		lazy = false,
		build = ":TSUpdate",
	},
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		config = true,
		cond = vim.g.vscode,
	},
	{ "windwp/nvim-ts-autotag" },
	{
		"numToStr/Comment.nvim",
		opts = {
			-- add any options here
		},
	},
}

if vim.g.vscode then
	define_vscode_keymaps()
else
	init_lazy_nvim()
	setup_plugins()
	config_vim()
	define_keymaps()
end

vim.cmd("source ~/dotfiles/nvim/macmap.vim")
