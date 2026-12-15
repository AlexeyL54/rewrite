import { useState, useEffect } from 'react'

import { api } from '@/api/api'

import {
  Sidebar,
  SidebarContent,
  SidebarGroup,
  SidebarGroupLabel,
  SidebarGroupContent,
  SidebarHeader,
  SidebarMenu,
  SidebarMenuItem,
  SidebarMenuButton,
  SidebarMenuAction,
} from '@/components/ui/sidebar'

import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu'

import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog'

import { Button } from '@/components/ui/button'

import { Input } from '@/components/ui/input'

import {
  MoreHorizontal,
  Pencil,
  Trash2,
} from 'lucide-react'

import type { HistoryItemUI, HistoryGroup } from '@/types'

type AppSidebarProps = {
  history: HistoryItemUI[]
  fullHistory: HistoryItemUI[]
  activeId: string | null
  searchValue: string
  isProcessing: boolean
  onSelect: (item: HistoryItemUI) => void
  onHistoryChange: (history: HistoryItemUI[]) => void
  onSearchChange: (value: string) => void
}

const groupLabels: Record<HistoryGroup, string> = {
  today: 'Сегодня',
  yesterday: 'Вчера',
  previous: 'Предыдущие',
}

export function AppSidebar({
  history: initialHistory,
  fullHistory,
  activeId,
  searchValue,
  isProcessing,
  onSelect,
  onHistoryChange,
  onSearchChange,
}: AppSidebarProps) {
  const [history, setHistory] = useState(initialHistory)

  useEffect(() => {
    setHistory(initialHistory)
  }, [initialHistory])

  const [deleteItem, setDeleteItem] = useState<HistoryItemUI | null>(null)
  const [deleteGroup, setDeleteGroup] = useState<HistoryGroup | null>(null)
  const [clearAllOpen, setClearAllOpen] = useState(false)

  async function handleDeleteItem() {
    if (!deleteItem) return

    try {
      await api.deleteHistory(Number(deleteItem.id))

      const updatedHistory = history.filter(
        (item) => item.id !== deleteItem.id,
      )

      setHistory(updatedHistory)
      onHistoryChange(updatedHistory)

      setDeleteItem(null)
    } catch (error) {
      console.error('Ошибка удаления записи:', error)
    }
  }

  async function handleDeleteGroup() {
    if (!deleteGroup) return

    const itemsToDelete = fullHistory.filter(
      (item) => item.group === deleteGroup,
    )

    const dates = [...new Set(
      itemsToDelete
        .filter((item): item is HistoryItemUI & { date: string } => item.date !== null)
        .map((item) => item.date.slice(0, 10)),
    )]

    try {
      for (const date of dates) {
        await api.deleteByDate(date)
      }

      const updatedHistory = history.filter(
        (item) => item.group !== deleteGroup,
      )

      setHistory(updatedHistory)
      onHistoryChange(updatedHistory)

      setDeleteGroup(null)
    } catch (error) {
      console.error('Ошибка удаления группы:', error)
    }
  }

  async function handleClearAll() {
    try {
      await api.clearHistory()

      setHistory([])
      onHistoryChange([])
      setClearAllOpen(false)
    } catch (error) {
      console.error('Ошибка очистки истории:', error)
    }
  }

  const groups: HistoryGroup[] = ['today', 'yesterday', 'previous']

  return (
    <>
      <Sidebar>
        <SidebarHeader className="flex flex-row items-center justify-between px-4 py-3">
          <span className="text-sm font-semibold tracking-tight">
            История
          </span>

          <DropdownMenu>
            <DropdownMenuTrigger
              render={
                <SidebarMenuAction className="static ml-auto">
                  <MoreHorizontal className="size-4" />
                </SidebarMenuAction>
              }
            />

            <DropdownMenuContent side="right" align="start">
              <DropdownMenuItem
                onClick={() => setClearAllOpen(true)}
                className="text-destructive focus:text-destructive"
              >
                <Trash2 className="size-4" />
                Очистить историю
              </DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>
        </SidebarHeader>

        <Input
          value={searchValue}
          onChange={(e) => onSearchChange(e.target.value)}
          placeholder="Поиск по истории..."
          className="mb-3"
        />

        <SidebarContent>
          {groups.map((group) => {
            const items = history.filter((item) => item.group === group)

            if (items.length === 0) return null

            return (
              <SidebarGroup key={group}>
                <div className="flex items-center justify-between pr-2">
                  <SidebarGroupLabel>
                    {groupLabels[group]}
                  </SidebarGroupLabel>

                  <DropdownMenu>
                    <DropdownMenuTrigger
                      render={
                        <Button
                          variant="ghost"
                          size="icon"
                          className="size-7"
                        >
                          <MoreHorizontal className="size-4 text-muted-foreground" />
                        </Button>
                      }
                    />

                    <DropdownMenuContent side="right" align="start">
                      <DropdownMenuItem
                        onClick={() => setDeleteGroup(group)}
                        className="text-destructive focus:text-destructive"
                      >
                        <Trash2 className="size-4" />
                        Удалить группу
                      </DropdownMenuItem>
                    </DropdownMenuContent>
                  </DropdownMenu>
                </div>

                <SidebarGroupContent>
                  <SidebarMenu>
                    {items.map((item) => (
                      <SidebarMenuItem key={item.id}>

                        <SidebarMenuButton
                          isActive={activeId === item.id}
                          disabled={isProcessing}
                          onClick={() => onSelect(item)}
                        >
                          <div className="flex min-w-0 flex-1 items-center gap-2">
                            <span className="truncate">{item.title}</span>

                            {item.isDraft && (
                              <span className="flex shrink-0 items-center gap-1 text-xs text-muted-foreground">
                                <Pencil className="size-3" />
                                Draft
                              </span>
                            )}
                          </div>

                        </SidebarMenuButton>
                        <DropdownMenu>
                          <DropdownMenuTrigger
                            render={
                              <SidebarMenuAction>
                                <MoreHorizontal className="size-4" />
                              </SidebarMenuAction>
                            }
                          />

                          <DropdownMenuContent side="right" align="start" className="min-w-40">

                            <DropdownMenuItem
                              onClick={() => setDeleteItem(item)}
                              className="text-destructive focus:text-destructive"
                            >
                              <Trash2 className="size-4" />
                              Удалить
                            </DropdownMenuItem>
                          </DropdownMenuContent>
                        </DropdownMenu>
                      </SidebarMenuItem>
                    ))}
                  </SidebarMenu>
                </SidebarGroupContent>
              </SidebarGroup>
            )
          })}

          {history.length === 0 && (
            <div className="px-4 py-8 text-center text-sm text-muted-foreground">
              {searchValue.trim()
                ? 'Ничего не найдено'
                : 'История пока пуста'}
            </div>
          )}

        </SidebarContent>
      </Sidebar>

      {/* Удаление записи */}
      <Dialog
        open={deleteItem !== null}
        onOpenChange={(open) => {
          if (!open) setDeleteItem(null)
        }}
      >
        <DialogContent className="sm:max-w-[400px]">
          <DialogHeader>
            <DialogTitle>Удалить запись?</DialogTitle>
          </DialogHeader>

          <p className="text-sm text-muted-foreground">
            {deleteItem?.title}
          </p>

          <div className="flex justify-end gap-2">
            <Button
              variant="outline"
              onClick={() => setDeleteItem(null)}
            >
              Отмена
            </Button>

            <Button
              variant="destructive"
              onClick={handleDeleteItem}
            >
              Удалить
            </Button>
          </div>
        </DialogContent>
      </Dialog>

      {/* Удаление группы */}
      <Dialog
        open={deleteGroup !== null}
        onOpenChange={(open) => {
          if (!open) setDeleteGroup(null)
        }}
      >
        <DialogContent className="sm:max-w-[400px]">
          <DialogHeader>
            <DialogTitle>Удалить группу?</DialogTitle>
          </DialogHeader>

          <p className="text-sm text-muted-foreground">
            Все записи группы «{deleteGroup && groupLabels[deleteGroup]}» будут удалены.
          </p>

          <div className="flex justify-end gap-2">
            <Button
              variant="outline"
              onClick={() => setDeleteGroup(null)}
            >
              Отмена
            </Button>

            <Button
              variant="destructive"
              onClick={handleDeleteGroup}
            >
              Удалить
            </Button>
          </div>
        </DialogContent>
      </Dialog>

      {/* Очистка всей истории */}
      <Dialog
        open={clearAllOpen}
        onOpenChange={setClearAllOpen}
      >
        <DialogContent className="sm:max-w-[400px]">
          <DialogHeader>
            <DialogTitle>Очистить историю?</DialogTitle>
          </DialogHeader>

          <p className="text-sm text-muted-foreground">
            Все записи истории будут удалены.
          </p>

          <div className="flex justify-end gap-2">
            <Button
              variant="outline"
              onClick={() => setClearAllOpen(false)}
            >
              Отмена
            </Button>

            <Button
              variant="destructive"
              onClick={handleClearAll}
            >
              Очистить
            </Button>
          </div>
        </DialogContent>
      </Dialog>
    </>
  )
}
