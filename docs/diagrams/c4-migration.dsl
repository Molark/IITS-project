/*
 * Граница миграции с WMS ПВЗ (ADR-009, Тема 4.2).
 * Расширяет основную модель c4-workspace.dsl, сам её не меняет.
 * Открыть: Structurizr Lite или CLI рядом с c4-workspace.dsl
 */
workspace extends c4-workspace.dsl {

    model {
        wms = softwareSystem "WMS ПВЗ (legacy)" "Старый учёт заказов на точке. Заменяется по ADR-009, отключается после миграции" "External"

        !element pvz {
            facade = container "Фасад маршрутизации" "Направляет запросы АРМ в WMS или в новый контур по флагу точки (ADR-009)" "API Gateway"
            migAcl = container "ACL миграции" "Читает изменения WMS из Kafka (CDC), переводит коды в нашу модель, пишет идемпотентно" "Java"
        }

        arm -> facade "Поиск и приёмка заказа" "HTTPS, синхронно"
        facade -> wms "Точки, ещё не переведённые" "HTTPS, синхронно"
        facade -> intake "Переведённые точки: приёмка, поиск" "HTTPS, синхронно"
        facade -> issue "Переведённые точки: карточка заказа" "HTTPS, синхронно"
        facade -> mdm "Читает флаг владельца точки" "HTTPS"
        wms -> broker "Изменения заказов через CDC (legacy.wms.orders.v1)" "CDC, асинхронно" "Async"
        migAcl -> broker "Читает изменения WMS (CDC) и события нового контура" "Kafka, асинхронно" "Async"
        migAcl -> intakeDb "Идемпотентная запись по order_id + wms_version" "SQL"
        migAcl -> wms "Обратная синхронизация до отключения WMS" "API WMS, асинхронно" "Async"
        recon -> wms "Сверка миграции: читает заказы WMS" "SQL, только чтение"
    }

    views {
        container pvz "C2-migration" {
            title "C2 · Граница миграции с WMS ПВЗ · ADR-009"
            include operator arm facade wms issue intake intakeDb broker migAcl recon mdm
            exclude "arm -> issue"
            exclude "arm -> intake"
            autoLayout lr
        }
    }
}
