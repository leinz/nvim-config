# Neovim configuration

## Install

Start Neovim once. `lazy.nvim` will bootstrap itself and install plugins.
No language servers are downloaded until you ask Mason to install them.

Then install language tools inside Neovim:

```vim
:Mason
```

Install syntax parsers explicitly (requires the `tree-sitter` CLI and a C compiler on `PATH`):

```vim
:TSInstall bash go gomod gosum java json lua markdown markdown_inline python rust toml vim vimdoc yaml
```

You can also run:

```vim
:MasonToolsInstall
```

## Update plugins

Automatic update checks are disabled, so updates only happen when you run them.

Update all plugins and write the new versions to `lazy-lock.json`:

```vim
:Lazy update
```

To update a single plugin, run `:Lazy`, move the cursor to the plugin, and
press `u`. Commit `lazy-lock.json` after checking that everything works.

If an update breaks something, revert to the versions in `lazy-lock.json`:

```vim
:Lazy restore
```

Update language tools and syntax parsers separately:

```vim
:MasonToolsUpdate
:TSUpdate
```

You can also open `:Mason` and press `U` to update all installed tools.

## Useful keys

- `<leader>ff`: find files
- `<leader>fg`: search text
- `<leader>f`: format
- `<leader>mp`: present the current markdown file with vimdeck.nvim
- `gd`: go to definition
- `gr`: references
- `<leader>ca`: code action
- `<leader>rn`: rename
- `-`: file browser

## AI assistant (CodeCompanion, opt-in)

[CodeCompanion](https://github.com/olimorris/codecompanion.nvim) is installed
but **off by default**. It is not loaded, has no commands or keymaps, and sends
nothing anywhere until you opt in. Opting in lasts until Neovim exits; each new
Neovim instance starts with it off.

> Once enabled, CodeCompanion sends whatever you share with it (buffers,
> selections, diagnostics, project rules files such as `AGENTS.md`) to the
> chosen provider. Most providers are cloud services. Use `ollama` to stay local.

Opt in from the command line:

```sh
nvim +AIEnable                  # default adapter
nvim "+AIEnable azure_openai"   # specific adapter
NVIM_AI=1 nvim                  # via environment, e.g. in a shell alias
```

Or from inside Neovim:

```vim
:AIEnable [adapter]
:AIStatus
```

To turn it off again, restart Neovim.

Once enabled:

- `<leader>ac`: toggle chat
- `<leader>aa`: actions
- `<leader>ad`: add visual selection to chat
- `:CodeCompanion <prompt>`: inline edit

### Adapters

The adapter is chosen by the `:AIEnable` argument, then `NVIM_AI_ADAPTER`,
then defaults to `copilot`. Secrets are read from environment variables only,
so never put API keys in this repository.

| Adapter | Environment variables |
| --- | --- |
| `copilot` | None. Reads the GitHub token saved in `~/.config/github-copilot/` by a previous sign-in with `copilot.vim` or `copilot.lua` (not included in this config). Override the directory with `CODECOMPANION_TOKEN_PATH` |
| `anthropic` | `ANTHROPIC_API_KEY` |
| `openai` | `OPENAI_API_KEY` |
| `gemini` | `GEMINI_API_KEY` |
| `ollama` | Local Ollama on `http://localhost:11434` |
| `azure_openai` | `AZURE_OPENAI_ENDPOINT`, `AZURE_OPENAI_API_KEY`, `AZURE_OPENAI_DEPLOYMENT`, optional `AZURE_OPENAI_API_VERSION` |
| `azure_foundry` | `AZURE_FOUNDRY_ENDPOINT` (e.g. `https://<resource>.services.ai.azure.com/models` or `https://<resource>.openai.azure.com/openai/v1`), `AZURE_FOUNDRY_API_KEY`, `AZURE_FOUNDRY_MODEL` |
| `openai_compatible` | `OPENAI_COMPATIBLE_URL`, `OPENAI_COMPATIBLE_API_KEY`, `OPENAI_COMPATIBLE_MODEL`, optional `OPENAI_COMPATIBLE_CHAT_PATH` (default `/v1/chat/completions`), `OPENAI_COMPATIBLE_MODELS_PATH` (default `/v1/models`) |

Use `azure_openai` for Azure OpenAI deployments (including those in Azure AI
Foundry) and `azure_foundry` for Foundry's OpenAI-compatible endpoints.
You can switch adapter or model during a chat with `ga`.

For anything else, create `lua/config/ai_overrides.lua` (git-ignored). It returns
a table that is deep-merged into the CodeCompanion setup options. Add as many
named adapters as you like; each key becomes an adapter name:

```lua
local function endpoint(name, opts)
  return function()
    return require("codecompanion.adapters").extend("openai_compatible", {
      name = name,
      env = { url = opts.url, api_key = opts.api_key },
      schema = { model = { default = opts.model } },
    })
  end
end

return {
  adapters = {
    http = {
      work_gpt = endpoint("work_gpt", {
        url = "https://work.services.ai.azure.com/models",
        api_key = "WORK_AI_API_KEY", -- name of an environment variable
        model = "gpt-4o",
      }),
      home_llm = endpoint("home_llm", {
        url = "http://192.168.1.10:8080",
        api_key = "HOME_LLM_API_KEY",
        model = "qwen2.5-coder",
      }),
    },
  },
}
```

Then run `:AIEnable work_gpt` or `NVIM_AI=1 NVIM_AI_ADAPTER=home_llm nvim`.
Custom names show up in `:AIEnable <Tab>` completion and in the chat's `ga`
adapter picker. Always set `model` for `openai_compatible` adapters, because
CodeCompanion shares their fetched model list between adapters.

Per-project CodeCompanion config is disabled, so a project directory cannot
change the provider.

## Markdown presentations

Markdown presentations use `vimdeck.nvim` and run inside Neovim.
Figlet headers are disabled by default so presentations do not need the
external `figlet` command.
Headers use underline styling, and vertical centering is disabled to avoid a
vimdeck.nvim header highlight offset issue.
Markdown tables are padded during rendering so column bars align.

Open a markdown file and run:

```vim
:Vimdeck
```

You can also use `<leader>mp` from a markdown buffer.

To present a specific markdown file:

```vim
:VimdeckFile path/to/slides.md
```

If a deck has frontmatter, keep `use_figlet: false` there too unless you have
installed `figlet` locally:

```markdown
---
use_figlet: false
header_style: underline
center_vertical: false
---
```
