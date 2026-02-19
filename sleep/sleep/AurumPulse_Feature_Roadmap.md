# AurumPulse — Feature Roadmap

## Текущее состояние

Сейчас приложение имеет:
- 3 экрана (Pulse / Rituals / Sanctum)
- XP-систему и уровни
- Streak tracking
- Создание ритуалов
- Аватар-билдер
- Экспорт/импорт JSON

Этого **недостаточно** для App Store ревью. Apple отклонит с пометкой:
> *"Your app does not provide enough functionality or content to be useful to users."*

---

## Что нужно для прохождения App Store Review

Apple ожидает:
1. Реальную пользу (не просто счётчик XP)
2. Уникальность (не клон стандартного трекера)
3. Повторную вовлечённость (зачем возвращаться каждый день)
4. Минимум 1 core feature с глубиной

---

## 🔥 ПРИОРИТЕТ 1 — Must Have (без этого не пройдёт ревью)

### 1.1 Таймер фокусировки (Focus Ritual Timer)
**Экран:** Pulse → Start Focus Ritual

Сейчас нажатие кнопки сразу даёт XP. Нужен реальный таймер:
- Выбор длительности (5 / 10 / 15 / 25 / 30 / 45 / 60 мин)
- Обратный отсчёт с анимированным кольцом
- Фоновые ambient-звуки (rain, fire, wind, silence) — опционально
- XP начисляется ТОЛЬКО после завершения таймера
- Возможность паузы
- Режим Pomodoro (25 мин фокус + 5 мин перерыв)
- Background timer с Local Notification по завершению

**Почему важно:** Это core feature. Без реального таймера приложение — пустышка.

---

### 1.2 Трекер сна с графиком (Sleep Tracker)
**Экран:** Pulse → Log Sleep (расширить)

Сейчас просто ввод часов. Нужно:
- Ввод времени засыпания и пробуждения (TimePicker)
- Автоматический расчёт длительности
- Оценка качества сна (1-5 звёзд или emoji)
- Недельный график сна (bar chart)
- Sleep goal tracking (цель vs реальность)
- Подсказки по улучшению сна

**Почему важно:** Sleep tracking — одна из самых востребованных wellness-фич.

---

### 1.3 Напоминания / Notifications
**Настройка:** Sanctum → Settings или при создании ритуала

- Напоминания для каждого ритуала (выбор времени)
- Утреннее напоминание "Start your day"
- Вечернее напоминание "Log your sleep"
- Streak warning: "Don't lose your 7-day streak!"
- Гибкое управление (вкл/выкл для каждого типа)

**Почему важно:** Без нотификаций нет retention. Apple это знает.

---

### 1.4 Onboarding с реальной ценностью
**Экран:** Genesis (расширить)

Добавить:
- Объяснение что такое Energy Points и как они работают
- Quick setup wizard: выбор 2-3 стартовых ритуалов из шаблонов
- Permission request для нотификаций (нативный)
- Обещание результата: "In 7 days you'll see your first streak milestone"

---

## ⚡ ПРИОРИТЕТ 2 — Strong Value (делает приложение полезным)

### 2.1 Библиотека шаблонов ритуалов
**Экран:** Rituals → Browse Templates

Предустановленные ритуалы по категориям:
- 🧘 **Mindfulness:** Meditation, Breathing, Gratitude Journal
- 💪 **Body:** Stretching, Cold Shower, Hydration Check
- 📚 **Growth:** Reading, Journaling, Learning
- 🌙 **Recovery:** Digital Detox, Evening Walk, No Screen Before Bed
- ☀️ **Morning:** Wake Up Early, Morning Pages, Sunlight Exposure

Каждый шаблон содержит:
- Описание и пользу
- Рекомендуемую длительность
- Предустановленный Aura Tier
- Quick-add в один тап

**Почему важно:** Пользователь не знает что добавить. Шаблоны снижают барьер входа.

---

### 2.2 Журнал рефлексии (Reflection Journal)
**Экран:** Новая секция в Pulse или отдельный таб

- Ежедневная запись: "How do you feel today?" (emoji picker)
- Опциональная текстовая заметка (1-3 предложения)
- Mood tracking по неделям (emoji timeline)
- Корреляция: настроение vs выполненные ритуалы
- +10 XP за каждую рефлексию

**Почему важно:** Journaling — тренд в wellness. Даёт глубину.

---

### 2.3 Система достижений (Achievements)
**Экран:** Sanctum → Achievements

Категории:
- **Streak Mastery:** 3 / 7 / 14 / 30 / 60 / 100 дней
- **Ritual Collector:** Создай 3 / 5 / 10 ритуалов
- **Early Bird:** 7 дней подряд логировал сон до 23:00
- **Focus Champion:** 10 / 50 / 100 фокус-сессий
- **XP Milestones:** 500 / 1000 / 5000 / 10000 XP
- **Aura Unlocker:** Разблокируй первую / все ауры

Каждое достижение:
- Locked/unlocked состояние
- Прогресс-бар
- Золотая анимация при получении
- Секретные (hidden) достижения

**Почему важно:** Это core геймификации. Без ачивок система XP бессмысленна.

---

### 2.4 Расширенная статистика
**Экран:** Sanctum → Deep Stats

- Месячный календарь-heatmap (как GitHub contributions)
- Графики за неделю / месяц / всё время
- Самый продуктивный день недели
- Самый частый ритуал
- Среднее время фокуса
- Тренд сна за 30 дней
- Сравнение текущей недели vs прошлой

---

## 🌟 ПРИОРИТЕТ 3 — Delight Features (выделяет среди конкурентов)

### 3.1 Визуальная эволюция аватара
**Экран:** Sanctum → Avatar

По мере роста уровня аватар визуально эволюционирует:
- Lv 1-4 (Spark): Простое свечение
- Lv 5-9 (Ember): Добавляются частицы
- Lv 10-19 (Flame): Анимированная аура
- Lv 20-34 (Blaze): Двойное кольцо
- Lv 35-49 (Radiance): Корона + эффекты
- Lv 50+ (Aurora): Полная сцена с фоном

Unlockable backgrounds для share card.

---

### 3.2 Daily Challenge / Quest System
**Экран:** Pulse → Daily Quest (новый блок)

Каждый день генерируется 1-3 мини-челленджа:
- "Complete 2 rituals before noon"
- "Log 8+ hours of sleep"
- "Do a 25-minute focus session"
- "Write a reflection 3 days in a row"

Bonus XP за выполнение (×1.5 - ×2.0 множитель).
Weekly challenge с повышенной наградой.

---

### 3.3 Widgets (iOS 16+)
- **Small:** Current streak + today's XP
- **Medium:** Energy ring + streak + level
- **Large:** Today's rituals checklist
- Lock Screen widget (streak flame)

**Почему важно:** Виджеты = daily visibility = retention.

---

### 3.4 Haptic Feedback System
- Лёгкая вибрация при завершении ритуала
- Medium impact при level up
- Success haptic при claim bonus
- Soft tap при навигации

---

### 3.5 Sound Design
- Subtle sound при получении XP
- Level up fanfare
- Timer completion chime
- Можно отключить в настройках

---

## 🔮 ПРИОРИТЕТ 4 — Future Expansion (v2.0+)

### 4.1 Apple Watch App
- Quick-start таймер фокусировки
- Streak counter на циферблате
- Haptic reminder для ритуалов
- Complication с текущим уровнем

### 4.2 Apple Health Integration (HealthKit)
- Импорт данных сна из Apple Health
- Синхронизация mindfulness minutes
- Чтение шагов для "Movement" ритуала

### 4.3 CloudKit Sync
- Синхронизация между устройствами
- Бекап в iCloud

### 4.4 Shortcuts & Siri
- "Hey Siri, start my focus ritual"
- Shortcuts actions для автоматизации

### 4.5 Community Features
- Анонимные лидерборды (streak / XP)
- Share achievements в соцсети
- Friend challenges

---

## 📋 Рекомендуемый план реализации

### Phase 1 — App Store Ready (2-3 недели)
| # | Фича | Приоритет |
|---|-------|-----------|
| 1 | Focus Timer с обратным отсчётом | 🔴 Critical |
| 2 | Sleep Tracker с графиком | 🔴 Critical |
| 3 | Local Notifications | 🔴 Critical |
| 4 | Ritual Templates библиотека | 🟡 High |
| 5 | Achievements (базовые 10 штук) | 🟡 High |
| 6 | Улучшенный Onboarding | 🟡 High |

### Phase 2 — User Value (2 недели)
| # | Фича | Приоритет |
|---|-------|-----------|
| 7 | Reflection Journal | 🟡 High |
| 8 | Расширенная статистика + heatmap | 🟡 High |
| 9 | Daily Challenges | 🟢 Medium |
| 10 | Haptic feedback | 🟢 Medium |

### Phase 3 — Polish & Retention (2 недели)
| # | Фича | Приоритет |
|---|-------|-----------|
| 11 | Widgets | 🟢 Medium |
| 12 | Sound design | 🟢 Medium |
| 13 | Avatar evolution | 🟢 Medium |
| 14 | Share card улучшения | 🔵 Low |

### Phase 4 — Ecosystem (v2.0)
| # | Фича | Приоритет |
|---|-------|-----------|
| 15 | Apple Watch | 🔵 Future |
| 16 | HealthKit | 🔵 Future |
| 17 | CloudKit | 🔵 Future |
| 18 | Siri Shortcuts | 🔵 Future |

---

## 💰 Монетизация (опционально)

### Freemium модель
**Бесплатно:**
- 3 активных ритуала
- Базовый таймер
- Sleep tracking
- Базовые achievements

**Premium (AurumPulse Pro):**
- Неограниченные ритуалы
- Ambient sounds для таймера
- Расширенная статистика
- Все avatar frames & glow colors
- Widgets
- Priority support

**Цена:** $2.99/мес или $19.99/год

---

## Итог

**Минимум для App Store:** Phase 1 (6 фич).  
**Для хороших отзывов:** Phase 1 + Phase 2.  
**Для featured:** Все 4 фазы + отличный дизайн (уже есть).

Главное правило: **каждый экран должен решать реальную задачу пользователя, а не просто показывать цифры.**
