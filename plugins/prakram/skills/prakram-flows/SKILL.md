---
name: prakram-flows
description: Answer "how does this work?" with Prakram's trace and flows. Use for "what calls this?", "what reads the Orders DB?", "what happens after checkout?", "walk me through…", "what happens when payment fails?", for telling a diagram as a step-by-step story the person can play on the canvas, for finding which connections no story explains yet, and for repairing flows after the core changed. Never draw a new diagram for a story.
---

# Trace and flows

Both read the diagram's **core** (its real nodes and edges). Neither changes it.

- **Trace** answers a question about one part, with no authoring: what goes in, what comes out.
- **Flows** are saved, named stories over real core edges, checked by code, and played step by step on the canvas.

## Trace: a quick answer

`trace` on a node gives what goes into it and what comes out, grouped by what each edge does (asks, replies, sends events, reads or writes, fails to, depends on), with each request paired with the reply that answers it. It returns data and a text form with `describe_diagram`'s short ids.

- `depth` greater than 1 (or `"all"`) also lists parts further away.
- `to` another node gives the shortest ways between the two (up to `maxPaths`; never through a dependency).
- Use it instead of reading the whole diagram for "what calls this?", "what reads the Orders DB?", "what happens downstream of checkout?".
- `show_trace` shows the same trace to the person on the open canvas (everything else dimmed); it changes only what they see.

**Reaching a part is not a flow.** A shared service joins every input to every output, so "A can reach B" does not mean "A's request ends up at B". For a story, use a flow.

## Flows: the story, step by step

A flow answers "walk me through checkout" or "what happens when payment fails" on a diagram that exists. It is a **story told along real core edges**: each step is one hop along one edge, with one plain sentence.

### The rules the check enforces

- Every step is on a **real core edge**, never a `dependency`.
- A step comes **after** the step before it, unless `after` names other earlier steps. Steps that come after the same step happen at the same time.
- A step **leaves from the start part, or from a part an earlier step it comes after arrived at**: information cannot appear out of nowhere.
- Step ids are unique; `name`, `trigger`, `outcome` and every step's `text` are written; at most 120 steps.
- A flow of `kind: "failure"` must step on a failure edge.

### Workflow

1. **Read the core:** `describe_diagram`, and `trace` to follow what happens next. Find the ways in: parts nothing calls (people, scheduled jobs) and outside systems that call in (webhooks).
2. **See what exists:** `list_flows` gives each flow's status and **coverage**: how many connections the flows explain, and which ones no flow tells yet. Reuse or update a flow rather than duplicating it.
3. **Write the main flow:** `start` at the part where the story begins; one step per hop, each step's `edge` a real edge id; one plain sentence per step a person who does not code understands, with route, table and event names in `detail`. Set `gap` where time passes ("Seconds later, …"), `chapter` to head a long story (past about 12 steps), `after` where steps happen at the same time.
4. **Check:** `check_flow` with the proposed flow returns exactly what `save_flow` would decide: status, every problem and warning with codes, and (with `flowId`) what the proposal changes and which of its forks it would break.
5. **Save:** `save_flow` (without `flowId` it creates; with it, replaces wholesale). It is refused unless the flow holds, and refused if it would break a fork of it that holds. Put the person's words in `request`.
6. **Say the person must review it.** Only they can (`review_flow` refuses AI).

```json
{
  "diagramId": "…",
  "flow": {
    "name": "Placing an order",
    "kind": "main",
    "trigger": "A shopper checks out",
    "outcome": "The order is paid and the shopper is emailed",
    "start": "<Shopper node id>",
    "request": "walk me through checkout",
    "steps": [
      { "id": "submit", "edge": "<Shopper → Checkout page edge id>", "text": "The shopper confirms their basket.", "detail": "POST /checkout" },
      { "id": "charge", "edge": "<Checkout → Payment provider edge id>", "text": "We ask the payment provider to take the money.", "chapter": "Paying" },
      { "id": "confirm", "edge": "<Payment provider → Checkout edge id>", "text": "The provider says it worked.", "gap": "A second later, …" }
    ]
  }
}
```

### Forks: branches and failures

A branch (a declined payment, an error) is a **fork**: `fork: { flow: <parent flow id>, after: <parent step id> }`. It shares the parent's steps up to the step it leaves after, starts where the parent does (leave `start` out), and adds only its own steps. Use `kind: "failure"` for a failure branch. When you save a main flow and its forks together, use `apply_operations` with `ref` on the parent's `save_flow` and `"$ref"` as `fork.flow`.

### Warnings you will meet

- **`UNTOLD_OUTCOME`:** a decision has an outcome no flow tells. Add a fork that leaves after the decision's step and tells it.
- **`NO_WAY_BACK`:** the story goes out but the core has no reply coming back. **Do not invent a reply or work around it:** tell the person what the core is missing and offer to add it.

## Keeping flows true

When the core changes, a flow is `valid`, `stale` (holds, but the core changed since it was checked) or `invalid`. `get_flow` says what broke and **which steps the change touches**; `describe_flow` is the same as text.

- Repair with `update_flow`, the smallest change, in order: `set_details`, `set_start` (not for a fork), `set_fork`, `add_step` (before a step, or at the end), `update_step` (text, detail, edge, after, gap, chapter; `null` clears detail, gap and chapter, and puts `after` back to the step before), `move_step`, `remove_step`. Step ids never change.
- Reroute a step onto the edge that replaced its own; add or remove the steps a new or removed connection needs; reword sentences that are no longer true. **Repair a parent before its forks.** An edit that would break a flow that holds, or a fork that holds, is refused; a flow that is already broken accepts any edit.
- Check the words, not only the check; keep to the flow's original `request`; tell the person it needs their review again.
- `delete_flow` (a flow others fork from is deleted only with `withForks: true`, and then its forks go too; the person can undo it).

## Showing it to the person

`play_flow` plays a flow on the open canvas a beat at a time, with what happens in plain words, and offers the forks where they branch off. It plays on what the canvas shows: the core, or a **view** (`viewId`, `"core"` for the core), where it moves between boxes along the lines that stand for it, a box "works" while the story stays inside it (the person can open it to watch), and a way the view has no line for travels a temporary line. Start from the beginning, from a step id, or on the outcome (`"@end"`); `auto` plays it by itself. A flow or view that does not hold cannot be played: fix it first. `get_player_state` says where the person is in it.

Open the canvas first (`open_canvas`) if it is not open.
