local capabilities = require('cmp_nvim_lsp').default_capabilities()

vim.lsp.config('*', {
    capabilities = capabilities,
})

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(event)
        local opts = { buffer = event.buf, remap = false }
        local tb = require('telescope.builtin')
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, { desc = "LSP: definition" }))
        vim.keymap.set("n", "gu", tb.lsp_references, vim.tbl_extend("force", opts, { desc = "LSP: references" }))
        vim.keymap.set("n", "gi", tb.lsp_implementations, vim.tbl_extend("force", opts, { desc = "LSP: implementations" }))
        vim.keymap.set("n", "gy", tb.lsp_type_definitions, vim.tbl_extend("force", opts, { desc = "LSP: type definitions" }))
        vim.keymap.set("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "LSP: hover" }))
        vim.keymap.set("n", "<leader>vds", tb.lsp_document_symbols, vim.tbl_extend("force", opts, { desc = "LSP: document symbols" }))
        vim.keymap.set("n", "<leader>vws", tb.lsp_dynamic_workspace_symbols, vim.tbl_extend("force", opts, { desc = "LSP: workspace symbols" }))
        vim.keymap.set("n", "<leader>vd", vim.diagnostic.open_float, vim.tbl_extend("force", opts, { desc = "Diagnostics: float" }))
        vim.keymap.set("n", "[d", vim.diagnostic.goto_next, vim.tbl_extend("force", opts, { desc = "Diagnostics: next" }))
        vim.keymap.set("n", "]d", vim.diagnostic.goto_prev, vim.tbl_extend("force", opts, { desc = "Diagnostics: previous" }))
        vim.keymap.set("n", "<leader>vca", vim.lsp.buf.code_action, vim.tbl_extend("force", opts, { desc = "LSP: code action" }))
        vim.keymap.set("n", "<leader>vrr", tb.lsp_references, vim.tbl_extend("force", opts, { desc = "LSP: references" }))
        vim.keymap.set("n", "<leader>vrn", vim.lsp.buf.rename, vim.tbl_extend("force", opts, { desc = "LSP: rename" }))
        vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, vim.tbl_extend("force", opts, { desc = "LSP: signature help" }))
    end,
})

require('mason').setup()
require('mason-lspconfig').setup({
    ensure_installed = { 'ts_ls', 'rust_analyzer', 'gopls' },
    automatic_enable = {
        exclude = { 'jdtls', 'java_language_server' }, -- java managed by nvim-jdtls via ftplugin/java.lua
    },
})

vim.diagnostic.config({
    virtual_text = true,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = 'E',
            [vim.diagnostic.severity.WARN]  = 'W',
            [vim.diagnostic.severity.HINT]  = 'H',
            [vim.diagnostic.severity.INFO]  = 'I',
        },
    },
})

local cmp = require('cmp')
local cmp_select = { behavior = cmp.SelectBehavior.Select }

cmp.setup({
    sources = {
        { name = 'nvim_lsp' },
        { name = 'nvim_lua' },
        { name = 'luasnip' },
        { name = 'buffer' },
        { name = 'path' },
    },
    mapping = cmp.mapping.preset.insert({
        ['<C-k>']     = cmp.mapping.select_prev_item(cmp_select),
        ['<C-j>']     = cmp.mapping.select_next_item(cmp_select),
        ['<Tab>']     = cmp.mapping.confirm({ select = true }),
        ['<C-Space>'] = cmp.mapping.complete(),
    }),
    snippet = {
        expand = function(args)
            require('luasnip').lsp_expand(args.body)
        end,
    },
})
