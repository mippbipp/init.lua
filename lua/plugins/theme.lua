-- Stylix writes the palette from modules/theme/mipp.yaml here on every host that imports modules/theme/palette.nix.
local palette_path = vim.fn.expand("~/.config/stylix/palette.json")
local fallback_theme = "base16-default-dark"

local function read_stylix_scheme()
  if vim.fn.filereadable(palette_path) == 0 then
    return nil
  end
  local ok, palette = pcall(vim.json.decode, table.concat(vim.fn.readfile(palette_path), "\n"))
  if not ok or type(palette) ~= "table" then
    vim.notify("Stylix palette is not valid JSON: " .. palette_path, vim.log.levels.WARN)
    return nil
  end
  local scheme = { variant = "dark" }
  for i = 0, 15 do
    local slot = string.format("base%02X", i)
    local hex = palette[slot]
    if type(hex) ~= "string" or not hex:match("^%x%x%x%x%x%x$") then
      vim.notify(string.format("Stylix palette has no valid %s: %s", slot, palette_path), vim.log.levels.WARN)
      return nil
    end
    scheme[slot] = "#" .. hex
  end
  return scheme
end

local mipp = read_stylix_scheme()
local theme = mipp and "base16-mipp" or fallback_theme

return {
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin/nvim", enabled = false },
  {
    "tinted-theming/tinted-nvim",
    lazy = false,
    priority = 1000,
    opts = {
      default_scheme = theme, -- synced with lazy colorscheme and lualine
      ui = { transparent = true },
      schemes = mipp and { ["base16-mipp"] = mipp } or {},
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = theme,
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = {
      options = {
        theme = "tinted",
      },
    },
  },
}
