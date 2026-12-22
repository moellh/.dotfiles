vim.opt.wrap = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

vim.opt.conceallevel = 0

if vim.g.vscode then
    return
end

vim.keymap.set("n", "<leader>a", "<cmd>VimtexTocToggle<CR>")
