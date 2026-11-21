-- CodeCompanion is installed but never loaded unless explicitly enabled for
-- the current session. Nothing is persisted, so every new session starts off.
--
-- Opt in with any of:
--   nvim +AIEnable            (or `nvim "+AIEnable openai"`)
--   NVIM_AI=1 nvim            (adapter from NVIM_AI_ADAPTER)
--   :AIEnable [adapter]       (from inside Neovim)
local M = {}

M.enabled = false
M.adapter = nil

M.adapters = {
  "anthropic",
  "azure_foundry",
  "azure_openai",
  "copilot",
  "gemini",
  "ollama",
  "openai",
  "openai_compatible",
}

local function env(name)
  local value = os.getenv(name)
  if value == nil or value == "" then
    return nil
  end
  return value
end

local function extend(base, opts)
  return function()
    return require("codecompanion.adapters").extend(base, opts)
  end
end

function M.opts()
  local adapter = M.adapter or env("NVIM_AI_ADAPTER") or "copilot"

  local opts = {
    adapters = {
      http = {
        -- Azure OpenAI deployments, including those in Azure AI Foundry.
        azure_openai = extend("azure_openai", {
          env = {
            api_key = "AZURE_OPENAI_API_KEY",
            endpoint = "AZURE_OPENAI_ENDPOINT",
            api_version = env("AZURE_OPENAI_API_VERSION") or "2024-06-01",
          },
          schema = { model = { default = env("AZURE_OPENAI_DEPLOYMENT") } },
        }),
        -- OpenAI-compatible Azure AI Foundry endpoints, e.g.
        -- https://<resource>.services.ai.azure.com/models
        -- https://<resource>.openai.azure.com/openai/v1
        azure_foundry = extend("openai_compatible", {
          name = "azure_foundry",
          formatted_name = "Azure AI Foundry",
          env = {
            api_key = "AZURE_FOUNDRY_API_KEY",
            url = "AZURE_FOUNDRY_ENDPOINT",
            chat_url = "/chat/completions",
            models_endpoint = "/models",
          },
          headers = { ["api-key"] = "${api_key}" },
          schema = { model = { default = env("AZURE_FOUNDRY_MODEL") } },
        }),
        -- Any other OpenAI-compatible endpoint.
        openai_compatible = extend("openai_compatible", {
          env = {
            api_key = "OPENAI_COMPATIBLE_API_KEY",
            url = "OPENAI_COMPATIBLE_URL",
            chat_url = env("OPENAI_COMPATIBLE_CHAT_PATH") or "/v1/chat/completions",
            models_endpoint = env("OPENAI_COMPATIBLE_MODELS_PATH") or "/v1/models",
          },
          schema = { model = { default = env("OPENAI_COMPATIBLE_MODEL") } },
        }),
      },
    },
    interactions = {
      chat = { adapter = adapter },
      inline = { adapter = adapter },
      cmd = { adapter = adapter },
      background = { adapter = adapter },
    },
    opts = {
      -- Do not let project directories change the AI configuration.
      per_project_config = { enabled = false },
    },
  }

  return vim.tbl_deep_extend("force", opts, M.overrides())
end

-- Optional, git-ignored overrides for custom adapters and options (see README).
function M.overrides()
  local ok, overrides = pcall(require, "config.ai_overrides")
  if ok and type(overrides) == "table" then
    return overrides
  end
  return {}
end

function M.adapter_names()
  local names = vim.deepcopy(M.adapters)
  local custom = vim.tbl_get(M.overrides(), "adapters", "http") or {}
  for name in pairs(custom) do
    if name ~= "opts" and name ~= "extend" and not vim.tbl_contains(names, name) then
      table.insert(names, name)
    end
  end
  table.sort(names)
  return names
end

local function set_keymaps()
  local map = vim.keymap.set
  map({ "n", "v" }, "<leader>ac", "<cmd>CodeCompanionChat Toggle<CR>", { desc = "AI chat" })
  map({ "n", "v" }, "<leader>aa", "<cmd>CodeCompanionActions<CR>", { desc = "AI actions" })
  map("v", "<leader>ad", "<cmd>CodeCompanionChat Add<CR>", { desc = "Add selection to AI chat" })
end

function M.enable(adapter)
  if M.enabled then
    if adapter and adapter ~= M.adapter then
      vim.notify("AI is already enabled. Use :CodeCompanionChat adapter=" .. adapter .. " to switch.", vim.log.levels.WARN)
    end
    return
  end

  M.adapter = adapter or env("NVIM_AI_ADAPTER") or "copilot"
  M.enabled = true
  require("lazy").load({ plugins = { "codecompanion.nvim" } })
  set_keymaps()
  vim.notify("AI enabled for this session (adapter: " .. M.adapter .. ")", vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("AIEnable", function(cmd)
  M.enable(cmd.args ~= "" and cmd.args or nil)
end, {
  nargs = "?",
  desc = "Enable CodeCompanion for this session",
  complete = function(lead)
    return vim.tbl_filter(function(name)
      return name:find(lead, 1, true) == 1
    end, M.adapter_names())
  end,
})

vim.api.nvim_create_user_command("AIStatus", function()
  if M.enabled then
    vim.notify("AI: enabled (adapter: " .. M.adapter .. ")", vim.log.levels.INFO)
  else
    vim.notify("AI: disabled. Run :AIEnable [adapter] to opt in.", vim.log.levels.INFO)
  end
end, { desc = "Show whether CodeCompanion is enabled" })

local flag = env("NVIM_AI")
if flag and flag ~= "0" and flag:lower() ~= "false" then
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      M.enable()
    end,
  })
end

return M
