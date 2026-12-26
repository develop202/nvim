-- lsp相关
---@class util.lsput
local M = {}

-- lsp config
M.config = {}

M.config.gopls = {
  settings = {
    gopls = {
      gofumpt = true,
      codelenses = {
        gc_details = false,
        generate = true,
        regenerate_cgo = true,
        run_govulncheck = true,
        test = true,
        tidy = true,
        upgrade_dependency = true,
        vendor = true,
      },
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        compositeLiteralTypes = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
      analyses = {
        nilness = true,
        unusedparams = true,
        unusedwrite = true,
        useany = true,
      },
      usePlaceholders = true,
      completeUnimported = true,
      staticcheck = true,
      directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules" },
      semanticTokens = true,
    },
  },
}

M.config.jdtls = {}

M.config.jdtls.root_markers = {
  ".git", -- IDE
  ".idea",
  ".project",

  "mvnw", -- Maven
  "pom.xml",

  "gradlew", -- Gradle
  "settings.gradle",
  "settings.gradle.kts",

  "build.xml", -- Ant
}

M.config.jdtls.full_cmd = function(options)
  local fname = vim.api.nvim_buf_get_name(0)
  local root_dir = options.root_dir(fname)
  local project_name = options.project_name(root_dir)
  local cmd = vim.deepcopy(options.cmd)
  if project_name then
    vim.list_extend(cmd, {
      "-configuration",
      options.jdtls_config_dir(project_name),
      "-data",
      options.jdtls_workspace_dir(project_name),
    })
  end
  return cmd
end

M.config.jdtls.get_config_file = function()
  local sys = OwnUtil.sys
  local file = ""
  if sys.is_linux() then
    file = "/config_linux"
  elseif sys.is_macos() then
    file = "/config_mac"
  elseif sys.is_windows() then
    file = "/config_win"
  end
  if file ~= "" then
    if sys.is_termux() then
      file = file .. "_arm"
    end
  else
    error("未知系统")
    return nil
  end
  return file
end

local HOME = vim.env["HOME"]
-- 开启inlay_hint
local inlay_hint_enabled = "all"

local ExecutionEnvironment = {
  J2SE_1_5 = "J2SE-1.5",
  JavaSE_1_6 = "JavaSE-1.6",
  JavaSE_1_7 = "JavaSE-1.7",
  JavaSE_1_8 = "JavaSE-1.8",
  JavaSE_9 = "JavaSE-9",
  JavaSE_10 = "JavaSE-10",
  JavaSE_11 = "JavaSE-11",
  JavaSE_12 = "JavaSE-12",
  JavaSE_13 = "JavaSE-13",
  JavaSE_14 = "JavaSE-14",
  JavaSE_15 = "JavaSE-15",
  JavaSE_16 = "JavaSE-16",
  JavaSE_17 = "JavaSE-17",
  JavaSE_18 = "JavaSE-18",
  JavaSE_19 = "JavaSE-19",
  JAVASE_20 = "JavaSE-20",
  JAVASE_21 = "JavaSE-21",
  JAVASE_22 = "JavaSE-22",
  JAVASE_23 = "JavaSE-23",
  JAVASE_24 = "JavaSE-24",
  JAVASE_25 = "JavaSE-25",
}
local runtimes = (function()
  local result = {}
  for _, value in pairs(ExecutionEnvironment) do
    local version = vim.fn.split(value, "-")[2]
    if string.match(version, "%.") then
      version = vim.split(version, "%.")[2]
    end
    local java_home = os.getenv(string.format("JAVA_%s_HOME", version))
    local default_jdk = false
    if java_home then
      -- local java_sources = get_java_ver_sources(
      --   version,
      --   fglob(vim.fn.glob(vim.fs.joinpath(java_home, "src.zip")))
      --     or fglob(vim.fn.glob(vim.fs.joinpath(java_home, "lib", "src.zip")))
      -- )
      if ExecutionEnvironment.JavaSE_17 == value then
        default_jdk = true
      end
      table.insert(result, {
        name = value,
        path = java_home,
        -- sources = java_sources,
        default = default_jdk,
      })
    end
  end
  if #result == 0 then
    vim.notify("Please config Java runtimes (JAVA_17_HOME...)")
  end
  return result
end)()

M.config.jdtls.settings = {
  java = {
    configuration = {
      maven = {
        -- 将settings.xml复制到.m2目录下即可生效
        userSettings = HOME .. "/.m2/settings.xml",
        globalSettings = HOME .. "/.m2/settings.xml",
      },
      runtimes = runtimes,
    },
    inlayhints = {
      parameterNames = {
        enabled = inlay_hint_enabled,
      },
    },
    implementationCodeLens = "all",
    referenceCodeLens = { enabled = true },
    codeGeneration = {
      toString = {
        template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
      },
      useBlocks = true,
    },
    templates = {
      typeComment = {
        "/**",
        " * ${type_name}.",
        " *",
        " * @author ${user}",
        " */",
      },
    },
    signatureHelp = {
      enabled = true,
    },
    completion = {
      maxResults = 20,
      favoriteStaticMembers = {
        "org.junit.Assert.*",
        "org.junit.Assume.*",
        "org.junit.jupiter.api.Assertions.*",
        "org.junit.jupiter.api.Assumptions.*",
        "org.junit.jupiter.api.DynamicContainer.*",
        "org.junit.jupiter.api.DynamicTest.*",
        "org.assertj.core.api.Assertions.assertThat",
        "org.assertj.core.api.Assertions.assertThatThrownBy",
        "org.assertj.core.api.Assertions.assertThatExceptionOfType",
        "org.assertj.core.api.Assertions.catchThrowable",
        "java.util.Objects.requireNonNull",
        "java.util.Objects.requireNonNullElse",
        "org.mockito.Mockito.*",
      },
      filteredTypes = {
        "com.sun.*",
        "io.micrometer.shaded.*",
        "java.awt.*",
        "org.graalvm.*",
        "jdk.*",
        "sun.*",
      },
      importOrder = {
        "java",
        "javax",
        "org",
        "com",
      },
      matchCase = "off",
    },
    sources = {
      organizeImports = {
        starThreshold = 9999,
        staticStarThreshold = 9999,
      },
    },
    saveActions = {
      organizeImports = true,
    },
    jdt = {
      ls = {
        androidSupport = {
          enabled = true,
        },
      },
    },
  },
}

local vtsls_lang = {
  updateImportsOnFileMove = { enabled = "always" },
  suggest = {
    completeFunctionCalls = true,
  },
  inlayHints = {
    enumMemberValues = { enabled = true },
    functionLikeReturnTypes = { enabled = true },
    parameterNames = { enabled = "literals" },
    parameterTypes = { enabled = true },
    propertyDeclarationTypes = { enabled = true },
    variableTypes = { enabled = false },
  },
}
M.config.vtsls = {
  filetypes = {
    "javascript",
    "javascriptreact",
    "javascript.jsx",
    "typescript",
    "typescriptreact",
    "typescript.tsx",
    "vue",
  },
  settings = {
    complete_function_calls = true,
    vtsls = {
      enableMoveToFileCodeAction = true,
      autoUseWorkspaceTsdk = true,
      experimental = {
        maxInlayHintLength = 30,
        completion = {
          enableServerSideFuzzyMatch = true,
        },
      },
      tsserver = {
        globalPlugins = {
          {
            name = "@vue/typescript-plugin",
            location = vim.fn.expand(
              "$HOME/.local/share/nvim/mason/packages/vue-language-server/node_modules/@vue/language-server"
            ),
            languages = { "vue" },
            configNamespace = "typescript",
            enableForWorkspaceTypeScriptVersions = true,
          },
        },
      },
    },
    typescript = vtsls_lang,
    javascript = vtsls_lang,
  },
}

M.config.lua_ls = {
  settings = {
    Lua = {
      workspace = {
        checkThirdParty = false,
        library = {
          vim.env.VIMRUNTIME,
          "${3rd}/luv/library",
          "${3rd}/busted/library",
        },
      },
      codeLens = {
        enable = true,
      },
      completion = {
        callSnippet = "Replace",
      },
      doc = {
        privateName = { "^_" },
      },
      hint = {
        enable = true,
        setType = false,
        paramType = true,
        paramName = "Disable",
        semicolon = "Disable",
      },
    },
  },
}

M.config.clangd = {
  root_markers = {
    "compile_commands.json",
    "compile_flags.txt",
    "configure.ac", -- AutoTools
    "Makefile",
    "configure.ac",
    "configure.in",
    "config.h.in",
    "meson.build",
    "meson_options.txt",
    "build.ninja",
    ".git",
  },
  capabilities = {
    offsetEncoding = { "utf-16" },
  },
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "--fallback-style=llvm",
  },
  init_options = {
    usePlaceholders = true,
    completeUnimported = true,
    clangdFileStatus = true,
  },
}

local jobstart = function(args, label, opts)
  opts = opts or {}
  local result = vim.system(args, { env = opts.env or {}, text = true }):wait()
  local level = result.code == 0 and vim.log.levels.INFO or vim.log.levels.WARN
  vim.notify(string.format("%s -> exit %d", label, result.code), level)
  if result.stderr and result.stderr ~= "" then
    vim.notify(result.stderr, vim.log.levels.WARN)
  end
end

--- intellij系列Termux端适配
---@param lsp_install_path string lsp安装根目录 需子目录是bin
M.intellij_termux_adapted = function(lsp_install_path)
  local ok_file_path = lsp_install_path .. "/ok"

  if OwnUtil.sys.is_termux() and not vim.uv.fs_stat(ok_file_path) then
    local server_path = lsp_install_path .. "/bin/intellij-server"
    local jbr_path = lsp_install_path .. "/jbr"

    jobstart({ "grun", "-f", "-c", server_path }, "intellij-server")
    jobstart({ "grun", "-f", "-c", jbr_path .. "/bin/java" }, "jbr java", {
      env = {
        LD_LIBRARY_PATH = jbr_path .. "/lib" .. (vim.env.LD_LIBRARY_PATH and (":" .. vim.env.LD_LIBRARY_PATH) or ""),
      },
    })
    jobstart({ "grun", "-f", "-c", jbr_path .. "/lib/jspawnhelper" }, "jbr jspawnhelper")

    local file = io.open(lsp_install_path .. "/bin/intellij-server.vmoptions", "r+")
    if file then
      local content = file:read("*a")
      content = content:gsub("512", "256")
      content = content:gsub("128", "512")
      content = content:gsub("2048", "512")

      content = content
        .. "\n"
        .. "-Djava.io.tmpdir=/data/data/com.termux/files/usr/tmp\n"
        .. "-Djdk.lang.Process.launchMechanism=fork"

      file:seek("set", 0)
      file:write(content)
      file:close()

      local f = io.open(ok_file_path, "w")
      if f then
        f:close()
      end
    end
  end
end

M.termux_mason_lsp_install_info = function()
  -- 获取lsp全称
  vim.ui.input({
    prompt = "📝 LSP全称: ",
    default = "",
  }, function(lspname)
    if not lspname or lspname == "" then
      return
    end

    -- 获取文件内容
    vim.ui.input({
      prompt = "📋 版本号: ",
      default = "",
    }, function(version)
      if not version or version == "" then
        return
      end
      OwnUtil.utils.update_lsp_version_when_not_newest(lspname, version)
    end)
  end)
end

return M
