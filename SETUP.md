# Bull Charge - Setup Instructions

## Настройка CoreData модели

1. Откройте проект в Xcode
2. В Project Navigator найдите папку `BullCharge/Core/Data/`
3. Убедитесь, что файл `BullChargeModel.xcdatamodeld` добавлен в проект:
   - Если файл отсутствует, создайте новый Data Model через File → New → File → Data Model
   - Назовите его `BullChargeModel`
   - Добавьте две сущности:

### GoalEntity
- `id` (UUID, не optional)
- `title` (String, не optional)
- `targetAmount` (Double, не optional)
- `currentCharge` (Double, не optional, default: 0)
- `chargePerDay` (Double, не optional, default: 0)
- `deadline` (Date, optional)
- `isCompleted` (Boolean, не optional, default: NO)
- `createdAt` (Date, не optional)
- Relationship: `dailyCharges` (to many, inverse: `goal`, delete rule: Cascade)

### DailyChargeEntity
- `id` (UUID, не optional)
- `date` (Date, не optional)
- `isCompleted` (Boolean, не optional, default: NO)
- Relationship: `goal` (to one, inverse: `dailyCharges`, delete rule: Nullify)

4. В настройках Data Model установите:
   - Codegen: Class Definition (или Manual/None если используете отдельные файлы)
   - Module: Current Product Module

## Настройка проекта

1. Убедитесь, что минимальная версия iOS установлена на 16.6 или выше
2. Проверьте, что все файлы добавлены в Target Membership
3. Убедитесь, что используется SwiftUI (не UIKit для основных экранов)

## Запуск

1. Соберите проект (Cmd+B)
2. Запустите на симуляторе или устройстве (Cmd+R)

## Структура проекта

```
BullCharge/
├── Core/
│   ├── Data/
│   │   ├── CoreDataStack.swift
│   │   ├── DataService.swift
│   │   ├── Entities/
│   │   └── BullChargeModel.xcdatamodeld
│   ├── Models/
│   ├── Services/
│   └── Utilities/
├── Modules/
│   ├── Dashboard/
│   ├── GoalList/
│   ├── GoalCreator/
│   ├── DailyCheckIn/
│   ├── GoalDetail/
│   └── Victory/
└── Coordinator/
```

## Примечания

- Все тексты в приложении на английском языке
- Цветовая палитра определена в `ColorPalette.swift`
- Анимация быка реализована через SwiftUI Shapes и Path
- CoreData используется для персистентного хранения данных

