local function prefer_bin_from_venv(
  executable_name
)
  -- Return the path to the executable if $VIRTUAL_ENV is set and the binary exists somewhere beneath the $VIRTUAL_ENV path, otherwise get it from Mason
  if
    vim.env.VIRTUAL_ENV
  then
    local paths =
      vim.fn.glob(
        vim.env.VIRTUAL_ENV
          .. "/**/bin/"
          .. executable_name,
        true,
        true
      )
    local executable_path =
      table.concat(
        paths,
        ", "
      )
    if
      executable_path
      ~= ""
    then
      --vim.api.nvim_echo({ { "Using path for " .. executable_name .. ": " .. executable_path, "None" } }, false, {})
      return executable_path
    end
  end

  -- find poetry.lock file in current directory or parent directories
  local poetry_lock =
    vim.fn.findfile(
      "poetry.lock",
      ".;"
    )
  if
    poetry_lock
    ~= ""
  then
    -- use `poetry env info -p -C <path of folder containing poetry.lock>` to get the virtualenv path
    local poetry_env_path =
      vim.fn.systemlist(
        "poetry env list --full-path -C "
          .. vim.fn.fnamemodify(
            poetry_lock,
            ":h"
          )
      )

    if
      #poetry_env_path
      > 0
    then
      local candidate_paths =
        {}
      for
        _,
        env_path
      in
        ipairs(
          poetry_env_path
        )
      do
        if
          env_path
          ~= ""
        then
          if
            string.sub(
              env_path,
              0,
              1
            )
            == "/"
          then
            table.insert(
              candidate_paths,
              0,
              env_path
            )
          end
        end
      end
      local selected_poetry_env_path =
        candidate_paths[0]
      if
        #poetry_env_path
        > 1
      then
        for
          _,
          env_path
        in
          ipairs(
            candidate_paths
          )
        do
          if
            string.find(
              env_path,
              "Activated"
            )
          then
            print(
              "Multiple virtualenvs found, using Activated "
                .. env_path
            )
            -- Must strip the word "(Activated)" from the string

            selected_poetry_env_path =
              string.gsub(
                env_path,
                " %(Activated%)",
                ""
              )
            selected_poetry_env_path =
              vim.fn.trim(
                selected_poetry_env_path
              )
            break
          end
        end
      end
      local venv_path_to_python = selected_poetry_env_path
        .. "/bin/"
        .. executable_name
      if
        vim.fn.filereadable(
          venv_path_to_python
        )
        == 1
      then
        print(
          "Using path for "
            .. executable_name
            .. ": "
            .. venv_path_to_python
        )
        return venv_path_to_python
      end
    end
  end

  local mason_registry =
    require(
      "mason-registry"
    )
  if
    mason_registry.has_package(
      executable_name
    )
    == false
  then
    return executable_name
  end
  local mason_path = mason_registry
    .get_package(
      executable_name
    )
    :get_install_path() .. "/venv/bin/" .. executable_name
  -- vim.api.nvim_echo({ { "Using path for " .. executable_name .. ": " .. mason_path, "None" } }, false, {})
  return mason_path
end

return {
  {
    -- lsp config
    "nvim-lspconfig",
    opts = {
      setup = {
        pyright = function(
          _,
          opts
        )
          opts.settings =
            {
              python = {
                pythonPath = prefer_bin_from_venv(
                  "python"
                ),
                analysis = {
                  diagnosticMode = "off",
                  typeCheckingMode = "off",
                },
              },
            }
          require(
            "lspconfig"
          ).pyright.setup(
            opts
          )
          return true
        end,
        ruff_lsp = function(
          _,
          opts
        )
          require(
            "lspconfig"
          ).ruff_lsp.setup(
            opts
          )
          return true
        end,
        ["*"] = function(
          server,
          opts
        )
        end,
      },
    },
  },
  {
    "tpope/vim-dispatch",
    "tpope/vim-fugitive",
    "tpope/vim-surround",
    "tpope/vim-repeat",
    "tpope/vim-endwise",
    "tpope/vim-abolish",
  },
  -- gr motion
  {
    "vim-scripts/ReplaceWithRegister",
    keys = {
      {
        -- default is bound to lsp_references
        -- so rebound it to <leader>gr
        "<leader>gr",
        "<Plug>ReplaceWithRegisterOperator",
        desc = "ReplaceWithRegisterOperator",
      },
    },
  },
  -- Looks like these are not compatible
  -- {
  --   "kana/vim-textobj-entire",
  --   "kana/vim-textobj-function",
  --   "kana/vim-textobj-indent",
  --   "kana/vim-textobj-line",
  --   "kana/vim-textobj-user",
  -- },
  {
    "christoomey/vim-sort-motion",
  },
  -- generate html from notation html > body > div
  {
    "rstacruz/sparkup",
  },
  -- move separated values right and left also add argument text object
  {

    "AndrewRadev/sideways.vim",
  },
  {
    "sindrets/diffview.nvim",
  },
  {
    "ellisonleao/gruvbox.nvim",
  },
  -- {
  --   "folke/flash.nvim",
  --   keys = {
  --     { "s", false },
  --   }
  -- },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "gruvbox",
    },
  },
  {
    "AstroNvim/astrolsp",
    opts = {
      -- set configuration options  as described below
    },
  },
  {
    "saghen/blink.cmp",
    opts = {
      keymap = {
        preset = "default",
        ["<Tab>"] = {
          function(
            cmp
          )
            if
              cmp.is_visible()
            then
              return cmp.select_next()
            end
            local col =
              vim.api.nvim_win_get_cursor(
                0
              )[2]
            local before =
              vim.api
                .nvim_get_current_line()
                :sub(
                  col,
                  col
                )
            if
              col
                ~= 0
              and before:match(
                  "%s"
                )
                == nil
            then
              cmp.show()
              return true
            end
          end,
          "snippet_forward",
          "fallback",
        },
        ["<S-Tab>"] = {
          "select_prev",
          "snippet_backward",
          "fallback",
        },
        ["<C-Space>"] = false,
        ["<C-n>"] = {
          function(
            cmp
          )
            if
              cmp.is_visible()
            then
              return cmp.select_next()
            end
            cmp.show()
            return true
          end,
          "fallback",
        },
        ["<CR>"] = {
          "accept",
          "fallback",
        },
      },
    },
  },
  {
    "coder/claudecode.nvim",
    dependencies = {
      "folke/snacks.nvim",
    },
    config = true,
    -- `cmd` lets lazy.nvim create command stubs that load the plugin on first use,
    -- so `:ClaudeCode` and friends work on a fresh start. Without it, a keys-only
    -- spec defers loading until a <leader>a* mapping is pressed and the commands
    -- would not exist yet.
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeSelectModel",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
      "ClaudeCodeTreeAdd",
      "ClaudeCodeStatus",
      "ClaudeCodeStart",
      "ClaudeCodeStop",
      "ClaudeCodeOpen",
      "ClaudeCodeClose",
      "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny",
      "ClaudeCodeCloseAllDiffs",
    },
    keys = {
      {
        "<leader>a",
        nil,
        desc = "AI/Claude Code",
      },
      {
        "<leader>ac",
        "<cmd>ClaudeCode<cr>",
        desc = "Toggle Claude",
      },
      {
        "<leader>af",
        "<cmd>ClaudeCodeFocus<cr>",
        desc = "Focus Claude",
      },
      {
        "<leader>ar",
        "<cmd>ClaudeCode --resume<cr>",
        desc = "Resume Claude",
      },
      {
        "<leader>aC",
        "<cmd>ClaudeCode --continue<cr>",
        desc = "Continue Claude",
      },
      {
        "<leader>am",
        "<cmd>ClaudeCodeSelectModel<cr>",
        desc = "Select Claude model",
      },
      {
        "<leader>ab",
        "<cmd>ClaudeCodeAdd %<cr>",
        desc = "Add current buffer",
      },
      {
        "<leader>as",
        "<cmd>ClaudeCodeSend<cr>",
        mode = "v",
        desc = "Send to Claude",
      },
      {
        "<leader>as",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Add file",
        ft = {
          "NvimTree",
          "neo-tree",
          "oil",
          "minifiles",
          "netrw",
          "snacks_picker_list",
        },
      },
      -- Diff management
      {
        "<leader>aa",
        "<cmd>ClaudeCodeDiffAccept<cr>",
        desc = "Accept diff",
      },
      {
        "<leader>ad",
        "<cmd>ClaudeCodeDiffDeny<cr>",
        desc = "Deny diff",
      },
    },
  },
}
