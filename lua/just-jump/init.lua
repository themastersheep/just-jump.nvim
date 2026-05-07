-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
--
-- Derived from nvim-jump by Yorick Peterse
-- https://github.com/yorickpeterse/nvim-jump

local M = {}
local NS = vim.api.nvim_create_namespace('just-jump')
local BS = vim.api.nvim_replace_termcodes('<Bs>', true, true, true)
local CTRL_H = vim.api.nvim_replace_termcodes('<C-h>', true, true, true)
local ESC = vim.api.nvim_replace_termcodes('<Esc>', true, true, true)

local LABELS = {
    'f', 'd', 's', 'a', 'g', 'h', 'j', 'k', 'l', 'r', 'e', 'w', 'q', 't', 'y',
    'u', 'i', 'o', 'p', 'v', 'c', 'x', 'z', 'b', 'n', 'm',
}

local CONFIG = {
    search = 'Search',
    label = 'IncSearch',
    dim = true,
    dim_color = '#6e6a86',
}

local function is_float(win)
    return vim.api.nvim_win_get_config(win).relative ~= ''
end

local function visible_snapshots()
    local snaps = {}
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if not is_float(win) then
            local buf = vim.api.nvim_win_get_buf(win)
            local info = vim.fn.getwininfo(win)[1]
            local raw = vim.api.nvim_buf_get_lines(buf, info.topline - 1, info.botline, true)
            local lines = {}
            for i, line in ipairs(raw) do
                lines[i] = line:lower()
            end
            table.insert(snaps, {
                win = win,
                buf = buf,
                top = info.topline,
                lines = lines,
            })
        end
    end
    return snaps
end

local function search_snapshot(snap, pattern, matches)
    for idx, line in ipairs(snap.lines) do
        local col = 1
        while true do
            local start, stop = line:find(pattern, col, true)
            if not start then
                break
            end
            col = stop + 1
            table.insert(matches, {
                win = snap.win,
                buf = snap.buf,
                line = snap.top - 2 + idx,
                start_col = start - 1,
                end_col = stop,
                next_char = line:sub(stop + 1, stop + 1),
            })
        end
    end
end

local function pickable_labels(matches)
    local blocked = {}
    for _, m in ipairs(matches) do
        blocked[m.next_char] = true
    end
    local out = {}
    for _, c in ipairs(LABELS) do
        if not blocked[c] then
            table.insert(out, c)
        end
    end
    return out
end

local function clear_marks(snaps)
    for _, snap in ipairs(snaps) do
        if vim.api.nvim_buf_is_valid(snap.buf) then
            vim.api.nvim_buf_clear_namespace(snap.buf, NS, 0, -1)
        end
    end
end

local function apply_dim(snaps)
    for _, snap in ipairs(snaps) do
        vim.api.nvim_buf_set_extmark(snap.buf, NS, snap.top - 1, 0, {
            end_row = snap.top - 1 + #snap.lines,
            end_col = 0,
            hl_group = 'JustJumpDim',
            hl_eol = true,
            priority = 150,
        })
    end
end

local function jump_to_match(match)
    pcall(vim.api.nvim_set_current_win, match.win)
    pcall(vim.api.nvim_win_set_cursor, match.win, { match.line + 1, match.start_col })
end

function M.start()
    if is_float(0) then
        return
    end

    local snaps = visible_snapshots()
    local chars = ''
    local active = {}

    while true do
        clear_marks(snaps)
        active = {}

        if CONFIG.dim then
            vim.api.nvim_set_hl(0, 'JustJumpDim', { fg = CONFIG.dim_color })
            apply_dim(snaps)
        end

        if #chars > 0 then
            local matches = {}
            for _, snap in ipairs(snaps) do
                search_snapshot(snap, chars, matches)
            end

            local labels = pickable_labels(matches)

            for i, match in ipairs(matches) do
                local label = labels[i]

                vim.hl.range(
                    match.buf,
                    NS,
                    CONFIG.search,
                    { match.line, match.start_col },
                    { match.line, match.end_col },
                    { priority = 200 }
                )

                if label then
                    active[label] = match
                    vim.api.nvim_buf_set_extmark(match.buf, NS, match.line, match.end_col, {
                        virt_text = { { label, CONFIG.label } },
                        virt_text_pos = 'overlay',
                        priority = 201,
                    })
                end
            end
        end

        vim.api.nvim_echo({ { '/' .. chars, '' } }, false, {})
        vim.cmd.redraw()

        local ok, char = pcall(vim.fn.getcharstr, -1)
        if not ok then
            break
        end

        local jump_to = active[char:lower()]

        if char == ESC then
            break
        elseif char == BS or char == CTRL_H then
            chars = chars:sub(1, #chars - 1)
        elseif jump_to then
            jump_to_match(jump_to)
            break
        else
            chars = chars .. char:lower()
        end
    end

    clear_marks(snaps)
    vim.api.nvim_echo({ { '', '' } }, false, {})
    vim.cmd.redraw()
end

function M.setup(opts)
    if opts then
        CONFIG = vim.tbl_extend('force', CONFIG, opts)
    end
end

return M
