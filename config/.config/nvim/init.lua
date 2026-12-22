-- Last modified: 2026-04-10
-- No modifications necessary

-- Description: Neovim entry point - loads core modules and plugin manager

require("core.options")
require("core.keymaps")
if vim.g.vscode then
    require("core.vscode")
    return
end
require("core.autocommands")
require("bootstrap")
