-- Formatting and Linting Configuration
-- null-ls sources and custom formatters

local M = {}

-- Tools to ensure via Mason
M.ensure_installed = {
  "prettier",
  "shfmt",
}

-- Custom Laravel Pint formatter
M.create_pint_formatter = function(null_ls)
  return {
    name = "laravel_pint",
    method = null_ls.methods.FORMATTING,
    filetypes = { "php" },
    generator = null_ls.generator({
      command = "pint",
      args = function(params)
        return {
          "--no-interaction",
          "--quiet",
          params.temp_path
        }
      end,
      to_temp_file = true,
      from_temp_file = true,
      format = "raw",
      check_exit_code = function(code)
        return code <= 1 -- 0 = success, 1 = fixed, >1 = error
      end,
      on_output = function(params, done)
        return done(params.output)
      end,
    }),
  }
end

-- Get available null-ls sources
M.get_sources = function(null_ls)
  local sources = {}

  local has_formatter = function(name)
    return null_ls.builtins.formatting[name] ~= nil
  end

  if has_formatter("prettier") then
    table.insert(sources, null_ls.builtins.formatting.prettier.with({
      prefer_local = "node_modules/.bin",
      filetypes = {
        "javascript", "javascriptreact", "typescript", "typescriptreact",
        "vue", "css", "scss", "less", "html", "json", "yaml",
        "markdown", "graphql"
      },
    }))
  end

  table.insert(sources, M.create_pint_formatter(null_ls))

  if has_formatter("shfmt") then
    table.insert(sources, null_ls.builtins.formatting.shfmt)
  end

  return sources
end

return M