import type { components } from "./generated";

export type HistoryEntry = components["schemas"]["HistoryEntryGet"]
export type HistoryEntryCreate = components["schemas"]["HistoryEntryCreate"];
export type TextProcess = components["schemas"]["TextProcess"];
export type ModelConnection = components["schemas"]["ModelConnectionGet"];
export type ModelConnectionCreate = components["schemas"]["ModelConnectionCreate"];
export type ModelConnectionUpdate = components["schemas"]["ModelConnectionUpdate"];
export type StyleEntry = components["schemas"]["StyleEntryGet"];
export type DraftUpdate = components["schemas"]["DraftUpdate"];

const BASE = import.meta.env.VITE_API_URL ?? "http://localhost:8000";

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const res = await fetch(`${BASE}${path}`, {
    headers: { "Content-Type": "application/json" },
    ...init,
    ...(init?.method === undefined || init.method === "GET"
      ? { cache: "no-store" as RequestCache }
      : {}),
  });

  if (!res.ok) {
    const body = await res.json().catch(() => ({}));

    const detail = body.details ?? body.detail;

    const message =
      typeof detail === "string"
        ? detail
        : Array.isArray(detail)
          ? detail.map((item) => item.msg ?? JSON.stringify(item)).join("\n")
          : detail
            ? JSON.stringify(detail)
            : `Error ${res.status}`;

    throw new Error(message);
  }

  if (res.status === 204) return undefined as T;
  return res.json();
}

export const api = {
  process: (body: TextProcess) =>
    request<string>("/process", { method: "POST", body: JSON.stringify(body) }),

  history: (limit = 1000, offset = 0) =>
    request<HistoryEntry[]>(
      `/history?limit=${limit}&offset=${offset}`),

  addToHistory: (body: HistoryEntryCreate) =>
    request<number>("/history/add", { method: "POST", body: JSON.stringify(body) }),

  updateDraft: (body: DraftUpdate) =>
    request<void>("/history/update/draft", { method: "PATCH", body: JSON.stringify(body) }),

  deleteHistory: (entryId: number) =>
    request<HistoryEntry>(`/history/delete/entry/${entryId}`, { method: "DELETE" }),

  clearHistory: () =>
    request<number>("/history/delete/all", { method: "DELETE" }),

  deleteByDate: (day: string) =>
    request<number>(`/history/delete/by_date?day=${day}`, { method: "DELETE" }),

  deleteDrafts: () =>
    request<number>("/history/draft/delete", { method: "DELETE" }),

  styles: () => request<StyleEntry[]>("/styles"),

  maxContext: () => request<number>("/models/context"),

  models: () => request<ModelConnection[]>("/models"),

  addModel: (body: ModelConnectionCreate) =>
    request<number>("/models/add", { method: "POST", body: JSON.stringify(body) }),

  updateModel: (body: ModelConnectionUpdate) =>
    request<void>("/models/update", { method: "PATCH", body: JSON.stringify(body) }),

  deleteModel: (entryId: number) =>
    request<ModelConnection>(`/models/delete/entry/${entryId}`, { method: "DELETE" }),
}
