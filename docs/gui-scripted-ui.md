# Принципы создания GUI в Far Cry через скрипты

Документ описывает базовый подход к созданию меню/окон интерфейса в Far Cry через Lua-скрипты: как устроены экраны, кнопки, поля ввода, текстовые элементы и диалоги. Опирается на структуру и примеры из `SCRIPTS/MenuScreens` и связанных модулей.

## Где живет UI
- Меню и экраны: `references/SCRIPTS/MenuScreens/` (набор экранов и утилит UI).
- HUD/scoreboard: `references/SCRIPTS/GUI/`.
- Хуки UI в мультиплеере: `references/SCRIPTS/Multiplayer/`.
- Скрипты мода могут переопределять файлы с теми же относительными путями в `SCRIPTS/`.

## Архитектура UI
- Бутстрап в `UISystem.lua`: загружает конфиг (`UISystemCfg.lua`), утилиты (`UISystemUtils.lua`) и экраны.
- Экраны создаются как таблицы `UI.Page<Name>`, в которых `GUI` содержит виджеты и callbacks.
- Экран регистрируется вызовом `UI:CreateScreenFromTable("ScreenName", UI.Page<Name>.GUI)`.
- Навигация между экранами обычно идет через `GotoPage(...)` и/или активацию/деактивацию экранов.

## Минимальный шаблон экрана
```lua
UI.PageExample =
{
  GUI =
  {
    OnActivate = function(self)
      -- Инициализация при входе на экран
    end,

    OnUpdate = function(self)
      -- Пер-кадровая логика экрана (по необходимости)
    end
  },
}

-- При необходимости можно добавить боковое меню
AddUISideMenu(UI.PageExample.GUI,
{
  { "Back", Localize("Back"), "MainScreen" },
  { "Action", Localize("Start"), UI.PageExample.SomeAction },
});

UI:CreateScreenFromTable("Example", UI.PageExample.GUI);
```

## Общий шаблон виджета
Новый элемент создается как поле внутри `GUI` таблицы экрана. Обычно берется базовый `skin` и переопределяются размеры/позиция/текст и обработчики.
```lua
UI.PageExample =
{
  GUI =
  {
    MyWidget =
    {
      skin = UI.skins.EditBox, -- базовый стиль/тип виджета
      left = 200, top = 150,
      width = 160, height = 28,
      text = Localize("SomeText"),
      tabstop = 1,
      OnChanged = function(self)
        -- реакция на изменение (если поддерживается виджетом)
      end,
    },
  },
}
```

## Базовые параметры виджетов (общие)
Большинство параметров приходят из `skin` и могут быть переопределены прямо в виджете.
- `skin` — ссылка на стиль из `references/SCRIPTS/MenuScreens/skin.lua`.
- `classname` — тип виджета (задается в skin: `static`, `button`, `editbox`, `combobox`, `listview`, `checkbox`, `scrollbar`).
- Геометрия: `left`, `top`, `width`, `height`.
- Текст: `text`, `fontsize`, `fontcolor`, `halign`, `valign`.
- Внешний вид: `color`, `bordersize`, `bordercolor`, `bordersides`, `style`, `flags`, `zorder`.
- Текстуры: `texture`, `downtexture`, `overtexture`, `texrect`.
- Отступы: `leftspacing`, `rightspacing`, `cellpadding`.
- Ввод: `maxlength`, `numeric`, `disallow`, `cursorcolor`, `selectioncolor`.
- Навигация: `tabstop`.
- Списки: `headerheight`, `selectioncolor`, `sortcolumncolor`, `itembgcolor`.
- Скроллы: `vscrollbar`/`hscrollbar` (как вложенный виджет).

## Каталог виджетов (по `skin.lua`)
Ниже — элементы, которые реально используются в меню Far Cry. Для каждого указаны тип, как создать и какие методы чаще применяются в скриптах.

### Static (classname = "static")
Используется для текста, фоновых панелей и изображений. Базовые skins: `MenuStatic`, `MenuBorder`, `BackStatic`, `MenuHeader`, `MenuFooter`, `MenuLeft`, `MenuRight`, `MultilineStatic`.
Создание:
```lua
Title = { skin = UI.skins.MenuStatic, left = 200, top = 110, width = 200, text = Localize("Title") },
```
Типичные параметры: `text`, `color`, `texture`, `texrect`, `bordersize`, `bordercolor`, `style` (например `UISTYLE_MULTILINE + UISTYLE_WORDWRAP` для многострочного текста).
Методы в скриптах: `SetText(...)`.

### Label (classname = "static", прозрачный)
Это статик с прозрачным стилем и выравниванием (по умолчанию вправо). Используется для подписей к полям.
Создание:
```lua
Label = { skin = UI.skins.Label, left = 200, top = 150, width = 200, text = Localize("ServerName") },
```
Типичные параметры: `halign`, `leftspacing`, `text`.
Методы: `SetText(...)`.

### Button (classname = "button")
Используется для действий. Базовые skins: `TopMenuButton`, `BottomMenuButton`, `SideMenuButton`.
Создание:
```lua
Apply =
{
  skin = UI.skins.BottomMenuButton,
  text = Localize("Apply"),
  OnCommand = function(self)
    -- действие
  end,
},
```
Типичные параметры: `text`, `texture`/`downtexture`/`overtexture`, `bordersides`, `fontsize`, `halign`.
Callbacks/методы: `OnCommand`, `OnGotFocus`, `OnLostFocus`, `SetOverState(...)`, `SetFontColor(...)`, `SetBorderColor(...)`.

### ComboBox (classname = "combobox")
Списки выбора (режимы игры, разрешение и т.д.).
Создание:
```lua
GameType =
{
  skin = UI.skins.ComboBox,
  left = 610, top = 280, width = 160, height = 32,
  vscrollbar = { skin = UI.skins.VScrollBar },
  OnChanged = function(self) end,
},
```
Типичные параметры: `itembgcolor`, `buttontexture`, `buttontexrect`, `buttonsize`, `rollup`, `vscrollbar`.
Методы в скриптах: `AddItem(...)`, `Clear()`, `Select(...)`, `SelectIndex(...)`, `GetSelection()`, `GetSelectionIndex()`, `GetItemCount()`.

### EditBox (classname = "editbox")
Поля ввода текста/чисел.
Создание:
```lua
TimeLimit =
{
  skin = UI.skins.EditBox,
  left = 388, top = 412, width = 42,
  halign = UIALIGN_CENTER,
  maxlength = 3,
  numeric = 1,
  disallow = ".",
},
```
Типичные параметры: `maxlength`, `numeric`, `disallow`, `leftspacing`, `rightspacing`, `cursorcolor`, `selectioncolor`.
Методы в скриптах: `SetText(...)`, `GetText()`.

### CheckBox (classname = "checkbox")
Переключатели (friendly fire, fullscreen и т.п.).
Создание:
```lua
FriendlyFire =
{
  skin = UI.skins.CheckBox,
  left = 622, top = 412,
  OnChanged = function(self) end,
},
```
Типичные параметры: `checkcolor`, `bordersize`, `bordercolor`.
Методы: `SetChecked(0/1)`, `GetChecked()`.

### ListView (classname = "listview")
Таблицы/списки (профили, сервера, карты).
Создание:
```lua
ProfileList =
{
  skin = UI.skins.ListView,
  left = 200, top = 140, width = 500, height = 260,
  headerheight = 22,
  cellpadding = 4,
},
```
Типичные параметры: `headerheight`, `cellpadding`, `selectioncolor`, `sortcolumncolor`.
Методы в скриптах: `AddColumn(...)`, `AddItem(...)`, `InsertItem(...)`, `Clear()`, `GetSelection(index)`, `Select(...)`, `SelectIndex(...)`.

### ScrollBar (classname = "scrollbar")
Вертикальные/горизонтальные скроллы. Базовые skins: `VScrollBar`, `HScrollBar`. Обычно подключаются к `ComboBox` или `ListView` через `vscrollbar/hscrollbar`.
Создание:
```lua
vscrollbar = { skin = UI.skins.VScrollBar },
```
Типичные параметры: `pathtexture`, `slidertexture`, `minustexture`, `plustexture`, `width`, `height`.

### Chat элементы
Готовые skins: `ChatBox` (static), `ChatTarget` (combobox), `ChatInput` (editbox). Используются в `UISystemUtils.lua` для чата.

### Иконки сервера
`UI.skins.ServerTypeIcon` — массив картинок для отрисовки значков (тип сервера, PB, пароль). Это не виджет, а набор текстур/rect для `static` или отрисовки в списках.

## Часто используемые функции UI (система)
Эти вызовы встречаются в MenuScreens и помогают управлять экранами и виджетами:
- `UI:CreateScreenFromTable(name, guiTable)` — регистрация экрана.
- `UI:ActivateScreen(name)` / `UI:DeactivateScreen(name)` — показать/скрыть экран.
- `UI:ShowWidget(widget, screen?)` / `UI:HideWidget(widget, screen?)` — видимость.
- `UI:EnableWidget(widget, screen?)` — включить/выключить.
- `UI:IsWidgetVisible(widget, screen?)` — проверка видимости.
- `UI:GetWidget(name, screen)` — получить виджет по имени/экрану.

## Стандартные диалоги (готовые экраны)
- Подтверждение: `UI.YesNoBox(title, message, onYes, onNo)` — `Common/Confirmation.lua`.
- Сообщения: `UI.MessageBox(title, message, onOk)` — `Common/MessageDialog.lua`.
- Ввод: `UI.InputBox(title, message, default, onOk, onCancel)` и `UI.InputBoxEx(...)` — `Common/InputDialog.lua`.
- Логин: `UI.LoginBox(...)` — `Common/LoginDialog.lua`.
- Прогресс: `UI.ProgressBox(title, message, onCancel)` и `UI.ProgressBoxDone()` — `Common/ProgressDialog.lua`.
- Ввод IP: `JoinIPDialog` — `Common/JoinIPDialog.lua`.

## Кнопки
- Текст — короткий глагол действия ("Сохранить", "Продолжить", "Назад").
- Основное действие — одно на экран, визуально выделенное.
- Необратимые действия выделяются отдельно и требуют подтверждения.
- Состояния: normal / hover / pressed / disabled / focus.
- Включение/отключение виджетов делайте через `UI:EnableWidget(...)` (где это применимо).

## Окна и диалоги
- Для подтверждений используйте `UI.YesNoBox(...)`.
- Для сообщений — `UI.MessageBox(...)`.
- Для ввода текста — `UI.InputBox(...)` или расширенные варианты (`UI.InputBoxEx(...)`).
- Модальные окна должны иметь явное действие отмены и стандартное закрытие (Esc).

## Поля ввода
- Каждый input имеет явный label, placeholder не заменяет подпись.
- Валидация отображается рядом с полем и объясняет причину ошибки.
- Для паролей/ключей используйте маску ввода (см. `InputBoxEx`).
- Ограничивайте длину ввода и явно задавайте допустимые символы.

## Текст и локализация
- Все строки должны быть локализуемыми: используйте `Localize("Key")`.
- Строки живут в `MenuTable.xml` (загружается в `UISystem.lua`).
- Для цветных акцентов в HUD используйте стандартные коды (`FontColors.txt`).

## Навигация и фокус
- Всегда есть понятный путь назад.
- Tab-порядок соответствует визуальному порядку элементов.
- Esc закрывает модальные окна или отменяет действие, если это безопасно.
- Не теряйте фокус при переходах между экранами.

## Состояния и обратная связь
- Каждое действие пользователя получает ответ (анимация, звук, текст).
- Долгие операции показывают прогресс (`ProgressDialog`).
- Успех подтверждается кратким сообщением.

## Стабильность и поддержка
- Используйте единые токены стилей (цвета, размеры, отступы) из `UISystemCfg.lua`.
- Виджеты должны иметь уникальные имена/идентификаторы.
- Сложную логику выносите в отдельные функции/модули.
- Не перегружайте OnUpdate — переносите тяжелую логику в события.

## Чек-лист перед интеграцией
- Экран зарегистрирован через `UI:CreateScreenFromTable`.
- Есть путь назад и корректное закрытие.
- Тексты локализованы и не хардкодятся.
- Поля ввода валидируются и не ломают экран.
- Есть состояния загрузки/ошибки для долгих операций.
- Экран корректно работает в main menu и in-game контексте (если требуется).

---

Если нужен конкретный рецепт под новый экран, ориентируйтесь на примеры в `references/SCRIPTS/MenuScreens/MainScreen.lua` и `references/SCRIPTS/MenuScreens/Common/*`.
