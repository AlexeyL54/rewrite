# Rewrite

Локальное приложение для переписывания и редактирования текстов с использованием LLM. Поддерживает выбор модели, настройку подключения, выбор стиля обработки, сохранение истории и поиск по сохранённым текстам.

Приложение работает с локальными LLM через Ollama REST API.

<p align="center">
  <img src="assets/demo.gif" width="800" alt="Rewrite demo">
</p>

<p align="center">
  <img src="https://skillicons.dev/icons?i=python,fastapi,react,ts,tailwind,docker,sqlite,linux" />
</p>

## Содержание

- [Возможности](#возможности)
- [Архитектура](#архитектура)
  - [Схема взаимодействия](#схема-взаимодействия)
- [Требования](#требования)
- [Развёртывание через Docker Compose](#развёртывание-через-docker-compose)
  - [1. Клонирование репозитория](#1-клонирование-репозитория)
  - [2. Настройка сетевого доступа Ollama](#2-настройка-сетевого-доступа-ollama)
  - [3. Запуск приложения](#3-запуск-приложения)
  - [4. Доступ к приложению](#4-доступ-к-приложению)
  - [5. Добавление модели в интерфейсе](#5-добавление-модели-в-интерфейсе)
- [Развёртывание без Docker](#развёртывание-без-docker)
  - [1. Клонирование репозитория](#1-клонирование-репозитория-1)
  - [2. Установка зависимостей Python](#2-установка-зависимостей-python)
  - [3. Настройка Core](#3-настройка-core)
  - [4. Запуск Core](#4-запуск-core)
  - [5. Запуск LLM-сервиса](#5-запуск-llm-сервиса)
  - [6. Запуск Frontend](#6-запуск-frontend)
  - [7. Адрес Ollama при локальном запуске](#7-адрес-ollama-при-локальном-запуске)
- [Формат API Ollama](#формат-api-ollama)
  - [Запрос](#запрос)
  - [Ответ](#ответ)
- [Сохранность данных](#сохранность-данных)
  - [Полный сброс БД](#полный-сброс-бд)
- [Пересборка отдельных сервисов](#пересборка-отдельных-сервисов)
- [Troubleshooting](#troubleshooting)
  - [Ollama недоступна из Docker](#ollama-недоступна-из-docker)
  - [Ошибка обработки текста](#ошибка-обработки-текста)
  - [Timeout при обработке текста](#timeout-при-обработке-текста)
  - [Кнопка «Обработать» неактивна](#кнопка-обработать-неактивна)
- [Технологии](#технологии)

## Возможности

- Переписывание текста с помощью LLM.
- Выбор модели и настройка подключения к ней.
- Настраиваемый timeout для запросов.
- Стили обработки текста, хранящиеся в базе данных.
- Сохранение исходного и обработанного текста в истории.
- Черновики.
- Поиск по исходному и обработанному тексту в истории.
- Валидация входного текста и обработка ошибок.
- Docker Compose для запуска всего приложения.

## Архитектура

Проект состоит из трёх сервисов и общей библиотеки:

| Компонент | Технологии | Назначение |
|---|---|---|
| `frontend` | React, TypeScript, Vite, shadcn/ui | Пользовательский интерфейс |
| `core` | Python, FastAPI, SQLAlchemy, SQLite | API, история, настройки моделей, работа с БД |
| `llm` | Python, FastAPI, HTTPX | Взаимодействие с LLM |
| `shared` | Python, Pydantic | Общие схемы и типы |

Ollama является внешним сервисом и не входит в Docker Compose проекта. Она может работать на хост-машине или на отдельном сервере.

### Схема взаимодействия

```mermaid
flowchart TD
    A[Browser] --> B[Frontend / Nginx]
    A --> C[Core API]
    C --> D[SQLite]
    C --> E[LLM Service]
    E --> F[Ollama]
```

## Требования

Для Docker-развёртывания:

- Docker Engine
- Docker Compose
- Ollama
- Загруженная в Ollama модель

Для локального запуска без Docker:

- Python 3.12+
- uv
- Node.js 22+
- npm
- Ollama

## Развёртывание через Docker Compose

### 1. Клонирование репозитория

```bash
git clone https://github.com/AlexeyL54/rewrite.git
cd rewrite
```

### 2. Настройка сетевого доступа Ollama

Ollama по умолчанию слушает `127.0.0.1:11434`. В таком режиме Docker-контейнеры не могут подключиться к ней через loopback хост-машины.

Для доступа из контейнеров Ollama должна слушать интерфейс, доступный Docker. Для этого можно разрешить Ollama слушать все сетевые интерфейсы.

На Linux с установленной системной службой Ollama:

```bash
sudo systemctl edit ollama
```

Добавить:

```ini
[Service]
Environment="OLLAMA_HOST=0.0.0.0:11434"
```

Сохранить файл и перезапустить службу:

```bash
sudo systemctl restart ollama
```

Проверить, на каком адресе слушает Ollama:

```bash
ss -ltnp | grep 11434
```

Ожидаемый результат должен содержать адрес `0.0.0.0:11434` или wildcard-адрес `*:11434`.

### 3. Запуск приложения

Из корня проекта:

```bash
sudo docker compose up -d --build
```

Проверить состояние контейнеров:

```bash
sudo docker compose ps
```

Просмотреть логи:

```bash
sudo docker compose logs -f
```

Логи конкретного сервиса:

```bash
sudo docker compose logs -f core
sudo docker compose logs -f llm
sudo docker compose logs -f frontend
```

### 4. Доступ к приложению

| Сервис | Адрес |
|---|---|
| Frontend | http://localhost:5173 |
| Core API | http://localhost:8000 |
| Core Swagger | http://localhost:8000/docs |
| LLM API | http://localhost:8001 |
| LLM Swagger | http://localhost:8001/docs |

### 5. Добавление модели в интерфейсе

После запуска приложения:

1. Открыть интерфейс.
2. Добавить подключение к модели.
3. Указать имя модели, например `ministral-3:8b`.
4. Указать Base URL Ollama:

```text
http://host.docker.internal:11434
```

5. Указать timeout.
6. Сохранить подключение.
7. Выбрать модель и начать обработку текста.

Имя модели должно соответствовать модели, установленной в Ollama.

При Docker-развёртывании `host.docker.internal` используется для доступа к Ollama, работающей на хост-машине, из контейнера.

## Развёртывание без Docker

### 1. Клонирование репозитория

```bash
git clone https://github.com/AlexeyL54/rewrite.git
cd rewrite
```

### 2. Установка зависимостей Python

Установить uv:

https://docs.astral.sh/uv/

Из корня проекта:

```bash
uv sync
```

### 3. Настройка Core

В `core/.env`:

```env
DATABASE_URL=sqlite+aiosqlite:///rewrite.db
LLM_SERVICE_URL=http://localhost:8001
MAX_TEXT_LENGTH=1000
MAX_HISTORY_ENTRIES=1000
ALLOWED_ORIGINS=["http://localhost:5173","http://127.0.0.1:5173"]
```

Параметры:

| Переменная | Назначение |
|---|---|
| `DATABASE_URL` | URL подключения к SQLite |
| `LLM_SERVICE_URL` | Адрес LLM-сервиса |
| `MAX_TEXT_LENGTH` | Максимальная длина входного текста |
| `MAX_HISTORY_ENTRIES` | Максимальное количество записей истории |
| `ALLOWED_ORIGINS` | Разрешённые источники запросов |

### 4. Запуск Core

Из директории проекта:

```bash
cd core
uv run uvicorn main:app --reload --port 8000
```

### 5. Запуск LLM-сервиса

В отдельном терминале из корня проекта:

```bash
cd llm
uv run uvicorn main:app --reload --port 8001
```

### 6. Запуск Frontend

Установить зависимости:

```bash
cd frontend
npm install
```

В `frontend/.env`:

```env
VITE_API_URL=http://localhost:8000
```

Запустить dev-сервер:

```bash
npm run dev
```

Frontend будет доступен по адресу:

http://localhost:5173

### 7. Адрес Ollama при локальном запуске

При запуске Core и LLM-сервиса без Docker, если Ollama запущена на той же машине, необходимо указать Base URL:

```text
http://localhost:11434
```

## Формат API Ollama

Приложение использует API генерации текста Ollama `/api/generate`.

Приведённые примеры описывают стандартный формат запроса и ответа Ollama при отключённой потоковой передаче данных (`stream: false`).

### Запрос

HTTP-запрос:

```http
POST /api/generate
Content-Type: application/json
```

Пример тела запроса:

```json
{
  "model": "ministral-3:8b",
  "prompt": "Перепиши текст в деловом стиле: Привет, надо сделать эту задачу.",
  "stream": false
}
```

Пример запроса через curl:

```bash
curl http://localhost:11434/api/generate \
  -H "Content-Type: application/json" \
  -d '{
    "model": "ministral-3:8b",
    "prompt": "Перепиши текст в деловом стиле: Привет, надо сделать эту задачу.",
    "stream": false
  }'
```

Параметры:

| Параметр | Назначение |
|---|---|
| `model` | Имя модели, установленной в Ollama |
| `prompt` | Текст запроса, сформированный приложением |
| `stream` | Отключает потоковую передачу, позволяя получить единый JSON-ответ |

### Ответ

При `stream: false` Ollama возвращает JSON примерно следующего вида:

```json
{
  "model": "ministral-3:8b",
  "created_at": "2026-11-29T12:00:00Z",
  "response": "Здравствуйте, необходимо выполнить данную задачу.",
  "done": true,
  "done_reason": "stop",
  "total_duration": 1234567890,
  "load_duration": 123456,
  "prompt_eval_count": 45,
  "prompt_eval_duration": 123456,
  "eval_count": 25,
  "eval_duration": 456789
}
```

Пример является иллюстративным: значения метрик и набор полей могут отличаться в зависимости от версии Ollama и модели.

<text color="secondary" size="sm">В текущей реализации приложения используется только поле `response`, содержащее сгенерированный текст. Значения остальных полей ответа игнорируются.</text>

## Сохранность данных

База данных SQLite хранится в Docker volume `sqlite_data` и сохраняется при пересборке и удалении контейнеров.

Обычная пересборка:

```bash
sudo docker compose up -d --build
```

Остановка и удаление контейнеров:

```bash
sudo docker compose down
```

### Полный сброс БД

Для удаления базы данных и всех сохранённых записей:

```bash
sudo docker compose down -v
sudo docker compose up -d --build
```

## Пересборка отдельных сервисов

Пересборка только Core:

```bash
sudo docker compose up -d --build core
```

Пересборка LLM:

```bash
sudo docker compose up -d --build llm
```

Пересборка Frontend:

```bash
sudo docker compose up -d --build frontend
```

## Troubleshooting

### Ollama недоступна из Docker

- Убедитесь, что Ollama запущена.
- Убедитесь, что Ollama слушает интерфейс `0.0.0.0:11434`, а не только `127.0.0.1:11434`.
- Проверьте Base URL модели: при Docker-развёртывании должен использоваться `http://host.docker.internal:11434`.
- Проверьте доступность Ollama из контейнера `llm`:

```bash
sudo docker compose exec llm python -c "import urllib.request; print(urllib.request.urlopen('http://host.docker.internal:11434/api/tags', timeout=5).read().decode())"
```

### Ошибка обработки текста

- Убедитесь, что имя модели соответствует модели, установленной в Ollama.
- Проверьте Base URL подключения.
- Убедитесь, что модель доступна по указанному адресу.
- Проверьте логи сервисов `core` и `llm`:

```bash
sudo docker compose logs -f core llm
```

### Timeout при обработке текста

- Проверьте значение timeout в настройках модели.
- Учитывайте размер модели, длину входного текста и производительность CPU/GPU.
- Убедитесь, что модель успевает обработать запрос за заданное время.

### Кнопка «Обработать» неактивна

- Текст не введён.
- Модель не выбрана.
- Стиль обработки не выбран.

## Технологии

- React
- TypeScript
- Vite
- shadcn/ui
- Tailwind CSS
- FastAPI
- SQLAlchemy
- SQLite
- Pydantic
- HTTPX
- uv
- Docker
- Docker Compose
- Ollama
