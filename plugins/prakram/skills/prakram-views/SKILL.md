---
name: prakram-views
description: Make and maintain Prakram views — higher-level pictures of an existing diagram (overview, high-level, simplified or business picture, summary, user journey, "big picture", one team's part) that are checked against the detailed core. Use whenever the person asks for any other level of a diagram that already exists, asks to show, open or walk through a view, or when views are stale or invalid after the core changed. Never create a new diagram for an overview.
---

# Views: the same diagram at other levels

A diagram is the detailed **core**: every part and connection. A **view** shows it at another level for a reader: an overview, a user journey, one team's part. A view is saved with the diagram and **checked against the core by code**, so it cannot say something the core does not, and cannot hide a connection that is there.

> **An overview of a diagram that exists is a view, never a new diagram.** A second diagram copies the parts, drifts from the original, and loses the way back to the detail. If the person says "give me a high-level / simple / business version of this" (including "this architecture" you just drew), make a view of that same diagram.

## How a view works

- The core is the truth and is never changed by a view.
- A view groups core nodes into **boxes**, in **story order** (the reader reads them in this order), and draws **lines** between boxes, each line standing for real core edges.
- **Levels:** `levels[0]` is the top (most abstract). Usually one level. Add a level above to group boxes into stages (up to 6; the last level's boxes hold core node ids as `members`, every other level's boxes hold the box ids of the level directly below). The person opens a box to see what it is made of, down to the real parts.
- **Boxes** have a short readable `id` (`sign-in`, kept across updates), a plain `title` and a one-or-two-sentence `summary`, and a `role`: `story` (a step of the story) or `supporting` (something steps rely on, such as a database or a provider, drawn aside).
- **Lines** have `source` and `target` (box ids on the same level), `kind` (`flow`: the normal way on; `failure`: what happens when it goes wrong) and a `label` in the reader's words.

### The rules the check enforces

1. Every node **in scope** is in exactly one box of the last level. Scope is `types` (`"all"` or a list of node type ids) plus `include` (node ids shown although their type is out) minus `exclude` (`{id, reason}`: left out although the type is in scope; the reader sees the reason).
2. Upper levels put every box of the level below into exactly one box.
3. A line needs real edges under it: direct core edges from a node in one box to a node in the other, **or** `routes`: arrays of core node ids from a part in the source box, through parts the view leaves out, to a part in the target box, each step a real edge. A line to the same box needs routes. Flow lines stand for normal edges; failure lines for paths that include a failure edge.
4. Every **failure edge** that crosses between boxes, or between a box and a left-out node, is under a failure line or listed in `dismissed` (`{edge, reason}`).
5. Boxes and lines need plain titles, summaries and labels; `scopeNote` says in plain words what the view leaves out (required when it leaves anything out).

Write titles and labels **in the reader's words, not code names**: "Choosing how to sign in", not "AuthController". Technical names belong in the core.

## Workflow

1. **Read the core first:** `describe_diagram` (short ids with an `ids` map) and `list_types` for type ids. A view is built only from what is there.
2. **Look at what exists:** `list_views`. Reuse or update a view that serves the request rather than duplicating it.
3. **Decide the scope and the story.** Which node types does the reader care about? Which other nodes to include, or leave out (with reasons)? Group every in-scope node into a few boxes in story order; mark boxes the story relies on but does not walk through as `supporting`.
4. **Draw the lines** between boxes that stand for real edges (with `routes` where a connection passes through left-out parts). Draw every failure that touches the view as a failure line, or `dismissed` with a reason.
5. **Keep the brief:** put the person's words in `request`, so later updates keep to it.
6. **Check before saving:** `check_view` with the proposed view returns `valid`, `stale` or `invalid` and every problem (`code`, message, the box or line it is about). Give `viewId` to also see what the proposal changes compared with a saved view. Fix and check again until it is valid.
7. **Save:** `set_view` (without `viewId` it creates a view; with `viewId` it replaces that view wholesale). It **refuses** an invalid view.
8. **Show it:** `show_view` (with exactly the boxes open that you want, or `viewId: null` for the core), then `open_boxes` / `close_boxes` to walk the person through it; `get_view_state` says what they are looking at. Without a canvas open, `open_canvas` with the `viewId`.
9. **Tell the person it needs their review.** Only the person can mark a view reviewed (`review_view` refuses AI).

```json
{
  "diagramId": "…",
  "view": {
    "name": "Signing in, as you experience it",
    "kind": "journey",
    "request": "the sign-in journey as the person experiences it",
    "scope": { "types": "all", "include": [], "exclude": [{ "id": "<audit-log node id>", "reason": "Internal bookkeeping the reader does not see" }] },
    "scopeNote": "Leaves out internal logging.",
    "levels": [{
      "boxes": [
        { "id": "choose", "title": "Choosing how to sign in", "summary": "The visitor picks a password or a Google account.", "members": ["<login page id>", "<method picker id>"] },
        { "id": "verify", "title": "Proving who you are", "summary": "Prakram checks the password or asks Google.", "members": ["<POST /login id>", "<Google OAuth id>"] },
        { "id": "users", "title": "Where accounts are kept", "summary": "The record of who has signed up.", "role": "supporting", "members": ["<Users DB id>"] }
      ],
      "lines": [
        { "source": "choose", "target": "verify", "kind": "flow", "label": "Sends the details" },
        { "source": "verify", "target": "choose", "kind": "failure", "label": "Tells them the password was wrong" }
      ]
    }]
  }
}
```

## Keeping views true

When the core changes, `list_views` marks each view `valid`, `stale` (still holds, but the core changed since it was checked, so its text may now be untrue) or `invalid` (has problems; not drawn until fixed).

- `get_view` says exactly what changed in the core, every problem, new parts the view does not show (`newlyLeftOut`: decide whether it should), and connections between boxes no line stands for. `describe_view` is the same as readable text.
- **Repair with `update_view`**, the smallest change that fixes it, in order, as one step. Operations: `set_details`, `set_scope`, `add_box`, `update_box`, `remove_box` (must be empty), `move_box` (story order), `place` (put core nodes, or boxes of the level below, into a box; moves them from any other box), `unplace`, `set_line` (adds or changes a line; `routes` replaces its routes), `remove_line`, `dismiss` / `undismiss` (a failure edge, with a reason). A change that would break a view that holds is refused; a view that is already broken accepts any change, so you can repair it step by step.
- **Check the words, not only the check.** A view can pass and still say something untrue after the core changed. Re-read each label and summary against the core, and keep to the view's original `request`.
- A repaired view stays `stale` until the person reviews it: tell them what you changed.
- If a saved flow takes a way the view has no line for, `check_view` warns `FLOW_NOT_DRAWN`: add the line, or tell the person.
- `delete_view` removes a view; the core is untouched and the person can undo it.

Opening boxes and switching views change what the person sees, never the saved file.
