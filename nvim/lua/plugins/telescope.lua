-- Replaced telescope with raw fzf for speed on SSHFS
-- fd builds file list (cached to /tmp), fzf does the picking in :terminal

local fd_excludes = {
  ".venv", "venv", "node_modules", "__pycache__", ".git",
  ".mypy_cache", ".pytest_cache", "dist", "build", ".cache",
  "target", ".eggs", "*.egg-info",
}

local function fd_cmd()
  local parts = { "fd", "--type", "f", "--strip-cwd-prefix", "--hidden" }
  for _, exc in ipairs(fd_excludes) do
    parts[#parts + 1] = "--exclude"
    parts[#parts + 1] = vim.fn.shellescape(exc)
  end
  return table.concat(parts, " ")
end

local function cache_file()
  -- One cache file per cwd, stored in /tmp
  local cwd = vim.fn.getcwd()
  local hash = vim.fn.sha256(cwd):sub(1, 12)
  return "/tmp/nvim_fzf_cache_" .. hash
end

local function build_cache()
  local cf = cache_file()
  local cwd = vim.fn.getcwd()
  vim.fn.system("cd " .. vim.fn.shellescape(cwd) .. " && " .. fd_cmd() .. " > " .. cf .. " 2>/dev/null")
  return cf
end

local function ensure_cache()
  local cf = cache_file()
  if vim.fn.filereadable(cf) == 0 then
    build_cache()
  end
  return cf
end

local function fzf_pick(on_choice)
  local cf = ensure_cache()
  local tmpout = vim.fn.tempname()
  local cmd = string.format("cat %s | fzf > %s", cf, tmpout)

  vim.cmd("botright 15split")
  vim.fn.termopen(cmd, {
    on_exit = function(_, exit_code)
      vim.cmd("bdelete!")
      if exit_code == 0 then
        local lines = vim.fn.readfile(tmpout)
        if #lines > 0 and lines[1] ~= "" then
          on_choice(vim.trim(lines[1]))
        end
      end
      vim.fn.delete(tmpout)
    end,
  })
  vim.cmd("startinsert")
end

local function fzf_grep()
  local rg_parts = {
    "rg", "--color=always", "--no-heading", "--with-filename",
    "--line-number", "--column", "--smart-case",
  }
  for _, exc in ipairs(fd_excludes) do
    rg_parts[#rg_parts + 1] = "'--glob=!" .. exc .. "'"
  end
  local rg_cmd = table.concat(rg_parts, " ")

  local tmpout = vim.fn.tempname()
  local cmd = string.format(
    "%s '' | fzf --ansi --delimiter=: --preview-window=hidden > %s",
    rg_cmd, tmpout
  )

  vim.cmd("botright 15split")
  vim.fn.termopen(cmd, {
    on_exit = function(_, exit_code)
      vim.cmd("bdelete!")
      if exit_code == 0 then
        local lines = vim.fn.readfile(tmpout)
        if #lines > 0 and lines[1] ~= "" then
          local parts = vim.split(vim.trim(lines[1]), ":")
          local file = parts[1]
          local lnum = tonumber(parts[2]) or 1
          vim.cmd("edit " .. vim.fn.fnameescape(file))
          vim.api.nvim_win_set_cursor(0, { lnum, 0 })
        end
      end
      vim.fn.delete(tmpout)
    end,
  })
  vim.cmd("startinsert")
end

-- Commands
vim.api.nvim_create_user_command("Files", function() fzf_pick(function(f) vim.cmd("edit " .. vim.fn.fnameescape(f)) end) end, {})
vim.api.nvim_create_user_command("Rg", function() fzf_grep() end, {})
vim.api.nvim_create_user_command("Buffers", function()
  local bufs = {}
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(b) and vim.bo[b].buflisted then
      local name = vim.api.nvim_buf_get_name(b)
      if name ~= "" then bufs[#bufs + 1] = name end
    end
  end
  local tmpout = vim.fn.tempname()
  local tmpinput = vim.fn.tempname()
  vim.fn.writefile(bufs, tmpinput)
  local cmd = string.format("cat %s | fzf > %s", tmpinput, tmpout)
  vim.cmd("botright 15split")
  vim.fn.termopen(cmd, {
    on_exit = function(_, exit_code)
      vim.cmd("bdelete!")
      vim.fn.delete(tmpinput)
      if exit_code == 0 then
        local lines = vim.fn.readfile(tmpout)
        if #lines > 0 and lines[1] ~= "" then
          vim.cmd("edit " .. vim.fn.fnameescape(vim.trim(lines[1])))
        end
      end
      vim.fn.delete(tmpout)
    end,
  })
  vim.cmd("startinsert")
end, {})

vim.api.nvim_create_user_command("ClearFileCache", function()
  vim.fn.delete(cache_file())
  vim.notify("File cache cleared")
end, {})

-- Keymaps
vim.keymap.set("n", "<C-p>", function() vim.cmd("Files") end, { desc = "Find files (fzf)" })
vim.keymap.set("n", "<leader>ff", function() vim.cmd("Files") end, { desc = "Find files (fzf)" })
vim.keymap.set("n", "<leader>fF", function() vim.cmd("ClearFileCache") vim.cmd("Files") end, { desc = "Find files (refresh)" })
vim.keymap.set("n", "<leader>fg", function() vim.cmd("Rg") end, { desc = "Live grep (fzf)" })
vim.keymap.set("n", "<leader>fb", function() vim.cmd("Buffers") end, { desc = "Buffers (fzf)" })

-- Pre-warm cache on startup
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    vim.defer_fn(function()
      vim.fn.jobstart(
        "cd " .. vim.fn.shellescape(vim.fn.getcwd()) .. " && " .. fd_cmd() .. " > " .. cache_file() .. " 2>/dev/null",
        { detach = true }
      )
    end, 50)
  end,
})

return {}
