import type { HistoryEntry } from "@/api/api"
import type { HistoryItemUI, HistoryGroup } from "@/types"

export function mapHistoryEntry(entry: HistoryEntry): HistoryItemUI {
  const normalizedSource = entry.raw_text.trim().replace(/\s+/g, " ")

  const title =
    normalizedSource.slice(0, 50) +
    (normalizedSource.length > 50 ? "..." : "")

  // привести строку времени к UTC
  const entryDate = new Date(
    entry.date.endsWith('Z') || /[+-]\d{2}:\d{2}$/.test(entry.date)
      ? entry.date
      : `${entry.date}Z`
  )

  const today = new Date()

  const yesterday = new Date(today)
  yesterday.setDate(today.getDate() - 1)

  let group: HistoryGroup

  if (entryDate.toDateString() === today.toDateString()) {
    group = "today"
  } else if (entryDate.toDateString() === yesterday.toDateString()) {
    group = "yesterday"
  } else {
    group = "previous"
  }

  return {
    id: String(entry.id),
    title: title || "Новый текст",
    group,
    source: entry.raw_text,
    result: entry.processed_text ?? "",
    style: entry.style,
    isDraft: entry.draft,
    date: entry.date
  }
}
