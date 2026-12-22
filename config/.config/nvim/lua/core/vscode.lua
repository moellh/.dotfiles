-- Last modified: 2026-12-17
-- Description: VS Code (vscode-neovim) integration - motion plugins and keymaps bridged to VS Code actions

local vscode = require("vscode")

-- Use VS Code notifications for vim.notify
vim.notify = vscode.notify

-- Load VS Code-compatible motion plugins directly from lazy.nvim's directory
-- (skips lazy.nvim bootstrap and all UI/LSP/notebook plugins for instant startup)
local lazypath = vim.fn.stdpath("data") .. "/lazy"

local mini_path = lazypath .. "/mini.nvim"
if vim.uv.fs_stat(mini_path) then
    vim.opt.rtp:prepend(mini_path)
    require("mini.ai").setup {
        n_lines = 500,
        custom_textobjects = {
            g = require("mini.extra").gen_ai_spec.buffer(),
        },
    }
end

local flash_path = lazypath .. "/flash.nvim"
if vim.uv.fs_stat(flash_path) then
    vim.opt.rtp:prepend(flash_path)
    require("flash").setup {}
    vim.keymap.set({ "n", "x", "o" }, "s", function()
        require("flash").jump()
    end, { desc = "Flash" })
    vim.keymap.set("o", "r", function()
        require("flash").remote()
    end, { desc = "Remote Flash" })
    vim.keymap.set("c", "<c-s>", function()
        require("flash").toggle()
    end, { desc = "Toggle Flash Search" })
end

local function action(cmd, opts)
    return function()
        vscode.action(cmd, opts)
    end
end

-- Window / pane navigation (mirrors nvim-tmux-navigation)
vim.keymap.set("n", "<C-h>", action("workbench.action.navigateLeft"), { desc = "Navigate left" })
vim.keymap.set("n", "<C-j>", action("workbench.action.navigateDown"), { desc = "Navigate down" })
vim.keymap.set("n", "<C-k>", action("workbench.action.navigateUp"), { desc = "Navigate up" })
vim.keymap.set("n", "<C-l>", action("workbench.action.navigateRight"), { desc = "Navigate right" })

-- File explorer & fuzzy finding (mirrors nvim-tree & telescope)
vim.keymap.set("n", "<leader>e", action("workbench.action.toggleSidebarVisibility"), { desc = "Toggle sidebar" })
vim.keymap.set("n", "<leader>sf", action("workbench.action.quickOpen"), { desc = "Search files" })
vim.keymap.set("n", "<leader>sg", action("workbench.action.findInFiles"), { desc = "Search by grep" })
vim.keymap.set("n", "<leader>sw", action("workbench.action.findInFiles"), { desc = "Search current word" })
vim.keymap.set("n", "<leader>s.", action("workbench.action.openRecent"), { desc = "Search recent files" })
vim.keymap.set("n", "<leader><leader>", action("workbench.action.showAllEditors"), { desc = "Find open editors" })
vim.keymap.set("n", "<leader>/", action("actions.find"), { desc = "Search current buffer" })
vim.keymap.set("n", "<leader>sk", action("workbench.action.openGlobalKeybindings"), { desc = "Search keymaps" })
vim.keymap.set("n", "<leader>sd", action("workbench.actions.view.problems"), { desc = "Search diagnostics" })

-- Diagnostics (mirrors core/options.lua, lsp.lua, trouble.nvim)
vim.keymap.set("n", "[d", action("editor.action.marker.prev"), { desc = "Previous diagnostic" })
vim.keymap.set("n", "]d", action("editor.action.marker.next"), { desc = "Next diagnostic" })
vim.keymap.set("n", "<leader>ll", action("editor.action.showHover"), { desc = "Show diagnostics / hover" })
vim.keymap.set("n", "<leader>q", action("workbench.actions.view.problems"), { desc = "Open Problems panel" })
vim.keymap.set("n", "<leader>xx", action("workbench.actions.view.problems"), { desc = "Toggle Problems panel" })
vim.keymap.set("n", "<leader>xX", action("workbench.actions.view.problems"), { desc = "Toggle Problems panel" })

-- LSP actions (mirrors lsp.lua & Neovim 0.11+ gr* defaults)
vim.keymap.set("n", "grt", action("editor.action.goToTypeDefinition"), { desc = "Go to type definition" })
vim.keymap.set("n", "grd", action("editor.action.revealDeclaration"), { desc = "Go to declaration" })
vim.keymap.set("n", "grn", action("editor.action.rename"), { desc = "Rename symbol" })
vim.keymap.set({ "n", "x" }, "gra", action("editor.action.quickFix"), { desc = "Code action" })
vim.keymap.set("n", "grr", action("editor.action.goToReferences"), { desc = "Go to references" })
vim.keymap.set("n", "gri", action("editor.action.goToImplementation"), { desc = "Go to implementation" })

-- Formatting & outline (mirrors conform.nvim & aerial.nvim)
vim.keymap.set("n", "<leader>f", action("editor.action.formatDocument"), { desc = "Format document" })
vim.keymap.set("x", "<leader>f", action("editor.action.formatSelection"), { desc = "Format selection" })
vim.keymap.set("n", "<leader>a", action("outline.focus"), { desc = "Focus outline" })
vim.keymap.set("n", "<leader>cs", action("workbench.action.gotoSymbol"), { desc = "Go to symbol" })

-- Quick tab switching (mirrors harpoon)
vim.keymap.set("n", "<leader>1", action("workbench.action.openEditorAtIndex1"), { desc = "Editor tab 1" })
vim.keymap.set("n", "<leader>2", action("workbench.action.openEditorAtIndex2"), { desc = "Editor tab 2" })
vim.keymap.set("n", "<leader>3", action("workbench.action.openEditorAtIndex3"), { desc = "Editor tab 3" })
vim.keymap.set("n", "<leader>4", action("workbench.action.openEditorAtIndex4"), { desc = "Editor tab 4" })
vim.keymap.set("n", "<leader>hn", action("workbench.action.nextEditor"), { desc = "Next editor" })
vim.keymap.set("n", "<leader>hp", action("workbench.action.previousEditor"), { desc = "Previous editor" })

-- Debugging (mirrors nvim-dap)
vim.keymap.set("n", "<leader>b", action("editor.debug.action.toggleBreakpoint"), { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<leader>B", action("editor.debug.action.conditionalBreakpoint"), { desc = "Conditional breakpoint" })

-- Git & UI (mirrors git.lua & zen-mode.nvim)
vim.keymap.set("n", "<leader>gd", action("workbench.view.scm"), { desc = "Open Source Control" })
vim.keymap.set("n", "<leader>zz", action("workbench.action.toggleZenMode"), { desc = "Toggle Zen Mode" })
vim.keymap.set("n", "]c", function()
    if vim.api.nvim_buf_get_name(0):match("%.ipynb") then
        vscode.action("notebook.focusNextEditor")
    else
        vscode.action("workbench.action.editor.nextChange")
    end
end, { desc = "Next git change / notebook cell" })
vim.keymap.set("n", "[c", function()
    if vim.api.nvim_buf_get_name(0):match("%.ipynb") then
        vscode.action("notebook.focusPreviousEditor")
    else
        vscode.action("workbench.action.editor.previousChange")
    end
end, { desc = "Previous git change / notebook cell" })

-- Folding (VS Code folds instead of disabled Neovim folds)
vim.keymap.set("n", "za", action("editor.toggleFold"), { desc = "Toggle fold" })
vim.keymap.set("n", "zo", action("editor.unfold"), { desc = "Open fold" })
vim.keymap.set("n", "zc", action("editor.fold"), { desc = "Close fold" })
vim.keymap.set("n", "zR", action("editor.unfoldAll"), { desc = "Unfold all" })
vim.keymap.set("n", "zM", action("editor.foldAll"), { desc = "Fold all" })
