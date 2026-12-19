# GREEk for iOS / iPadOS

Исходники iOS-версии браузера GREEk (UIKit + WKWebView).

## Сборка

Требуется macOS с Xcode 15+:

1. Откройте `GREEk/GREEk.xcodeproj`.
2. В Signing & Capabilities выберите свою команду Apple ID.
3. Подключите iPhone/iPad или выберите симулятор и нажмите Run.

Готовая неподписанная сборка .ipa собирается GitHub Actions (workflow `Build iOS IPA`) и публикуется в Releases.

## Возможности

- вкладки, адресная строка, поиск Яндекс / Google / DuckDuckGo;
- 25 тем, GX-режим, меню и настройки в стиле настольной версии;
- стартовая страница с часами, поиском и новогодними анимированными обоями;
- JavaScript, localStorage, fetch, window.open, JS-диалоги.