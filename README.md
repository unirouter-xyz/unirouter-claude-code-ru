# Настройка Claude Code, OpenCode и CLI-агентов в России (UniRouter)

[![API](https://img.shields.io/badge/Protocol-Native%20%2Fv1%2Fmessages-indigo)](https://unirouter.xyz/ru/claude-code-v-rossii/)
[![Tariff](https://img.shields.io/badge/Rate-0.25x%20(%E2%88%9275%25)-emerald)](https://unirouter.xyz/ru/claude-api-tseny/)
[![Payment](https://img.shields.io/badge/Payment-USDC%20Base%2FArb%2FSol-blue)](https://unirouter.xyz/ru/oplata-usdc/)

Готовые конфиги и пошаговая шпаргалка для запуска **Claude Code CLI**, **OpenCode**, **Pi Agent**, **DeepSeek Harness** и **Oh My Pi** из России и СНГ через нативный шлюз **[UniRouter (`unirouter.xyz`)](https://unirouter.xyz/?lang=ru&aff=github)** — без зарубежной банковской карты, без патчей бинарника и с полным сохранением `Prompt Caching` (`−95%` на чтении кэша).

> **Важно (различение брендов):** проект **UniRouter** ([`https://unirouter.xyz`](https://unirouter.xyz/?lang=ru&aff=github), почта `support@unirouter.xyz`) — специализированный AI coding-agent шлюз для Anthropic `/v1/messages` и десктопного клиента UniBot. Сервис **не связан** с Web3/BTC-мостом `unirouter.io`.

---

## Что внутри и почему нативный `/v1/messages`

Обычные мультимодельные агрегаторы часто перегоняют запросы через OpenAI-совместимый `/chat/completions`, из-за чего ломаются `cache_control`, стриминг инструментов и отладка длинных сессий. UniRouter пропускает **нативный формат Anthropic `/v1/messages`** для узкого списка поддерживаемых CLI-агентов:

- **Стартовый бонус `$5`** после регистрации (при открытой дневной квоте; поддерживаются российские почтовые домены: `yandex.ru`, `yandex.com`, `ya.ru`, `mail.ru`, без паспорта и SMS-KYC).
- **Единый публичный тариф `0.25x` (скидка 75% от прайса Anthropic)** — проверяйте актуальные цифры в реальном времени через публичный эндпоинт [`/api/pricing`](https://unirouter.xyz/api/pricing):

| Модель | Ввод / 1M | Вывод / 1M | Запись кэша (5m) / 1M | Чтение кэша / 1M | 1 час в Claude Code (~25 шагов) |
|---|---:|---:|---:|---:|---:|
| **`claude-opus-5-5`** | **`$1.00`** (`$4.00`) | **`$5.00`** (`$20.00`) | **`$1.25`** (`$5.00`) | **`$0.05`** (`$0.20`) | **~`$0.43`** (офиц. `$1.70`) |
| **`claude-sonnet-5-5`** | **`$0.50`** (`$2.00`) | **`$2.50`** (`$10.00`) | **`$0.625`** (`$2.50`) | **`$0.025`** (`$0.10`) | **~`$0.21`** (офиц. `$0.85`) |

- **Пополнение**: нативный **USDC** в сетях `Base (8453)`, `Arbitrum One (42161)` и `Solana (SPL)` от `$10`, либо ваучеры (без СБП/МИР и подписок, баланс бессрочный).

---

## Быстрый старт за 2 минуты (Claude Code CLI)

### 1. Установите официальный `claude` CLI

```bash
# macOS / Linux
curl -fsSL https://claude.ai/install.sh | bash

# Windows PowerShell
irm https://claude.ai/install.ps1 | iex

# Или через npm (требуется Node.js 22+)
npm install -g @anthropic-ai/claude-code@latest
```

### 2. Выпустите ключ и запишите `~/.claude/settings.json`

1. Зарегистрируйтесь и создайте API-ключ: **[`https://unirouter.xyz/?lang=ru&aff=github`](https://unirouter.xyz/?lang=ru&aff=github)** (или откройте `Консоль → API-ключи`, поддерживается импорт в 1 клик для `CC Switch` и `Magpie`).
2. Скопируйте [`configs/claude-code.settings.json`](./configs/claude-code.settings.json) в `~/.claude/settings.json` (на Windows: `%USERPROFILE%\.claude\settings.json`) и подставьте ваш ключ:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://unirouter.xyz",
    "ANTHROPIC_AUTH_TOKEN": "sk-ваш-ключ-из-консоли"
  }
}
```

> **Правило URL:** для `Claude Code`, `Pi Agent`, `DeepSeek Harness` и `Oh My Pi` в адресе **НЕ должно быть `/v1`** на конце (`https://unirouter.xyz`). А вот для **OpenCode** обязательно указывается `https://unirouter.xyz/v1` — SDK OpenCode сам добавляет `/messages`.

### 3. Проверка подключения

Запустите в терминале скрипт самодиагностики конфига [`scripts/check-setup.sh`](./scripts/check-setup.sh), а затем откройте `claude` и выполните внутри сессии команду:

```text
/status
```

Убедитесь, что в поле `Anthropic base URL` отображается `https://unirouter.xyz`. Если ранее вы логинились в официальный аккаунт Anthropic и видите предупреждение `auth may not work as expected`, выполните `/logout` внутри `claude`.

---

## Готовые конфиги для других поддерживаемых CLI

| Агент | Файл конфига в репозитории | Куда сохранить на машине | URL шлюза |
|---|---|---|---|
| **Claude Code** | [`configs/claude-code.settings.json`](./configs/claude-code.settings.json) | `~/.claude/settings.json` | `https://unirouter.xyz` |
| **OpenCode** | [`configs/opencode.json`](./configs/opencode.json) | `~/.config/opencode/opencode.json` | `https://unirouter.xyz/v1` |
| **Pi Agent** | [`configs/pi-agent.json`](./configs/pi-agent.json) | `~/.pi/agent/models.json` | `https://unirouter.xyz` |
| **DeepSeek Harness** | [`configs/deepseek-harness.cordis.patch.yml`](./configs/deepseek-harness.cordis.patch.yml) + [`configs/deepseek-harness.credentials.yaml`](./configs/deepseek-harness.credentials.yaml) | `~/.dsh/profiles/desktop/cordis.patch.yml` и `~/.dsh/.credentials.yaml` | `https://unirouter.xyz` |
| **Oh My Pi** | [`configs/oh-my-pi.models.yml`](./configs/oh-my-pi.models.yml) | `~/.omp/agent/models.yml` | `https://unirouter.xyz` |

Нужен готовый десктопный клиент без правки JSON? Скачайте **UniBot** (macOS arm64 `.dmg` / Windows x64 `.exe`, на базе DeepSeek Harness) со страницы [`https://unirouter.xyz/ru/unibot/`](https://unirouter.xyz/ru/unibot/).

---

## Честные ограничения (чтобы не тратить время зря)

1. **Строгий допуск клиентов (HTTP `403` без списания):** `Cursor`, `Cline`, `Roo Code`, `Codex`, веб-чаты, `n8n` и обычные скрипты на `curl` / Python `requests` **блокируются со статусом `403`** (баланс не списывается). Проверяйте ключ только через поддерживаемый CLI (`/status`), а не через `curl .../v1/messages`.
2. **Только модели Claude:** GPT, Gemini и генерация изображений сейчас недоступны.
3. **Уровни параллельности:** `default` (2 потока / 15 RPM), `regular` (3 / 25 RPM), `vip` (8 / 60 RPM), для B2B-шлюзов — выделенные группы `relay` (`30` потоков / `240 RPM`, [`/ru/b2b-opt/`](https://unirouter.xyz/ru/b2b-opt/)).

---

## English Summary

**UniRouter (`https://unirouter.xyz`)** is a native Anthropic `/v1/messages` gateway built specifically for **Claude Code CLI**, **OpenCode**, **Pi Agent**, **DeepSeek Harness**, **Oh My Pi**, and the **UniBot** desktop app (unrelated to `unirouter.io`).

- **Public Rate (`0.25x` / 75% off list):** `claude-opus-5-5` at `$1.00 / $5.00` (5m cache write `$1.25`, cache read `$0.05` per MTok) and `claude-sonnet-5-5` at `$0.50 / $2.50` (`$0.625` / `$0.025` per MTok). Live feed: `https://unirouter.xyz/api/pricing`.
- **Billing:** `$5` signup trial credit (subject to daily quota; see sign-up page) + pay-as-you-go native **USDC** top-ups on **Base / Arbitrum / Solana** starting at `$10` (no passport/SMS KYC).
- **Important URL rule:** Set `ANTHROPIC_BASE_URL="https://unirouter.xyz"` (no `/v1`) for Claude Code, Pi Agent, DSH, and Oh My Pi; set `https://unirouter.xyz/v1` for OpenCode (`@ai-sdk/anthropic`). Unsupported clients (`Cursor`, `Cline`, `curl`, generic scripts) return unbilled HTTP `403`.

## Полезные ссылки

- [Гайд для РФ на сайте UniRouter](https://unirouter.xyz/ru/claude-code-v-rossii/)
- [Тарифы Claude API](https://unirouter.xyz/ru/claude-api-tseny/) | [JSON-прайс `/api/pricing`](https://unirouter.xyz/api/pricing)
- [Инструкции OpenCode и CLI](https://unirouter.xyz/ru/opencode-i-cli/) | [Пополнение USDC](https://unirouter.xyz/ru/oplata-usdc/)
- [Сравнение с агрегаторами (ProxyAPI, RouterAI и др.)](https://unirouter.xyz/ru/alternativa-proxyapi-routerai/)
- [Opus 5.5 vs Sonnet 5.5](https://unirouter.xyz/ru/opus-5-5-vs-sonnet-5-5/) | [Prompt Caching в Claude Code](https://unirouter.xyz/ru/prompt-caching-claude-code/)
- [Как купить USDC (Bybit / Telegram Wallet)](https://unirouter.xyz/ru/kak-kupit-usdc-bybit-telegram/) | [Разбор ошибок 403 / 429](https://unirouter.xyz/ru/oshibki-claude-code-403/)
- Поддержка и B2B-подключение: `support@unirouter.xyz`
