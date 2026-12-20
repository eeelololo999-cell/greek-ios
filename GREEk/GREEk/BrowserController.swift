import UIKit
import WebKit

final class WeakScriptHandler: NSObject, WKScriptMessageHandler {
    weak var delegate: WKScriptMessageHandler?

    init(_ delegate: WKScriptMessageHandler) {
        self.delegate = delegate
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        delegate?.userContentController(userContentController, didReceive: message)
    }
}

final class BrowserController: UIViewController, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, UITextFieldDelegate {
    final class Tab {
        let id = UUID()
        let webView: WKWebView
        var title: String = "Новая вкладка"
        var url: String? = nil
        var isStart: Bool = true
        init(webView: WKWebView) { self.webView = webView }
    }

    let prefs = UserDefaults.standard
    var theme: ThemeData
    var searchEngine: String
    var gxMode: Bool
    var nyWallpaper: Bool
    var nyPreset: String

    private var tabs: [Tab] = []
    private var activeIndex: Int = 0

    private let topBar = UIView()
    private let logoLabel = UILabel()
    private let gxBadge = UILabel()
    private let tabsButton = UIButton(type: .system)
    private let menuButton = UIButton(type: .system)
    private let navBar = UIView()
    private let backButton = UIButton(type: .system)
    private let forwardButton = UIButton(type: .system)
    private let reloadButton = UIButton(type: .system)
    private let addressField = UITextField()
    private let goButton = UIButton(type: .system)
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private let tabStrip = UIScrollView()
    private let contentContainer = UIView()
    private let gxBar = UIView()
    private var gxButtons: [UIButton] = []
    private var titleObservation: NSKeyValueObservation?
    private var progressObservation: NSKeyValueObservation?

    init() {
        let p = UserDefaults.standard
        theme = ThemeData.byId(p.string(forKey: "theme"))
        searchEngine = p.string(forKey: "searchEngine") ?? "yandex"
        gxMode = p.bool(forKey: "gxMode")
        nyWallpaper = p.bool(forKey: "nyWallpaper")
        nyPreset = p.string(forKey: "nyPreset") ?? "ny-snow"
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = theme.bg
        buildChrome()
        addTab(activate: true)
        applyTheme()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return theme.light ? .darkContent : .lightContent
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let w = view.bounds.width
        let h = view.bounds.height
        let safe = view.safeAreaInsets
        var y = safe.top
        topBar.frame = CGRect(x: 0, y: y, width: w, height: 44)
        y += 44
        navBar.frame = CGRect(x: 0, y: y, width: w, height: 50)
        y += 50
        progressView.frame = CGRect(x: 0, y: y, width: w, height: 3)
        y += 3
        tabStrip.frame = CGRect(x: 0, y: y, width: w, height: 40)
        y += 40
        let gxHeight: CGFloat = gxMode ? 48 : 0
        let bottomY = h - safe.bottom
        gxBar.isHidden = !gxMode
        if gxMode {
            gxBar.frame = CGRect(x: 0, y: bottomY - gxHeight, width: w, height: gxHeight)
        }
        let contentBottom = bottomY - gxHeight
        contentContainer.frame = CGRect(x: 0, y: y, width: w, height: max(0, contentBottom - y))
        for tab in tabs {
            tab.webView.frame = contentContainer.bounds
        }
        layoutBars()
    }

    private func buildChrome() {
        topBar.addSubview(logoLabel)
        topBar.addSubview(gxBadge)
        topBar.addSubview(tabsButton)
        topBar.addSubview(menuButton)
        view.addSubview(topBar)

        logoLabel.text = "GREEk"
        logoLabel.font = UIFont.italicSystemFont(ofSize: 21)
        logoLabel.text = "GREE\u{2009}k"
        logoLabel.textColor = theme.text

        gxBadge.text = "GX"
        gxBadge.font = UIFont.boldSystemFont(ofSize: 10)
        gxBadge.textAlignment = .center
        gxBadge.layer.cornerRadius = 6
        gxBadge.layer.masksToBounds = true

        styleBarButton(tabsButton, title: "Вкладки · 1", size: 12)
        tabsButton.addTarget(self, action: #selector(showTabsDialog), for: .touchUpInside)
        styleBarButton(menuButton, title: "☰", size: 20)
        menuButton.addTarget(self, action: #selector(openMenu), for: .touchUpInside)

        navBar.addSubview(backButton)
        navBar.addSubview(forwardButton)
        navBar.addSubview(reloadButton)
        navBar.addSubview(addressField)
        navBar.addSubview(goButton)
        view.addSubview(navBar)

        styleBarButton(backButton, title: "‹", size: 26)
        styleBarButton(forwardButton, title: "›", size: 26)
        styleBarButton(reloadButton, title: "↻", size: 20)
        backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        forwardButton.addTarget(self, action: #selector(goForward), for: .touchUpInside)
        reloadButton.addTarget(self, action: #selector(reloadPage), for: .touchUpInside)

        addressField.placeholder = "Поиск или адрес сайта"
        addressField.borderStyle = .none
        addressField.layer.cornerRadius = 12
        addressField.layer.borderWidth = 1
        addressField.font = UIFont.systemFont(ofSize: 14)
        addressField.autocapitalizationType = .none
        addressField.autocorrectionType = .no
        addressField.keyboardType = .webSearch
        addressField.returnKeyType = .go
        addressField.delegate = self
        addressField.clearButtonMode = .whileEditing
        addressField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1))
        addressField.leftViewMode = .always

        styleBarButton(goButton, title: "→", size: 20)
        goButton.addTarget(self, action: #selector(navigateFromAddress), for: .touchUpInside)

        progressView.trackTintColor = .clear
        progressView.isHidden = true
        view.addSubview(progressView)

        tabStrip.showsHorizontalScrollIndicator = false
        tabStrip.layer.borderWidth = 1
        view.addSubview(tabStrip)

        contentContainer.clipsToBounds = true
        view.addSubview(contentContainer)

        gxBar.isHidden = !gxMode
        view.addSubview(gxBar)
        let titles = ["СТАРТ", "GX CORNER", "ВКЛАДКИ", "НАСТРОЙКИ"]
        let selectors: [Selector] = [#selector(gxStart), #selector(gxCorner), #selector(showTabsDialog), #selector(openSettingsAction)]
        gxButtons = titles.enumerated().map { index, title in
            let b = UIButton(type: .system)
            b.setTitle(title, for: .normal)
            b.titleLabel?.font = UIFont.boldSystemFont(ofSize: 10.5)
            b.addTarget(self, action: selectors[index], for: .touchUpInside)
            gxBar.addSubview(b)
            return b
        }
    }

    private func styleBarButton(_ button: UIButton, title: String, size: CGFloat) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: size)
        button.setContentHuggingPriority(.required, for: .horizontal)
        button.setContentCompressionResistancePriority(.required, for: .horizontal)
    }

    private func layoutBars() {
        let topBounds = topBar.bounds
        let topPad: CGFloat = 10
        menuButton.frame = CGRect(x: topBounds.width - 44, y: 2, width: 40, height: 40)
        tabsButton.frame = CGRect(x: topBounds.width - 44 - 130, y: 4, width: 124, height: 36)
        gxBadge.frame = CGRect(x: 88, y: 12, width: 30, height: 18)
        logoLabel.frame = CGRect(x: topPad, y: 2, width: 78, height: 40)

        let nb = navBar.bounds
        let btnW: CGFloat = 34
        backButton.frame = CGRect(x: 4, y: 4, width: btnW, height: 42)
        forwardButton.frame = CGRect(x: 4 + btnW, y: 4, width: btnW, height: 42)
        reloadButton.frame = CGRect(x: 4 + btnW * 2, y: 4, width: btnW, height: 42)
        goButton.frame = CGRect(x: nb.width - btnW - 4, y: 4, width: btnW, height: 42)
        let addrX = 4 + btnW * 3 + 4
        addressField.frame = CGRect(x: addrX, y: 6, width: max(40, nb.width - addrX - btnW - 10), height: 38)

        let gb = gxBar.bounds
        let gw = gb.width / CGFloat(max(1, gxButtons.count))
        for (i, b) in gxButtons.enumerated() {
            b.frame = CGRect(x: CGFloat(i) * gw, y: 0, width: gw, height: gb.height)
        }
    }

    // MARK: - Theme and state

    func applyTheme() {
        view.backgroundColor = theme.bg
        applyTheme(theme)
        if let current = currentTab, current.isStart {
            loadStartPage(into: current)
        }
        refreshChrome()
    }

    private func applyTheme(_ t: ThemeData) {
        topBar.backgroundColor = t.panel
        navBar.backgroundColor = t.panel
        tabStrip.backgroundColor = t.panel
        tabStrip.layer.borderColor = t.border.cgColor
        gxBar.backgroundColor = t.panel2
        contentContainer.backgroundColor = t.bg
        logoLabel.textColor = t.text
        gxBadge.textColor = t.onAccent
        gxBadge.backgroundColor = t.accent
        for b in [tabsButton, menuButton, backButton, forwardButton, reloadButton, goButton] {
            b.tintColor = t.accent
            b.setTitleColor(t.text, for: .normal)
        }
        for b in gxButtons {
            b.setTitleColor(t.accent, for: .normal)
        }
        addressField.backgroundColor = t.panel2
        addressField.textColor = t.text
        addressField.tintColor = t.accent
        addressField.layer.borderColor = t.border.cgColor
        addressField.attributedPlaceholder = NSAttributedString(string: "Поиск или адрес сайта", attributes: [.foregroundColor: t.muted])
        progressView.progressTintColor = t.accent
        setNeedsStatusBarAppearanceUpdate()
    }

    private func refreshChrome() {
        tabsButton.setTitle("Вкладки · \(tabs.count)", for: .normal)
        let gxVisible = gxMode
        gxBar.isHidden = !gxVisible
        if let yourTab = currentTab {
            if yourTab.isStart {
                addressField.text = ""
            } else {
                if addressField.text != yourTab.url { addressField.text = yourTab.url }
            }
            backButton.isEnabled = yourTab.webView.canGoBack
            forwardButton.isEnabled = yourTab.webView.canGoForward
        }
        rebuildTabStrip()
        view.setNeedsLayout()
    }

    private func rebuildTabStrip() {
        tabStrip.subviews.forEach { $0.removeFromSuperview() }
        let h = tabStrip.bounds.height
        var x: CGFloat = 6
        for (i, tab) in tabs.enumerated() {
            let title = tab.title.isEmpty ? "Новая вкладка" : tab.title
            let chip = UIButton(type: .system)
            chip.setTitle(String(title.prefix(22)), for: .normal)
            chip.titleLabel?.font = UIFont.boldSystemFont(ofSize: 11.5)
            chip.setTitleColor(i == activeIndex ? theme.accent : theme.muted, for: .normal)
            chip.backgroundColor = i == activeIndex ? theme.panel2 : .clear
            chip.layer.cornerRadius = 9
            chip.layer.borderWidth = 1
            chip.layer.borderColor = (i == activeIndex ? theme.accent : theme.border).cgColor
            let width = min(150, max(76, title.count * 8 + 28))
            chip.frame = CGRect(x: x, y: 5, width: CGFloat(width), height: max(28, h - 10))
            chip.tag = i
            chip.addTarget(self, action: #selector(tabChipTapped(_:)), for: .touchUpInside)
            tabStrip.addSubview(chip)
            x += CGFloat(width) + 6
        }
        tabStrip.contentSize = CGSize(width: x + 6, height: h)
    }

    // MARK: - Tabs

    var currentTab: Tab? {
        guard activeIndex >= 0 && activeIndex < tabs.count else { return nil }
        return tabs[activeIndex]
    }

    private func makeWebView() -> WKWebView {
        let config = WKWebViewConfiguration()
        config.defaultWebpagePreferences.allowsContentJavaScript = true
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        if #available(iOS 15.4, *) {
            config.preferences.isElementFullscreenEnabled = true
        }
        config.applicationNameForUserAgent = "Version/18.0 Mobile/15E148 Safari/604.1"
        let ucc = WKUserContentController()
        ucc.add(WeakScriptHandler(self), name: "greek")
        config.userContentController = ucc
        let wv = WKWebView(frame: contentContainer.bounds, configuration: config)
        wv.navigationDelegate = self
        wv.uiDelegate = self
        wv.allowsBackForwardNavigationGestures = true
        wv.backgroundColor = theme.bg
        wv.isOpaque = false
        wv.scrollView.backgroundColor = theme.bg
        return wv
    }

    @discardableResult
    private func addTab(activate: Bool, url: String? = nil) -> Tab {
        if tabs.count >= 24 {
            let alert = UIAlertController(title: "GREEk", message: "Открыто максимум 24 вкладки. Закройте одну из них.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            present(alert, animated: true)
            return currentTab ?? tabs[0]
        }
        let tab = Tab(webView: makeWebView())
        tabs.append(tab)
        contentContainer.addSubview(tab.webView)
        tab.webView.frame = contentContainer.bounds
        if activate || tabs.count == 1 {
            activeIndex = tabs.count - 1
            attachActive()
        }
        tab.isStart = true
        if let url = url, let u = URL(string: url) {
            tab.isStart = false
            tab.webView.load(URLRequest(url: u))
        } else {
            loadStartPage(into: tab)
        }
        refreshChrome()
        return tab
    }

    private func attachActive() {
        guard let active = currentTab else { return }
        for tab in tabs {
            tab.webView.isHidden = (tab !== active)
        }
        contentContainer.bringSubviewToFront(active.webView)
        observeProgress(for: active)
    }

    private func observeProgress(for tab: Tab) {
        titleObservation?.invalidate()
        progressObservation?.invalidate()
        titleObservation = tab.webView.observe(\.title, options: [.new]) { [weak self, weak tab] _, _ in
            guard let self = self, let tab = tab, tab === self.currentTab else { return }
            if let t = tab.webView.title, !t.isEmpty, !tab.isStart { tab.title = t }
            self.rebuildTabStrip()
        }
        progressObservation = tab.webView.observe(\.estimatedProgress, options: [.new]) { [weak self] _, change in
            guard let self = self else { return }
            let p = Float(change.newValue ?? 0)
            self.progressView.isHidden = p >= 1.0
            self.progressView.setProgress(p, animated: true)
        }
    }

    func loadStartPage(into tab: Tab) {
        tab.isStart = true
        tab.title = "Новая вкладка"
        tab.url = nil
        let output = StartPage.html(theme: theme, gx: gxMode, engine: SearchEngineInfo.byId(searchEngine), ny: nyWallpaper, preset: nyPreset)
        tab.webView.loadHTMLString(output, baseURL: URL(string: "https://greek.start/"))
    }

    private func reloadStartTabs() {
        for tab in tabs where tab.isStart {
            loadStartPage(into: tab)
        }
        refreshChrome()
    }

    @objc private func tabChipTapped(_ sender: UIButton) {
        guard sender.tag >= 0 && sender.tag < tabs.count else { return }
        activeIndex = sender.tag
        attachActive()
        refreshChrome()
    }

    @objc private func showTabsDialog() {
        let sheet = UIAlertController(title: "Вкладки (\(tabs.count))", message: nil, preferredStyle: actionSheetStyle())
        for (i, tab) in tabs.enumerated() {
            let title = (i == activeIndex ? "● " : "   ") + (tab.title.isEmpty ? "Новая вкладка" : tab.title)
            sheet.addAction(UIAlertAction(title: title, style: .default) { [weak self] _ in
                self?.activeIndex = i
                self?.attachActive()
                self?.refreshChrome()
            })
        }
        sheet.addAction(UIAlertAction(title: "Новая вкладка", style: .default) { [weak self] _ in self?.addTab(activate: true) })
        sheet.addAction(UIAlertAction(title: "Закрыть текущую", style: .destructive) { [weak self] _ in self?.closeCurrentTab() })
        sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(sheet, animated: true)
    }

    private func closeCurrentTab() {
        guard activeIndex >= 0 && activeIndex < tabs.count else { return }
        let tab = tabs.remove(at: activeIndex)
        tab.webView.stopLoading()
        tab.webView.removeFromSuperview()
        if tabs.isEmpty {
            activeIndex = 0
            addTab(activate: true)
        } else {
            activeIndex = min(activeIndex, tabs.count - 1)
            attachActive()
            refreshChrome()
        }
    }

    private func actionSheetStyle() -> UIAlertController.Style {
        return UIDevice.current.userInterfaceIdiom == .pad ? .alert : .actionSheet
    }

    // MARK: - Navigation

    @objc private func goBack() {
        currentTab?.webView.goBack()
    }

    @objc private func goForward() {
        currentTab?.webView.goForward()
    }

    @objc private func reloadPage() {
        guard let tab = currentTab else { return }
        if tab.isStart { loadStartPage(into: tab) } else if tab.webView.url != nil { tab.webView.reload() }
    }

    @objc private func navigateFromAddress() {
        guard let text = addressField.text else { return }
        navigateActive(input: text)
        addressField.resignFirstResponder()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        navigateFromAddress()
        return true
    }

    func navigateActive(input: String) {
        let s = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty, let tab = currentTab else { return }
        if s.lowercased() == "greek://newtab" || s.lowercased() == "about:newtab" {
            loadStartPage(into: tab)
            refreshChrome()
            return
        }
        guard let url = resolveInput(s) else { return }
        tab.isStart = false
        tab.webView.load(URLRequest(url: url))
    }

    private func resolveInput(_ raw: String) -> URL? {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if let url = URL(string: s), let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" {
            return url
        }
        if let url = URL(string: s), url.scheme?.lowercased() == "file" {
            return url
        }
        if !s.contains(" ") && s.contains(".") {
            return URL(string: "https://" + s)
        }
        let q = s.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? s
        return URL(string: SearchEngineInfo.byId(searchEngine).urlTemplate + q)
    }

    // MARK: - WKNavigationDelegate

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        progressView.isHidden = false
        if let tab = tabs.first(where: { $0.webView === webView }) {
            tab.isStart = false
            if let u = webView.url?.absoluteString { tab.url = u }
        }
        if let tab = currentTab, tab.webView === webView {
            refreshChrome()
        }
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        if let tab = tabs.first(where: { $0.webView === webView }), let u = webView.url?.absoluteString {
            tab.url = u
            if tab === currentTab {
                addressField.text = u
                refreshChrome()
            }
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        progressView.isHidden = true
        guard let tab = tabs.first(where: { $0.webView === webView }) else { return }
        if let t = webView.title, !t.isEmpty, !tab.isStart { tab.title = t }
        if let u = webView.url?.absoluteString { tab.url = u }
        if tab === currentTab {
            if !tab.isStart { addressField.text = tab.url }
            backButton.isEnabled = webView.canGoBack
            forwardButton.isEnabled = webView.canGoForward
            rebuildTabStrip()
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        progressView.isHidden = true
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        progressView.isHidden = true
    }

    func webView(_ webView: WKWebView, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        completionHandler(.performDefaultHandling, nil)
    }

    // MARK: - WKUIDelegate

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url?.absoluteString, url.hasPrefix("http") {
            _ = addTab(activate: true, url: url)
        }
        return nil
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = UIAlertController(title: "GREEk", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ОК", style: .default) { _ in completionHandler() })
        present(alert, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let alert = UIAlertController(title: "GREEk", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ОК", style: .default) { _ in completionHandler(true) })
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel) { _ in completionHandler(false) })
        present(alert, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        let alert = UIAlertController(title: "GREEk", message: prompt, preferredStyle: .alert)
        alert.addTextField { field in field.text = defaultText }
        alert.addAction(UIAlertAction(title: "ОК", style: .default) { _ in completionHandler(alert.textFields?.first?.text) })
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel) { _ in completionHandler(nil) })
        present(alert, animated: true)
    }

    // MARK: - WKScriptMessageHandler (start page)

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "greek", let body = message.body as? [String: Any], let type = body["type"] as? String else { return }
        switch type {
        case "search":
            if let q = body["q"] as? String { navigateActive(input: q) }
        case "open":
            if let u = body["url"] as? String { navigateActive(input: u) }
        case "engine":
            if let id = body["id"] as? String { setEngine(id) }
        case "themes":
            openSettings(tab: .themes)
        case "wallpaper":
            openSettings(tab: .wallpaper)
        case "gx":
            setGX(!gxMode)
        case "ny":
            setNyWallpaper(!nyWallpaper)
        case "scene":
            if let id = body["id"] as? String {
                nyPreset = id
                prefs.set(id, forKey: "nyPreset")
                if !nyWallpaper { nyWallpaper = true; prefs.set(true, forKey: "nyWallpaper") }
                reloadStartTabs()
            }
        case "settings":
            openSettings(tab: .appearance)
        default:
            break
        }
    }

    // MARK: - Actions

    @objc private func gxStart() {
        if let tab = currentTab { loadStartPage(into: tab) }
    }

    @objc private func gxCorner() {
        _ = addTab(activate: true, url: "https://store.steampowered.com/")
    }

    func setTheme(_ id: String) {
        prefs.set(id, forKey: "theme")
        theme = ThemeData.byId(id)
        applyTheme()
    }

    func setEngine(_ id: String) {
        prefs.set(id, forKey: "searchEngine")
        searchEngine = id
        reloadStartTabs()
    }

    func setGX(_ on: Bool) {
        gxMode = on
        prefs.set(on, forKey: "gxMode")
        applyTheme()
    }

    func setNyWallpaper(_ on: Bool) {
        nyWallpaper = on
        prefs.set(on, forKey: "nyWallpaper")
        reloadStartTabs()
    }

    func setNyPreset(_ id: String) {
        nyPreset = id
        prefs.set(id, forKey: "nyPreset")
        if !nyWallpaper {
            nyWallpaper = true
            prefs.set(true, forKey: "nyWallpaper")
        }
        reloadStartTabs()
    }

    @objc private func openMenu() {
        let items: [MenuItem] = [
            MenuItem(glyph: "⚙", title: "Настройки", subtitle: "Темы, обои, поиск и GX-режим", action: "settings"),
            MenuItem(glyph: "⚡", title: "GX Corner", subtitle: "Игровой уголок", action: "gxcorner"),
            MenuItem(glyph: "◆", title: "Темы", subtitle: "Текущая: \(theme.name)", action: "themes"),
            MenuItem(glyph: "❄", title: "Новогодние обои", subtitle: nyWallpaper ? "Анимация включена" : "Анимация выключена", action: "ny"),
            MenuItem(glyph: "⌕", title: "Поисковая система", subtitle: "Текущая: \(SearchEngineInfo.byId(searchEngine).name)", action: "engine"),
            MenuItem(glyph: "＋", title: "Новая вкладка", subtitle: "Открыть чистую вкладку", action: "newtab"),
            MenuItem(glyph: "▣", title: "Вкладки", subtitle: "Открыто: \(tabs.count)", action: "tabs"),
            MenuItem(glyph: "ⓘ", title: "О программе", subtitle: "GREEk 1.0.1 (iOS)", action: "about")
        ]
        let vc = MenuViewController(items: items, theme: theme) { [weak self] action in
            guard let self = self else { return }
            switch action {
            case "settings": self.openSettings(tab: .appearance)
            case "gxcorner": self.gxCorner()
            case "themes": self.openSettings(tab: .themes)
            case "ny": self.setNyWallpaper(!self.nyWallpaper)
            case "engine": self.showEnginePicker()
            case "newtab": self.addTab(activate: true)
            case "tabs": self.showTabsDialog()
            case "about": self.showAbout()
            default: break
            }
        }
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .pageSheet
        present(nav, animated: true)
    }

    @objc private func openSettingsAction() {
        openSettings(tab: .appearance)
    }

    func openSettings(tab: SettingsSection) {
        let vc = SettingsViewController(browser: self, initialTab: tab)
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .formSheet
        present(nav, animated: true)
    }

    private func showEnginePicker() {
        let sheet = UIAlertController(title: "Поисковая система", message: nil, preferredStyle: actionSheetStyle())
        for e in SearchEngineInfo.all {
            let mark = e.id == searchEngine ? "✓ " : ""
            sheet.addAction(UIAlertAction(title: mark + e.name, style: .default) { [weak self] _ in self?.setEngine(e.id) })
        }
        sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(sheet, animated: true)
    }

    private func showAbout() {
        let alert = UIAlertController(title: "О браузере GREEk", message: "GREEk 1.0.1 (iOS)\nКастомный браузер для iPhone и iPad на WebKit (WKWebView).\n\n26 тем, GX-режим, поисковики Яндекс / Google / DuckDuckGo, новогодние анимированные обои и меню в стиле настольной версии.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ОК", style: .default))
        present(alert, animated: true)
    }
}
