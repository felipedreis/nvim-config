-- Floating cheat sheet of every keymap defined from this config (plugins' own defaults excluded).
-- Open with <leader>vk or :Keymaps. Grouped by the "Group:" prefix of each desc; groups start collapsed.
-- Inside: <CR>/<Tab>/za toggle a group, zR / zM expand / collapse all, q / <Esc> close.
local M = {}

local config_dir = vim.fs.normalize(vim.fn.stdpath('config'))
local modes = { 'n', 'v', 'x', 'i', 't' } -- 'v' also lists the x/s maps, so x only adds x-specific ones

-- true when the map was defined by a script under the config dir (not a plugin's own default)
local function is_mine(map)
    if not map.sid or map.sid <= 0 then return false end
    local info = vim.fn.getscriptinfo({ sid = map.sid })[1]
    return info ~= nil and vim.fs.normalize(info.name):sub(1, #config_dir) == config_dir
end

local function pretty_lhs(lhs)
    lhs = lhs:gsub('<Space>', '<leader>'):gsub('^ ', '<leader>'):gsub('<leader> ', '<leader><leader>')
    return lhs
end

local function collect()
    local seen, items = {}, {}
    local function add(map, mode)
        if not is_mine(map) then return end
        local key = mode .. map.lhs .. (map.buffer == 1 and '@buf' or '')
        if seen[key] or (mode == 'x' and seen['v' .. map.lhs .. (map.buffer == 1 and '@buf' or '')]) then return end
        seen[key] = true
        local what = map.desc
        if not what or what == '' then
            what = map.rhs
            if not what or what == '' then what = '<lua function>' end
        end
        items[#items + 1] = {
            mode = mode,
            lhs = pretty_lhs(map.lhs) .. (map.buffer == 1 and ' (buf)' or ''),
            what = (what:gsub('%s+', ' '):gsub('<lt>', '<')),
        }
    end
    for _, mode in ipairs(modes) do
        for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do add(map, mode) end
        for _, map in ipairs(vim.api.nvim_buf_get_keymap(0, mode)) do add(map, mode) end
    end
    table.sort(items, function(a, b)
        if a.lhs ~= b.lhs then return a.lhs:lower() < b.lhs:lower() end
        return a.mode < b.mode
    end)
    return items
end

-- Group = the "Group: text" prefix of a keymap's desc. Aliases fold small groups into bigger ones.
local alias = { Diagnostics = 'LSP', Go = 'DAP', Java = 'DAP' }
local order = { 'LSP', 'DAP', 'Telescope', 'Harpoon', 'Tree', 'Git', 'Refactor', 'Navigate', 'Edit', 'Clipboard', 'Quickfix' }
local MAX_WHAT = 50

local function group_of(it)
    local g, rest = it.what:match('^([%w][%w ]-): (.+)$')
    if not g then return 'Other', it.what end
    return alias[g] or g, rest
end

local function build_groups(items)
    local by = {}
    for _, it in ipairs(items) do
        local g, text = group_of(it)
        by[g] = by[g] or { name = g, items = {} }
        table.insert(by[g].items, { mode = it.mode, lhs = it.lhs, text = text })
    end
    local rank = {}
    for i, g in ipairs(order) do rank[g] = i end
    local list = vim.tbl_values(by)
    table.sort(list, function(x, y)
        local rx, ry = rank[x.name] or (x.name == 'Other' and 1e6 or 1e3), rank[y.name] or (y.name == 'Other' and 1e6 or 1e3)
        if rx ~= ry then return rx < ry end
        return x.name < y.name
    end)
    return list
end

function M.open()
    local groups = build_groups(collect())
    local collapsed = {}
    for _, g in ipairs(groups) do collapsed[g.name] = true end

    local lhs_w, text_w = 4, 4
    for _, g in ipairs(groups) do
        for _, it in ipairs(g.items) do
            lhs_w = math.max(lhs_w, vim.fn.strdisplaywidth(it.lhs))
            text_w = math.max(text_w, math.min(vim.fn.strdisplaywidth(it.text), MAX_WHAT))
        end
    end
    local width = math.min(math.max(lhs_w + text_w + 10, 44), vim.o.columns - 4)

    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = 'wipe'
    local win
    local line_group = {} -- buffer line -> group name

    local function render()
        local lines = {}
        line_group = {}
        for _, g in ipairs(groups) do
            local open = not collapsed[g.name]
            lines[#lines + 1] = string.format(' %s %s (%d)', open and '▾' or '▸', g.name, #g.items)
            line_group[#lines] = g.name
            if open then
                for _, it in ipairs(g.items) do
                    local text = it.text
                    if vim.fn.strdisplaywidth(text) > MAX_WHAT then text = vim.fn.strcharpart(text, 0, MAX_WHAT - 1) .. '…' end
                    lines[#lines + 1] = string.format('     %-2s %-' .. lhs_w .. 's  %s', it.mode, it.lhs, text)
                    line_group[#lines] = g.name
                end
            end
        end
        if #lines == 0 then lines = { ' No keymaps found' } end
        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.bo[buf].modifiable = false
        vim.api.nvim_buf_clear_namespace(buf, -1, 0, -1)
        for i, l in ipairs(lines) do
            if l:match('^ [▾▸]') then
                vim.api.nvim_buf_add_highlight(buf, -1, 'Title', i - 1, 0, -1)
            end
        end
        if win and vim.api.nvim_win_is_valid(win) then
            local height = math.min(#lines, vim.o.lines - 6)
            vim.api.nvim_win_set_config(win, {
                relative = 'editor', width = width, height = height,
                row = math.floor((vim.o.lines - height) / 2) - 1,
                col = math.floor((vim.o.columns - width) / 2),
            })
        end
    end

    render()
    local height = math.min(vim.api.nvim_buf_line_count(buf), vim.o.lines - 6)
    win = vim.api.nvim_open_win(buf, true, {
        relative = 'editor', width = width, height = height,
        row = math.floor((vim.o.lines - height) / 2) - 1,
        col = math.floor((vim.o.columns - width) / 2),
        style = 'minimal', border = 'rounded',
        title = ' Keymaps ', title_pos = 'center',
        footer = ' <CR> toggle · zR/zM expand/collapse all · q close ', footer_pos = 'center',
    })
    vim.wo[win].cursorline = true

    local function toggle()
        local row = vim.api.nvim_win_get_cursor(win)[1]
        local name = line_group[row]
        if not name then return end
        collapsed[name] = not collapsed[name]
        render()
        -- keep the cursor on the group's header line
        for i, l in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
            if line_group[i] == name and l:match('^ [▾▸]') then
                vim.api.nvim_win_set_cursor(win, { i, 0 })
                break
            end
        end
    end
    local function set_all(state)
        for _, g in ipairs(groups) do collapsed[g.name] = state end
        render()
        vim.api.nvim_win_set_cursor(win, { 1, 0 })
    end
    local function close() if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end end

    local o = { buffer = buf, nowait = true }
    vim.keymap.set('n', 'q', close, o)
    vim.keymap.set('n', '<Esc>', close, o)
    vim.keymap.set('n', '<CR>', toggle, o)
    vim.keymap.set('n', '<Tab>', toggle, o)
    vim.keymap.set('n', 'za', toggle, o)
    vim.keymap.set('n', 'zR', function() set_all(false) end, o)
    vim.keymap.set('n', 'zM', function() set_all(true) end, o)
    vim.api.nvim_create_autocmd('WinLeave', { buffer = buf, once = true, callback = close })
end

vim.api.nvim_create_user_command('Keymaps', M.open, { desc = 'Misc: show keymaps (this panel)' })
vim.keymap.set('n', '<leader>vk', M.open, { desc = 'Misc: show keymaps (this panel)' })

return M
