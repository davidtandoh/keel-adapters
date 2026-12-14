# `knowledge/` — Knowledge Store & Capture Adapters

Configure how agents retrieve durable repository context (`retrieval_policy`) and propose lessons back to a vault or knowledge base (`insertion_policy`).

All recipes default to **`proposal-first`** writes and bounded retrieval so agents never silently mutate team knowledge bases or bloat context windows.

## Choices

| Adapter | File | Summary |
| --- | --- | --- |
| `git-markdown-fts` *(default)* | [`git-markdown-fts.yaml`](git-markdown-fts.yaml) | Local Git-backed Markdown knowledge base searched via FTS/BM25 |
| `obsidian-vault` | [`obsidian-vault.yaml`](obsidian-vault.yaml) | Local Obsidian vault with `task-scoped-preload` (`max_preload_tokens: 1500`) |
| `external-mcp` | [`external-mcp.yaml`](external-mcp.yaml) | Read-only external MCP knowledge server with `proposal-first` writes |
