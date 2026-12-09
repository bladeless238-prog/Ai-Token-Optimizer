<div align="center">

# ⚡ AI Token Optimizer

**Cut LLM token usage and API costs without sacrificing output quality.**

Smart prompt compression · Context window budgeting · Response caching · Multi-provider token accounting

[Features](#-features) · [Installation](#-installation) · [Quick Start](#-quick-start) · [App Launcher](#%EF%B8%8F-app-launcher-windows) · [Configuration](#%EF%B8%8F-configuration) · [Architecture](#-architecture) · [Benchmarks](#-benchmarks) · [Roadmap](#-roadmap) · [Contributing](#-contributing)

</div>

---

## 📖 Overview

Every token you send to a large language model costs money, adds latency, and eats into your context window. **AI Token Optimizer** is a lightweight toolkit that sits between your application and any LLM API to:

- **Measure** exactly how many tokens each request consumes.
- **Reduce** that count through lossless and lossy prompt optimization.
- **Budget** the context window so critical information is never truncated.
- **Cache** repeated requests so you never pay twice for the same answer.

It works as a **CLI tool**, a **library**, and a **drop-in middleware** for existing LLM clients.

---

## ✨ Features

| Category | Capability |
|---|---|
| 🔢 **Token Counting** | Accurate, tokenizer-aware counting per model family (offline, no API calls required) |
| 🗜️ **Prompt Compression** | Whitespace normalization, redundancy removal, filler-word pruning, stop-phrase trimming |
| 🧠 **Semantic Dedup** | Detects and merges near-duplicate sentences and repeated instructions |
| 📏 **Context Budgeting** | Priority-based trimming that keeps system prompts and recent turns, compresses the rest |
| 💬 **History Summarization** | Rolling summarization of long conversation history |
| 💾 **Response Caching** | Exact-match and similarity-based cache with TTL and size limits |
| 💲 **Cost Estimation** | Pre-flight cost estimates and running spend reports per model |
| 🔌 **Provider Agnostic** | Works with any chat-completion style API (OpenAI-compatible, Anthropic, local models) |
| 🧩 **Pluggable Pipeline** | Enable, disable, reorder, or write your own optimization stages |
| 📊 **Reporting** | Before/after diffs, savings summaries, JSON and Markdown export |
| 🛡️ **Safe Mode** | Protects code blocks, JSON, URLs, and quoted text from being modified |
| 🖥️ **App Launcher** | One-click Windows batch menu that optimizes the instruction files of Claude Code, Codex, opencode, Antigravity, and more |

---

## 📦 Installation

### From source

```bash
git clone https://github.com/bladeless238-prog/Ai-Token-Optimizer.git
cd Ai-Token-Optimizer
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -e .
```

### From PyPI (if published)

```bash
pip install ai-token-optimizer
```

### Requirements

- Python 3.9+
- No GPU required
- Optional: provider SDKs for the integrations you use

---

## 🚀 Quick Start

### 1. Count tokens

```python
from token_optimizer import count_tokens

text = "Please could you kindly summarize the following document for me."
print(count_tokens(text, model="gpt-4o"))
```

### 2. Optimize a prompt

```python
from token_optimizer import Optimizer

optimizer = Optimizer(level="balanced")

result = optimizer.optimize(
    "I would really appreciate it if you could please take a look at the "
    "following text and then provide me with a short summary of it."
)

print(result.text)
print(f"Saved {result.tokens_saved} tokens ({result.savings_percent:.1f}%)")
```

### 3. Wrap an existing LLM client

```python
from token_optimizer import OptimizedClient

client = OptimizedClient(
    provider="openai",
    model="gpt-4o-mini",
    optimizer_level="balanced",
    cache=True,
)

response = client.chat([
    {"role": "system", "content": "You are a helpful assistant."},
    {"role": "user", "content": "Explain how TCP congestion control works."},
])

print(response.content)
print(client.stats())
```

### 4. Use the CLI

```bash
# Count tokens in a file
token-optimizer count prompt.txt --model gpt-4o

# Optimize a file and write the result
token-optimizer optimize prompt.txt --level aggressive -o prompt.optimized.txt

# Show a before/after diff and cost estimate
token-optimizer diff prompt.txt --level balanced --show-cost

# Pipe-friendly
cat prompt.txt | token-optimizer optimize --level safe
```

---

## 🖥️ App Launcher (Windows)

`token-optimizer-apps.bat` is an interactive menu that runs the optimizer on the instruction/rules files used by popular AI coding tools, so every session starts with a smaller prompt footprint.

```bat
token-optimizer-apps.bat
```

### Supported apps

| # | App | Files processed |
|---|---|---|
| 1 | Claude Code | `CLAUDE.md` (project) · `%USERPROFILE%\.claude\CLAUDE.md` |
| 2 | Codex | `AGENTS.md` (project) · `%USERPROFILE%\.codex\AGENTS.md` |
| 3 | opencode | `AGENTS.md` (project) · `%USERPROFILE%\.config\opencode\AGENTS.md` |
| 4 | Antigravity | `GEMINI.md` · `AGENTS.md` · `.agent\rules\*.md` |
| 5 | Gemini CLI | `GEMINI.md` · `%USERPROFILE%\.gemini\GEMINI.md` |
| 6 | Cursor | `.cursorrules` · `.cursor\rules\*.mdc` |
| 7 | Windsurf | `.windsurfrules` |
| 8 | Cline | `.clinerules` |
| 9 | GitHub Copilot | `.github\copilot-instructions.md` |
| A | **All of the above** | Every file listed, each processed once |

> Paths follow each tool's commonly used conventions. If your setup differs, edit the matching `:app_*` block in the batch file.

### Menu controls

| Key | Action |
|---|---|
| `1`–`9` | Optimize files for a single app |
| `A` | Optimize files for all apps |
| `L` | Change level (`safe` / `balanced` / `aggressive`) |
| `P` | Change the project folder (defaults to the current directory) |
| `D` | Toggle **dry run** (report savings without changing files) |
| `Q` | Quit |

### How it works

1. Each target file is passed through `token-optimizer optimize` into a temporary output file.
2. The launcher compares sizes. If the result is not smaller, the original is kept untouched.
3. If it is smaller, the original is backed up as `<file>.<timestamp>.bak`, then replaced.
4. A per-file and total savings summary is printed.

### Configuration

Edit the variables at the top of the batch file:

```bat
set "OPT_CMD=token-optimizer"     :: or: python -m token_optimizer
set "LEVEL=balanced"
set "DRYRUN=0"
```

### Safety notes

- Run with `D` (dry run) first to preview savings.
- Instruction files are wording-sensitive. Prefer `safe` or `balanced`, and review `aggressive` results manually.
- Backups are never deleted automatically; remove old `.bak` files yourself once you are satisfied.

---

## 🎚️ Optimization Levels

| Level | Behavior | Risk | Typical Use |
|---|---|---|---|
| `safe` | Whitespace and formatting cleanup only | None | Production prompts with strict wording |
| `balanced` | Safe + filler removal + dedup | Very low | General default |
| `aggressive` | Balanced + sentence compression + history summarization | Low–medium | Long contexts, cost-critical workloads |
| `custom` | User-defined pipeline | Varies | Advanced tuning |

> **Tip:** Always evaluate `aggressive` mode against your own quality benchmarks before deploying.

---

## ⚙️ Configuration

Configuration can be supplied via code, environment variables, or a config file (`token_optimizer.yaml`).

```yaml
# token_optimizer.yaml
optimizer:
  level: balanced
  preserve:
    code_blocks: true
    urls: true
    json: true
    quoted_text: true

pipeline:
  - normalize_whitespace
  - remove_filler
  - dedup_sentences
  - compress_history

budget:
  max_context_tokens: 8000
  reserve_for_output: 1000
  priority:
    system: 100
    last_user_message: 90
    recent_turns: 70
    older_turns: 30

cache:
  enabled: true
  backend: disk            # memory | disk | redis
  ttl_seconds: 86400
  max_entries: 10000
  similarity_threshold: 0.95

pricing:
  currency: USD
  models:
    gpt-4o-mini:
      input_per_1m: 0.00
      output_per_1m: 0.00
```

> ⚠️ Pricing values above are placeholders. Fill them in with the current rates from your provider's pricing page.

### Environment variables

| Variable | Description | Default |
|---|---|---|
| `TOKEN_OPTIMIZER_LEVEL` | Default optimization level | `balanced` |
| `TOKEN_OPTIMIZER_CACHE_DIR` | Disk cache location | `~/.cache/token_optimizer` |
| `TOKEN_OPTIMIZER_LOG_LEVEL` | `DEBUG`, `INFO`, `WARNING`, `ERROR` | `INFO` |
| `TOKEN_OPTIMIZER_CONFIG` | Path to a YAML config file | `./token_optimizer.yaml` |

---

## 🧱 Architecture

```text
                ┌──────────────────────────────────────────┐
                │               Your Application           │
                └──────────────────┬───────────────────────┘
                                   │  messages / prompt
                                   ▼
┌──────────────────────────────────────────────────────────────────┐
│                       AI Token Optimizer                         │
│                                                                  │
│  ┌────────────┐   ┌───────────────┐   ┌────────────────────┐     │
│  │ Tokenizer  │──▶│   Pipeline    │──▶│  Context Budgeter  │     │
│  │  Registry  │   │ (stages)      │   │ (priority trimming)│     │
│  └────────────┘   └───────┬───────┘   └─────────┬──────────┘     │
│                           │                     │                │
│                           ▼                     ▼                │
│                    ┌─────────────┐       ┌─────────────┐         │
│                    │ Protectors  │       │    Cache    │         │
│                    │ (code/json) │       │ (exact/sim) │         │
│                    └─────────────┘       └──────┬──────┘         │
│                                                 │ miss           │
└─────────────────────────────────────────────────┼────────────────┘
                                                  ▼
                                      ┌───────────────────────┐
                                      │   LLM Provider API    │
                                      └───────────────────────┘
```

### Pipeline stages

1. **Protect** – Masks code blocks, URLs, JSON, and quoted spans.
2. **Normalize** – Collapses whitespace, fixes redundant punctuation, trims boilerplate.
3. **Prune** – Removes filler phrases and low-information tokens.
4. **Dedup** – Merges repeated or near-identical sentences.
5. **Compress history** – Summarizes older conversation turns.
6. **Budget** – Enforces the final token limit using priority rules.
7. **Restore** – Unmasks protected spans.

### Writing a custom stage

```python
from token_optimizer import Stage, register_stage

@register_stage("strip_markdown_headers")
class StripMarkdownHeaders(Stage):
    def apply(self, text: str, context) -> str:
        return "\n".join(line.lstrip("# ").rstrip() for line in text.splitlines())
```

---

## 📊 Benchmarks

> Replace the table below with **measured** results from your own workloads. Run `token-optimizer bench` to generate it.

| Dataset | Level | Tokens Before | Tokens After | Savings | Quality Δ |
|---|---|---|---|---|---|
| _your dataset_ | safe | – | – | – | – |
| _your dataset_ | balanced | – | – | – | – |
| _your dataset_ | aggressive | – | – | – | – |

### Reproduce

```bash
token-optimizer bench --dataset ./data/samples.jsonl --levels safe,balanced,aggressive --report bench.md
```

---

## 🧪 Testing

```bash
pip install -e ".[dev]"
pytest -q
ruff check .
mypy src/
```

---

## 🔐 Privacy & Security

- Token counting and optimization run **locally**; no text is sent anywhere unless you call a provider through the wrapper client.
- API keys are read from environment variables and are never logged or cached.
- Disk cache stores request hashes and responses; point `TOKEN_OPTIMIZER_CACHE_DIR` to an encrypted location if prompts contain sensitive data.
- Use `safe` mode for legal, medical, or compliance-sensitive prompts where exact wording matters.

---

## 🗺️ Roadmap

- [x] Token counting for major model families
- [x] Rule-based prompt compression
- [x] Priority-based context budgeting
- [x] Exact-match response cache
- [x] Windows app launcher for AI coding tool instruction files
- [ ] Cross-platform launcher (Linux/macOS shell script)
- [ ] Embedding-based similarity cache
- [ ] Learned compression (model-assisted)
- [ ] Streaming-aware optimization
- [ ] Web dashboard for spend analytics
- [ ] LangChain / LlamaIndex integrations
- [ ] GitHub Action for prompt-size regression checks

---

## 🤝 Contributing

Contributions are welcome!

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-idea`
3. Commit with clear messages: `git commit -m "Add amazing idea"`
4. Push the branch: `git push origin feature/amazing-idea`
5. Open a Pull Request

Please read [CONTRIBUTING.md](CONTRIBUTING.md) and follow the [Code of Conduct](CODE_OF_CONDUCT.md).

---

## ❓ FAQ

**Does optimization change the meaning of my prompt?**
`safe` and `balanced` are designed to preserve meaning. `aggressive` trades a small amount of fidelity for larger savings, so validate it on your own tasks.

**Does it support non-English text?**
Token counting works for any language the tokenizer supports. Rule-based pruning is currently tuned for English; other languages should use `safe` mode.

**Can I use it with local models?**
Yes. Register a tokenizer for your model and use the optimizer as a standalone library.

---

## 📄 License

Distributed under the **MIT License**. See [LICENSE](LICENSE) for details.

---

<div align="center">

**If this project saves you tokens, consider giving it a ⭐**

Made by [Bladeless](https://github.com/bladeless238-prog)

</div>
