---
name: prakram
description: Draw how software works on the Prakram canvas — flows, architecture, request paths, data flows, user journeys, system maps — as live, typed diagrams the person can watch and edit. Use when the person asks to draw, diagram, map, sketch, visualise or chart how something works (a feature, a codebase, a service, a login flow, a pipeline), or asks to open, review, tidy or change a Prakram diagram.
---

# Drawing with Prakram

Prakram is a canvas for how software works. You build diagrams with the `prakram` MCP tools; the person sees each change live in their browser and can edit alongside you. Diagrams are saved as JSON files in `~/Prakram/diagrams/`.

## Workflow

1. **Find the project, then the diagram.** Every diagram belongs to a project (the home of one piece of software, with its tech stack, documents, builds and deployments). `list_projects` first and work in the one the person means; `create_project` only for new software (`startedFrom`: `code` or `scratch`). Then `list_diagrams` with its `projectId`; reuse one that matches, otherwise `create_diagram` with the `projectId` and a clear name ("Checkout flow", "Auth service architecture").
2. **Show it.** Call `open_canvas` with the `diagramId` early, so the person watches it being drawn. If it cannot open a browser, give them the URL it returns.
3. **Read before you draw from code.** When the diagram describes a real codebase, read the code first and draw what is actually there: real route paths, service names, table names, queue names. Do not invent components.
4. **Build the flow in one `apply_operations` call.** Order: `add_nodes` (give each a `ref`), then `connect` (use `"$ref"` for `sourceId`/`targetId`), then `group_items` if there are clear boundaries. One call is one undo step for the person. The type field is `typeId` (not `type`), on nodes and edges alike:

   ```json
   {
     "diagramId": "…",
     "operations": [
       { "op": "add_nodes", "input": { "nodes": [
         { "ref": "page", "typeId": "ui_screen", "title": "Login page" },
         { "ref": "api", "typeId": "api_endpoint", "title": "POST /login" }
       ] } },
       { "op": "connect", "input": { "edges": [
         { "sourceId": "$page", "targetId": "$api", "typeId": "request", "label": "submit" },
         { "sourceId": "$api", "targetId": "$page", "typeId": "failure", "label": "wrong password" }
       ] } }
     ]
   }
   ```

   An edge without `typeId` is a `request`.
5. **Check it.** `describe_diagram` returns a compact text form: read it back and fix anything wrong. `check_diagram` reports problems such as unconnected nodes.
6. **Leave layout to Prakram.** Layout is automatic. Do not set positions unless the person asks. After big edits, `run_layout` tidies everything.

Large subjects: draw the main path first (5–15 nodes), then add detail in further `apply_operations` calls rather than one huge call.

## Types

Use the built-in types by key. `list_types` shows them all, including the person's custom types.

| Node type | Use for |
|---|---|
| `actor` | A person or role (Visitor, Admin) |
| `ui_screen` | A page, screen or view |
| `api_endpoint` | An HTTP/RPC endpoint; title it like `POST /auth/login` |
| `service` | A service, worker or module with logic |
| `decision` | A branch in the flow (valid? paid?) |
| `scheduled_job` | Cron jobs and scheduled tasks |
| `data_store` | Databases, tables, caches, buckets |
| `queue_event` | Queues, topics, event buses |
| `external` | Third-party systems (Stripe, email provider) |
| `security_control` | Auth checks, rate limits, WAF, secrets handling |
| `generic` | Anything that fits none of the above |

| Edge type | Use for |
|---|---|
| `request` (default) | A call or the main forward step |
| `response` | A reply going back |
| `event` | Async: publish, emit, notify |
| `data` | Reads and writes to a data store |
| `failure` | Error and fallback paths |
| `dependency` | "Uses" or "depends on", not a step in the flow |

Mark replies as `response` and error paths as `failure`: the layout draws those going backwards, so the main path reads left to right. If the subject needs a kind of thing that is missing, create it once with `create_node_type` or `create_edge_type` rather than overloading `generic`.

## Writing good diagrams

- **Titles are short nouns** (`Orders DB`, `Payment service`). Put details in the node's `description` or `fields`.
- **Label edges with the action**, as a verb phrase: `submit credentials`, `insert order`, `publish order.created`.
- **Group by boundary**: a deployable, a team, a trust zone (`Backend`, `Payment provider`). Groups can nest.
- **No secrets.** Never put passwords, keys, tokens or connection strings in a diagram, even when they are in the code. Name the secret (`STRIPE_KEY`) instead.

## Working with the person

- Everything you create is marked as made by AI, and each tool call is one undo step for them.
- `get_selection` returns what they have selected on the canvas. When they say "this" or "these", start there. `select_items` and `focus_items` point them at what you changed.
- When they edit by hand, read the diagram again (`describe_diagram`) before changing it further.

## Views: the same diagram at other levels

A diagram is the detailed **core**: every part and connection. A **view** shows it at another level for a reader: an overview, a user journey, one team's part. Views are saved with the diagram and checked against the core, so they cannot say something the core does not.

**An overview of a diagram that exists is a view, never a new diagram.** When the person asks for a high-level, simplified or summary picture of a diagram (including "this architecture" you just drew), make a view on that same diagram. A second diagram would copy the parts, drift from the original and lose the way back to the detail.

1. **Read the core first:** `describe_diagram`. A view is built only from what is there.
2. **Draft the view** as boxes and lines. The last level's boxes list core node ids as `members`; each line has a plain label, and lines between boxes must be backed by real core connections (`routes` name the core path when it runs through parts the view leaves out). Leave parts out on purpose with `scope.exclude` and a reason; leave a failure off with `dismissed` and a reason.
3. **Check before saving:** `check_view` returns `valid`, `stale` or `invalid`, with every error (code, message, the box or line it is about). Fix and check again until it is valid.
4. **Save:** `set_view`. It refuses an invalid view. `update_view` makes small changes (add a box, move a part, relabel a line) without rewriting the whole view.
5. **Show it:** `show_view`, then `open_boxes` / `close_boxes` to walk the person through it; `get_view_state` says what they are looking at.
6. **When the core changes:** `list_views` shows each view's status. A `stale` view still holds but may now say something untrue: read what changed and update the text. An `invalid` view is not drawn until fixed: make the smallest `update_view` that fixes it (the `refresh_views` prompt does this).

Only the person can mark a view as reviewed (`review_view` refuses AI). Opening boxes and switching views are per viewer and never change the saved file.

## Files and pictures

- `export_diagram` gives a Prakram file (`.pkrm`), the diagram with its views and custom types; `import_diagram` reads it back (older `.json` exports too).
- `export_image` takes a PNG or PDF of what the canvas shows: the whole core, or the view on screen with its open boxes (`show_view` and `open_boxes` first to choose). The diagram must be open on the canvas (`open_canvas`). The file is saved in `~/Prakram/exports`, and a PNG comes back as an image: look at it to check your diagram reads well.

## When something fails

Errors come back as tool results with a code and a hint (for example `TYPE_NOT_FOUND … Did you mean: data_store?`). Read the hint, fix the input, and retry. `CONFLICT` means the diagram changed underneath you: read it again, then retry. `apply_operations` is atomic, so a failed call changed nothing.
