# Branch Commit Message

[English](README.md) · **[Русский](README.ru.md)**

<p align="left">
  <a href="https://github.com/baileyseye/commit-branch-message/actions/workflows/build.yml"><img src="https://github.com/baileyseye/commit-branch-message/actions/workflows/build.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT">
  <img src="https://img.shields.io/badge/Java-21%2B-orange?logo=openjdk&logoColor=white" alt="Java 21+">
</p>

<p align="center">
  <img src="docs/marketplace/logo-512.png" width="128" height="128" alt="Логотип Branch Commit Message">
</p>

Branch Commit Message заполняет сообщение коммита именем текущей ветки Git при открытии окна
Commit. Тема готова ещё до того, как вы начали печатать, пустая строка, которой ждёт Git, уже на
месте, а каретка стоит в строке тела.

## Как это работает

<p align="center">
  <img src="docs/marketplace/before-after.gif" width="100%" alt="До: пустое сообщение коммита. После открытия Commit: тема — текущая ветка, следом пустая строка, а каретка стоит в строке тела.">
</p>

Тема — это текущая ветка, обязательная для Git пустая строка уже на месте, а каретка ждёт в строке
тела. Если тело не добавлять, Git получает только имя ветки как тему; платформа обрезает завершающую
пустую строку.

Плагин предлагает имя ветки только один раз — когда вы впервые открываете Commit на ветке. После
этого сообщение принадлежит вам: то, что вы печатаете, — или сам факт, что вы его очистили, —
запоминается для каждой ветки и восстанавливается при возвращении.

## Возможности

- Работает в новом окне инструмента Commit и в классическом диалоге коммита.
- Вставляет имя ветки и каретку только один раз — при первом посещении ветки.
- Запоминает набранный текст для каждой ветки и восстанавливает его при возвращении.
- Запоминает намеренно очищенное сообщение и больше никогда не подставляет имя ветки обратно.
- Ничего не делает в состоянии detached HEAD.
- Работает с проектами, где несколько репозиториев Git.
- Никаких фоновых сервисов, сетевого доступа и телеметрии.

## Совместимость

IntelliJ IDEA **2026.2 (build 262)** и новее.

## Установка

### Из JetBrains Marketplace

1. Откройте **Settings → Plugins → Marketplace**.
2. Найдите **Branch Commit Message**.
3. Нажмите **Install** и перезапустите IDE, если будет предложено.

### Из ZIP-файла

1. Скачайте ZIP-архив плагина.
2. Откройте **Settings → Plugins**.
3. Нажмите значок шестерёнки → **Install Plugin from Disk...**
4. Выберите ZIP и перезапустите IDE.

## Использование

1. Откройте репозиторий Git и переключитесь на ветку, например
   `feature/JIRA-123-login`.
2. Измените файл и откройте окно инструмента Commit (`Alt+0`).
3. В сообщении уже есть имя ветки, пустая строка и каретка в
   третьей строке.
4. При необходимости наберите тело коммита и сделайте коммит.

## Лицензия

MIT. См. [LICENSE](LICENSE).

## Ссылки

- Исходный код: <https://github.com/baileyseye/commit-branch-message>
- Задачи: <https://github.com/baileyseye/commit-branch-message/issues>
