---
name: prakram
description: Draw how software works on the Prakram canvas — flows, architecture, request paths, data flows, user journeys, system maps — as live, typed diagrams the person can watch and edit. Use when the person asks to draw, diagram, map, sketch, visualise or chart how something works (a feature, a codebase, a service, a login flow, a pipeline), asks to open, review, tidy, change, copy, export or undo anything on a Prakram diagram, or mentions Prakram. This is the base skill; it points to the others for projects, views, flows and trace, and drawing from code.
---

# Drawing with Prakram

Prakram is a canvas for how software works. You build diagrams with the `prakram` MCP tools; the person sees each change live in their browser and can edit alongside you. Projects and diagrams are saved in the person's Prakram account, which these tools are signed in to.

The idea behind everything: **one detailed core, and everything else derived from it and checked against it.** A diagram's nodes and edges are its **core**, the detailed truth. Views (overviews, journeys), flows (step-by-step stories) and traces are all read from the core and refused or marked when they stop being true. Parts of the core can be backed by the project's code. Code checks all of this; your job is to say true things and to say plainly what you could not back.

## Which skill for which job

| The person wants… | Use |
|---|---|
| a new piece of software, its brief, tech stack, documents, builds or deployments | `prakram-projects` |
| an overview, a simplified or business picture, a user journey, "the big picture" | `prakram-views` |
| "walk me through…", "what happens when…", "what calls this?", "what reads the Orders DB?" | `prakram-flows` |
| the core drawn from a real codebase, parts backed by code, a check after a push | `prakram-code` |
| to change the code of a mapped app (a repository with `.prakram.json`), or plan a change on the map first | `prakram-coding` |
| to draw or change a diagram | this skill |

## Workflow

1. **Find the project, then the diagram.** Every diagram belongs to a project (the home of one piece of software). `list_projects` first and work in the one the person means; `create_project` only for new software (see `prakram-projects`). Then `list_diagrams` with its `projectId`; reuse one that matches, otherwise `create_diagram` with the `projectId` and a clear name ("Checkout flow", "Auth service architecture"). A diagram for a new *subject* is a new diagram; a higher-level or simpler picture of one that exists is a **view**, never a new diagram (`prakram-views`).
2. **Show it.** Call `open_canvas` with the `diagramId` early and give the person the URL it returns, so they watch it being drawn. `projectId` opens a project's page; `viewId` opens on a view.
3. **Read before you draw from code.** When the diagram describes a real codebase, read the code first and draw what is actually there: real route paths, service names, table names, queue names. Do not invent components. If the project has a linked repository, read it through Prakram (`prakram-code`); otherwise read the local files, or say you have no code to read and work from what the person tells you.
4. **Read what is already there.** `describe_diagram` (compact text, short ids `n1`, `g1`, `e1`, and an `ids` map to the real ids) before changing anything. Search for a part by name (`search`) before adding one: never add a second "Orders DB".
5. **Build the flow in one `apply_operations` call.** Order: `add_nodes` (give each a `ref`), then `connect` (use `"$ref"` for `sourceId`/`targetId`), then `group_items` if there are clear boundaries. One call is one undo step for the person. The type field is `typeId` (not `type`), on nodes and edges alike:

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
       ] } },
       { "op": "group_items", "input": { "ids": ["$page"], "name": "Client" } }
     ]
   }
   ```

   An edge without `typeId` is a `request`. `apply_operations` takes any diagram command, and also `set_view`, `update_view`, `delete_view`, `save_flow`, `update_flow` and `delete_flow`, so a diagram and its overview can land as one undo step.
6. **Check it.** `describe_diagram` and read it back; `check_diagram` reports unconnected nodes, edges missing a required label, nodes missing required fields, overlapping items, groups nested deeper than 3, unknown types. Fix what is wrong.
7. **Leave layout to Prakram.** Layout is automatic. Do not set positions unless the person asks. After big edits, `run_layout` tidies everything. `set_layout_settings` changes direction (`LR` for flows, `TB` for sequences), `layoutMode` (`auto` or `manual`) and spacing (`compact`, `normal`, `roomy`). `pin_items` / `unpin_items` keep chosen items where they are; `move_items` places exactly (only when asked); `resize_nodes` sets sizes.

Large subjects: draw the main path first (5–15 nodes), then add detail in further `apply_operations` calls, then the failure paths, rather than one huge call. A diagram past about 25 parts on one level should be grouped, or its detail moved into a view or another diagram.

## What a part is

A part is something with its own name that someone could point to in a running system or in its code: a screen, an endpoint or route, a service or module with its own responsibility, a job, a data store or table, a queue or topic, an outside system, a security control, a decision that changes the path. A function, a field, a column or a constant is detail for the part's `description` or `fields`, not a part. A **group** is a boundary that is real: something deployed together, one team's, one trust zone, one outside provider. (How fine to cut parts is the person's call; ask if it matters and they have not said.)

## Types

Use the built-in types by key. `list_types` shows them all, including the person's custom types (and what each edge type does: `behaves`).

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

Mark replies as `response` and error paths as `failure`: the layout draws those going backwards, so the main path reads left to right. Traces, views and flows all go by what an edge *does*, so a wrong edge type makes them wrong.

**Custom types.** Reuse a type (plus tags) when it fits. If the subject needs a kind of thing that is missing, create it once with `create_node_type` (name, `baseKind`: actor, interface, logic, store, external or other; fields of kind text, longText, number, boolean, select, multiSelect, list or url) or `create_edge_type` (line style, arrowhead, and **`behaves`**: request, response, event, data, failure or dependency, which is what trace, views and flows go by) rather than overloading `generic`. `get_type`, `update_node_type`, `update_edge_type`, `duplicate_type` (an editable copy of any type, built-ins included). `delete_node_type` / `delete_edge_type` convert the items using them to another type and clear undo history: ask first. `change_node_type` re-types existing nodes (values the new type lacks are kept as "no longer in type").

## The rest of the toolbox

- **Edit:** `update_nodes` (title, summary, notes, tags, field values; `null` clears), `update_edges` (type, label, notes), `reconnect_edge`, `reverse_edges`, `delete_items` (edges on a deleted node go too; a deleted group's contents move up unless `groupContents: "delete"`), `rename_diagram`.
- **Groups:** `group_items`, `ungroup`, `move_into_group`, `remove_from_group`, `update_groups` (name, tint, notes), `set_group_collapsed`.
- **Read:** `get_diagram` (whole JSON; prefer `describe_diagram`), `get_items` (full records by id, plus a fragment), `search` (by text, type, tag or group; one diagram, one project or all), `trace` (see `prakram-flows`).
- **Copy:** `duplicate_items`, `insert_fragment` (paste what `get_items` returned, into any diagram), `duplicate_diagram`, `move_diagram` (to another project; if it was the old project's core, that project loses its core).
- **History:** `undo`, `redo`, `get_history` (labels of the steps). One capability call, including a whole `apply_operations`, is one step. Undo only the person's last change when they ask; never undo to hide a mistake without saying so.
- **Files and pictures:** `export_diagram` gives a Prakram file (`.pkrm`: the diagram with its views and the custom types it uses); `import_diagram` reads one back into a project as a new diagram (`dryRun` first if unsure; `typeConflicts`: `both`, `mine`, `theirs`). `export_image` takes a PNG or PDF of what the canvas shows: the whole core, or the view on screen with its open boxes (`show_view` and `open_boxes` first to choose). The diagram must be open on the canvas (`open_canvas`). The picture comes back to you: look at it to check your diagram reads well.

## Writing good diagrams

- **Titles are short nouns** (`Orders DB`, `Payment service`). Put details in the node's `description` or `fields`.
- **Label edges with the action**, as a verb phrase: `submit credentials`, `insert order`, `publish order.created`. Request, event and failure edges need a label.
- **Group by boundary**: a deployable, a team, a trust zone (`Backend`, `Payment provider`). Groups can nest (keep to 3 levels).
- **Draw failure paths**, not only the happy path: what happens when each outside call or step fails or times out, and what the person sees.
- **A complete design answers**: how people prove who they are and what each kind may do; where each piece of data is written, by whom, and who else reads it; what runs in the background, on a schedule or from a queue, and what retries it; what is validated at the edge; where secrets and configuration live (by name); what is logged or monitored. Draw it, or say it is missing. Do not pad a diagram to look thorough: a gap you name is worth more than a part you invented.
- **No secrets.** Never put passwords, keys, tokens or connection strings in a diagram, a description, an anchor excerpt or a document, even when they are in the code. Name the secret (`STRIPE_KEY`) instead.

## Working with the person

- Everything you create is marked as made by AI, and each tool call is one undo step for them.
- `get_selection` returns what they have selected on the canvas. When they say "this" or "these", start there. `select_items` and `focus_items` point them at what you changed; `get_view_state` says which diagram, view and open boxes they are looking at.
- When they edit by hand, read the diagram again (`describe_diagram`) before changing it further.
- **Make the smallest change that does what was asked.** Keep the person's titles and wording; do not move, rename, regroup or delete what you were not asked to touch. When your change makes a view or flow stale, repair it or tell them which ones need attention.
- **Ask before** deleting, replacing a diagram's contents, changing the tech stack, or acting on a request that could mean two different things. Otherwise act, and say what you assumed.
- **Only the person** can review a view or a flow (`review_view`, `review_flow`), delete a project (`delete_project`), or delete a build or deployment record (`delete_record`): those tools refuse an AI, and you say so rather than working around it. `delete_diagram` and `delete_document` are permanent: ask first, and export a diagram first if it may be needed.
- Reply like a colleague: lead with what you did or found, name things the way the person sees them (titles, not ids), say plainly what you could not do or verify, and mention anything that looks wrong that they did not ask about.

## When something fails

Errors come back as tool results with a code and a hint (for example `TYPE_NOT_FOUND … Did you mean: data_store?`). Read the hint, fix the input, and retry once or twice. `CONFLICT` means the thing changed underneath you: read it again, then retry. `apply_operations` is atomic, so a failed call changed nothing. If it still fails, tell the person what you tried and stop; never work around a rule.

## MCP prompts and resources

The server also offers ready-made prompts the person can run: `draw_flow`, `review_diagram`, `make_view`, `refresh_views`, `make_flows`, `refresh_flows`. Resources (`prakram://types`, `prakram://diagrams/{id}`, `…/text`, and views and flows with their checks) give the same reads as `list_types`, `get_diagram`, `describe_diagram`, `get_view` and `get_flow`.
