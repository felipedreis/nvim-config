vim.g.mapleader = " "
vim.keymap.set("n", "<leader>0", vim.cmd.Ex, { desc = "Navigate: open netrw (Ex)" })

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "Edit: move selection down" })
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "Edit: move selection up" })


vim.keymap.set("n", "J", "mzJ`z", { desc = "Edit: join lines, keep cursor" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Navigate: half page down, centered" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Navigate: half page up, centered" })
vim.keymap.set("n", "n", "nzzzv", { desc = "Navigate: next match, centered" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Navigate: previous match, centered" })

-- greatest remap ever
vim.keymap.set("x", "<leader>p", [["_dP]], { desc = "Clipboard: paste without overwriting register" })

-- next greatest remap ever : asbjornHaland
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]], { desc = "Clipboard: yank to system clipboard" })
vim.keymap.set("n", "<leader>Y", [["+Y]], { desc = "Clipboard: yank line to system clipboard" })

vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]], { desc = "Clipboard: delete without yanking" })

-- This is going to get me cancelled
vim.keymap.set("i", "<C-c>", "<Esc>", { desc = "Edit: escape insert mode" })

vim.keymap.set("n", "Q", "<nop>", { desc = "Edit: disable Ex mode" })
vim.keymap.set("n", "gb", "<C-o>", { desc = "Navigate: jump back" })
vim.keymap.set("n", "<C-F>", "<cmd>silent !tmux neww tmux-sessionizer<CR>", { desc = "Navigate: tmux-sessionizer" })
vim.keymap.set("n", "<leader>f", vim.lsp.buf.format, { desc = "LSP: format buffer" })

vim.keymap.set("n", "<C-k>", "<cmd>cnext<CR>zz", { desc = "Quickfix: quickfix next" })
vim.keymap.set("n", "<C-j>", "<cmd>cprev<CR>zz", { desc = "Quickfix: quickfix previous" })
vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz", { desc = "Quickfix: location list next" })
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz", { desc = "Quickfix: location list previous" })

vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Edit: replace word under cursor (file)" })
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true, desc = "Misc: chmod +x current file" })

vim.keymap.set("n", "<leader>mr", "<cmd>CellularAutomaton make_it_rain<CR>", { desc = "Misc: cellular automaton make it rain" });

vim.keymap.set("n", "<leader><leader>", function()
    vim.cmd("so")
end, { desc = "Misc: source current file" })
