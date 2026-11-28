export type HistoryEntry = {
  id: string
  title: string
}

export type HistoryGroup = 'today' | 'yesterday' | 'previous'

export type HistoryItemUI = {
  id: string
  title: string
  group: HistoryGroup
  source: string
  result: string
  style: string
  isDraft?: boolean
  date: string | null
}
