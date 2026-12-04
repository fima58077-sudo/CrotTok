# Crot Tok 2.0

Твик для TikTok (Theos, iOS 14+, arm64 и arm64e). Подключается только к `com.zhiliaoapp.musically`.

## Где настройки
- В настройках TikTok CrotTok пытается добавить карточку «CrotTok» (находит экран по его содержимому).
- Запасной вход: нажми на питомца и выбери «Настройки» (или зажми питомца).

## Категории
- Сеть: подмена региона, выбор страны.
- Оформление: тема Material You, акцентный цвет (палитра, HEX, предпросмотр, сброс), форма аватарки.
- Рофлы: скример (выключен по умолчанию, интервал 5 минут).
- Основное: Крот, автолистание, экран, фильтр, отдых, вибро, блокировка ленты, яркость, чистые ссылки, кэш, диагностика, сброс.

## Что делает «Material You во всём TikTok»
Акцент и стили применяются к стандартным элементам UIKit: окна, переключатели, ползунки, индикаторы,
поля ввода, всплывающие окна и меню. Собственные элементы TikTok (лента, нижняя панель, профиль)
нарисованы его собственными классами. Чтобы перекрасить их, нужны их названия:
открой нужный экран, вызови «Диагностика экрана» и пришли скопированный текст.

## Форма аватарки
Применяется ко всем круглым картинкам нужного размера, которые находит CrotTok. Возможны ложные срабатывания
(например, круглые кнопки с картинкой). Капсула на квадратной аватарке выглядит как круг.

## Сборка
Actions -> Build CrotTok -> Run workflow. В артефакте два .deb: rootful (iphoneos-arm) и rootless (iphoneos-arm64).

## Важно
- Подмена региона меняет сигналы SIM и региональных настроек. Лента и аккаунт зависят ещё от IP.
- Скример: тихий звук системным каналом (уважает беззвучный режим), без вспышек, закрывается касанием.
- Модификация TikTok нарушает его правила. Аккаунт могут ограничить.

## Версия 2.1.0
- Декоративные эффекты (Оформление → Гирлянда, Снег). Оба выключены по умолчанию.
- Эффекты рисуются поверх интерфейса твика и не перехватывают касания.
- Мод по-прежнему нарушает правила TikTok: ставь на отдельный аккаунт или устройство.

## Patch: design modes and settings backup

This incremental patch adds:
- `Оформление → Дизайн TikTok`: Standard / Material You / Liquid Glass.
- Optional translucent treatment for supported UIKit text fields and segmented controls in Liquid Glass mode.
- `Основное → Экспорт настроек`: copies a JSON backup of CrotTok preferences.
- `Основное → Импорт настроек`: imports a valid CrotTok JSON backup from the clipboard.
- `Основное → Экономия ресурсов`: stores the low-power preference for the effects layer to consume.

### Patch contents
Replace the files at the same relative paths and add the new files:
- `Makefile`
- `CTCore.m`
- `CTSettings.m`
- `Tweak.x`
- `CTAdvanced.h` (new)
- `CTAdvanced.m` (new)

### Important implementation limits
This patch does **not** yet implement drag-and-drop repositioning of TikTok's native feed/action controls, custom feed filtering, gesture remapping, or a full Liquid Glass redesign of TikTok's proprietary views. TikTok draws those views with app-specific classes; changing their layout safely requires diagnostics from the target TikTok version. The low-power preference is saved and exposed in settings, but existing effect components must be wired to it before it changes animation load. The glass mode styles only supported UIKit controls; it is not a full-app glass conversion.

The patch has not been compiled against Theos in this environment. Build both rootful and rootless packages in GitHub Actions and test on a spare/test account before daily use.
