vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") then vim.cmd("syntax reset") end
vim.g.colors_name = "matugen"

local c = {
    bg = "{{colors.surface.default.hex}}",
    fg = "{{colors.on_surface.default.hex}}",
    primary = "{{colors.primary.default.hex}}",
    secondary = "{{colors.secondary.default.hex}}",
    tertiary = "{{colors.tertiary.default.hex}}",
    surface_low = "{{colors.surface_container_low.default.hex}}",
    surface_mid = "{{colors.surface_container.default.hex}}",
    surface_high = "{{colors.surface_container_high.default.hex}}",
    muted = "{{colors.outline.default.hex}}",
    border = "{{colors.outline_variant.default.hex}}",
    error = "{{colors.error.default.hex}}",
}

_G.matugen_palette = c

local hl = function(group, opts) vim.api.nvim_set_hl(0, group, opts) end

-- 투명 터미널 배경 유지 + 기본 텍스트/커서라인
hl("Normal", { fg = c.fg, bg = "NONE" })
hl("NormalFloat", { fg = c.fg, bg = c.surface_low })
hl("FloatBorder", { fg = c.primary, bg = c.surface_low })
hl("CursorLine", { bg = c.surface_mid })
hl("LineNr", { fg = c.muted })
hl("CursorLineNr", { fg = c.primary, bold = true })
hl("Visual", { bg = c.surface_high })
hl("Search", { fg = c.bg, bg = c.primary, bold = true })
hl("StatusLine", { fg = c.fg, bg = c.surface_low })
hl("VertSplit", { fg = c.border })
hl("WinSeparator", { fg = c.border })

-- 구문 강조 (Syntax & Treesitter)
hl("Comment", { fg = c.muted, italic = true })
hl("String", { fg = c.tertiary })
hl("Number", { fg = c.secondary })
hl("Boolean", { fg = c.secondary, bold = true })
hl("Function", { fg = c.primary, bold = true })
hl("Keyword", { fg = c.secondary, italic = true })
hl("Statement", { fg = c.secondary })
hl("Type", { fg = c.tertiary })
hl("Identifier", { fg = c.fg })
hl("Constant", { fg = c.tertiary })
hl("Operator", { fg = c.primary })
hl("Special", { fg = c.primary })
hl("Error", { fg = c.error, bold = true })
