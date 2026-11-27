return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    config = function()
        local conform = require("conform")

        conform.setup({
            -- Use the project-local prettier so per-repo .prettierrc and
            -- plugins (e.g. @ianvs/prettier-plugin-sort-imports) are honored.
            formatters = {
                prettier = {
                    prefer_local = "node_modules/.bin",
                },
            },
            formatters_by_ft = {
                javascript = { "prettier" },
                javascriptreact = { "prettier" },
                typescript = { "prettier" },
                typescriptreact = { "prettier" },
                json = { "prettier" },
                jsonc = { "prettier" },
                css = { "prettier" },
                markdown = { "prettier" },
            },
            format_on_save = function(bufnr)
                if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
                    return
                end
                return { timeout_ms = 2000, lsp_format = "never" }
            end,
        })

        -- Remove unused imports on save via the TS language server, before
        -- prettier reorders the remaining imports.
        local ts_filetypes = {
            "javascript",
            "javascriptreact",
            "typescript",
            "typescriptreact",
        }

        local function apply_ts_action(bufnr, action_kind)
            local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "ts_ls" })
            if #clients == 0 then
                return
            end
            vim.lsp.buf.code_action({
                context = { only = { action_kind }, diagnostics = {} },
                apply = true,
            })
        end

        vim.api.nvim_create_autocmd("BufWritePre", {
            group = vim.api.nvim_create_augroup("TsRemoveUnusedImports", { clear = true }),
            pattern = { "*.js", "*.jsx", "*.ts", "*.tsx" },
            callback = function(args)
                if vim.g.disable_autoformat or vim.b[args.buf].disable_autoformat then
                    return
                end
                if not vim.tbl_contains(ts_filetypes, vim.bo[args.buf].filetype) then
                    return
                end
                apply_ts_action(args.buf, "source.removeUnused.ts")
            end,
        })

        -- Manual toggle if you ever need to save without formatting.
        vim.api.nvim_create_user_command("FormatDisable", function(cmd)
            if cmd.bang then
                vim.b.disable_autoformat = true
            else
                vim.g.disable_autoformat = true
            end
        end, { desc = "Disable autoformat-on-save", bang = true })

        vim.api.nvim_create_user_command("FormatEnable", function()
            vim.b.disable_autoformat = false
            vim.g.disable_autoformat = false
        end, { desc = "Re-enable autoformat-on-save" })
    end,
}
