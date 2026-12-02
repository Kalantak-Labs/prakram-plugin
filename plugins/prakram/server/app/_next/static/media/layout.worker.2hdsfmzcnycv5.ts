/// <reference lib="webworker" />
import type { ElkNode } from "elkjs/lib/elk-api";
import { runElk } from "./run";

export type WorkerRequest = { seq: number; graph: ElkNode };
export type WorkerResponse = { seq: number; ok: true; graph: ElkNode } | { seq: number; ok: false; message: string };

const scope = self as unknown as DedicatedWorkerGlobalScope;

/**
 * elk.bundled.js, when it is evaluated inside a worker (no `document`), installs its own
 * `self.onmessage` to act as an ELK worker. The bundler may evaluate it lazily, on the first
 * layout, which would replace a handler set here and swallow every later request. So requests
 * are taken with addEventListener, and ELK's handler is removed whenever it appears.
 */
const dropElkHandler = () => {
  scope.onmessage = null;
};

scope.addEventListener("message", async (ev: MessageEvent<WorkerRequest>) => {
  const { seq, graph } = ev.data;
  try {
    const laid = await runElk(graph);
    dropElkHandler();
    scope.postMessage({ seq, ok: true, graph: laid } satisfies WorkerResponse);
  } catch (e) {
    dropElkHandler();
    scope.postMessage({ seq, ok: false, message: e instanceof Error ? e.message : String(e) } satisfies WorkerResponse);
  }
});
