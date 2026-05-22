return {
    cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--completion-style=bundled",
        "--header-insertion=iwyu",
        "--cross-file-rename",
    },
    on_attach = function()
        -- vim.lsp.inlay_hint.enable()

        require("clangd_extensions").hint_aucmd_set_up = true
        vim.keymap.set("n", "<leader>h", function()
            require("clangd_extensions.switch_source_header").switch_source_header()
        end)
    end,
    -- handlers = lsp_status.extensions.clangd.setup(),
    init_options = {
        clangdFileStatus = true,
        usePlaceholders = true,
        completeUnimported = true,
        semanticHighlighting = true,
    },
    filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "hpp" },
}
