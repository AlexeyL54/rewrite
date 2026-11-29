import { useState } from 'react'
import { WandSparkles, LoaderCircle, Copy, Check } from 'lucide-react'

import { Textarea } from '@/components/ui/textarea'
import { Button } from '@/components/ui/button'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'

import type { StyleEntry } from '@/api/api'

type TextEditorProps = {
  source: string
  result: string
  style: string
  isProcessing: boolean
  hasSelectedModel: boolean
  hasSelectedStyle: boolean
  maxLength: number
  serverStyles: StyleEntry[]
  onSourceChange: (value: string) => void
  onResultChange: (value: string) => void
  onStyleChange: (value: string) => void
  onProcess: () => void
}

export function TextEditor({
  source,
  result,
  style,
  serverStyles,
  isProcessing,
  hasSelectedModel,
  hasSelectedStyle,
  maxLength,
  onSourceChange,
  onResultChange,
  onStyleChange,
  onProcess,
}: TextEditorProps) {
  const [copied, setCopied] = useState(false)

  async function handleCopy() {
    if (!result) return

    try {
      await navigator.clipboard.writeText(result)
      setCopied(true)
    } catch (error) {
      console.error('Не удалось скопировать текст:', error)
    }
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      {/* Поля редактора */}
      <div className="grid grid-cols-1 gap-5 lg:grid-cols-2">
        {/* Исходный текст */}
        <div className="flex h-[65vh] min-h-[300px] flex-col rounded-2xl border bg-background shadow-sm transition-shadow focus-within:border-sky-500/40 focus-within:shadow-md">
          <div className="flex items-center justify-between border-b px-5 py-4">
            <h2 className="text-sm font-semibold tracking-tight">
              Исходный текст
            </h2>

            <span className="text-xs tabular-nums text-muted-foreground">
              {source.length} / {maxLength}
            </span>
          </div>

          <Textarea
            value={source}
            onChange={(e) => onSourceChange(e.target.value)}
            maxLength={maxLength}
            placeholder="Введите текст, который хотите изменить..."
            className="flex-1 resize-none border-0 bg-transparent px-5 py-4 text-sm leading-7 shadow-none placeholder:text-muted-foreground/60 focus-visible:ring-0"
          />
        </div>

        {/* Результат */}
        <div className="flex h-[65vh] min-h-[300px] flex-col rounded-2xl border bg-background shadow-sm transition-shadow focus-within:border-sky-500/40 focus-within:shadow-md">
          <div className="flex items-center justify-between border-b px-5 py-4">
            <h2 className="text-sm font-semibold tracking-tight">
              Результат
            </h2>

            <Button
              variant="ghost"
              size="sm"
              disabled={!result}
              onClick={handleCopy}
              className="gap-2 text-muted-foreground"
            >
              {copied ? (
                <Check className="size-4" />
              ) : (
                <Copy className="size-4" />
              )}

              {copied ? 'Скопировано' : 'Копировать'}
            </Button>
          </div>

          <Textarea
            value={result}
            onChange={(e) => {
              onResultChange(e.target.value)
              setCopied(false)
            }}
            placeholder="Здесь появится переработанный текст..."
            className="flex-1 resize-none border-0 bg-transparent px-5 py-4 text-sm leading-7 shadow-none placeholder:text-muted-foreground/60 focus-visible:ring-0"
          />
        </div>
      </div>

      {/* Панель управления */}
      <div className="grid grid-cols-1 items-center gap-5 lg:grid-cols-3">
        {/* Выбор стиля */}
        <div className="flex items-center gap-3">
          <span className="text-sm text-muted-foreground">
            Стиль
          </span>

          <Select value={style} onValueChange={(value) => {
            if (value !== null) {
              onStyleChange(value)
            }
          }}>
            <SelectTrigger className="w-[180px] rounded-xl bg-background shadow-sm">
              <SelectValue placeholder="Выберите стиль" />
            </SelectTrigger>

            <SelectContent>
              {serverStyles.map((item) => (
                <SelectItem key={item.style} value={item.style}>
                  {item.style}
                </SelectItem>
              ))}
            </SelectContent>

          </Select>
        </div>

        {/* Обработка */}
        <div className="flex justify-center">
          <Button
            disabled={!source.trim() || isProcessing || !hasSelectedModel || !hasSelectedStyle}
            onClick={onProcess}
            className="gap-2 rounded-xl bg-slate-900 px-6 text-white shadow-sm transition-colors hover:bg-slate-800 focus-visible:ring-2 focus-visible:ring-sky-500/50 disabled:opacity-40 dark:bg-slate-100 dark:text-slate-900 dark:hover:bg-slate-200"
          >
            {isProcessing ? (
              <LoaderCircle className="size-4 animate-spin" />
            ) : (
              <WandSparkles className="size-4" />
            )}

            {isProcessing ? 'Обработка...' : 'Обработать'}
          </Button>
        </div>

        <div className="hidden lg:block" />
      </div>
    </div>
  )
}
