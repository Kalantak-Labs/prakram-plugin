---
name: prakram-projects
description: Work with Prakram projects — the home of one piece of software with its brief, tech stack, documents, links, diagrams, builds and deployments. Use when the person describes a new app or idea to design, wants a project created or updated, asks to record or read a brief, requirements, decision or tech choice, to upload a file, to log or check a build or deployment, to see project activity, or to choose which diagram is the project's core. Also use to design software from scratch end to end.
---

# Prakram projects

A **project** is the home of one piece of software. Every diagram belongs to one. It holds:

- **Details:** name (unique, up to 80 characters), a one-line `summary` (280), a Markdown `description` (what it is, who it is for, what it must do), and how it began: `startedFrom` `code` (the software exists; its core is drawn from the code) or `scratch` (an idea; nothing is built). That never changes.
- **Tech stack:** the central list of technology choices, the **ground truth when building**. Items have a `category` (language, framework, runtime, database, storage, messaging, auth, hosting, ci, testing, observability, other), a `name` (TypeScript, PostgreSQL, Vercel), optional `version` and `notes` (why it was chosen, or how it is used). Up to 60.
- **Links:** label and URL (Repository, Production, Docs…). Up to 20. The linked GitHub repository is set by the person in the project's Settings, not by you.
- **Documents:** Markdown briefs, requirements, design notes, decisions, and uploaded files.
- **Diagrams**, one of which can be named the **core** (the detailed truth its views, flows and later its build plan stand on).
- **Builds and deployments:** a real log, never simulated.

## Finding and reading

- `list_projects` first: summary, how each began, diagram and document counts, core status, newest build and deployment. Start here, and reuse the project the person means.
- `get_project` returns one in full (documents without bodies: `get_document` for those). Read it before changing a project's details.
- `list_activity` lists builds and deployments (filter by `kind` or `environment`).

## Creating and changing

- `create_project` only for new software: `name`, `startedFrom`, and a `summary`; the `description`, `techStack` and `links` can come in the same call. It returns the `projectId`; then `create_diagram` with it.
- `update_project` changes only the fields you give. **`techStack` and `links` replace the whole list**: read `get_project` first and send the full list, keeping each item's `id` to keep it (leave `id` out for a new item). Changing the tech stack changes what everything builds to: ask first unless the person told you to.
- `set_core_diagram` names a diagram as the project's core (`diagramId: null` clears it). Be careful: a core that people drew by hand cannot later be built into from code (`prakram-code`).
- `move_diagram` moves a diagram to another project.
- `delete_project` is for the person only.

## Documents

`create_document` (a Markdown `body`; `kind`: brief, requirements, design, decision, notes, reference, other), `update_document` (replaces the whole body; pass `expectedVersion` from your last read so a change made meanwhile gives `CONFLICT` instead of being overwritten), `get_document` (a text document with its body; an upload with its details, `includeContent` for bytes as base64), `list_documents`, `upload_document` (PNG, JPEG, GIF, WebP, PDF, or text, Markdown, CSV, JSON; up to 10 MB; `content` is base64 and the bytes must really be that type; SVG and HTML are refused), `delete_document` (permanent: ask first).

Write for people: short paragraphs, headings only when there are several sections, concrete over general, the *why* next to the decision. Record an uncertain choice as a question or an assumption, never as a fact. Documents the project already has bear on your work: `list_documents`, then read the relevant ones before you design or change things.

## Builds and deployments

Log what really happened, when it happened:

- `record_build` (`status`: queued, running, succeeded, failed, cancelled; optional `title`, `branch`, `commit`, `url`, `notes`) and `update_build` to move it on (queued → running → succeeded, failed or cancelled). A finished build's status does not change.
- `record_deployment` (`environment` such as production or staging; `status`: pending, in_progress, succeeded, failed, rolled_back; optional `version`, `commit`, `url`, `buildId`, `notes`) and `update_deployment` the same way.
- `delete_record` is for the person only: the history is evidence. The project keeps its 500 newest records.

Never record a build or deployment that did not happen, and never put secrets (tokens, connection strings) in `notes` or `url`.

## Designing software from scratch

When the person has an idea and nothing exists, do not start drawing from a one-line wish.

1. **Ask once, briefly.** If the answer to any of these is missing and would change the design, ask in a single short message, at most three questions, each with the default you would pick so they can just say "yes": who uses it and what they come to do; the two or three things it must do first; where it must run or what it must connect to (web, mobile, an existing system, a payment or email provider). If they say "just do it" or give enough, go ahead and state your assumptions in the reply.
2. **Record what you learned:** a project (`startedFrom: scratch`) with a summary, and a short `brief` document: the problem, who it is for, what it does and does not do yet.
3. **Record the tech stack**, each with a one-line reason: only what the person chose, or what you propose and label as proposed.
4. **Draw the big picture** in the project's core diagram (`create_diagram`, then `set_core_diagram`): the people and systems around it, the main parts, the data they keep.
5. **Deepen where it matters:** the main path first, then what happens when each step fails.
6. **Tell the key journeys as flows and make an overview view** for readers who do not want the detail (`prakram-flows`, `prakram-views`).
7. **Check everything** (`check_diagram`, `check_view`, `check_flow`) and fix what it reports. Say what is still a gap.

Prakram does not build the software for you: it designs, explains and checks. When the person is ready to build, the project's brief, tech stack and core are the ground truth for the tool that writes the code.
