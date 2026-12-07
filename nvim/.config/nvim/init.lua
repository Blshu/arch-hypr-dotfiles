-- 1. 기본 에디터 옵션
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.termguicolors = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.smartindent = true
opt.wrap = false
opt.scrolloff = 8
opt.clipboard = "unnamedplus"
opt.laststatus = 3

-- 2. lazy.nvim 부트스트랩
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- 3. 플러그인 명세
require("lazy").setup({
    { "nvim-tree/nvim-web-devicons", lazy = true },

    -- Quickshell 알약 감성 둥근 상태바 (lualine)
    {
        "nvim-lualine/lualine.nvim",
        event = "VeryLazy",
        config = function()
            local function build_lualine()
                local p = _G.matugen_palette or {
                    bg = "#1e1e2e",
                    fg = "#cdd6f4",
                    primary = "#89b4fa",
                    secondary = "#cba6f7",
                    tertiary = "#a6e3a1",
                    surface_low = "#181825",
                    surface_mid = "#313244",
                    muted = "#6c7086",
                    error = "#f38ba8",
                }

                local matugen_theme = {
                    normal = {
                        a = { fg = p.bg, bg = p.primary, gui = "bold" },
                        b = { fg = p.fg, bg = p.surface_mid },
                        c = { fg = p.fg, bg = p.surface_low },
                    },
                    insert = {
                        a = { fg = p.bg, bg = p.tertiary, gui = "bold" },
                        b = { fg = p.fg, bg = p.surface_mid },
                    },
                    visual = {
                        a = { fg = p.bg, bg = p.secondary, gui = "bold" },
                        b = { fg = p.fg, bg = p.surface_mid },
                    },
                    replace = {
                        a = { fg = p.bg, bg = p.error, gui = "bold" },
                        b = { fg = p.fg, bg = p.surface_mid },
                    },
                    command = {
                        a = { fg = p.bg, bg = p.tertiary, gui = "bold" },
                        b = { fg = p.fg, bg = p.surface_mid },
                    },
                    inactive = {
                        a = { fg = p.muted, bg = p.surface_low },
                        b = { fg = p.muted, bg = p.surface_low },
                        c = { fg = p.muted, bg = p.surface_low },
                    },
                }

                require("lualine").setup({
                    options = {
                        theme = matugen_theme,
                        component_separators = "",
                        section_separators = { left = "\u{e0b4}", right = "\u{e0b6}" },
                        globalstatus = true,
                    },
                    sections = {
                        lualine_a = { { "mode", separator = { left = "\u{e0b6}" }, right_padding = 2 } },
                        lualine_b = { "branch", "diff" },
                        lualine_c = { { "filename", path = 1 } },
                        lualine_x = { "diagnostics", "filetype" },
                        lualine_y = { "progress" },
                        lualine_z = { { "location", separator = { right = "\u{e0b4}" }, left_padding = 2 } },
                    },
                })
            end

            _G.reload_lualine = build_lualine
            build_lualine()
        end,
    },

    -- 대시보드 + 파일 피커 + 인덴트 가이드 (snacks.nvim)
    {
        "folke/snacks.nvim",
        priority = 900,
        lazy = false,
        opts = {
            dashboard = {
                enabled = true,
                preset = {
                    header = [[
 ██████╗ ██╗     ███████╗██╗  ██╗██╗   ██╗
 ██╔══██╗██║     ██╔════╝██║  ██║██║   ██║
 ██████╔╝██║     ███████╗███████║██║   ██║
 ██╔══██╗██║     ╚════██║██╔══██║██║   ██║
 ██████╔╝███████╗███████║██║  ██║╚██████╔╝
 ╚═════╝ ╚══════╝╚══════╝╚═╝  ╚═╝ ╚═════╝ 
    arch linux · hyprland · quickshell    ]],
                    keys = {
                        { icon = " ", key = "f", desc = "파일 찾기", action = ":lua Snacks.dashboard.pick('files')" },
                        { icon = " ", key = "g", desc = "텍스트 검색", action = ":lua Snacks.dashboard.pick('live_grep')" },
                        { icon = "󱁿 ", key = "q", desc = "Quickshell 설정", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.expand('~/.config/quickshell')})" },
                        { icon = " ", key = "h", desc = "Hyprland 설정", action = ":e ~/.config/hypr/hyprland.lua" },
                        { icon = " ", key = "c", desc = "Neovim 설정", action = ":e $MYVIMRC" },
                        { icon = "󰒲 ", key = "l", desc = "Lazy.nvim", action = ":Lazy" },
                        { icon = " ", key = "x", desc = "종료", action = ":qa" },
                    },
                },
                sections = {
                    { section = "header" },
                    { section = "keys", gap = 1, padding = 1 },
                    { icon = " ", title = "최근 파일", section = "recent_files", indent = 2, padding = 1 },
                    { icon = " ", title = "프로젝트", section = "projects", indent = 2, padding = 1 },
                    {
                        icon = " ",
                        title = "Git 상태",
                        section = "terminal",
                        enabled = function()
                            return Snacks.git.get_root() ~= nil
                        end,
                        cmd = "git status --short --branch --renames",
                        height = 5,
                        padding = 1,
                        ttl = 5 * 60,
                        indent = 3,
                    },
                    { section = "startup" },
                },
            },
            picker = { enabled = true },
            indent = { enabled = true },
            notifier = { enabled = true },
        },
        keys = {
            { "<leader><space>", function() Snacks.picker.files() end, desc = "파일 찾기" },
            { "<leader>/", function() Snacks.picker.grep() end, desc = "텍스트 검색" },
            { "<leader>e", function() Snacks.explorer() end, desc = "파일 트리" },
        },
    },

    -- 구문 강조 (Treesitter main 브랜치 호환)
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local ts = require("nvim-treesitter")
            local parsers = { "lua", "c", "cpp", "rust", "go", "python", "qmljs", "bash", "json" }
            ts.install(parsers)

            vim.api.nvim_create_autocmd("FileType", {
                callback = function(ev)
                    pcall(vim.treesitter.start, ev.buf)
                end,
            })
        end,
    },
})

-- 4. Matugen 네이티브 컬러 스킴 적용 및 SIGUSR1 실시간 리로드
pcall(vim.cmd.colorscheme, "matugen")
vim.api.nvim_create_autocmd("Signal", {
    pattern = "SIGUSR1",
    callback = function()
        vim.schedule(function()
            pcall(vim.cmd.colorscheme, "matugen")
            if _G.reload_lualine then _G.reload_lualine() end
        end)
    end,
})
