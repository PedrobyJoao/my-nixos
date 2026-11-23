local builtin = require('telescope.builtin')
local actions = require('telescope.actions')

require('telescope').setup {
    defaults = {
        mappings = {
            n = {
                ["<leader>q"] = actions.close,
            },
            i = {
                ["<ESC>"] = actions.close,
                ["<Tab>"] = actions.delete_buffer,
                ["<C-k>"] = actions.move_selection_previous,
                ["<C-j>"] = actions.move_selection_next,
            },
        },
        layout_config = {
            height = 0.99,
            width = 0.99,
            mirror = true,
            preview_width = 0.60,
        },

    },
}

local function map(m, k, v)
    vim.keymap.set(m, k, v, { noremap = true, silent = true })
end


map('n', '<leader>gi', builtin.lsp_implementations, {})
map('n', '<leader>fr', builtin.lsp_references, {})

map('n', '<leader>ff', builtin.find_files, {})
map('n', '<leader>gf', builtin.git_files, {})
map('n', '<leader>fg', builtin.live_grep, {})
map('n', '<leader>fb', builtin.buffers, {})
map('n', '<leader>fh', builtin.help_tags, {})
map('n', '<leader>fw', builtin.grep_string, {})
map('n', '<leader>tr', builtin.resume, {})

local delta_picker

map('n', '<leader>gs', function()
    delta_picker('git_status')()
end)

map('n', '<leader>gst', function()
    delta_picker('git_stash')()
end)

map('n', '<leader>gc', function()
    delta_picker('git_commits')()
end)

map('n',
    '<leader>fgd',
    ":lua require('telescope.builtin').live_grep({ search_dirs = { vim.fn.input('Directory: ') } })<CR>"
)

map('n', '<leader>ps', function()
    builtin.grep_string({ search = vim.fn.input("Grep > ") })
end)

function delta_picker(picker)
    return function()
        local root = vim.fn.systemlist({
            'git', 'rev-parse', '--show-toplevel',
        })[1]

        if vim.v.shell_error ~= 0 then
            vim.notify('Not inside a Git repository', vim.log.levels.WARN)
            return
        end

        builtin[picker]({
            cwd = root,
            previewer = require('telescope.previewers').new_termopen_previewer({
                title = 'Delta diff',
                cwd = root,

                get_command = function(entry, status)
                    local value = vim.fn.shellescape(entry.value)
                    local git = 'git --no-pager --literal-pathspecs '
                    local command

                    if picker == 'git_status' then
                        if entry.status == '??' then
                            command = git .. 'diff --no-ext-diff --no-index -- /dev/null ' .. value
                        else
                            command = git .. 'diff --no-ext-diff HEAD -- ' .. value
                        end
                    elseif picker == 'git_stash' then
                        command = git .. 'stash show --patch ' .. value
                    else
                        command = git .. 'show --no-ext-diff --format=medium ' .. value .. ' --'
                    end

                    local width = vim.api.nvim_win_get_width(status.layout.preview.winid)
                    local delta = string.format(
                        'delta --paging=never --true-color=always --syntax-theme=gruvbox-dark --width=%d --%s',
                        width,
                        vim.o.background
                    )
                    return {
                        'sh', '-c',
                        command .. ' | ' .. delta .. " | LESS='' less -Rc -~ +g",
                    }
                end,
            }),
        })
    end
end

-- helpful note: `:Telescope keymaps` to see keymaps being used
--
