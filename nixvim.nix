{
  config,
  inputs,
  pkgs,
  ...
}:
{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    enable = true;
    defaultEditor = false;
    viAlias = false;
    vimAlias = false;

    globals.mapleader = " ";

    opts = {
      number = true;
      relativenumber = true;
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      ignorecase = true;
      smartcase = true;
      termguicolors = true;
      signcolumn = "yes";
      splitbelow = true;
      splitright = true;
      undofile = true;
    };

    clipboard = {
      register = "unnamedplus";
      providers.wl-copy.enable = true;
    };

    colorschemes.base16.enable = true;

    extraConfigLua = ''
      -- Base16 does not emit ColorScheme when applying a palette directly.
      local base16 = require("base16-colorscheme")
      local setup = base16.setup
      base16.setup = function(...)
        setup(...)
        vim.api.nvim_exec_autocmds("ColorScheme", { pattern = "base16" })
      end

      -- Preserve the initialization line recognized by Noctalia's hook.
      -- stylua: ignore
      local ok, matugen = pcall(require, 'matugen')
      if ok then matugen.setup() end
    '';

    extraPackages = with pkgs; [
      nixfmt
      stylua
      ripgrep
      fd
    ];

    plugins = {
      lspconfig.enable = true;

      blink-cmp = {
        enable = true;
        settings = {
          keymap.preset = "default";
          completion.documentation.auto_show = true;
        };
      };

      conform-nvim = {
        enable = true;
        settings = {
          formatters_by_ft = {
            nix = [ "nixfmt" ];
            c = [ "clang_format" ];
            cpp = [ "clang_format" ];
            lua = [ "stylua" ];
          };
          format_on_save = {
            timeout_ms = 1000;
            lsp_format = "fallback";
          };
        };
      };

      treesitter = {
        enable = true;
        highlight.enable = true;
        grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
          bash
          c
          cpp
          json
          lua
          markdown
          markdown_inline
          nix
          toml
          vim
          vimdoc
          yaml
        ];
      };

      telescope = {
        enable = true;
        keymaps = {
          "<leader>ff" = "find_files";
          "<leader>fg" = "live_grep";
          "<leader>fb" = "buffers";
          "<leader>fh" = "help_tags";
        };
      };

      lualine = {
        enable = true;
        settings.options.icons_enabled = false;
      };

      which-key = {
        enable = true;
        settings.icons.mappings = false;
      };
    };

    lsp = {
      servers = {
        nil_ls = {
          enable = true;
          package = pkgs.nil;
        };
        clangd = {
          enable = true;
          package = pkgs.clang-tools;
          config.cmd = [
            "clangd"
            "--background-index"
            "--clang-tidy"
            "--completion-style=detailed"
            "--header-insertion=iwyu"
          ];
        };
        lua_ls = {
          enable = true;
          package = pkgs.lua-language-server;
          config.settings.Lua = {
            diagnostics.globals = [ "vim" ];
            workspace.checkThirdParty = false;
          };
        };
      };

      keymaps = [
        {
          mode = "n";
          key = "gd";
          lspBufAction = "definition";
          options.desc = "Go to definition";
        }
        {
          mode = "n";
          key = "gr";
          lspBufAction = "references";
          options.desc = "Find references";
        }
        {
          mode = "n";
          key = "K";
          lspBufAction = "hover";
          options.desc = "Show documentation";
        }
        {
          mode = "n";
          key = "<leader>rn";
          lspBufAction = "rename";
          options.desc = "Rename symbol";
        }
        {
          mode = "n";
          key = "<leader>ca";
          lspBufAction = "code_action";
          options.desc = "Code action";
        }
      ];
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>cf";
        action = "<cmd>lua require('conform').format({ async = true, lsp_format = 'fallback' })<CR>";
        options.desc = "Format buffer";
      }
    ];
  };
}
