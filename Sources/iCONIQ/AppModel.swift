import AppKit
import Combine
import SwiftUI
import UniformTypeIdentifiers
import iCONIQCore

enum SidebarItem: Hashable {
    case all, starred, recent
    case group(String), collection(String), portal(String)
}

/// Enveloppe d'une icône pour NSCache.
final class IconBox { let icon: Icon; init(_ i: Icon) { icon = i } }

struct Toast: Equatable { var id = UUID(); var text: String; var error = false }

struct ImportProgress { var title: String; var fraction: Double; var detail: String }

@MainActor
final class AppModel: ObservableObject {
    static let shared = AppModel()
    let lib: Library

    @Published var item: SidebarItem = .all { didSet { if item != oldValue { selection = []; reload() } } }
    @Published var search = "" { didSet { if search != oldValue { debounceReload() } } }
    @Published var sort: IconSort = .name { didSet { reload() } }
    /// Identifiants des icônes affichées, dans l'ordre : seul ce tableau léger grandit avec la bibliothèque.
    /// Les icônes elles-mêmes se chargent à la demande (`icon(_:)`) dans un cache borné.
    @Published private(set) var iconIDs: [String] = []
    private let iconCache: NSCache<NSString, IconBox> = { let c = NSCache<NSString, IconBox>(); c.countLimit = 3000; return c }()
    private var selectedCache: (ids: Set<String>, icons: [Icon])?
    @Published var selection: Set<String> = []
    /// Icônes en cours de glisser (déplacement vers une collection de la barre latérale).
    var dragIDs: [String] = []
    /// Groupe ou collection en cours de glisser dans la barre latérale (réorganisation).
    var sideDrag: SidebarItem?
    @Published var separators: [Separator] = []
    /// Séparateur en cours de glisser dans la barre latérale.
    var sepDrag: String?
    @Published var groups: [IconGroup] = []
    @Published var collections: [IconCollection] = []
    @Published var portals: [Portal] = []
    @Published var total = 0
    @Published var linkedCount = 0
    @Published var expanded: Set<String> = []
    @Published var progress: ImportProgress?
    @Published var toast: Toast?
    @Published var portalSheet: Portal?
    @Published var inspectorOpen = false

    private var generation = 0
    private var controllers: [String: PortalController] = [:]
    private var debounce: Task<Void, Never>?
    private var inboxSource: DispatchSourceFileSystemObject?
    private var anchor: String?

    init() {
        do { lib = try Library() } catch { fatalError("Bibliothèque illisible : \(error)") }
        lib.seedPortalsIfNeeded()
        _ = try? lib.miconeCollection()
        refreshSidebar()
        reload()
    }

    // MARK: Données

    func refreshSidebar() {
        groups = lib.groups(); separators = lib.separators(); collections = lib.collections(); portals = lib.portals(); total = lib.totalCount(); linkedCount = lib.linkedCount()
    }

    var query: IconQuery? {
        let scope: Scope
        switch item {
        case .all: scope = .all
        case .starred: scope = .starred
        case .recent: scope = .recent
        case .group(let id): scope = .group(id)
        case .collection(let id): scope = .collection(id)
        case .portal: return nil
        }
        return IconQuery(scope: scope, text: search, sort: sort)
    }

    func reload() {
        refreshSidebar()
        guard let q = query else { iconIDs = []; iconCache.removeAllObjects(); return }
        generation += 1
        let g = generation, lib = lib
        Task.detached(priority: .userInitiated) {
            let r = lib.iconIDs(q)
            await MainActor.run {
                guard g == self.generation else { return }
                self.iconCache.removeAllObjects(); self.selectedCache = nil
                self.iconIDs = r
                if !self.selection.isEmpty {
                    let keep = self.selection.count > 64 ? self.selection.intersection(Set(r)) : self.selection.filter { id in r.contains(id) }
                    if keep != self.selection { self.selection = keep }
                }
            }
        }
    }

    private func debounceReload() {
        debounce?.cancel()
        debounce = Task { try? await Task.sleep(nanoseconds: 180_000_000); if !Task.isCancelled { reload() } }
    }

    /// Une icône par identifiant, chargée dans la base au besoin (cache borné à 3000).
    func icon(_ id: String) -> Icon? {
        if let b = iconCache.object(forKey: id as NSString) { return b.icon }
        guard let i = lib.icon(id: id) else { return nil }
        iconCache.setObject(IconBox(i), forKey: id as NSString)
        return i
    }

    /// Icônes sélectionnées (mémorisées tant que la sélection ne change pas), triées par nom.
    var selectedIcons: [Icon] {
        if let c = selectedCache, c.ids == selection { return c.icons }
        let list = (selection.count > 50 ? lib.icons(ids: Array(selection)) : selection.compactMap { icon($0) }).sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        selectedCache = (selection, list)
        return list
    }

    var title: String {
        switch item {
        case .all: return L("side.all")
        case .starred: return L("side.starred")
        case .recent: return L("side.recent")
        case .group(let id): return groups.first { $0.id == id }?.name ?? ""
        case .collection(let id): return collections.first { $0.id == id }?.name ?? ""
        case .portal(let id): return portals.first { $0.id == id }?.name ?? ""
        }
    }

    func say(_ text: String, error: Bool = false) {
        let t = Toast(text: text, error: error)
        toast = t
        Task { try? await Task.sleep(nanoseconds: 3_500_000_000); if self.toast?.id == t.id { self.toast = nil } }
    }

    // MARK: Sélection

    func click(_ icon: Icon, command: Bool, shift: Bool) {
        if shift, let a = anchor, let i = iconIDs.firstIndex(of: a), let j = iconIDs.firstIndex(of: icon.id) {
            selection = Set(iconIDs[min(i, j)...max(i, j)])
        } else if command {
            if selection.contains(icon.id) { selection.remove(icon.id) } else { selection.insert(icon.id) }
            anchor = icon.id
        } else { selection = [icon.id]; anchor = icon.id }
    }

    // MARK: Actions sur les icônes

    func toggleStar(_ list: [Icon]) {
        let on = !list.allSatisfy(\.starred)
        lib.setStarred(list.map(\.id), on)
        reload()
    }

    func copy(_ icon: Icon) { IconExport.copy(icon, lib: lib); say(L("toast.copied", icon.name)) }

    func delete(_ list: [Icon]) {
        lib.delete(list.map(\.id)); selection = []; reload()
        say(L("toast.deleted", list.count))
    }

    func move(_ list: [Icon], to collection: String) {
        for i in list { lib.update(i.id, collection: collection) }
        reload()
    }

    // MARK: Séparateurs (bibliothèque)

    func addSeparator(parent: String, after: String) { lib.addSeparator(parent: parent, after: after); refreshSidebar() }
    func renameSeparator(_ id: String, to name: String) { lib.renameSeparator(id, to: name.trimmingCharacters(in: .whitespacesAndNewlines)); refreshSidebar() }
    func deleteSeparator(_ id: String) { lib.deleteSeparator(id); refreshSidebar() }
    func moveSeparator(_ id: String, parent: String, after: String) {
        defer { sepDrag = nil }
        lib.moveSeparator(id, parent: parent, after: after)
        if !parent.isEmpty { expanded.insert(parent) }
        refreshSidebar()
    }

    /// Groupe ou collection de la barre latérale déposé dans un groupe (`nil` : à la racine).
    func moveSidebar(_ item: SidebarItem, into group: String?) {
        defer { sideDrag = nil }
        switch item {
        case .collection(let id):
            guard collections.first(where: { $0.id == id })?.group != group else { return }
            lib.moveCollection(id, to: group)
        case .group(let id):
            // Pas dans lui-même ni dans un de ses descendants.
            var up = group
            while let g = up { if g == id { return }; up = groups.first { $0.id == g }?.parent }
            guard groups.first(where: { $0.id == id })?.parent != group else { return }
            lib.moveGroup(id, to: group)
        default: return
        }
        if let group { expanded.insert(group) }
        refreshSidebar()
    }

    /// Icônes déposées sur une collection de la barre latérale.
    func moveDragged(to collection: IconCollection) {
        let ids = Set(dragIDs); dragIDs = []
        let list = lib.icons(ids: Array(ids)).filter { $0.collection != collection.id }
        guard !list.isEmpty else { return }
        move(list, to: collection.id)
        refreshSidebar()
        say(L("toast.moved", list.count, collection.name))
    }

    func rename(_ icon: Icon, name: String, tags: String) {
        if name != icon.name { lib.update(icon.id, name: name) }
        if tags != icon.tags { lib.update(icon.id, tags: tags) }
        reload()
    }

    /// Boîte « Renommer » : champ de texte prérempli, validé par Entrée.
    func promptRename(_ icon: Icon) {
        let a = NSAlert()
        a.messageText = L("act.rename.title")
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.stringValue = icon.name
        a.accessoryView = field
        a.addButton(withTitle: L("act.rename.ok")); a.addButton(withTitle: L("common.cancel"))
        a.window.initialFirstResponder = field
        guard a.runModal() == .alertFirstButtonReturn else { return }
        let nom = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if !nom.isEmpty { rename(icon, name: nom, tags: icon.tags) }
    }

    func reveal(_ list: [Icon]) { NSWorkspace.shared.activateFileViewerSelecting(list.map { lib.fileURL($0) }) }

    func exportPNG(_ list: [Icon], side: Int) {
        guard !list.isEmpty else { return }
        let dest: URL
        if list.count == 1 {
            let p = NSSavePanel(); p.allowedContentTypes = [.png]; p.nameFieldStringValue = "\(list[0].name).png"
            guard p.runModal() == .OK, let u = p.url else { return }
            dest = u
            if let d = IconExport.png(list[0], lib: lib, side: side) { try? d.write(to: dest); say(L("toast.exported", 1)) }
            return
        }
        guard let dir = pickFolder(L("export.choose")) else { return }
        var n = 0
        for i in list { if let d = IconExport.png(i, lib: lib, side: side) { try? d.write(to: dir.appendingPathComponent("\(Library.safeName(i.name)).png")); n += 1 } }
        say(L("toast.exported", n))
    }

    func exportOriginals(_ list: [Icon]) {
        guard let dir = pickFolder(L("export.choose")) else { return }
        var n = 0
        for i in list {
            let to = dir.appendingPathComponent(i.file)
            try? FileManager.default.removeItem(at: to)
            if (try? FileManager.default.copyItem(at: lib.fileURL(i), to: to)) != nil { n += 1 }
        }
        say(L("toast.exported", n))
    }

    func pickFolder(_ message: String) -> URL? {
        let p = NSOpenPanel(); p.canChooseFiles = false; p.canChooseDirectories = true; p.canCreateDirectories = true; p.message = message
        return p.runModal() == .OK ? p.url : nil
    }

    // MARK: Groupes et collections

    func newCollection(name: String, group: String? = nil) {
        if let c = try? lib.addCollection(name: name, group: group) { refreshSidebar(); item = .collection(c.id) }
    }

    func newGroup(name: String, parent: String? = nil) {
        if let g = try? lib.addGroup(name: name, parent: parent) { expanded.insert(g.id); if let parent { expanded.insert(parent) }; refreshSidebar() }
    }

    func deleteSidebar(_ it: SidebarItem) {
        switch it {
        case .collection(let id): lib.deleteCollection(id)
        case .group(let id): lib.deleteGroup(id)
        case .portal(let id): lib.deletePortal(id)
        default: return
        }
        if item == it { item = .all }
        refreshSidebar(); reload()
    }

    func rename(_ it: SidebarItem, to name: String) {
        switch it {
        case .collection(let id): lib.renameCollection(id, to: name)
        case .group(let id): lib.renameGroup(id, to: name)
        default: return
        }
        refreshSidebar()
    }

    // MARK: Import

    func chooseImport(_ kind: ImportKind) {
        let p = NSOpenPanel()
        p.canChooseFiles = true; p.canChooseDirectories = true; p.allowsMultipleSelection = kind == .files
        switch kind {
        case .iconjar: p.message = L("import.iconjar.message"); p.canChooseDirectories = true
        case .folder: p.message = L("import.folder.message"); p.canChooseFiles = false
        case .files: p.message = L("import.files.message"); p.canChooseDirectories = false
        }
        guard p.runModal() == .OK else { return }
        importURLs(p.urls)
    }

    enum ImportKind { case iconjar, folder, files }

    /// Importe ce qui est déposé ou ouvert : bibliothèque IconJar, dossier, fichiers.
    func importURLs(_ urls: [URL]) {
        let lib = lib
        var files: [URL] = []
        for u in urls {
            let isDir = (try? u.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if isDir {
                let title = IconJarImporter.isLibrary(u) ? L("import.iconjar.title", u.deletingPathExtension().lastPathComponent) : L("import.folder.title", u.lastPathComponent)
                run(title) { prog in
                    if IconJarImporter.isLibrary(u) { return try IconJarImporter.importLibrary(at: u, into: lib, progress: prog) }
                    return try FolderImporter.importFolder(at: u, into: lib, groupNamed: nil, progress: prog)
                }
            } else if ImageMeta.supported.contains(u.pathExtension.lowercased()) { files.append(u) }
        }
        guard !files.isEmpty else { return }
        let coll: String
        if case .collection(let id) = item { coll = id }
        else if let c = try? lib.collection(named: L("import.loose"), kind: .normal) { coll = c.id } else { return }
        let r = FolderImporter.importFiles(files, into: coll, lib: lib)
        reload(); say(L("toast.imported", r.icons))
    }

    private func run(_ title: String, _ work: @escaping @Sendable (@escaping ProgressHandler) throws -> ImportReport) {
        progress = ImportProgress(title: title, fraction: 0, detail: "")
        Task.detached(priority: .utility) {
            do {
                let r = try work { f, d in Task { @MainActor in self.progress?.fraction = f; self.progress?.detail = d } }
                await MainActor.run {
                    self.progress = nil; self.reload()
                    self.say(L("toast.imported.detail", r.icons, r.collections) + (r.missing > 0 ? " " + L("toast.imported.missing", r.missing) : ""))
                }
            } catch {
                await MainActor.run { self.progress = nil; self.say(L("toast.import.failed", error.localizedDescription), error: true) }
            }
        }
    }

    /// Un navigateur par portail, conservé tant que l'appli tourne : on retrouve la page en revenant sur le portail.
    func controller(for portal: Portal) -> PortalController {
        if let c = controllers[portal.id], c.portal == portal { return c }
        let c = PortalController(portal: portal, model: self)
        controllers[portal.id] = c
        return c
    }

    // MARK: Lien MiCONE

    func startInbox() {
        processInbox()
        let fd = open(lib.inboxDir.path, O_EVTONLY)
        guard fd >= 0 else { return }
        let src = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: .write, queue: .main)
        src.setEventHandler { [weak self] in
            // laisse MiCONE finir d'écrire le fichier et son descripteur
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { MainActor.assumeIsolated { self?.processInbox() } }
        }
        src.setCancelHandler { close(fd) }
        src.resume()
        inboxSource = src
    }

    func processInbox() {
        let lib = lib
        Task.detached {
            let ids = Inbox.process(lib)
            guard !ids.isEmpty else { return }
            Thumbs.shared.forget()
            await MainActor.run {
                self.reload()
                self.say(L("toast.micone", ids.count))
            }
        }
    }
}

extension Library {
    static func safeName(_ s: String) -> String { fileSafe(s) }
}
