import { useState, useEffect } from 'react'
import { api } from '@/api/api'
import { mapHistoryEntry } from '@/lib/history-mappers'
import './App.css'

import { AppSidebar } from '@/components/app-sidebar'
import { TextEditor } from '@/components/text-editor'
import { useTheme } from '@/components/theme-provider'

import {
  SidebarInset,
  SidebarProvider,
} from '@/components/ui/sidebar'

import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'

import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog'

import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'

import { Trash2, Pencil, Sun, Moon } from 'lucide-react'

import type { HistoryItemUI } from '@/types'
import type { StyleEntry, ModelConnection } from '@/api/api'
import { toast, Toaster } from 'sonner'

function App() {
  const [models, setModels] = useState<ModelConnection[]>([])
  const [selectedModel, setSelectedModel] = useState('')

  const [dialogOpen, setDialogOpen] = useState(false)
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false)
  const [editingModel, setEditingModel] = useState<ModelConnection | null>(null)

  const [modelName, setModelName] = useState('')
  const [baseUrl, setBaseUrl] = useState('')
  const [modelTimeout, setModelTimeout] = useState(60)

  const [source, setSource] = useState('')
  const [result, setResult] = useState('')
  const [style, setStyle] = useState('')
  const [activeHistoryId, setActiveHistoryId] = useState<string | null>(null)

  const [activeDraftId, setActiveDraftId] = useState<string | null>(null)
  const [isDraftDirty, setIsDraftDirty] = useState(false)

  const [isProcessing, setIsProcessing] = useState(false)

  const [history, setHistory] = useState<HistoryItemUI[]>([])

  const [serverStyles, setServerStyles] = useState<StyleEntry[]>([])

  const [maxLength, setMaxLength] = useState<number>(1000)

  const { theme, toggleTheme } = useTheme()

  const [historySearch, setHistorySearch] = useState('')
  const [debouncedSearch, setDebouncedSearch] = useState('')

  useEffect(() => {
    async function loadStyles() {
      try {
        const data = await api.styles()
        setServerStyles(data)

        if (data.length > 0) {
          setStyle(data[0].style)
        }

      } catch (error) {
        console.error('Ошибка загрузки стилей:', error)
      }
    }

    loadStyles()
  }, [])

  useEffect(() => {
    async function loadModels() {
      try {
        const data = await api.models()
        setModels(data)

        if (data.length > 0) {
          setSelectedModel(String(data[0].id))
        }
      } catch (error) {
        console.error('Ошибка загрузки моделей:', error)
      }
    }

    loadModels()
  }, [])

  useEffect(() => {
    async function loadHistory() {
      try {
        const data = await api.history()
        console.log('Дата новой записи:', data[0]?.date)
        setHistory(data.map(mapHistoryEntry))
      } catch (error) {
        console.error('Ошибка загрузки истории:', error)
      }
    }

    loadHistory()
  }, [])

  const currentModel = models.find(
    (model) => String(model.id) === selectedModel,
  )

  useEffect(() => {
    async function loadMaxLength() {
      try {
        const data = await api.maxContext()
        setMaxLength(data)
      } catch (error) {
        console.error('Ошибка загрузки лимита:', error)
      }
    }

    loadMaxLength()
  }, [])

  useEffect(() => {
    const timer = setTimeout(() => {
      setDebouncedSearch(historySearch)
    }, 300)

    return () => clearTimeout(timer)
  }, [historySearch])


  async function saveCurrentDraft(): Promise<boolean> {
    if (!source.trim() || !isDraftDirty) return true

    try {
      let draftId = activeDraftId

      if (activeDraftId) {
        await api.updateDraft({
          id: Number(activeDraftId),
          raw_text: source,
          style,
        })
      } else {

        const id = await api.addToHistory({
          raw_text: source,
          processed_text: null,
          style,
          draft: true,
        })

        draftId = String(id)
        setActiveDraftId(draftId)
      }

      const normalizedSource = source.trim().replace(/\s+/g, ' ')
      const title =
        normalizedSource.slice(0, 50) +
        (normalizedSource.length > 50 ? '...' : '')

      const savedDraft: HistoryItemUI = {
        id: draftId!,
        title: title || 'Новый текст',
        group: 'today',
        date: new Date().toISOString(),
        source,
        result,
        style,
        isDraft: true,
      }

      setHistory((prev) => [
        savedDraft,
        ...prev.filter((item) => item.id !== draftId),
      ])

      setIsDraftDirty(false)

      return true
    } catch (error) {
      console.error('Ошибка сохранения черновика:', error)

      const message =
        error instanceof Error
          ? error.message
          : 'Не удалось сохранить черновик'

      toast.error('Не удалось сохранить черновик', {
        description: message,
      })

      return false
    }
  }

  async function handleHistorySelect(item: HistoryItemUI) {
    if (isProcessing) return

    const saved = await saveCurrentDraft()

    if (!saved) return

    setActiveHistoryId(item.isDraft ? null : item.id)
    setActiveDraftId(item.isDraft ? item.id : null)
    setIsDraftDirty(false)

    setSource(item.source)
    setResult(item.result)
    setStyle(item.style)
  }

  async function handleNewText() {
    if (isProcessing) return

    const saved = await saveCurrentDraft()

    if (!saved) return

    setActiveHistoryId(null)
    setActiveDraftId(null)
    setIsDraftDirty(false)

    setSource('')
    setResult('')

    if (serverStyles.length > 0) {
      setStyle(serverStyles[0].style)
    } else {
      setStyle('')
      toast.error('Отсутсвуют стили', {
        description: 'Не удалось загрузить стили по неизвестной пречине.',
      })

    }
  }

  async function handleProcess() {
    if (!source.trim() || isProcessing || !currentModel || !style) return

    const letterCount = (source.match(/\p{L}/gu) ?? []).length
    const letterRatio = letterCount / source.trim().length

    if (letterCount < 2 || letterRatio < 0.4) {
      toast.error('Введите текст для обработки', {
        description: 'В тексте должно быть больше читаемых букв.',
      })
      return
    }

    if (source.length > maxLength) {
      toast.error('Текст превышает допустимую длину', {
        description: `Максимум ${maxLength} символов.`,
      })
      return
    }

    setIsProcessing(true)

    try {
      const processedText = await api.process({
        raw_text: source,
        style,
        model_connection_id: currentModel.id,
      })

      if (processedText.trim() === 'INVALID_INPUT') {
        toast.error('Не удалось обработать текст', {
          description: 'Похоже, введён бессмысленный или некорректный текст.',
        })
        return
      }

      let newId: string

      if (activeDraftId) {
        await api.updateDraft({
          id: Number(activeDraftId),
          raw_text: source,
          processed_text: processedText,
          style,
        })

        newId = activeDraftId
      } else {
        const id = await api.addToHistory({
          raw_text: source,
          processed_text: processedText,
          style,
          draft: false,
        })

        newId = String(id)
      }

      setResult(processedText)

      // Получаем обновлённую историю с датами, назначенными сервером.
      const updatedHistory = await api.history()
      setHistory(updatedHistory.map(mapHistoryEntry))

      setActiveHistoryId(newId)
      setActiveDraftId(null)
      setIsDraftDirty(false)

    } catch (error) {
      console.error('Ошибка обработки или сохранения:', error)

      const message =
        error instanceof Error
          ? error.message
          : 'Не удалось обработать текст'

      toast.error('Не удалось обработать текст', {
        description: message,
      })
    } finally {
      setIsProcessing(false)
    }
  }

  function handleModelChange(value: string | null) {
    if (value === null) return
    if (value === 'add-model') {
      setDialogOpen(true)
      return
    }

    setSelectedModel(value)
  }

  async function handleAddModel() {
    const name = modelName.trim()
    const url = baseUrl.trim()

    if (!name || !url) return

    try {
      const id = await api.addModel({
        model_name: name,
        base_url: url,
        timeout: modelTimeout,
      })

      const newModel: ModelConnection = {
        id,
        model_name: name,
        base_url: url,
        timeout: modelTimeout,
      }

      setModels((prev) => [...prev, newModel])
      setSelectedModel(String(id))

      setModelName('')
      setBaseUrl('')
      setModelTimeout(60)
      setDialogOpen(false)
    } catch (error) {
      console.error('Ошибка добавления модели:', error)
      const message =
        error instanceof Error
          ? error.message
          : 'Не удалось добавить модель'

      toast.error('Не удалось добавить модель', {
        description: message,
      })
    }
  }

  async function handleUpdateModel() {
    if (!editingModel) return

    const name = modelName.trim()
    const url = baseUrl.trim()

    if (!name || !url) return

    try {
      await api.updateModel({
        id: editingModel.id,
        model_name: name,
        base_url: url,
        timeout: modelTimeout,
      })

      setModels((prev) =>
        prev.map((model) =>
          model.id === editingModel.id
            ? {
              ...model,
              model_name: name,
              base_url: url,
              timeout: modelTimeout,
            }
            : model,
        ),
      )

      setEditingModel(null)
      setModelName('')
      setBaseUrl('')
      setModelTimeout(60)
      setDialogOpen(false)
    } catch (error) {
      console.error('Ошибка обновления модели:', error)
      const message =
        error instanceof Error
          ? error.message
          : 'Не удалось обновить модель'

      toast.error('Не удалось обновить модель', {
        description: message,
      })
    }
  }

  function handleEditModel() {
    if (!currentModel) return

    setEditingModel(currentModel)
    setModelName(currentModel.model_name)
    setBaseUrl(currentModel.base_url)
    setModelTimeout(currentModel.timeout)
    setDialogOpen(true)
  }

  async function handleDeleteModel() {
    if (!currentModel) return

    try {
      await api.deleteModel(currentModel.id)

      const remainingModels = models.filter(
        (model) => String(model.id) !== selectedModel,
      )

      setModels(remainingModels)

      if (remainingModels.length > 0) {
        setSelectedModel(String(remainingModels[0].id))
      } else {
        setSelectedModel('')
      }

      setDeleteDialogOpen(false)
    } catch (error) {
      console.error('Ошибка удаления модели:', error)
    }
  }

  function handleCloseModelDialog() {
    setDialogOpen(false)
    setEditingModel(null)
    setModelName('')
    setBaseUrl('')
    setModelTimeout(60)
  }

  function handleSourceChange(value: string) {
    setSource(value)
    setIsDraftDirty(true)
  }

  function handleStyleChange(value: string) {
    setStyle(value)
    setIsDraftDirty(true)
  }

  const filteredHistory = history.filter((item) => {
    const query = debouncedSearch.trim().toLowerCase()

    if (!query) return true

    return (
      item.source.toLowerCase().includes(query) ||
      item.result.toLowerCase().includes(query)
    )
  })

  return (
    <SidebarProvider>

      <Toaster />

      <AppSidebar
        history={filteredHistory}
        fullHistory={history}
        activeId={activeHistoryId}
        searchValue={historySearch}
        isProcessing={isProcessing}
        onSelect={handleHistorySelect}
        onHistoryChange={setHistory}
        onSearchChange={setHistorySearch}
      />

      <SidebarInset>
        <main className="flex min-h-svh flex-col">
          {/* Верхняя панель */}
          <header className="flex h-14 items-center justify-between border-b px-6">
            <div className="flex items-center gap-3">
              <h1 className="text-sm font-medium">
                Редактор
              </h1>

              <Button
                variant="outline"
                size="sm"
                disabled={isProcessing}
                onClick={handleNewText}
              >
                Новый текст
              </Button>
            </div>

            {/* Управление моделями */}
            <div className="flex items-center gap-1">
              <Select
                value={selectedModel}
                onValueChange={handleModelChange}
              >
                <SelectTrigger className="w-[220px] border-0 bg-transparent shadow-none">
                  <SelectValue placeholder="Выберите модель" >
                    {currentModel?.model_name}
                  </SelectValue>
                </SelectTrigger>

                <SelectContent align="end">
                  {models.map((model) => (
                    <SelectItem
                      key={model.id}
                      value={String(model.id)}
                    >
                      {model.model_name}
                    </SelectItem>
                  ))}

                  <SelectItem value="add-model">
                    + Добавить модель
                  </SelectItem>
                </SelectContent>
              </Select>

              {/* Удаление выбранной модели */}
              <Button
                variant="ghost"
                size="icon"
                disabled={!currentModel}
                onClick={() => setDeleteDialogOpen(true)}
                title="Удалить выбранную модель"
                aria-label="Удалить выбранную модель"
              >
                <Trash2 className="size-4 text-muted-foreground" />
              </Button>

              <Button
                variant="outline"
                size="icon"
                disabled={!currentModel}
                onClick={handleEditModel}
              >
                <Pencil />
              </Button>

              <Button
                variant="ghost"
                size="icon"
                onClick={toggleTheme}
                title={theme === 'light' ? 'Тёмная тема' : 'Светлая тема'}
                aria-label="Переключить тему"
              >
                {theme === 'light' ? (
                  <Moon className="size-4" />
                ) : (
                  <Sun className="size-4" />
                )}
              </Button>

            </div>
          </header>

          {/* Рабочая область */}
          <section className="flex flex-1 flex-col gap-4 p-6">

            <TextEditor
              source={source}
              result={result}
              style={style}
              serverStyles={serverStyles}
              isProcessing={isProcessing}
              hasSelectedModel={Boolean(selectedModel)}
              hasSelectedStyle={Boolean(style)}
              maxLength={maxLength}
              onSourceChange={handleSourceChange}
              onStyleChange={handleStyleChange}
              onProcess={handleProcess}
              onResultChange={setResult}
            />

          </section>
        </main>
      </SidebarInset>

      {/* Диалог добавления модели */}
      <Dialog
        open={dialogOpen}
        onOpenChange={(open) => {
          if (!open) {
            handleCloseModelDialog()
          } else {
            setDialogOpen(true)
          }
        }}
      >
        <DialogContent className="sm:max-w-[425px]">
          <DialogHeader>
            <DialogTitle>
              Добавить модель
            </DialogTitle>

            <DialogDescription>
              Укажите название модели и адрес локального API.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-4 py-2">
            <div className="flex flex-col gap-2">
              <Label htmlFor="model-name">
                Название
              </Label>

              <Input
                id="model-name"
                placeholder="Например, Qwen 3"
                value={modelName}
                onChange={(e) => setModelName(e.target.value)}
              />
            </div>

            <div className="flex flex-col gap-2">
              <Label htmlFor="model-url">
                Base URL
              </Label>

              <Input
                id="model-url"
                placeholder="http://localhost:11434/v1"
                value={baseUrl}
                onChange={(e) => setBaseUrl(e.target.value)}
              />

              <p className="text-xs text-muted-foreground">
                Адрес локального API модели.
              </p>

              <div className="flex flex-col gap-2">
                <Label htmlFor="model-timeout">
                  Таймаут (секунды)
                </Label>

                <Input
                  id="model-timeout"
                  type="number"
                  min={1}
                  value={modelTimeout}
                  onChange={(e) => setModelTimeout(Number(e.target.value))}
                />

                <p className="text-xs text-muted-foreground">
                  Максимальное время ожидания ответа от модели.
                </p>

              </div>
            </div>
          </div>

          <div className="flex justify-end gap-2">
            <Button
              variant="outline"
              onClick={handleCloseModelDialog}
            >
              Отмена
            </Button>

            <Button
              disabled={!modelName.trim() || !baseUrl.trim()}
              onClick={editingModel ? handleUpdateModel : handleAddModel}
            >
              {editingModel ? 'Сохранить' : 'Добавить'}
            </Button>
          </div>
        </DialogContent>
      </Dialog>

      {/* Подтверждение удаления */}
      <Dialog
        open={deleteDialogOpen}
        onOpenChange={setDeleteDialogOpen}
      >
        <DialogContent className="sm:max-w-[425px]">
          <DialogHeader>
            <DialogTitle>
              Удалить модель?
            </DialogTitle>

            <DialogDescription>
              {currentModel
                ? `Подключение «${currentModel.model_name}» будет удалено из списка.`
                : 'Выбранная модель будет удалена.'}
              {' '}Это действие нельзя отменить.
            </DialogDescription>
          </DialogHeader>

          <div className="flex justify-end gap-2">
            <Button
              variant="outline"
              onClick={() => setDeleteDialogOpen(false)}
            >
              Отмена
            </Button>

            <Button
              variant="destructive"
              onClick={handleDeleteModel}
            >
              Удалить
            </Button>
          </div>
        </DialogContent>
      </Dialog>
    </SidebarProvider>
  )
}

export default App
