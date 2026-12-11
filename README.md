# seo-keyword-research

A reusable SEO research skill for deciding which keywords deserve a guide, tool, product page, integration or documentation. It uses [SignalDig MCP](https://signaldig.com/) for research and separates measured evidence from proposed opportunities.

## Install

Clone this repository into your Codex skills directory if the skill is not already installed.

```sh
git clone https://github.com/daily-growth-signals/seo-keyword-research.git "${CODEX_HOME:-$HOME/.codex}/skills/seo-keyword-research"
```

Follow the [official MCP setup guide](https://signaldig.com/agent-setup). Keep your API key in your client's protected credential field. Start a new session and invoke `$seo-keyword-research`.

## Try it

> Use $seo-keyword-research with SignalDig MCP to find US English opportunities for signaldig.com. Discover competitors and seed keywords. Recommend one page to build or improve, cite the evidence, and identify missing data.

For another site, replace the domain, audience, market, language and goals in the [website configuration](references/website-config.md). For a single keyword, specify the exact term and market. Set a research limit before submitting queries.

## Research guide

- [Skill instructions](SKILL.md) and [Codex metadata](agents/openai.yaml)
- [MCP requests, results and pagination](references/mcp-contract.md)
- [Site visibility, competitors and keyword expansion](references/discovery.md)
- [Google Trends and missing data](references/trends.md)
- [Search intent, clustering and page decisions](references/decisions.md)
- [Report template](references/research-template.md) and [worked example](references/signaldig-example.md)
