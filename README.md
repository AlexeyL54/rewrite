# Rewrite

Локальное приложение для переписывания и редактирования текстов с использованием LLM. Поддерживает выбор модели, настройку подключения, выбор стиля обработки, сохранение истории и поиск по сохранённым текстам.

Приложение работает с локальными LLM через Ollama REST API.

## Содержание

- [Возможности](#возможности)
- [Архитектура](#архитектура)
  - [Схема взаимодействия](#схема-взаимодействия)
- [Требования](#требования)
- [Развёртывание через Docker Compose](#развёртывание-через-docker-compose)
  - [1. Клонирование репозитория](#1-клонирование-репозитория)
  - [2. Настройка сетевого доступа Ollama](#2-настройка-сетевого-доступа-ollama)
  - [5. Адрес Ollama при Docker-развёртывании](#5-адрес-ollama-при-docker-развёртывании)
  - [6. Запуск приложения](#6-запуск-приложения)
  - [7. Доступ к приложению](#7-доступ-к-приложению)
  - [8. Добавление модели в интерфейсе](#8-добавление-модели-в-интерфейсе)
- [Развёртывание без Docker](#развёртывание-без-docker)
  - [1. Установка зависимостей Python](#1-установка-зависимостей-python)
  - [2. Настройка Core](#2-настройка-core)
  - [3. Запуск Core](#3-запуск-core)
  - [4. Запуск LLM-сервиса](#4-запуск-llm-сервиса)
  - [5. Запуск Frontend](#5-запуск-frontend)
  - [6. Адрес Ollama при локальном запуске без Docker](#6-адрес-ollama-при-локальном-запуске-без-docker)
- [Сохранность данных](#сохранность-данных)
  - [Полный сброс БД](#полный-сброс-бд)
- [Пересборка отдельных сервисов](#пересборка-отдельных-сервисов)
- [Troubleshooting](#troubleshooting)
  - [Ollama недоступна из Docker](#ollama-недоступна-из-docker)
  - [Connection refused](#connection-refused)
  - [Timeout](#timeout)
  - [Ошибка подключения к LLM-сервису](#ошибка-подключения-к-llm-сервису)
  - [Frontend не подключается к API](#frontend-не-подключается-к-api)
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
git clone <repository-url>
cd <project-directory>
```

### 2. Настройка сетевого доступа Ollama

Ollama по умолчанию слушает `127.0.0.1:11434`. В таком режиме Docker-контейнеры не могут подключиться к ней через loopback хост-машины.

Для доступа из контейнеров Ollama должна слушать интерфейс, доступный Docker. Для этого можно разрешить Ollama слушать любые адреса.

Создать override-файл для службы Ollama:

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

Проверить доступность API на хосте:

```bash
curl http://localhost:11434/api/tags
```

### 5. Адрес Ollama при Docker-развёртывании

При добавлении модели в интерфейсе приложения необходимо указать:

```text
http://host.docker.internal:11434
```

Не используйте `http://localhost:11434` в настройках модели, если Ollama запущена на хост-машине, а запрос к ней выполняется из контейнера.

Внутри контейнера `localhost` указывает на сам контейнер, а не на хост-машину.

### 6. Запуск приложения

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

### 7. Доступ к приложению

| Сервис | Адрес |
|---|---|
| Frontend | http://localhost:5173 |
| Core API | http://localhost:8000 |
| Core Swagger | http://localhost:8000/docs |
| LLM API | http://localhost:8001 |
| LLM Swagger | http://localhost:8001/docs |

### 8. Добавление модели в интерфейсе

После запуска приложения:

1. Открыть интерфейс.
2. Добавить подключение к модели.
3. Указать имя модели, например `qwen3.5:4b`.
4. Указать Base URL Ollama:

   ```text
   http://host.docker.internal:11434
   ```

5. Указать timeout.
6. Сохранить подключение.
7. Выбрать модель и начать обработку текста.

Имя модели должно соответствовать модели, установленной в Ollama.

## Развёртывание без Docker

При локальном запуске сервисы работают непосредственно на хост-машине.

В этом случае адрес Ollama отличается от Docker-развёртывания.

### 1. Установка зависимостей Python

Установить uv:

https://docs.astral.sh/uv/

Из корня проекта:

```bash
uv sync
```

### 2. Настройка Core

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

### 3. Запуск Core

```bash
cd core
uv run uvicorn main:app --reload --port 8000
```

### 4. Запуск LLM-сервиса

В отдельном терминале из корня проекта:

```bash
cd llm
uv run uvicorn main:app --reload --port 8001
```

### 5. Запуск Frontend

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

### 6. Адрес Ollama при локальном запуске без Docker

Если Core и LLM-сервис запущены непосредственно на хост-машине, а Ollama также работает на хосте, при добавлении модели в интерфейсе необходимо указать:

```text
http://localhost:11434
```

### Сохранность данных

Обычная пересборка:

```bash
sudo docker compose up -d --build
```

не удаляет данные базы.

Удаление контейнеров без удаления volumes:

```bash
sudo docker compose down
```

Данные сохраняются.

### Полный сброс БД

Если необходимо удалить БД и начать с чистого состояния:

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

Проверить, что Ollama запущена:

```bash
ollama list
```

Проверить API на хосте:

```bash
curl http://localhost:11434/api/tags
```

Проверить сетевой адрес, на котором слушает Ollama:

```bash
ss -ltnp | grep 11434
```

Убедиться, что Ollama слушает не только `127.0.0.1:11434`.

Проверить доступность Ollama из контейнера LLM:

```bash
sudo docker compose exec llm python -c "import urllib.request; print(urllib.request.urlopen('http://host.docker.internal:11434/api/tags', timeout=5).read().decode())"
```

Если соединение не устанавливается, проверить firewall хост-машины. Firewall может блокировать подключения со стороны Docker bridge.

### Connection refused

Возможные причины:

- Ollama не запущена.
- Ollama слушает только `127.0.0.1`.
- Неверный Base URL модели.
- Контейнер не имеет маршрута к хосту.

### Timeout

Возможные причины:

- Firewall блокирует соединение.
- Ollama не отвечает.
- Модель слишком медленно загружается или генерирует ответ.
- Timeout подключения или обработки недостаточен.

### Ошибка подключения к LLM-сервису

Проверить:

```bash
sudo docker compose ps
sudo docker compose logs llm
sudo docker compose logs core
```

В Docker Compose Core должен обращаться к LLM-сервису по адресу:

```text
http://llm:8001
```

Это внутренний адрес Docker Compose, а не адрес, используемый браузером.

### Frontend не подключается к API

Проверить `frontend/.env`:

```env
VITE_API_URL=http://localhost:8000
```

При Docker-развёртывании браузер пользователя обращается к опубликованному порту Core на хост-машине.

`localhost` в данном случае используется браузером, а не контейнером Frontend.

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
