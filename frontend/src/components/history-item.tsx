import {
  SidebarMenuItem,
  SidebarMenuButton,
  SidebarMenuAction,
} from "@/components/ui/sidebar"

import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu"

import { MoreHorizontal, Pencil } from "lucide-react"

type HistoryItemProps = {
  title: string
  active?: boolean
  isDraft?: boolean
  onClick: () => void
}

export function HistoryItem({
  title,
  active,
  isDraft,
  onClick,
}: HistoryItemProps) {
  return (
    <SidebarMenuItem>
      <SidebarMenuButton
        isActive={active}
        onClick={onClick}
      >
        <div className="flex min-w-0 flex-1 items-center gap-2">
          <span className="truncate">{title}</span>

          {isDraft && (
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
              <MoreHorizontal />
            </SidebarMenuAction>
          }
        />

        <DropdownMenuContent side="right" align="start">
          <DropdownMenuItem>
            Переименовать
          </DropdownMenuItem>

          <DropdownMenuItem>
            Удалить
          </DropdownMenuItem>
        </DropdownMenuContent>
      </DropdownMenu>
    </SidebarMenuItem>
  )
}
