# Prakram for Claude Code

Draw how software works, with Claude. Prakram is a live canvas of typed nodes, edges and groups with automatic layout. Ask Claude to draw a flow and watch it appear in your browser; edit it by hand alongside Claude.

## Install

You need [Node.js](https://nodejs.org) 20 or newer. In Claude Code:

```
/plugin marketplace add Kalantak-Labs/prakram-plugin
/plugin install prakram@kalantak
```

Restart Claude Code if it asks. Then try:

> Draw the login flow of this app in Prakram.

## What you get

- **The Prakram canvas** at http://localhost:4317, opened when Claude starts drawing.
- **MCP tools** for every canvas action: create diagrams, add and connect nodes, group, lay out, undo, search, export.
- **A skill** that teaches Claude to draw clear, accurate diagrams from your code.

Diagrams are saved as JSON files in `~/Prakram/diagrams/`. Set `PRAKRAM_DIR` to use another folder. Nothing leaves your machine: the canvas and its API listen on localhost only.

## Updates

```
/plugin marketplace update kalantak
```

Or turn on auto-update for the `kalantak` marketplace in `/plugin`.

## Uninstall

```
/plugin uninstall prakram@kalantak
```

Your diagrams stay in `~/Prakram`.

---

This repository holds the plugin and a compiled build of the Prakram companion (`plugins/prakram/server`). © Kalantak Labs. All rights reserved.
