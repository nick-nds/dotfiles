-- snippets/init.lua

local M = {}

-- Load all snippets and set them up with LuaSnip
function M.setup()
    local ls = require("luasnip")
    local types = require("luasnip.util.types")
    
    -- Configure LuaSnip
    ls.config.set_config({
        history = true,
        updateevents = "TextChanged,TextChangedI",
        enable_autosnippets = false,
        ext_opts = {
            [types.choiceNode] = {
                active = {
                    virt_text = { { "●", "GruvboxOrange" } }
                }
            }
        }
    })
    
    -- Clear any existing snippets
    ls.cleanup()
    
    -- Load friendly-snippets
    require("luasnip.loaders.from_vscode").lazy_load()
    
    -- Load custom snippets
    local laravel = require("utils.snippets.laravel")
    local vue = require("utils.snippets.vue")
    
    -- Register snippets
    ls.add_snippets("php", laravel)
    ls.add_snippets("blade", laravel)
    ls.add_snippets("vue", vue)
    
    -- Add filetype extensions
    ls.filetype_extend("vue", { "html", "javascript", "typescript" })
    
    -- Add common snippets available in all filetypes
    ls.add_snippets("all", {
        ls.snippet("date", {
            ls.function_node(function() return os.date("%Y-%m-%d") end, {})
        }),
        -- Simple test snippet that should work in any file
        ls.snippet("test", {
            ls.text_node("This is a test snippet!"),
        })
    })

    for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact", "vue" }) do
        ls.add_snippets(ft, {
            ls.snippet("cl", {
                ls.text_node("console.log("),
                ls.insert_node(1, "value"),
                ls.text_node(");")
            }),
        })
    end
end

-- Function to reload snippets
function M.reload()
    -- Unload snippet modules
    package.loaded["utils.snippets.laravel"] = nil
    package.loaded["utils.snippets.vue"] = nil
    
    -- Re-setup the snippets
    M.setup()
    
    vim.notify("Snippets reloaded successfully")
end

-- Setup snippets immediately when required
M.setup()

vim.api.nvim_create_user_command("SnippetsReload", function()
    M.reload()
end, {})

return M