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
        opts = {
            options = {
                theme = "auto",
                component_separators = "",
                section_separators = { left = "�", right = "�" },
                globalstatus = true,
            },
            sections = {
                lualine_a = { { "mode", separator = { left = "�" }, right_padding = 2 } },
                lualine_b = { "branch", "diff" },
                lualine_c = { { "filename", path = 1 } },
                lualine_x = { "diagnostics", "filetype" },
                lualine_y = { "progress" },
                lualine_z = { { "location", separator = { right = "�" }, left_padding = 2 } },
            },
        },
    },

    -- 대시보드 + 파일 피커 + 인덴트 가이드 (snacks.nvim)
    {
        "folke/snacks.nvim",
        priority = 900,
        lazy = false,
        opts = {
            dashboard = { enabled = true },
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

    -- 구문 강조 (Treesitter)
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            ensure_installed = { "lua", "c", "cpp", "rust", "go", "python", "qmljs", "bash", "json" },
            highlight = { enable = true },
        },
        config = function(_, opts)
            require("nvim-treesitter.configs").setup(opts)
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
        end)
    end,
})
