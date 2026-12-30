local assert = require 'luassert'

describe('theme persistence', function()
  local temp_dir
  local project_cache

  local function read_config()
    return vim.json.decode(table.concat(vim.fn.readfile(vim.g.personal_config), '\n'))
  end

  before_each(function()
    temp_dir = vim.fn.tempname()
    vim.fn.mkdir(temp_dir, 'p')
    vim.g.personal_config = temp_dir .. '/nvim-personal.json'
    vim.fn.writefile({
      vim.json.encode {
        version = tostring(vim.version()),
        logo = { style = 'default' },
        theme = { colorscheme = 'default', background = 'dark' },
      },
    }, vim.g.personal_config)

    package.loaded.config = nil
    package.loaded.theme_mngr = nil
    require 'theme_mngr'
    project_cache = require 'core.project_cache'
  end)

  after_each(function()
    project_cache.setup(temp_dir .. '/outside')
    vim.fn.delete(temp_dir, 'rf')
  end)

  it('keeps project colorschemes out of the global personal config', function()
    vim.cmd.colorscheme 'blue'
    assert.are.same('blue', read_config().theme.colorscheme)

    local root = temp_dir .. '/project'
    vim.fn.mkdir(root .. '/.nvim', 'p')
    vim.fn.writefile({}, root .. '/.nvim/config.lua')
    assert.is_true(project_cache.setup(root))

    vim.cmd.colorscheme 'darkblue'
    assert.are.same('blue', read_config().theme.colorscheme)
    assert.is_true(project_cache.save())
    local cache = vim.json.decode(table.concat(vim.fn.readfile(root .. '/.nvim/cache.json'), '\n'))
    assert.are.same('darkblue', cache.Colorscheme)
  end)
end)

describe('macOS appearance sync', function()
  local temp_dir
  local original_system
  local original_background
  local original_personal_config
  local original_runtimepath
  local next_result
  local completed_async

  local function load_theme_mngr()
    package.loaded.config = nil
    package.loaded.theme_mngr = nil
    return require 'theme_mngr'
  end

  before_each(function()
    temp_dir = vim.fn.tempname()
    vim.fn.mkdir(temp_dir, 'p')
    original_personal_config = vim.g.personal_config
    original_background = vim.o.background
    original_system = vim.system
    original_runtimepath = vim.o.runtimepath
    completed_async = 0
    next_result = { code = 1, stdout = '' }
    vim.api.nvim_create_augroup('theme_mngr', { clear = true })
    vim.g.colors_name = nil

    vim.g.personal_config = temp_dir .. '/nvim-personal.json'
    vim.fn.writefile({
      vim.json.encode {
        version = tostring(vim.version()),
        logo = { style = 'default' },
        theme = { colorscheme = 'default', background = 'dark' },
      },
    }, vim.g.personal_config)

    vim.system = function(cmd, opts, on_exit)
      if cmd[1] ~= 'defaults' then
        return original_system(cmd, opts, on_exit)
      end
      local res = next_result
      if on_exit then
        vim.schedule(function()
          on_exit(res)
          vim.schedule(function()
            completed_async = completed_async + 1
          end)
        end)
        return {
          wait = function()
            return res
          end,
        }
      end
      return {
        wait = function()
          return res
        end,
      }
    end
  end)

  after_each(function()
    vim.system = original_system
    vim.o.background = original_background
    vim.g.personal_config = original_personal_config
    vim.o.runtimepath = original_runtimepath
    vim.api.nvim_create_augroup('theme_mngr', { clear = true })
    vim.fn.delete(temp_dir, 'rf')
  end)

  it('syncs background on startup and on FocusGained changes', function()
    if vim.fn.has 'macunix' == 0 then
      return
    end

    vim.o.background = 'dark'
    next_result = { code = 1, stdout = '' }
    load_theme_mngr()
    assert.are.same('light', vim.o.background)

    next_result = { code = 0, stdout = 'Dark\n' }
    vim.api.nvim_exec_autocmds('FocusGained', {})
    assert.is_true(vim.wait(1000, function()
      return completed_async == 1
    end))
    assert.are.same('dark', vim.o.background)

    next_result = { code = 1, stdout = '' }
    vim.api.nvim_exec_autocmds('FocusGained', {})
    assert.is_true(vim.wait(1000, function()
      return completed_async == 2
    end))
    assert.are.same('light', vim.o.background)
  end)

  it('does not override manual background change when system appearance is unchanged', function()
    if vim.fn.has 'macunix' == 0 then
      return
    end

    vim.o.background = 'light'
    next_result = { code = 0, stdout = 'Dark\n' }
    load_theme_mngr()
    assert.are.same('dark', vim.o.background)

    vim.o.background = 'light'
    vim.api.nvim_exec_autocmds('FocusGained', {})
    assert.is_true(vim.wait(1000, function()
      return completed_async == 1
    end))
    assert.are.same('light', vim.o.background)
  end)

  it('restores macOS light background when switching from emberveil to x and heals x on FocusGained', function()
    if vim.fn.has 'macunix' == 0 or vim.fn.isdirectory 'plugins/grayveil.nvim' == 0 then
      return
    end

    vim.opt.rtp:prepend(vim.fn.fnamemodify('plugins/grayveil.nvim', ':p'))
    vim.fn.writefile({
      vim.json.encode {
        version = tostring(vim.version()),
        logo = { style = 'default' },
        theme = { colorscheme = 'emberveil', background = 'dark' },
      },
    }, vim.g.personal_config)

    next_result = { code = 1, stdout = '' }
    load_theme_mngr()
    assert.are.same('emberveil', vim.g.colors_name)
    assert.are.same('dark', vim.o.background)

    vim.cmd.colorscheme 'x'
    assert.are.same('x', vim.g.colors_name)
    assert.are.same('light', vim.o.background)
    assert.are.same(0xd8d9df, vim.api.nvim_get_hl(0, { name = 'Normal', link = false }).bg)

    vim.o.background = 'dark'
    assert.are.same(0x050505, vim.api.nvim_get_hl(0, { name = 'Normal', link = false }).bg)

    vim.api.nvim_exec_autocmds('FocusGained', {})
    assert.is_true(vim.wait(1000, function()
      return completed_async == 1
    end))
    assert.are.same('light', vim.o.background)
    assert.are.same(0xd8d9df, vim.api.nvim_get_hl(0, { name = 'Normal', link = false }).bg)
  end)
end)
