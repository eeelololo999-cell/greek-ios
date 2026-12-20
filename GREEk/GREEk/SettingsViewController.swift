import UIKit

enum SettingsSection: Int {
    case appearance, themes, wallpaper, search, gx, about
}

struct MenuItem {
    let glyph: String
    let title: String
    let subtitle: String
    let action: String
}

final class MenuViewController: UITableViewController {
    private let items: [MenuItem]
    private let theme: ThemeData
    private let onSelect: (String) -> Void

    init(items: [MenuItem], theme: ThemeData, onSelect: @escaping (String) -> Void) {
        self.items = items
        self.theme = theme
        self.onSelect = onSelect
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "GREEk — меню"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Закрыть", style: .done, target: self, action: #selector(close))
        styleTable()
    }

    private func styleTable() {
        view.backgroundColor = theme.bg
        tableView.backgroundColor = theme.bg
        tableView.separatorColor = theme.border
        navigationController?.navigationBar.barTintColor = theme.panel
        navigationController?.navigationBar.tintColor = theme.accent
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: theme.text]
    }

    @objc private func close() { dismiss(animated: true) }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { items.count }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = items[indexPath.row]
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        cell.backgroundColor = theme.panel2
        cell.textLabel?.text = "\(item.glyph)  \(item.title)"
        cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        cell.textLabel?.textColor = theme.text
        cell.detailTextLabel?.text = item.subtitle
        cell.detailTextLabel?.textColor = theme.muted
        cell.accessoryType = .disclosureIndicator
        cell.tintColor = theme.accent
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let action = items[indexPath.row].action
        let handler = onSelect
        dismiss(animated: true) { handler(action) }
    }
}

final class SettingsViewController: UITableViewController {
    private weak var browser: BrowserController?
    private let initialTab: SettingsSection

    init(browser: BrowserController, initialTab: SettingsSection) {
        self.browser = browser
        self.initialTab = initialTab
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Настройки GREEk"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Готово", style: .done, target: self, action: #selector(close))
        styleTable()
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let row: Int
            switch self.initialTab {
            case .themes: row = 0
            case .wallpaper: row = 2
            case .search: row = 0
            case .gx, .appearance: row = 0
            case .about: row = 0
            }
            let section = self.sectionIndex(for: self.initialTab)
            if section >= 0 && row < self.tableView.numberOfRows(inSection: section) {
                self.tableView.scrollToRow(at: IndexPath(row: row, section: section), at: .top, animated: false)
            }
        }
    }

    private func sectionIndex(for tab: SettingsSection) -> Int {
        switch tab {
        case .appearance, .wallpaper, .gx: return 0
        case .themes: return 1
        case .search: return 2
        case .about: return 4
        }
    }

    private func styleTable() {
        guard let browser = browser else { return }
        let t = browser.theme
        view.backgroundColor = t.bg
        tableView.backgroundColor = t.bg
        tableView.separatorColor = t.border
        navigationController?.navigationBar.barTintColor = t.panel
        navigationController?.navigationBar.tintColor = t.accent
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: t.text]
        navigationController?.navigationBar.largeTitleTextAttributes = [.foregroundColor: t.text]
    }

    @objc private func close() { dismiss(animated: true) }

    override func numberOfSections(in tableView: UITableView) -> Int { 5 }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return "Внешний вид и поведение"
        case 1: return "Темы"
        case 2: return "Поиск"
        case 3: return "GX-режим"
        case 4: return "О браузере"
        default: return nil
        }
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 2
        case 1: return 1
        case 2: return 1
        case 3: return 0
        case 4: return 3
        default: return 0
        }
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let browser = browser else { return UITableViewCell() }
        let t = browser.theme
        if indexPath.section == 0 {
            if indexPath.row == 0 {
                let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
                cell.backgroundColor = t.panel2
                cell.textLabel?.text = "GX-режим для геймеров"
                cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 15)
                cell.textLabel?.textColor = t.text
                cell.detailTextLabel?.text = "Стиль Opera GX, нижняя панель и GX Corner"
                cell.detailTextLabel?.textColor = t.muted
                let sw = UISwitch()
                sw.isOn = browser.gxMode
                sw.onTintColor = t.accent
                sw.addTarget(self, action: #selector(gxSwitchChanged(_:)), for: .valueChanged)
                cell.accessoryView = sw
                cell.selectionStyle = .none
                return cell
            }
            let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
            cell.backgroundColor = t.panel2
            cell.textLabel?.text = "Новогодние анимированные обои"
            cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 15)
            cell.textLabel?.textColor = t.text
            cell.detailTextLabel?.text = browser.nyWallpaper ? "Включены · сцена \(browser.nyPreset)" : "Выключены"
            cell.detailTextLabel?.textColor = t.muted
            cell.accessoryType = .disclosureIndicator
            cell.tintColor = t.accent
            return cell
        }
        if indexPath.section == 1 {
            let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
            cell.backgroundColor = t.panel2
            cell.textLabel?.text = "Выбрать тему"
            cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 15)
            cell.textLabel?.textColor = t.text
            cell.detailTextLabel?.text = "Текущая: \(t.name) · всего \(ThemeData.themes.count)"
            cell.detailTextLabel?.textColor = t.muted
            cell.accessoryType = .disclosureIndicator
            cell.tintColor = t.accent
            return cell
        }
        if indexPath.section == 2 {
            let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
            cell.backgroundColor = t.panel2
            cell.textLabel?.text = "Поисковая система"
            cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 15)
            cell.textLabel?.textColor = t.text
            cell.detailTextLabel?.text = "Текущая: \(SearchEngineInfo.byId(browser.searchEngine).name)"
            cell.detailTextLabel?.textColor = t.muted
            cell.accessoryType = .disclosureIndicator
            cell.tintColor = t.accent
            return cell
        }
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        cell.backgroundColor = t.panel2
        cell.textLabel?.textColor = t.text
        cell.detailTextLabel?.textColor = t.muted
        cell.selectionStyle = .none
        if indexPath.row == 0 {
            cell.textLabel?.text = "GREEk 1.0.1 (iOS)"
            cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 15)
            cell.detailTextLabel?.text = "iPhone и iPad · WebKit / WKWebView"
        } else if indexPath.row == 1 {
            cell.textLabel?.text = "Возможности"
            cell.detailTextLabel?.text = "26 тем, GX-режим, 3 поисковика, новогодние анимированные обои"
        } else {
            cell.textLabel?.text = "Меню"
            cell.detailTextLabel?.text = "Вертикальное меню и настройки в духе настольной версии"
        }
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let browser = browser else { return }
        if indexPath.section == 0 && indexPath.row == 1 {
            showWallpaperPicker(browser)
        } else if indexPath.section == 1 {
            navigationController?.pushViewController(ThemeListViewController(browser: browser), animated: true)
        } else if indexPath.section == 2 {
            showEnginePicker(browser)
        }
    }

    @objc private func gxSwitchChanged(_ sender: UISwitch) {
        browser?.setGX(sender.isOn)
        styleTable()
        tableView.reloadData()
    }

    private func showWallpaperPicker(_ browser: BrowserController) {
        let sheet = UIAlertController(title: "Новогодние анимированные обои", message: "Выберите сцену или выключите анимацию", preferredStyle: .actionSheet)
        let scenes = [("ny-snow", "Снегопад"), ("ny-garland", "Гирлянда"), ("ny-fireworks", "Салют"), ("ny-aurora", "Северное сияние"), ("ny-tree", "Ёлочка")]
        for (id, name) in scenes {
            let mark = (browser.nyWallpaper && browser.nyPreset == id) ? "✓ " : ""
            sheet.addAction(UIAlertAction(title: mark + name, style: .default) { [weak self, weak browser] _ in
                browser?.setNyPreset(id)
                self?.tableView.reloadData()
            })
        }
        sheet.addAction(UIAlertAction(title: "Выключить", style: .destructive) { [weak self, weak browser] _ in
            browser?.setNyWallpaper(false)
            self?.tableView.reloadData()
        })
        sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        if let pop = sheet.popoverPresentationController {
            pop.sourceView = view
            pop.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
        }
        present(sheet, animated: true)
    }

    private func showEnginePicker(_ browser: BrowserController) {
        let sheet = UIAlertController(title: "Поисковая система", message: nil, preferredStyle: .actionSheet)
        for e in SearchEngineInfo.all {
            let mark = e.id == browser.searchEngine ? "✓ " : ""
            sheet.addAction(UIAlertAction(title: mark + e.name, style: .default) { [weak self, weak browser] _ in
                browser?.setEngine(e.id)
                self?.tableView.reloadData()
            })
        }
        sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        if let pop = sheet.popoverPresentationController {
            pop.sourceView = view
            pop.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
        }
        present(sheet, animated: true)
    }
}

final class ThemeListViewController: UITableViewController {
    private weak var browser: BrowserController?

    init(browser: BrowserController) {
        self.browser = browser
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Темы GREEk"
        if let t = browser?.theme {
            view.backgroundColor = t.bg
            tableView.backgroundColor = t.bg
            tableView.separatorColor = t.border
            navigationController?.navigationBar.tintColor = t.accent
            navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: t.text]
        }
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return ThemeData.themes.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let theme = ThemeData.themes[indexPath.row]
        let browser = self.browser
        let current = browser?.theme.id == theme.id
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        cell.backgroundColor = theme.panel
        cell.textLabel?.text = theme.name
        cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        cell.textLabel?.textColor = theme.text
        cell.detailTextLabel?.text = theme.light ? "Светлая тема" : "Тёмная тема"
        cell.detailTextLabel?.textColor = theme.muted
        cell.accessoryType = current ? .checkmark : .none
        cell.tintColor = theme.accent
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let theme = ThemeData.themes[indexPath.row]
        browser?.setTheme(theme.id)
        tableView.reloadData()
    }
}
