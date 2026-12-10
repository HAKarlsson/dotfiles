-- LaTeX language server, installed by scripts/texlab.sh.
-- Builds with latexmk on save and shows the PDF in zathura (forward search).
--   <Leader>ll  build the document
--   <Leader>lv  show the cursor position in zathura

local function request(client, buf, method, params)
    client:request(method, params, function(err, result)
        if err then
            vim.notify('texlab: ' .. err.message, vim.log.levels.ERROR)
            return
        end
        -- Build:         0 success, 1 error, 2 failure, 3 cancelled
        -- Forward search: 0 success, 1 error, 2 failure, 3 unconfigured
        if result and result.status ~= 0 then
            vim.notify(('texlab: %s finished with status %d'):format(method, result.status),
                vim.log.levels.WARN)
        end
    end, buf)
end

return {
    cmd = { 'texlab' },
    filetypes = { 'tex', 'plaintex', 'bib' },
    root_markers = { '.latexmkrc', 'latexmkrc', '.texlabroot', 'texlabroot', '.git' },
    settings = {
        texlab = {
            build = {
                executable = 'latexmk',
                args = { '-pdf', '-interaction=nonstopmode', '-synctex=1', '%f' },
                onSave = true,
                forwardSearchAfter = true,
            },
            forwardSearch = {
                executable = 'zathura',
                args = { '--synctex-forward', '%l:1:%f', '%p' },
            },
        },
    },
    on_attach = function(client, buf)
        vim.keymap.set('n', '<Leader>ll', function()
            request(client, buf, 'textDocument/build',
                { textDocument = vim.lsp.util.make_text_document_params(buf) })
        end, { buffer = buf, desc = 'texlab: build' })
        vim.keymap.set('n', '<Leader>lv', function()
            request(client, buf, 'textDocument/forwardSearch',
                vim.lsp.util.make_position_params(0, client.offset_encoding))
        end, { buffer = buf, desc = 'texlab: forward search' })
    end,
}
