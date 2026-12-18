#import "@preview/lovelace:0.3.0": *
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.1": *
#show: codly-init.with()


#set page(
  width: 210mm,
  height: 297mm,
  margin: 2.5cm,
  numbering: "1",
)


#let api_code_font = "BlexMono Nerd Font Mono"


#set text(font: "BlexMono Nerd Font Mono")
#counter(page).update(1)
#set text(size: 14pt, lang: "ru")
#set heading(numbering: "1.1.")


#let listing(path, l: "python") = {
  let listing = read(path)
  set text(size: 10pt)
  raw(listing, block: true, lang: l)
}


#let warning(body) = block(
  fill: rgb("#FFF7E6"),
  stroke: (
    left: 3pt + rgb("#E5A000"),
  ),
  inset: 12pt,
  radius: 4pt,
  width: 100%,
)[
  #set text(size: 10pt)

  #text(
    weight: "bold",
    fill: rgb("#9A6700"),
  )[⚠ Внимание]

  #v(5pt)

  #body
]

#let note(body) = block(
  fill: rgb("#EFF6FF"),
  stroke: (
    left: 3pt + rgb("#3B82F6"),
  ),
  inset: 12pt,
  radius: 4pt,
  width: 100%,
)[
  #set text(size: 10pt)

  #text(
    weight: "bold",
    fill: rgb("#1D4ED8"),
  )[ⓘ Примечание]

  #v(5pt)

  #body
]


#let api_label(label) = text(
  size: 7pt,
  weight: "bold",
  fill: rgb("#64748B"),
)[#label]



#let api_colors = (
  accent: rgb("#2563EB"),
  code_bg: rgb("#202A3D"),
  code_text: rgb("#E2E8F0"),
  muted: rgb("#64748B"),
  border: rgb("#E2E8F0"),
  danger: rgb("#DC2626"),
  warning: rgb("#B7791F"),
)

#let api_method(
  name,
  signature,
  description: none,
  params: (),
  returns: none,
  errors: (),
) = [
  *Метод #name*

  #raw(signature, lang: "python", block: true)

  #if description != none [
    #description
  ]

  #if params.len() > 0 [
    - *Параметры:*
      #for p in params [
        - #p.at(0): #p.at(1) — #p.at(2)
      ]
  ]

  #if returns != none [
    - *Возвращает:* #returns.at(0) — #returns.at(1)
  ]

  #if errors.len() > 0 [
    - *Ошибки:*
      #for e in errors [
        - #if e.at(0) != none [
            #box(
              fill: if e.at(0) >= 500 {
                rgb("#FEF2F2")
              } else {
                rgb("#FFFBEB")
              },
              radius: 3pt,
              inset: (x: 4pt, y: 2pt),
            )[
              #text(
                weight: "bold",
                fill: if e.at(0) >= 500 {
                  rgb("#DC2626")
                } else {
                  rgb("#B7791F")
                },
              )[#e.at(0)]
            ]
            #h(4pt)
          ]
          #e.at(1) — #e.at(2)
      ]
  ]

  #line(length: 100%, stroke: 1.0pt + rgb("#AAB3C2"))
  #v(8pt)
]



/*
  Пример искользования api_method  

  #api_method(
  "delete_project",
  "delete_project(project_id: str) -> SProject",
  params: (
    ("project_id", "str", "Идентификатор удаляемого проекта"),
  ),
  returns: ("SProject", "Данные удалённой записи"),
  errors: (
    (503, "DatabaseConnectionTimeout", "Нет соединения с БД"),
    (404, "ProjectNotFound", "ID не найден"),
  ),
)
*/



#let api_class(
  name,
  signature,
  description: none,
  attributes: (),
) = [
  *Класс #name*

  #raw(signature, lang: "python", block: true)

  #if description != none [
    #description
  ]

  #if attributes.len() > 0 [
    - *Атрибуты:*

    #table(
      columns: (auto, auto, 1fr),
      align: (left, left, left),
      inset: (x: 6pt, y: 4pt),
      stroke: (bottom: 0.5pt + rgb("#D9DEE7")),
      table.header(
        [*Имя*],
        [*Тип*],
        [*Описание*],
      ),
      ..attributes.map(a => (
        a.at(0),
        a.at(1),
        a.at(2),
      )).flatten(),
    )
  ]

  #line(length: 100%, stroke: 1.0pt + rgb("#AAB3C2"))
  #v(8pt)
]



/*
Пример использования api_class

#api_class(
  "SProject",
  "class SProject(BaseModel):",
  description: [
    Модель проекта, содержащая основные сведения о проекте и его конфигурации.
  ],
  attributes: (
    ("id", "str", "Уникальный идентификатор проекта"),
    ("name", "str", "Название проекта"),
    ("created_at", "datetime", "Дата и время создания проекта"),
  ),
)
*/



#let pict(path, cap: "", w: auto) = {
  figure(
    image(path, width: w),
    caption: [#cap],
  )
}

// ======================================================================================
// Начало отчета


#set page(numbering: none)

#align(center)[

  #set text(size: 16pt)
  *
  МИНИСТЕРСТВО НАУКИ И ВЫСШЕГО ОБРАЗОВАНИЯ
  РОССИЙСКОЙ ФЕДЕРАЦИИ
  * \

  #v(1cm)
  *
  ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ \
  «МОСКОВСКИЙ АВИАЦИОННЫЙ ИНСТИТУТ
  (НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ)»
  *

  #v(1cm)
  #set text(size: 16pt)
  Институт № 7 \
  «Робототехнические и интеллектуальные системы» \

  Кафедра 703 \
  «Системное проектирование авиакомплексов»

  #v(1cm)
  ОТЧЕТ \
  о курсовой работе по дисциплине\
  «Технологии сетевого взаимодействия»
]

#v(2cm)

#align(right)[
  #box(width: 8cm, inset: 0pt, stroke: none)[
    Разработал: \
    Студент группы М70-506С-22 \
    Лапшин А. А. \ #underline("                           ")

    Принял:\
    Старший преподаватель кафедры 703 \
    Барчев Н. Б. \ #underline("                           ")
  ]
]

#align(bottom)[
  #align(center)[Москва, 2026]
]

#pagebreak()

// ------------------------------------------------------------------------------------
//
#set outline(
  title: [Содержание],
  indent: 1em,
)
#outline()
#pagebreak()

// ------------------------------------------------------------------------------------

= Задание

*Описание предметной области:*  
- Разработать приложение для изменения стиля готового текста с помощью LLM. Приложение
  предназначено для подготовки разных вариантов одного сообщения с сохранением его
  основных фактов и смысла.  
- Пользователь должен вводить исходный текст и выбирать один из заранее заданных
  стилей: деловой, дружелюбный или нейтральный. Приложение должно проверять наличие
  текста и ограничивать его максимальную длину.  
- После обработки приложение должно показывать исходный и переработанный тексты.
  Пользователь должен иметь возможность скопировать результат, исправить исходный текст
  и отправить его на повторную обработку.  
- В базе данных необходимо сохранять исходный текст, выбранный стиль, полученный
  вариант и дату обработки. Пользователь должен иметь возможность просматривать
  историю преобразований и удалять ненужные записи.  
  
*Технические требования:*
- Бэкенд (Backend): API необходимо разработать на Python. Рекомендуется использовать
  FastAPI, Flask или Django REST Framework. Предусмотреть проверку входных данных
  и понятные сообщения об ошибках.  
- База данных (Database): Использовать SQL или NoSQL СУБД на выбор для хранения данных
  и истории работы приложения. Самостоятельно спроектировать структуру хранения
  согласно описанию предметной области.  
- Микросервисы: Реализовать основной сервис, принимающий запросы пользователя и
  сохраняющий историю в БД, и отдельный сервис работы с LLM. Отдельный сервис LLM
  должен принимать исходный текст и выбранный стиль, обращаться к модели и возвращать
  переработанный вариант. Взаимодействие между сервисами организовать по HTTP в
  формате JSON.  
- Взаимодействие с LLM: Допускается API внешнего провайдера или локальная модель с
  HTTP API. Настройки модели и ключ доступа передавать через переменные окружения.
  Ограничить размер входного текста; обрабатывать тайм-аут и ошибку обращения к
  модели.  
- Документация API: Все эндпоинты обоих сервисов должны быть задокументированы.
  Рекомендуется использовать OpenAPI с отображением документации через Swagger UI или
  ReDoc.  
- Фронтенд (Frontend): Реализовать клиентское веб-приложение на технологиях по
  выбору. Оно должно взаимодействовать с основным API, предоставлять формы ввода,
  показывать результат, историю, состояние ожидания и сообщения об ошибках.  
- Контейнеризация: Оба backend-сервиса должны запускаться в отдельных
  Docker-контейнерах через Docker Compose. При использовании серверной СУБД запускать
  её в отдельном контейнере. Данные БД сохранять в Docker volume.

= Псевдокод

#pseudocode-list(title: [Обработать текст])[
  + *ФУНКЦИЯ* обработать\_текст(исходный текст, выбранный стиль, выбранная модель):
    + *ЕСЛИ* исходный текст пуст:
      + *ВЕРНУТЬ* ошибку "Текст не введён"
    + *ЕСЛИ* выбранный стиль не выбран:
      + *ВЕРНУТЬ* ошибку "Стиль не выбран"
    + *ЕСЛИ* выбранная модель не выбрана:
      + *ВЕРНУТЬ* ошибку "Модель не выбрана"
    + *ЕСЛИ* длина исходного текста превышает допустимую:
      + *ВЕРНУТЬ* ошибку "Текст слишком длинный"
    + *ЕСЛИ* количество\_букв(исходный текст) меньше 2:
      + *ВЕРНУТЬ* ошибку "Текст слишком короткий"
    + показать\_состояние\_ожидания()
    + запрос = сформировать\_запрос(исходный текст, выбранный стиль, выбранная модель)
    + ответ = отправить\_запрос(запрос)
    + *ЕСЛИ* ответ невалиден:
      + *ВЕРНУТЬ* ошибку "Не удалось обработать текст"
    + показать\_результат(ответ)
    + сохранить\_в\_историю(исходный текст, ответ, выбранный стиль, ложь)
    + обновить\_интерфейс\_истории()
]

// Добавить модель
#pseudocode-list(title: [Добавить модель])[
  + *ФУНКЦИЯ* добавить\_модель(название, адрес, таймаут):
    + *ЕСЛИ* название пусто:
      + *ВЕРНУТЬ* ошибку "Укажите название модели"
    + *ЕСЛИ* адрес пуст:
      + *ВЕРНУТЬ* ошибку "Укажите адрес API"
    + *ЕСЛИ* таймаут не в допустимом диапазоне:
      + *ВЕРНУТЬ* ошибку "Некорректное значение таймаута"
    + сохранить\_подключение(название, адрес, таймаут)
    + обновить\_список\_моделей()
    + выбрать\_новую\_модель()
]

// Редактировать модель
#pseudocode-list(title: [Редактировать модель])[
  + *ФУНКЦИЯ* редактировать\_модель(старая модель, новое название, новый адрес, новый таймаут):
    + *ЕСЛИ* новое название пусто:
      + *ВЕРНУТЬ* ошибку "Укажите название модели"
    + *ЕСЛИ* новый адрес пуст:
      + *ВЕРНУТЬ* ошибку "Укажите адрес API"
    + *ЕСЛИ* новый таймаут не в допустимом диапазоне:
      + *ВЕРНУТЬ* ошибку "Некорректное значение таймаута"
    + обновить\_подключение(уникальный идентификатор старой модели, новое название, новый адрес, новый таймаут)
    + обновить\_список\_моделей()
]

// Сохранить попытку
#pseudocode-list(title: [Сохранить попытку])[
  + *ФУНКЦИЯ* сохранить\_попытку(исходный текст, результат, стиль, статус черновика):
    + *ЕСЛИ* исходный текст пуст:
      + пропустить
    + *ЕСЛИ* есть активная запись:
      + *ЕСЛИ* есть уникальный идентификатор:
        + обновить\_запись(идентификатор, исходный текст, результат, стиль, статус черновика)
      + *ИНАЧЕ*:
        + создать\_новую\_запись(исходный текст, результат, стиль, статус черновика)
    + *ИНАЧЕ*:
      + создать\_новую\_запись(исходный текст, результат, стиль, статус черновика)
    + обновить\_интерфейс\_истории()
]

// Просмотреть попытку
#pseudocode-list(title: [Просмотреть попытку])[
  + *ФУНКЦИЯ* просмотреть\_попытку(запись):
    + *ЕСЛИ* запись не найдена:
      + пропустить
    + очистить\_текущие\_поля()
    + заполнить\_поле\_исходного\_текста(исходный текст)
    + *ЕСЛИ* искомый текст не пуст:
      + заполнить\_поле\_результата(искомый текст)
    + выбрать\_стиль(стиль)
    + *ЕСЛИ* запись является черновиком:
      + пометить\_как\_черновик()
      + активировать\_редактирование()
    + *ИНАЧЕ*:
      + снять\_метку\_черновика()
    + активировать\_кнопку\_обработки()
]

// Удалить попытку из истории
#pseudocode-list(title: [Удалить попытку из истории])[
  + *ФУНКЦИЯ* удалить\_попытку(идентификатор):
    + *ЕСЛИ* запись не найдена:
      + пропустить
    + запросить\_подтверждение()
    + *ЕСЛИ* подтверждено:
      + удалить\_запись(идентификатор)
      + обновить\_интерфейс\_истории()
]

// Удалить группу истории
#pseudocode-list(title: [Удалить группу истории])[
  + *ФУНКЦИЯ* удалить\_группу\_истории(группа):
    + записи группы = найти\_записи\_по\_группе(группа)
    + *ЕСЛИ* записи группы пусты:
      + пропустить
    + запросить\_подтверждение()
    + *ЕСЛИ* подтверждено:
      + даты для удаления = собрать\_уникальные\_даты(записи группы)
      + *ДЛЯ* каждой даты из дат для удаления:
        + удалить\_записи\_за\_дату(дата)
      + обновить\_интерфейс\_истории()
]

// Очистить историю
#pseudocode-list(title: [Очистить историю])[
  + *ФУНКЦИЯ* очистить\_историю():
    + запросить\_подтверждение()
    + *ЕСЛИ* подтверждено:
      + удалить\_все\_записи()
      + очистить\_список\_истории()
      + обновить\_интерфейс\_истории()
]

// Найти попытку
#pseudocode-list(title: [Найти попытку])[
  + *ФУНКЦИЯ* найти\_попытку(поисковый запрос):
    + *ЕСЛИ* поисковый запрос пуст:
      + показать\_все\_записи()
      + вернуть
    + отфильтрованные = \[\]
    + *ДЛЯ* каждой записи из истории:
      + *ЕСЛИ* исходный текст содержит поисковый запрос *ИЛИ* искомый текст содержит поисковый запрос:
        + добавить(отфильтрованные, запись)
    + показать(отфильтрованные)
]

// Обновить состояние кнопки "Обработать"
#pseudocode-list(title: [Обновить состояние кнопки "Обработать"])[
  + *ФУНКЦИЯ* обновить\_состояние\_кнопки\_обработки():
    + *ЕСЛИ* текст пуст *ИЛИ* стиль не выбран *ИЛИ* модель не выбрана *ИЛИ* текст превышает лимит:
      + заблокировать\_кнопку()
    + *ИНАЧЕ*:
      + разблокировать\_кнопку()
]

// Скопировать результат обработки
#pseudocode-list(list: [Скопировать результат обработки])[
  + *ФУНКЦИЯ* скопировать\_результат():
    + *ЕСЛИ* результат не пуст:
      + поместить\_в\_буфер\_обмена(результат)
      + показать\_уведомление("Скопировано")
]

// Инициализировать интерфейс
#pseudocode-list(title: [Инициализировать интерфейс])[
  + *ФУНКЦИЯ* инициализировать\_интерфейс():
    + загрузить\_стили()
    + загрузить\_модели()
    + загрузить\_историю()
    + загрузить\_максимальную\_длину\_исходного\_текста()
    + *ЕСЛИ* стили не пусты:
      + выбрать\_первый\_стиль()
    + *ЕСЛИ* модели не пусты:
      + выбрать\_первую\_модель()
    + обновить\_состояние\_кнопки\_обработки()
]

= Сведения о программной реализации

== Язык программирования и среда разработки

*Языки программирования:* 
- Python 3.12 
- TypeScript

*Среда разработки:* 

- *Редактор кода:* 
  - NeoVim v0.12.7

- *Пакетные менеджеры:*
  - uv (Using CPython 3.13.11)
  - npm 12.2.3

- *Линтеры:*
  - pyright
  - tsserver
  - ruff
  - eslint

- *Фреймворки:*
  - FastAPI
  - React

== Описание входных и выходных данных

*Входные данные:*
- ввод пользователя с клавиатуры;
- взаимодействие с графическими примитивами;
- HTTP запросы;
- переменные окружения.

*Выходные данные:*
- сгенерированная последовательность токенов в результате работы большой языковой
  модели;
- диагностические сообщения;
- анимированная индикация действий пользователя в графическом интерфейсе.

== Программный интерфейс


=== Модуль shared/schemas

Общие Pydantic-схемы для обоих сервисов. Типы #raw("NonEmptyStr", lang: "python"),
#raw("HttpUrl", lang: "python") и #raw("TimeOut", lang: "python") — пользовательские
аннотации, определённые в модуле shared/src/shared/types.py.

#api_class(
  "TextGenerate",
  "class TextGenerate(BaseModel):",
  description: [
    Схема запроса на генерацию текста.
  ],
  attributes: (
    ("raw_text", "NonEmptyStr", "Исходный текст"),
    ("style", "NonEmptyStr", "Название стиля"),
    ("style_description", "NonEmptyStr", "Описание стиля"),
    ("base_url", "HttpUrl", "Базовый URL модели"),
    ("model_name", "NonEmptyStr", "Название модели"),
    ("timeout", "TimeOut", "Таймаут запроса"),
  ),
)



=== Модуль core/client

Создание клиента LLM-сервиса, выполнение HTTP-запросов.

#api_class(
  "LLMClient",
  "class LLMClient:",
  description: [
    Клиент LLM-сервиса.
  ],
  attributes: (
    ("client", "httpx.AsyncClient", "Экземпляр асинхронного HTTP-клиента"),
  ),
)

#api_method(
  "generate",
  "generate(payload: TextGenerate) -> str",
  description: [
    Выполнить запрос для обработки текста.
  ],
  params: (
    ("payload", "TextGenerate", "Тело запроса"),
  ),
  returns: ("str", "Искомый текст"),
)

=== Модуль core/config

Конфигурация приложения через переменные окружения. Единственный экземпляр
настроек — `settings` — создаётся на уровне модуля.

#api_class(
  "Settings",
  "class Settings(BaseSettings):",
  description: [
    Настройки приложения.
  ],
  attributes: (
    ("database_url", "str", "URL подключения к БД"),
    ("base_url", "str", "Базовый URL LLM-сервиса"),
    ("max_text_length", "int", "Максимальная допустимая длина входного текста"),
    ("max_history_entries", "int", "Максимальное количество записей в истории"),
    ("allowed_origins", "list[str]", "Список разрешённых CORS-источников"),
  ),
)

=== Модуль core/database

Модели SQLAlchemy для истории преобразований, стилей и подключений моделей.

#api_class(
  "Base",
  "class Base:",
  description: [
    Базовый класс для всех моделей SQLAlchemy.
  ],
)

#api_class(
  "History",
  "class History(Base):",
  description: [
    Запись истории преобразований текста.
  ],
  attributes: (
    ("id", "int", "Уникальный идентификатор записи"),
    ("raw_text", "str", "Исходный текст"),
    ("processed_text", "str | None", "Переработанный текст (может быть пустым для черновиков)"),
    ("style", "str", "Название стиля преобразования"),
    ("date", "datetime", "Дата и время создания записи"),
    ("draft", "bool", "Флаг черновика"),
  ),
)

#api_class(
  "Styles",
  "class Styles(Base):",
  description: [
    Доступный стиль преобразования текста.
  ],
  attributes: (
    ("style", "str", "Название стиля"),
    ("description", "str | None", "Описание стиля"),
  ),
)

#api_class(
  "Models",
  "class Models(Base):",
  description: [
    Подключение к LLM-модели.
  ],
  attributes: (
    ("id", "int", "Уникальный идентификатор подключения"),
    ("model_name", "str", "Название модели"),
    ("base_url", "str", "URL LLM-сервиса"),
    ("timeout", "int", "Таймаут в секундах"),
  ),
)

=== Модуль core/deps

Зависимости FastAPI для инъекции сессии БД и LLM-клиента.

#api_method(
  "get_llm_client",
  "get_llm_client(request: Request) -> AsyncClient",
  description: [
    Получить HTTP-клиент LLM-сервиса из состояния приложения.
  ],
  params: (
    ("request", "Request", "Запрос FastAPI"),
  ),
  returns: ("AsyncClient", "Экземпляр httpx.AsyncClient"),
)

#api_method(
  "get_session",
  "get_session(request: Request) -> AsyncGenerator[AsyncSession, None]",
  description: [
    Получить и закрыть сессию БД на каждый запрос.
  ],
  params: (
    ("request", "Request", "Запрос FastAPI"),
  ),
  returns: ("AsyncGenerator[AsyncSession, None]", "Асинхронная сессия SQLAlchemy"),
)

=== Модуль core/repository

Реализация работы с данными.

#api_class(
  "Repository",
  "class Repository:",
  description: [
    Репозиторий для работы с базой данных.
  ],
  attributes: (
    ("session", "AsyncSession", "Асинхронная сессия SQLAlchemy для выполнения запросов"),
  ),
)

#api_method(
  "add_to_history",
  "add_to_history(entry: HistoryEntryCreate) -> int",
  description: [
    Добавить запись в историю.
  ],
  params: (
    ("entry", "HistoryEntryCreate", "Данные новой записи истории"),
  ),
  returns: ("int", "Идентификатор созданной записи"),
  errors: (
    (none, "HistoryIsFull", "Достигнут лимит записей истории"),
  ),
)

#api_method(
  "get_history",
  "get_history(limit: int, offset: int) -> list[HistoryEntryGet]",
  description: [
    Получить записи истории с пагинацией.
  ],
  params: (
    ("limit", "int", "Максимальное количество записей"),
    ("offset", "int", "Смещение от начала списка"),
  ),
  returns: ("list[HistoryEntryGet]", "Список записей истории"),
)

#api_method(
  "update_draft",
  "update_draft(changes: DraftUpdate) -> None",
  description: [
    Обновить черновик записи истории.
  ],
  params: (
    ("changes", "DraftUpdate", "Изменения для черновика"),
  ),
  errors: (
    (none, "HistoryEntryNotFound", "Запись истории не найдена"),
  ),
)

#api_method(
  "delete_history_entry",
  "delete_history_entry(entry_id: int) -> HistoryEntryGet",
  description: [
    Удалить запись истории.
  ],
  params: (
    ("entry_id", "int", "Идентификатор записи истории"),
  ),
  returns: ("HistoryEntryGet", "Удалённая запись истории"),
  errors: (
    (none, "HistoryEntryNotFound", "Запись истории не найдена"),
  ),
)

#api_method(
  "delete_history_entries_by_date",
  "delete_history_entries_by_date(day: date) -> int",
  description: [
    Удалить записи истории за указанный день.
  ],
  params: (
    ("day", "date", "День, за который нужно удалить записи"),
  ),
  returns: ("int", "Количество удалённых записей"),
)

#api_method(
  "delete_drafts",
  "delete_drafts() -> int",
  description: [
    Удалить все черновики из истории.
  ],
  returns: ("int", "Количество удалённых записей"),
)

#api_method(
  "clear_history",
  "clear_history() -> int",
  description: [
    Очистить всю историю.
  ],
  returns: ("int", "Количество удалённых записей"),
)

#api_method(
  "get_styles",
  "get_styles() -> list[StyleEntryGet]",
  description: [
    Получить все стили.
  ],
  returns: ("list[StyleEntryGet]", "Список стилей"),
)

#api_method(
  "get_style",
  "get_style(style_name: str) -> StyleEntryGet",
  description: [
    Получить стиль по имени.
  ],
  params: (
    ("style_name", "str", "Название стиля"),
  ),
  returns: ("StyleEntryGet", "Найденный стиль"),
  errors: (
    (none, "StyleNotFound", "Стиль не найден"),
  ),
)

#api_method(
  "add_model_connection",
  "add_model_connection(con: ModelConnectionCreate) -> int",
  description: [
    Добавить подключение к модели.
  ],
  params: (
    ("con", "ModelConnectionCreate", "Данные нового подключения к модели"),
  ),
  returns: ("int", "Идентификатор созданного подключения"),
)

#api_method(
  "get_model_connections",
  "get_model_connections() -> list[ModelConnectionGet]",
  description: [
    Получить все подключения к моделям.
  ],
  returns: ("list[ModelConnectionGet]", "Список подключений к моделям"),
)

#api_method(
  "get_model_connection",
  "get_model_connection(model_conn_id: int) -> ModelConnectionGet",
  description: [
    Получить подключение к модели по идентификатору.
  ],
  params: (
    ("model_conn_id", "int", "Идентификатор подключения"),
  ),
  returns: ("ModelConnectionGet", "Найденное подключение к модели"),
)

#api_method(
  "update_model_connection",
  "update_model_connection(changes: ModelConnectionUpdate) -> None",
  description: [
    Обновить подключение к модели.
  ],
  params: (
    ("changes", "ModelConnectionUpdate", "Изменения для подключения к модели"),
  ),
  errors: (
    (none, "ModelConnectionNotFound", "Подключение не найдено"),
  ),
)

#api_method(
  "delete_model_connection",
  "delete_model_connection(entry_id: int) -> ModelConnectionGet",
  description: [
    Удалить подключение к модели.
  ],
  params: (
    ("entry_id", "int", "Идентификатор подключения"),
  ),
  returns: ("ModelConnectionGet", "Удалённое подключение к модели"),
  errors: (
    (none, "ModelConnectionNotFound", "Подключение не найдено"),
  ),
)

=== Модуль core/router

Роутер основного сервиса. Зависимости сессии БД и LLM-клиента внедряются
через механизм Depends.

#api_method(
  "process",
  "process(payload: TextProcess, session: AsyncSession, llm_client: LLMClient) -> str",
  description: [
    Переработать текст в выбранном стиле через LLM-сервис.
  ],
  params: (
    ("payload", "TextProcess", "Исходный текст, id подключения модели и стиль"),
    ("session", "AsyncSession", "Сессия БД"),
    ("llm_client", "LLMClient", "HTTP-клиент LLM-сервиса"),
  ),
  returns: ("str", "Переработанный текст"),
)

#api_method(
  "add_to_history",
  "add_to_history(entry: HistoryEntryCreate, session: AsyncSession) -> int",
  description: [
    Добавить запись в историю преобразований.
  ],
  params: (
    ("entry", "HistoryEntryCreate", "Исходный текст, стиль, результат, дата"),
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("int", "id созданной записи истории"),
)

#api_method(
  "get_history",
  "get_history(limit: int = 1000, offset: int = 0, session: AsyncSession) -> list[HistoryEntryGet]",
  description: [
    Получить историю преобразований с пагинацией.
  ],
  params: (
    ("limit", "int", "Максимум записей, по умолчанию 1000"),
    ("offset", "int", "Смещение, по умолчанию 0"),
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("list[HistoryEntryGet]", "Список записей истории"),
)

#api_method(
  "update_draft",
  "update_draft(changes: DraftUpdate, session: AsyncSession) -> None",
  description: [
    Обновить черновик записи истории.
  ],
  params: (
    ("changes", "DraftUpdate", "id записи и новые значения полей черновика"),
    ("session", "AsyncSession", "Сессия БД"),
  ),
)

#api_method(
  "delete_history_entry",
  "delete_history_entry(entry_id: int, session: AsyncSession) -> HistoryEntryGet",
  description: [
    Удалить одну запись истории по id.
  ],
  params: (
    ("entry_id", "int", "Положительный id записи"),
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("HistoryEntryGet", "Удалённая запись"),
)

#api_method(
  "delete_history_entry_by_date",
  "delete_history_entry_by_date(day: date, session: AsyncSession) -> int",
  description: [
    Удалить записи истории за указанную дату.
  ],
  params: (
    ("day", "date", "Дата в query-параметре"),
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("int", "Количество удалённых записей за эту дату"),
)

#api_method(
  "delete_drafts",
  "delete_drafts(session: AsyncSession) -> int",
  description: [
    Удалить все черновики из истории.
  ],
  params: (
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("int", "Количество удалённых черновиков"),
)

#api_method(
  "clear_history",
  "clear_history(session: AsyncSession) -> int",
  description: [
    Очистить всю историю преобразований.
  ],
  params: (
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("int", "Количество удалённых записей"),
)

#api_method(
  "get_styles",
  "get_styles(session: AsyncSession) -> list[StyleEntryGet]",
  description: [
    Получить список доступных стилей.
  ],
  params: (
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("list[StyleEntryGet]", "Стили"),
)

#api_method(
  "get_max_context",
  "get_max_context() -> int",
  description: [
    Вернуть максимально допустимую длину входного текста.
  ],
  returns: ("int", "Максимальная длина текста из настроек приложения"),
)

#api_method(
  "health",
  "health() -> dict",
  description: [
    Проверка работоспособности сервиса (health-check).
  ],
  returns: ("dict", "Словарь {\"status\": \"ok\"} при успешном ответе"),
)

#api_method(
  "add_model_connection",
  "add_model_connection(con: ModelConnectionCreate, session: AsyncSession) -> int",
  description: [
    Добавить подключение к LLM-модели.
  ],
  params: (
    ("con", "ModelConnectionCreate", "Параметры подключения к модели"),
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("int", "id созданного подключения"),
)

#api_method(
  "get_model_connections",
  "get_model_connections(session: AsyncSession) -> list[ModelConnectionGet]",
  description: [
    Получить список подключений к LLM-моделям.
  ],
  params: (
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("list[ModelConnectionGet]", "Сохранённые подключения моделей"),
)

#api_method(
  "update_model_connection",
  "update_model_connection(changes: ModelConnectionUpdate, session: AsyncSession) -> None",
  description: [
    Обновить настройки подключения к LLM-модели.
  ],
  params: (
    ("changes", "ModelConnectionUpdate", "id подключения и новые значения полей"),
    ("session", "AsyncSession", "Сессия БД"),
  ),
)

#api_method(
  "delete_model_connection",
  "delete_model_connection(entry_id: int, session: AsyncSession) -> ModelConnectionGet",
  description: [
    Удалить подключение к LLM-модели по id.
  ],
  params: (
    ("entry_id", "int", "Положительный id подключения (path-параметр)"),
    ("session", "AsyncSession", "Сессия БД"),
  ),
  returns: ("ModelConnectionGet", "Удалённое подключение"),
)

=== Модуль core/schemas

Pydantic-схемы сервиса core. Типы #raw("NonEmptyStr", lang: "python") и
#raw("TimeOut", lang: "python") — пользовательские аннотации, определённые
в этом же модуле.

#api_class(
  "TextProcess",
  "class TextProcess(BaseModel):",
  description: [
    Схема исходных данных для генерации текста.
  ],
  attributes: (
    ("raw_text", "NonEmptyStr", "Исходный текст"),
    ("style", "NonEmptyStr", "Название стиля генерируемого текста"),
    ("model_connection_id", "int", "Уникальный идентификатор модели в БД"),
  ),
)

#api_class(
  "HistoryEntryCreate",
  "class HistoryEntryCreate(BaseModel):",
  description: [
    Схема создания записи в истории.
  ],
  attributes: (
    ("raw_text", "NonEmptyStr", "Исходный текст"),
    ("processed_text", "NonEmptyStr | None", "Сгенерированный текст"),
    ("style", "NonEmptyStr", "Название стиля сгенерированного текста"),
    ("draft", "bool", "Флаг, описывающий, является ли запись черновиком"),
  ),
)

#api_class(
  "HistoryEntryGet",
  "class HistoryEntryGet(BaseModel):",
  description: [
    Схема записи в истории.
  ],
  attributes: (
    ("id", "int", "Идентификатор записи"),
    ("raw_text", "str", "Исходный текст"),
    ("processed_text", "str | None", "Сгенерированный текст"),
    ("style", "str", "Название стиля"),
    ("draft", "bool", "Флаг черновика"),
    ("date", "datetime", "Дата создания записи"),
  ),
)

#api_class(
  "DraftUpdate",
  "class DraftUpdate(BaseModel):",
  description: [
    Схема обновления черновика записи истории.
  ],
  attributes: (
    ("id", "PositiveInt", "Идентификатор записи"),
    ("processed_text", "NonEmptyStr | None", "Сгенерированный текст"),
    ("raw_text", "NonEmptyStr | None", "Исходный текст"),
    ("style", "NonEmptyStr | None", "Название стиля"),
  ),
)

#api_class(
  "ModelConnectionCreate",
  "class ModelConnectionCreate(BaseModel):",
  description: [
    Схема создания подключения к модели.
  ],
  attributes: (
    ("model_name", "NonEmptyStr", "Название модели"),
    ("base_url", "HttpUrl", "Базовый URL модели"),
    ("timeout", "TimeOut", "Таймаут запроса"),
  ),
)

#api_class(
  "ModelConnectionUpdate",
  "class ModelConnectionUpdate(BaseModel):",
  description: [
    Схема обновления подключения к модели.
  ],
  attributes: (
    ("id", "int", "Идентификатор подключения"),
    ("model_name", "NonEmptyStr | None", "Название модели"),
    ("base_url", "HttpUrl | None", "Базовый URL модели"),
    ("timeout", "TimeOut | None", "Таймаут запроса"),
  ),
)

#api_class(
  "ModelConnectionGet",
  "class ModelConnectionGet(BaseModel):",
  description: [
    Схема подключения к модели.
  ],
  attributes: (
    ("id", "int", "Идентификатор подключения"),
    ("model_name", "str", "Название модели"),
    ("base_url", "HttpUrl", "Базовый URL модели"),
    ("timeout", "int", "Таймаут запроса"),
  ),
)

#api_class(
  "StyleEntryGet",
  "class StyleEntryGet(BaseModel):",
  description: [
    Схема стиля.
  ],
  attributes: (
    ("style", "str", "Название стиля"),
    ("description", "str", "Описание стиля"),
  ),
)

=== Модуль core/seed

Заполнение таблиц записями по умолчанию.

#api_method(
  "seed_styles",
  "seed_styles(session: AsyncSession) -> None",
  description: [
    Заполнить таблицу стилями по умолчанию.
  ],
  params: (
    ("session", "AsyncSession", "Экземпляр асинхронной сессии"),
  ),
)



=== Модуль llm/router

Роутер LLM-сервиса. На уровне модуля импортируется константа `SYSTEM_PROMPT`,
используемая при формировании запроса к модели.

#api_method(
  "health",
  "health() -> dict",
  returns: ("dict", "Словарь {\"status\": \"ok\"} при успешном ответе"),
  description: [
    Проверка работоспособности LLM-сервиса.
  ],
)

#api_method(
  "generate",
  "generate(payload: TextGenerate) -> str",
  params: (
    ("payload", "TextGenerate", "Исходные данные для обработки"),
  ),
  returns: ("str", "Переработанный текст, сгенерированный моделью"),
  description: [
    Переработать текст в заданном стиле через модель.
  ],
)

=== Модуль llm/schemas

Pydantic-схемы сервиса llm. Тип `NonEmptyStr` — пользовательская аннотация,
определённая в модуле shared (shared/src/shared/types.py).

#api_class(
  "OllamaGenerateRequest",
  "class OllamaGenerateRequest(BaseModel):",
  description: [
    Схема запроса для генерации текста.
  ],
  attributes: (
    ("model", "NonEmptyStr", "Название модели"),
    ("prompt", "NonEmptyStr", "Промпт"),
    ("stream", "bool", "Флаг стриминга"),
    ("options", "dict | None", "Дополнительные необязательные параметры работы модели"),
  ),
)

#api_class(
  "OllamaGenerateResponse",
  "class OllamaGenerateResponse(BaseModel):",
  description: [
    Схема ответа модели.
  ],
  attributes: (
    ("model", "str", "Название модели"),
    ("created_at", "str", "Время генерации в формате ISO 8601"),
    ("response", "NonEmptyStr", "Сгенерированный текст"),
    ("done", "bool", "Флаг завершения генерации"),
    ("done_reason", "str | None", "Причина остановки генерации"),
    ("total_duration", "int | None", "Общее время генерации в наносекундах"),
    ("load_duration", "int | None", "Время загрузки модели в наносекундах"),
    ("prompt_eval_count", "int | None", "Количество токенов во входном промпте"),
    ("prompt_eval_duration", "int | None", "Время оценки промпта в наносекундах"),
    ("eval_count", "int | None", "Количество сгенерированных токенов"),
    ("eval_duration", "int | None", "Время генерации токенов в наносекундах"),
  ),
)


= Инструкция пользователя

#pict("assets/ui.svg")

== Начало работы

Перед началом работы необходимо добавить хотя бы одну модель (см. пункт "Как 
добавить модель"). Также необходимо убедиться, что на устройстве установлен
сервис для инфиренса моделей, Ollama. Проверьте, что для Ollama доступна хотя бы
одна генеративная модель. URL приложения должен входить в список адресов, 
которые прослушивает сервер Ollama.

== Как добавить модель

1. Чтобы добавить модель кликните по триггеру выпадающего списка (*4*). В открывшемся 
   списке выберите "+ Добавить модель". 

2. Откроется форма. Вам нужно ввести название модели, URL модели и настроить 
   таймаут.

3. После ввода нажмите "Сохранить".

#warning[
  1. Название модели в форме должно полностью совпадать с названием модели в 
     выводе 
     ```bash
     ollama list
     ```
  2. Если вы запустили приложение с помощью Docker, URL модели должен иметь 
     соответствующий формат, например:
     ```URL
     http://host.docker.internal:11434
     ```
]

== Как изменить модель

1. Нажмите на триггер выпадающего списка (*4*). 

2. Выберите нужную модель из списка.

3. Нажмите на карандаш (*6*). Откроется форма. 

4. Измените поля. Нажмите "Сохранить".

== Как удалить модель

1. Нажмите на триггер выпадающего списка (*4*). 

2. Выберите нужную модель из списка.

3. Нажмите на корзину (*5*).

4. Подтвердите действие в открывшемся диалоге.

== Как обработать текст

1. Введите текст в поле "Исходный текст" (*10*). Следите за индикатором символов,
чтобы объем вводимого текста не превышал максимально допустимое количество
символов.

2. Выберите модель в выпадающем списке (*4*).

3. Выберите стиль текста (*13*).

4. Нажмите на кнопку "Обработать". Дождитесь завершения обработки. Этот процесс
   может занимать разное время в зависимости от нагрузки на устройство и 
   объема текста.

5. По завершении обработки искомый текст появится в поле (*12*).

6. Вы можете скопировать искомый текст, нажав на кнопку "Скопировать" (*11*).

7. Запись сохранится в историю (*8*). 

#note[
Вы всегда сможете вернуться к попытке, отредактировать исходный текст и
обработать заново. В этом случае старая запись останется без изменений,
создастся новая. Для этого кликните на нужную попытку в панели истории (*8*).

Если Вы начали вводить новый текст, но по какой-то причине не смогли завершить
обработку, запись сохранится, как черновик и обозначена карандашом. Вы сможете
вернуться к ней позже и завершить обработку.

Если Вы закончили работать со старым текстом, Вы можете создать новую попытку с
нуля, нажав на кнопку "Новый текст" (*3*).
]

== Как удалить попытку из истории

1. В панели истории (*8*) выбери нужную запись, нажмите на ":" в правой части
   элемента.

2. Вы увидите кнопку "Удалить". Нажмите на нее и подтвердите действие в 
   открывшмся диалоге.

== Как очистить историю

1. Нажмите на значок ":" (*2*) правее от "История". 

2. Подтвердите действие в открывшемся диалоге.

== Группы истории

Попытки в истории объединяются в три группы:
  - "Сегодня"
  - "Вчера"
  - "Предыдущие"

Вы можете удалить все записи в рамках каждой группы отдельно. 

1. Для этого нажмите на значок ":" правее от названия группы,
   далее нажмите на "Удалить".

2. Подтвердите действие в открывшемся диалоге.

== Поиск попытки

Вы можете найти нужные Вам попытки по совпадению в исходном тексте и в искомом.
Для этого введите текст в поле поиска (*1*).

== Как сменить цветовую тему

Нажмите на кнопку в виде месяца/солнца (*7*).

= Листинг


== shared

=== shared/src/shared/schemas.py
#listing("shared/src/shared/schemas.py")

=== shared/src/shared/types.py
#listing("shared/src/shared/types.py")


== core

=== core/config.py
#listing("core/config.py")

=== core/errors.py
#listing("core/errors.py")

=== core/seed.py
#listing("core/seed.py")

=== core/deps.py
#listing("core/deps.py")

=== core/main.py
#listing("core/main.py")

=== core/schemas.py
#listing("core/schemas.py")

=== core/database.py
#listing("core/database.py")

=== core/client.py
#listing("core/client.py")

=== core/router.py
#listing("core/client.py")

=== core/repository.py
#listing("core/repository.py")

=== core/Dockerfile
#listing("core/Dockerfile")


== llm

=== llm/errors.py
#listing("llm/errors.py")

=== llm/main.py
#listing("llm/main.py")

=== llm/schemas.py
#listing("llm/schemas.py")

=== llm/router.py
#listing("llm/router.py")

=== llm/Dockerfile
#listing("llm/Dockerfile")


== docker-compose.yml
#listing("docker-compose.yml")


== UI

=== frontend/src/App.tsx
#listing("frontend/src/App.tsx")

=== frontend/src/api/api.tsx
#listing("frontend/src/api/api.ts")

=== frontend/src/components/app-sidebar.tsx
#listing("frontend/src/components/app-sidebar.tsx")

=== frontend/src/components/history-item.tsx
#listing("frontend/src/components/history-item.tsx")

=== frontend/src/components/text-editor.tsx
#listing("frontend/src/components/text-editor.tsx")

=== frontend/src/components/theme-provider.tsx
#listing("frontend/src/components/theme-provider.tsx")

= Тестирование

== Добавление модели

*Ожидаемое поведение*\
Выбор пункта "+ Добаить модель" в выпадающем списке моделей
откроет соответствующую форму. После заполнения формы и сохранения 
в списке моделей появится новая и будет выбрана автоматически.
В логе контейнера появится корректный запрос.

#pict("assets/img/create_new_model.png")
#pict("assets/img/create_new_model_result.png")

Фрагмент лога контейнера:\
```bash
core-1  | INFO:     172.19.0.1:59786 - "POST /models/add HTTP/1.1" 200 OK
```

*Фактическое поведение*
Совпало с ожидаемым.

== Редактирование модели

*Ожидаемое поведение*\
Нажатие на кнопку с иконкой в виде карандаша откроет форму редактирования
выбранной модели. После редактирования и сохранения настроек соединения
изменения будут сразу применены, клиентским приложением будет отправлен 
соответствующий запрос.

#pict("assets/img/model_before_changes.png")
#pict("assets/img/model_changes_form_before.png")
#pict("assets/img/model_changes_form_after.png")
#pict("assets/img/model_after_changes.png")

Фрагмент лога контейнера:\
```bash
core-1  | INFO:     172.19.0.1:56250 - "PATCH /models/update HTTP/1.1" 200 OK
```

*Фактическое поведение*\
Совпало с ожидаемым.

== Удаление модели

*Ожидаемое поведение*\
После нажатия на кнопку с иконкой в виде корзины появится диалог для
подтверждения удаления выбранной модели. После подтверждения удаления
изменения применятся моментально. Клиентским приложением будет отправлен 
соответствующий запрос, модель пропадет из меню.

#pict("assets/img/model_before_changes.png")
#pict("assets/img/delete_model_dialog.png")
#pict("assets/img/model_menu_after_delete.png")

Фрагмент лога контейнера:\
```bash
core-1  | INFO:     172.19.0.1:45056 - "DELETE /models/delete/entry/1 HTTP/1.1" 200 OK
```

*Фактическое поведение*\
Совпало с ожидаемым.

== Обработка текста

*Ожидаемое поведение*\
После ввода исходного текста и активации обработки текста кнопка "Обработать"
будет деактивирована, пользователь сможет наблюдать анимацию, пока текст 
обрабатывается. Кнопки сайдбара также будут деактивированы. После обработки
в поле "Результат" появится искомый текст, а в истории появится соответствующая
запись.

#pict("assets/img/input_text.png")
#pict("assets/img/processing.png")
#pict("assets/img/processed.png")

```bash
core-1  | INFO:     172.19.0.1:34744 - "OPTIONS /process HTTP/1.1" 200 OK
core-1  | INFO:     172.19.0.1:34744 - "POST /process HTTP/1.1" 200 OK
core-1  | INFO:     172.19.0.1:34744 - "OPTIONS /history/add HTTP/1.1" 200 OK
core-1  | INFO:     172.19.0.1:34744 - "POST /history/add HTTP/1.1" 200 OK
core-1  | INFO:     172.19.0.1:34744 - "OPTIONS /history?limit=1000&offset=0 HTTP/1.1" 200 OK
core-1  | INFO:     172.19.0.1:34744 - "GET /history?limit=1000&offset=0 HTTP/1.1" 200 OK
```

*Фактическое поведение*\
Совпало с ожидаемым.

// == Обработка бессмысленного текста
// == Валидация ввода

== Просмотр попыток

*Ожидаемое поведение*\
После нажатия на запись в истории ее содержимое появится в редакторе, а 
селектор стиля установится в значение соответствующее стилю просматриваемой
попытки.

#pict("assets/img/choose_history_item.png")
#pict("assets/img/processed.png")

*Фактическое поведение*\
Совпало с ожидаемым.

== Повторная обработка

*Ожидаемое поведение*\
После выбора попытки в сайдбаре и повторной обработки в истории создастся 
новая запись, а пользователь увидит в поле "Результат" новый текст. Старая 
попытка останется без изменений.

#pict("assets/img/choose_history_item.png")
#pict("assets/img/processed.png")
#pict("assets/img/processed_again.png")

*Фактическое поведение*\
Совпало с ожидаемым.

// == Создание черновика
// == Завершение черновика

== Поиск попытки

*Ожидаемое поведение*\
После ввода текста в поле поиска в сайдбаре останутся только те попытки, в 
тексте которых окажутся совпадения. Поиск должен быть регистро независимый и 
осуществляться как по исходному, так и по искомому тексту. Если совпадений не
окажется, пользователь увидит соответствующее сообщение в сайдбаре.

#pict("assets/img/before_typing.png", w: 200pt)
#pict("assets/img/before_typing.png", w: 200pt)
#pict("assets/img/no_matchings.png", w: 200pt)
#pict("assets/img/matchings.png", w: 200pt)
#pict("assets/img/matchings_in_result.png")

*Фактическое поведение*\
Совпало с ожидаемым.

== Удаление попытки

*Ожидаемое поведение*\
После нажатия на кнопку в виде ":" в элементе истории откроется кнопка
"Удалить". После нажатия на нее появится диалог подтверждения удаления.
После подтверждения запись пропадет из сайдбара, клиентское приложение 
выполнит соответствующий запрос.

#pict("assets/img/choose_history_item.png")
#pict("assets/img/deleting.png")
#pict("assets/img/accept_deleting.png")

Фрагмент лога контейнера:\
```bash
core-1  | INFO:     172.19.0.1:60888 - "DELETE /history/delete/entry/6 HTTP/1.1" 200 OK
```

*Фактическое поведение*\
Совпало с ожидаемым.

== Удаление группы истории

*Ожидаемое поведение*\
После нажатия на кнопку в виде ":", соответствующей выбранной группе, откроется
кнопка "Удалить группу". После нажатия на нее появится диалог подтверждения удаления.
После подтверждения все элементы группы исчезнут из сайдбара.

#pict("assets/img/choose_group.png")
#pict("assets/img/delete_group.png")
#pict("assets/img/deleted_group.png", w: 200pt)

```bash
core-1  | INFO:     172.19.0.1:49986 - "DELETE /history/delete/by_date?day=2026-12-16 HTTP/1.1" 200 OK
```

*Фактическое поведение*\
Совпало с ожидаемым.

== Очистка истории

*Ожидаемое поведение*\
После нажания на кнопку в виде ":" в верхней части сайдбара откроется кнопка
"Очистить историю". После нажатия на нее появится диалог подтверждения 
очистки истории. После подтверждения все записи в истории будут удалены.

#pict("assets/img/choose_clear_history.png")
#pict("assets/img/clear_history.png")
#pict("assets/img/history_cleared.png", w: 200pt)

```bash
core-1  | INFO:     172.19.0.1:42690 - "DELETE /history/delete/all HTTP/1.1" 200 OK
```

*Фактическое поведение*\
Совпало с ожидаемым.
