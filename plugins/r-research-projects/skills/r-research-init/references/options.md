# Customize only what matters

Offer a short menu of relevant groups, with the current choice and an option to leave everything else unchanged. Accept a sentence combining any number of changes. For a full walkthrough take one group at a time and allow "finish now" at every step. Resolve conflicting choices before saving. Keep each choice independent.

| Group | Useful choices and trade-offs |
| --- | --- |
| Collaboration | Guided decisions or concise outcomes. Code visible or hidden in replies, independently of explanations. Agree on any decisions to reserve, audience, language and deliverable. Always surface material uncertainty and failures. |
| Table code | Readable tidyverse pipelines, base R for limited dependencies, data.table for efficient in-memory work, or no dialect preference. Ask whether it is a preference or a requirement when the distinction affects the work. A base table preference need not exclude specialist estimators. |
| Execution | Keep the current engine or compare feasible routes. Ask about the expensive step, available RAM, temporary disk, privacy and allowed tools only when relevant. Parquet is a storage format. Arrow scan/filter or DuckDB queries can retain dplyr syntax. Verify support before moving work, especially joins, sorting and collection. Use data-wrangling guidance if available. |
| Reproducibility | Offer Git for change history or collaboration, `renv` for repeatable R libraries, and [a container](https://rstudio.github.io/renv/articles/docker.html) for concrete system-library, deployment or platform constraints. Distinguish an R package manager, a package repository and OS packages if the user says "RPM". Respect existing arrangements. |
| Workspace | A clean R process for independent reruns or a connected session when someone needs to inspect current objects, output or plots together. |

For a useful live workflow check the available editor and connections. If missing, offer [Positron installation](https://positron.posit.co/) when integrated R inspection would materially help. For an existing installation, offer [its MCP connection](https://positron.posit.co/mcp-server.html) when supported. Explain that it grants the agent code execution in that session. Confirm the intended window, workspace and R session before touching state. With [btw](https://posit-dev.github.io/btw/reference/mcp.html) distinguish an explicitly connected session from the server's own process. If unavailable, explain what a fresh process can verify separately.

A preference is not authorization to install packages, enable connections, initialize Git, alter a lockfile, start containers or publish. For requested setup, describe the changes, perform only authorized steps and verify each one. Keep machine-specific connection details and secrets out of the research files. Record an agreed requirement in prose only when future work depends on it. Do not copy detected tool inventories or claim a proposed tool is configured.
