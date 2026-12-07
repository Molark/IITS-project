# Value-to-Operations Traceability Matrix
---

## 0. Оглавление Architecture Dossier

| Модуль           | Артефакт                                  | Ссылка                                                                 |
| ---------------- | ----------------------------------------- | ---------------------------------------------------------------------- |
| **1 · Ценность** | Паспорт системы                           | [01-system-charter.md](./01-system-charter.md)                         |
|                  | Паспорт способности, VSM, KPI             | [02-capability-passport.md](./02-capability-passport.md)               |
|                  | Experience Pack                           | [03-experience-pack.md](./03-experience-pack.md)                       |
|                  | Реестр FR/NFR, прототип, Spike            | [04-requirements-and-prototype.md](./04-requirements-and-prototype.md) |
| **2 · Каркас**   | Контексты, Event Storming, C4             | [05-c4-and-adr.md](./05-c4-and-adr.md)                                 |
|                  | Модель данных, CRUD, MDM, DQ, lineage     | [data/06-data-model.md](./data/06-data-model.md)                       |
|                  | Интеграции, сага, Outbox, идемпотентность | [07-integrations.md](./07-integrations.md)                             |
|                  | Перевод моделей внешних систем (ACL)      | [data/external-models-mapping.md](./data/external-models-mapping.md)   |
|                  | Матрица зависимости от поставщиков        | [data/vendor-lockin-matrix.md](./data/vendor-lockin-matrix.md)         |
|                  | Диаграммы (C4 DSL, сага)                  | [diagrams/](./diagrams/)                                               |
|                  | Реестр ADR                                | [adr/](./adr/)                                                         |
|                  | Контракты API / событий                   | [../openapi/](../openapi/) · [../asyncapi/](../asyncapi/)              |
| **3 · Доверие**  | Модель угроз, матрица доступа             | [security/](./security/)                                               |
|                  | Стратегия качества                        | [quality/quality-strategy.md](./quality/quality-strategy.md)           |
|                  | Каталог E2E                               | [quality/e2e-catalog.md](./quality/e2e-catalog.md)                     |
|                  | Тестовые данные                           | [quality/test-data.md](./quality/test-data.md)                         |
|                  | SLI/SLO, бюджет ошибок, DR                | [sre/sre-spec.md](./sre/sre-spec.md)                                   |
|                  | Runbook                                   | [runbooks/](./runbooks/)                                               |
|                  | Инциденты и severity                      | [incidents/](./incidents/)                                             |
|                  | Post-mortem                               | [postmortems/](./postmortems/)                                         |
|                  | Техдолг                                   | [tech-debt/](./tech-debt/)                                             |
| **4 · Эволюция** | TCO на 3 года                             | [tco-3-year.md](./tco-3-year.md)                                       |
|                  | Cost-to-Serve                             | [cost-to-serve.md](./cost-to-serve.md)                                 |
|                  | Capacity Plan                             | [capacity-plan.md](./capacity-plan.md)                                 |
|                  | План миграции и откат                     | [migration/](./migration/)                                             |

### Реестр ADR

| ADR | Решение | Ссылка |
|---|---|---|
| ADR-001 | Архитектурный стиль: сервисы по контекстам | [ADR-001-architecture-style.md](./adr/ADR-001-architecture-style.md) |
| ADR-002 | СУБД | [ADR-002-database.md](./adr/ADR-002-database.md) |
| ADR-003 | Брокер сообщений | [ADR-003-message-broker.md](./adr/ADR-003-message-broker.md) |
| ADR-004 | Доставка данных в аналитику | [ADR-004-analytics-data-delivery.md](./adr/ADR-004-analytics-data-delivery.md) |
| ADR-005 | Стиль саги | [ADR-005-saga-style.md](./adr/ADR-005-saga-style.md) |
| ADR-006 | Провайдер оплаты и план выхода | [ADR-006-payment-vendor-lockin.md](./adr/ADR-006-payment-vendor-lockin.md) |
| ADR-007 | Статус оплаты на сервере | [ADR-007-payment-status-server-side.md](./adr/ADR-007-payment-status-server-side.md) |
| ADR-008 | Аварийное восстановление (DR) | [ADR-008-disaster-recovery.md](./adr/ADR-008-disaster-recovery.md) |
| ADR-009 | Перенос учёта из WMS (Strangler Fig) | [ADR-009-wms-migration-strangler.md](./adr/ADR-009-wms-migration-strangler.md) |

---

## 1. От бизнес-ценности к решению

| ID | Business KPI | FR / NFR | Архитектура (C2) | ADR | Обоснование |
|---|---|---|---|---|---|
| **TR-01** | Доля выдач с НП без подтверждения оплаты: **0,1% → < 0,01%**<br>[паспорт](./02-capability-passport.md) · [lineage](./data/06-data-model.md) | [FR-01, FR-02, FR-05](./04-requirements-and-prototype.md)<br>NFR-01: первый ответ ≤ 2 с в **95%** случаев при загруженной кассе | Сервис выдачи (оркестратор) → Адаптер оплаты (ACL) → Банк<br>[C2](./05-c4-and-adr.md) · [перевод кодов](./data/external-models-mapping.md) | [ADR-005](./adr/ADR-005-saga-style.md) · [ADR-006](./adr/ADR-006-payment-vendor-lockin.md) · [ADR-007](./adr/ADR-007-payment-status-server-side.md) | Три исхода вместо двух: `unknown` ≠ отказ. ACL не пускает коды банка в нашу модель. Таймаут 1,5 с внутри бюджета NFR-01 ([§5](./07-integrations.md)) |
| **TR-02** | Lead Time сортцентр → выдача: **44,9 → 32 ч**<br>[паспорт](./02-capability-passport.md) | NFR-01 | АРМ (PWA, IndexedDB) → Сервис выдачи; изоляция контекстов | [ADR-001](./adr/ADR-001-architecture-style.md) — вариант B, **26/35** | Тормозящая сверка или банк не останавливают выдачу. Цена: нужен брокер ([ADR-003](./adr/ADR-003-message-broker.md)) и eventual consistency |
| **TR-03** | Работа точки при обрыве связи, сохранность фактов | [FR-03, FR-04](./04-requirements-and-prototype.md)<br>NFR-02 (**4 ч; выдача с НП приостановлена**), NFR-03 (**0 потерянных событий**), NFR-04 | АРМ с очередью в IndexedDB; `issue_id` создаёт АРМ; `UNIQUE(order_id)`<br>[модель](./data/06-data-model.md) | [ADR-003](./adr/ADR-003-message-broker.md)<br>**[пробел]** отдельного ADR по офлайн-очереди нет — механика только в [C4-описании](./05-c4-and-adr.md) → [G-07](#5-открытые-вопросы-и-план-закрытия) | Офлайн допускается **только для предоплаченных**. Осознанное ограничение, а не недоработка |
| **TR-04** | Возвраты при неявке: **5% → 3,5%** | **— [пробел]** нет FR на уведомления → [G-06](#5-открытые-вопросы-и-план-закрытия) | Сервис приёмки, уведомления | [ADR-004](./adr/ADR-004-analytics-data-delivery.md) — база для прогноза загрузки | ML-кандидат оценён по шести критериям: [07-integrations §10](./07-integrations.md). Стартуем с правила |
| **TR-05** | Автоматическая сверка вместо ручной (DQ-03 заменяет Excel) | [FR-06](./04-requirements-and-prototype.md) — **MoSCoW: Should** | Выдача → Outbox → Kafka → Сверка → Адаптер ERP (ACL, очередь)<br>[§6–7](./07-integrations.md) | [ADR-003](./adr/ADR-003-message-broker.md) · [ADR-005](./adr/ADR-005-saga-style.md) | Outbox: факт и событие в одной транзакции. Приём идемпотентен по `event_id`. ERP вне синхронной цепочки |
| **TR-06** | Прозрачность SLA, разбор споров с франчайзи | FR-06 · [DQ-03, DQ-06](./data/06-data-model.md) | БД выдачи (append-only), журнал аудита, хранилище | [ADR-002](./adr/ADR-002-database.md) · [ADR-004](./adr/ADR-004-analytics-data-delivery.md) | Выдачу нельзя изменить — только возврат ([E2E-04](./quality/e2e-catalog.md)). Спор решается по журналу, не по часам устройства |
| **TR-07** | Замена WMS ПВЗ без остановки 3 500 точек | NFR-02, NFR-04, DQ-02, DQ-04 | Фасад перед WMS, флаг точки в Справочнике, CDC | [ADR-009](./adr/ADR-009-wms-migration-strangler.md) — вариант C, **39/45** | CDC вместо записи приложения в две БД. Обратная синхронизация сохраняет откат. Отключение после 30 дней сверки без расхождений |

---

## 2. От решения к эксплуатации

| ID | Проверка (E2E, негативные ветки) | Production SLI | SLO за 30 суток | Владелец (бизнес) | Связь с ценностью |
|---|---|---|---|---|---|
| **TR-01** | [E2E-01](./quality/e2e-catalog.md): отказ банка (`51`→`declined`), банк молчит (+61 с → `unknown`, новая оплата → 409), повтор команды (один `issue_id` → 200), подмена суммы | АРМ получил `paid`/`declined`/`unknown` ≤ 2 с после первого нажатия «Оплатить» | **≥ 95%** ([NFR-01](./04-requirements-and-prototype.md)) | Финансовый директор ([E5](./data/06-data-model.md)) | Снижение доли неподтверждённых оплат |
| **TR-01** | E2E-01, ветка «банк молчит»: после `paid` списание ровно одно | Подтверждённый `paid`/`declined` ≤ 60 с после запуска | **≥ 99,5%** ([sre-spec](./sre/sre-spec.md)) | Финансовый директор | Исключение двойных списаний |
| **TR-01** | [DQ-05](./data/06-data-model.md) при записи: выдача с НП только при `paid` | Доля выдач с НП с оплатой ≠ `paid` (`fact_issue.payment_not_confirmed`) | DQ-05: **0**<br>KPI: **< 0,01%** | Финансовый директор | [Lineage метрики](./data/06-data-model.md) §6 |
| **TR-02** | Нагрузочный тест «касса + ПВЗ». Пик ≈ **100 выдач/с** ([capacity](./capacity-plan.md), [ADR-009](./adr/ADR-009-wms-migration-strangler.md)) | Доля ответов на запуск оплаты ≤ 2 с | ≥ 95% | Руководитель сети ПВЗ ([E6](./data/06-data-model.md)) | Сокращение очереди в пик 17:00–18:00 |
| **TR-03** | [E2E-02](./quality/e2e-catalog.md): 30 предоплаченных выдач, 4 ч без связи; НП без связи → блок; обрыв после 12 событий; маркетплейс 5xx 30 мин → дошли все 30 | Сервер подтвердил выдачу ≤ 5 мин после первого восстановления связи с API | **≥ 99,9%** | Руководитель сети ПВЗ | [NFR-03](./04-requirements-and-prototype.md): 0 потерянных событий |
| **TR-03** | [DQ-01](./data/06-data-model.md) (100% полнота), DQ-02 (`UNIQUE(order_id)`) | Возраст старейшего неотправленного события в очереди АРМ | DQ-04: ≤ 15 мин; после офлайна ≤ 4 ч 15 мин, **99%** | Стюард (архитектор данных) | Сохранность фактов при офлайне |
| **TR-05** | [E2E-03](./quality/e2e-catalog.md): 35 выдач, сумма НП = сумме `paid`; одно расхождение; ERP — один документ на `shift_id`; ERP недоступна → очередь; дубль → учтён один раз; закрытие оператором → 403 | Реестр сохранён, ERP подтвердила приём ≤ 15 мин после запроса закрытия | **≥ 99%** | Финансовый директор ([E7](./data/06-data-model.md)) | DQ-03 (0 расхождений) заменяет ручную сверку |
| **TR-06** | [E2E-04](./quality/e2e-catalog.md): возврат только старшим смены (оператор → 403), без причины → 422, банк молчит → `refund_pending`, один возврат | Доля возвратов с причиной, зафиксированных в аудите | **[пробел]** SLO нет; E2E-04 привязан только к угрозам → [G-03](#5-открытые-вопросы-и-план-закрытия) | Руководитель сети ПВЗ | Доказательная база в спорах |
| **TR-07** | Сверка контуров на каждой фазе; откат по флагу точки ([migration/](./migration/)) | Отставание CDC; расхождения сверки за сутки | **0 расхождений 30 дней** до отключения WMS | Руководитель сети ПВЗ | Миграция без потери фактов |
| **DR** | Проверки из [ADR-008 «Пересмотр»](./adr/ADR-008-disaster-recovery.md): оплата в NFR-01 с репликацией; восстановление за 30 мин; нет повторных списаний; корректный добор событий | RTO / RPO по компонентам ([sre-spec §6](./sre/sre-spec.md)) | Выдача и Оплата: **30 мин / 0**<br>Приёмка и Сверка: 60 мин / 0<br>Kafka: 60 мин / ≤ 1 мин + добор из Outbox<br>Аудит: 4 ч / 0<br>Справочник: 4 ч / 24 ч<br>Хранилище: 24 ч / 24 ч | Исполнитель — архитектор платформы;<br>риск принимает Финансовый директор | Тёплый резерв во втором ЦОД |

---

## 3. Кросс-проверка согласованности

### 3.1. Экономика ↔ архитектура

| Показатель | Значение | Источник |
|---|---|---|
| TCO за запуск + 3 года | **66,5 млн ₽** (CapEx 12,0 + OpEx 54,5) | [tco-3-year.md](./tco-3-year.md) |
| Годовой OpEx контура выдачи | **18,0 млн ₽** | [tco-3-year.md](./tco-3-year.md) |
| Завершённых выдач в год | 300 млн × 95% = **285 млн** | [cost-to-serve.md](./cost-to-serve.md) |
| Cost-to-Serve | **≈ 0,063 ₽ за выдачу** | [cost-to-serve.md](./cost-to-serve.md) |
| Бюджет −30% | 12,6 млн ₽: подписки −2,0; тестовые среды −2,4; некритичная телеметрия −1,0. **DR и мониторинг сохраняем** | [tco-3-year.md](./tco-3-year.md) |
| Нагрузка ×10 | 30,0 млн ₽: узлы выдачи 3 → 19 (+4,8); PostgreSQL/Kafka/трафик (+7,2). Резерв N+1 сохраняется | [tco-3-year.md](./tco-3-year.md) · [capacity-plan.md](./capacity-plan.md) |


### 3.2. Миграция ↔ архитектура
[ADR-009](./adr/ADR-009-wms-migration-strangler.md) не противоречит [C2](./05-c4-and-adr.md): фасад перед WMS, флаг точки в Справочнике ([E4](./data/06-data-model.md), владелец — руководитель сети ПВЗ). Данные через **CDC**, приложение не пишет в две БД. Обратная синхронизация обеспечивает откат. Триггер пересмотра: двойные расходы > бюджета TCO на **25%**. Детали — [migration/](./migration/).

### 3.3. Безопасность ↔ требования
[E2E-01](./quality/e2e-catalog.md) (подмена суммы) и E2E-03/04 (403 при попытке оператора закрыть смену или оформить возврат) проверяют разграничение доступа. Возврат — прерогатива старшего смены: ответственность не перекладывается на линейного оператора. Матрица доступа — [security/](./security/).



