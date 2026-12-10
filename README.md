# Prakram for Claude Code

Draw how software works, with Claude. Prakram is a live canvas of typed nodes, edges and groups with automatic layout. Ask Claude to draw a flow and watch it appear in your browser; edit it by hand alongside Claude.

## Install

In Claude Code:

```
/plugin marketplace add Kalantak-Labs/prakram-plugin
/plugin install prakram@kalantak
```

Restart Claude Code if it asks.

## Sign in

The plugin works on your Prakram account, at https://prakram-production.up.railway.app. Sign in once:

1. In Claude Code, run `/mcp`, choose **prakram** and then **Authenticate**.
2. Your browser opens Prakram. Sign in, or create an account.
3. Prakram asks whether to let Claude Code use your projects. Choose **Allow**.

Claude Code keeps you signed in and renews the sign-in on its own. Then try:

> Draw the login flow of this app in Prakram.

## What you get

- **The Prakram canvas** in your browser: Claude gives you the link when it starts drawing.
- **MCP tools** for every capability: projects, documents and tech stack, diagrams, views, flows and trace, builds and deployments, and (on hosted Prakram) reading a linked repository and backing the diagram with code.
- **Skills** that teach Claude how to use them well:
  - `prakram`: drawing clear, accurate diagrams, and working alongside you on the canvas.
  - `prakram-projects`: projects, briefs, tech stack, documents, builds and deployments, and designing from an idea.
  - `prakram-views`: overviews and journeys of a diagram, checked against its detail.
  - `prakram-flows`: trace ("what calls this?") and step-by-step flows you can play.
  - `prakram-code`: drawing the core from your code, backing each part with the exact lines, and re-checking after a push (Prakram can also check by itself after each push: `get_code_check` reads the result).
  - `prakram-coding`: changing a mapped app's code: what a change touches before you edit, new parts planned on the map first, and the map brought up to date after you push.
- **A session-start hook**: in a repository with a `.prakram.json` (`{ "project": "<project id>" }`), Claude is told which Prakram project the code belongs to. It reads only that file and uses no network.

## If tools are missing or sign-in fails

- **A tool the skills mention is not there** (for example `get_code_check`): Prakram was updated after Claude Code connected. Update the plugin (below), then in Claude Code run `/mcp`, choose **prakram** and **Reconnect**, or restart Claude Code.
- **Sign-in expired or refused:** `/mcp` → **prakram** → **Authenticate** again.
- **A different server:** check `PRAKRAM_URL`; unset it to use https://prakram-production.up.railway.app.

Projects and diagrams are saved in your Prakram account. Claude sees only your own projects, and only after you allow it.

To use another Prakram server (your own deployment, or `npx prakram` on this computer), set `PRAKRAM_URL` before starting Claude Code, for example `PRAKRAM_URL=http://localhost:4317`.

## Updates

```
/plugin marketplace update kalantak
```

Or turn on auto-update for the `kalantak` marketplace in `/plugin`.

## Uninstall

```
/plugin uninstall prakram@kalantak
```

Your projects stay in your Prakram account.

---

This repository holds the plugin and a compiled build of the Prakram companion (`plugins/prakram/server`). © Kalantak Labs. All rights reserved.
