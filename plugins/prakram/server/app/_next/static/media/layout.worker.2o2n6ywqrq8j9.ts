/// <reference lib="webworker" />
import type { ElkNode } from "elkjs/lib/elk-api";
import { runElk } from "./run";

export type WorkerRequest = { seq: number; graph: ElkNode };
export type WorkerResponse = { seq: number; ok: true; graph: ElkNode } | { seq: number; ok: false; message: string };

self.onmessage = async (ev: MessageEvent<WorkerRequest>) => {
  const { seq, graph } = ev.data;
  try {
    const laid = await runElk(graph);
    (self as unknown as Worker).postMessage({ seq, ok: true, graph: laid } satisfies WorkerResponse);
  } catch (e) {
    (self as unknown as Worker).postMessage({ seq, ok: false, message: e instanceof Error ? e.message : String(e) } satisfies WorkerResponse);
  }
};
