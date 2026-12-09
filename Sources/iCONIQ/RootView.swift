import SwiftUI
import UniformTypeIdentifiers
import iCONIQCore

struct RootView: View {
    @ObservedObject var model: AppModel
    @State private var dropTargeted = false

    var body: some View {
        HStack(spacing: 0) {
            SidebarView(model: model).frame(width: 250)
            Rectangle().fill(Socle.C.border).frame(width: 1)
            Group {
                if case .portal(let id) = model.item, let p = model.portals.first(where: { $0.id == id }) {
                    PortalView(model: model, portal: p).id(p.id)
                } else {
                    LibraryView(model: model)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .ignoresSafeArea(.container, edges: .top)
        .background(Socle.C.bg)
        .overlay(alignment: .bottom) { if let t = model.toast { ToastView(toast: t).padding(.bottom, Socle.M.space6).transition(.move(edge: .bottom).combined(with: .opacity)) } }
        .overlay { if let p = model.progress { ProgressCard(progress: p) } }
        .overlay { if dropTargeted { DropOverlay() } }
        .animation(.easeOut(duration: 0.18), value: model.toast)
        .onDrop(of: [.fileURL], delegate: FileDropDelegate(targeted: $dropTargeted) { urls in model.importURLs(urls) })
        .sheet(item: $model.portalSheet) { PortalSheet(model: model, portal: $0) }
        .frame(minWidth: WindowConfigurator.minSize.width, minHeight: WindowConfigurator.minSize.height)
        .background(WindowConfigurator())
    }
}

/// Marqueur des glissers internes (icônes d'iCONIQ) : le fichier qu'ils portent pour le Finder ne doit pas être importé.
enum IconDrag {
    static let type = UTType(exportedAs: "fr.stephan.iconiq.icons")
}

/// Dépôt de fichiers venus de l'extérieur (Finder…) : importés. Les glissers internes sont refusés ici.
struct FileDropDelegate: DropDelegate {
    @Binding var targeted: Bool
    let onFiles: ([URL]) -> Void

    func validateDrop(info: DropInfo) -> Bool { info.hasItemsConforming(to: [.fileURL]) && !info.hasItemsConforming(to: [IconDrag.type]) }
    func dropEntered(info: DropInfo) { targeted = true }
    func dropExited(info: DropInfo) { targeted = false }
    func dropUpdated(info: DropInfo) -> DropProposal? { DropProposal(operation: .copy) }
    func performDrop(info: DropInfo) -> Bool {
        targeted = false
        let providers = info.itemProviders(for: [.fileURL])
        Task {
            var urls: [URL] = []
            for p in providers {
                if let d = try? await p.loadItem(forTypeIdentifier: UTType.fileURL.identifier) as? Data, let u = URL(dataRepresentation: d, relativeTo: nil) { urls.append(u) }
            }
            await MainActor.run { onFiles(urls) }
        }
        return true
    }
}

struct ProgressCard: View {
    let progress: ImportProgress
    var body: some View {
        ZStack {
            Socle.C.scrim
            VStack(alignment: .leading, spacing: Socle.M.space3) {
                Text(progress.title).socle(Socle.T.title).foregroundStyle(Socle.C.textStrong)
                ProgressBar(fraction: progress.fraction)
                HStack {
                    Text(progress.detail).socle(Socle.T.meta).foregroundStyle(Socle.C.textSubtle).lineLimit(1)
                    Spacer()
                    Text("\(Int(progress.fraction * 100)) %").socle(Socle.T.meta).foregroundStyle(Socle.C.accentText)
                }
            }
            .padding(Socle.M.space6).frame(width: 440)
            .background(Socle.C.surface, in: RoundedRectangle(cornerRadius: Socle.M.radiusLg))
            .overlay(RoundedRectangle(cornerRadius: Socle.M.radiusLg).stroke(Socle.C.border, lineWidth: 1))
        }
    }
}

struct DropOverlay: View {
    var body: some View {
        ZStack {
            Socle.C.scrim
            VStack(spacing: Socle.M.space3) {
                Image(systemName: "square.and.arrow.down").font(.system(size: 34)).foregroundStyle(Socle.C.accent)
                Text(L("drop.title")).socle(Socle.T.heading).foregroundStyle(Socle.C.textStrong)
                Text(L("drop.sub")).socle(Socle.T.body).foregroundStyle(Socle.C.textMuted)
            }
            .padding(Socle.M.space8)
            .overlay(RoundedRectangle(cornerRadius: Socle.M.radiusLg).stroke(Socle.C.accent, style: StrokeStyle(lineWidth: 2, dash: [8, 6])))
        }.allowsHitTesting(false)
    }
}

// MARK: - Barre latérale

struct SidebarView: View {
    @ObservedObject var model: AppModel
    @State private var renaming: SidebarItem?
    @State private var renameText = ""
    @State private var creating: (kind: String, parent: String?)?
    @State private var newName = ""
    @State private var renamingSep: Separator?
    @State private var sepName = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Socle.M.space2) {
                Text(branded: "iCONIQ").font(.system(size: 15, weight: .bold)).foregroundStyle(Socle.C.textStrong)
                Spacer()
            }
            .padding(.leading, WindowConfigurator.brandLeading).frame(height: WindowConfigurator.topRow)

            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    row(.all, "square.grid.2x2", L("side.all"), model.total)
                    row(.starred, "star", L("side.starred"), nil)
                    row(.recent, "clock", L("side.recent"), nil)
                    if let m = model.collections.first(where: { $0.kind == .micone }) { row(.collection(m.id), "app.badge", m.name, m.count) }

                    header(L("side.library"), root: true) {
                        Menu {
                            Button(L("side.newCollection")) { creating = ("collection", nil); newName = "" }
                            Button(L("side.newGroup")) { creating = ("group", nil); newName = "" }
                            Divider()
                            Button(L("side.sep.new")) { model.addSeparator(parent: "", after: "~") }
                        } label: { Image(systemName: "plus").font(.system(size: 11, weight: .bold)) }
                        .menuStyle(.borderlessButton).menuIndicator(.hidden).frame(width: 20)
                    }
                    tree(parent: nil, level: 0)

                    header(L("side.portals")) {
                        Button { model.portalSheet = Portal(id: UUID().uuidString, name: "", url: "", searchURL: "", sort: model.portals.count) } label: {
                            Image(systemName: "plus").font(.system(size: 11, weight: .bold))
                        }.buttonStyle(.plain).help(L("portal.add"))
                    }
                    ForEach(model.portals) { p in
                        row(.portal(p.id), "globe", p.name, nil)
                            .contextMenu {
                                Button(L("portal.edit")) { model.portalSheet = p }
                                Button(L("common.delete"), role: .destructive) { model.deleteSidebar(.portal(p.id)) }
                            }
                    }
                    if model.portals.isEmpty { Hint(L("portal.none")).padding(.horizontal, Socle.M.space4).padding(.top, 4) }
                }
                .padding(.horizontal, Socle.M.space2).padding(.bottom, Socle.M.space4)
            }
            // Sans cela, la liste défile jusque sous les boutons de fenêtre (zone de la barre de titre).
            .clipped()
        }
        .socleWatermark { IconiqMark() }
        .background(Socle.C.surfaceRaised)
        .alert(creating?.kind == "group" ? L("side.newGroup") : L("side.newCollection"), isPresented: Binding(get: { creating != nil }, set: { if !$0 { creating = nil } })) {
            TextField(L("common.name"), text: $newName)
            Button(L("common.create")) {
                let n = newName.trimmingCharacters(in: .whitespaces)
                if !n.isEmpty, let c = creating { c.kind == "group" ? model.newGroup(name: n, parent: c.parent) : model.newCollection(name: n, group: c.parent) }
                creating = nil
            }
            Button(L("common.cancel"), role: .cancel) { creating = nil }
        }
        .alert(L("side.sep.rename"), isPresented: Binding(get: { renamingSep != nil }, set: { if !$0 { renamingSep = nil } })) {
            TextField(L("side.sep.label"), text: $sepName)
            Button(L("common.rename.ok")) { if let r = renamingSep { model.renameSeparator(r.id, to: sepName) }; renamingSep = nil }
            Button(L("common.cancel"), role: .cancel) { renamingSep = nil }
        }
        .alert(L("common.rename"), isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField(L("common.name"), text: $renameText)
            Button(L("common.rename.ok")) { if let r = renaming, !renameText.trimmingCharacters(in: .whitespaces).isEmpty { model.rename(r, to: renameText) }; renaming = nil }
            Button(L("common.cancel"), role: .cancel) { renaming = nil }
        }
    }

    private func header(_ title: String, root: Bool = false, @ViewBuilder trailing: () -> some View) -> some View {
        HStack {
            Text(title.uppercased()).socle(Socle.T.eyebrow).foregroundStyle(Socle.C.textSubtle)
            Spacer()
            trailing().foregroundStyle(Socle.C.textMuted)
        }
        .padding(.horizontal, Socle.M.space2_5).padding(.top, Socle.M.space5).padding(.bottom, 4)
        .modifier(SidebarMove(model: model, target: root ? .root : nil, item: nil, anchor: root ? ("", "") : nil))
    }

    private enum Entry: Identifiable {
        case group(IconGroup), collection(IconCollection), sep(Separator)
        var id: String { switch self { case .group(let g): return "g" + g.id; case .collection(let c): return "c" + c.id; case .sep(let s): return "s" + s.id } }
    }

    /// Éléments d'un groupe dans l'ordre d'affichage : groupes puis collections, chaque séparateur après l'élément qu'il suit.
    private func entries(parent: String?) -> [Entry] {
        let key = parent ?? ""
        let seps = model.separators.filter { $0.parent == key }
        var out: [Entry] = seps.filter { $0.after.isEmpty }.map { .sep($0) }
        func append(_ e: Entry, id: String) { out.append(e); out += seps.filter { $0.after == id }.map { .sep($0) } }
        for g in model.groups.filter({ $0.parent == parent }) { append(.group(g), id: g.id) }
        for c in model.collections.filter({ $0.group == parent && $0.kind != .micone }) { append(.collection(c), id: c.id) }
        let placed = Set(out.map(\.id))
        out += seps.filter { !placed.contains("s" + $0.id) }.map { .sep($0) }
        return out
    }

    private func tree(parent: String?, level: Int) -> AnyView {
        AnyView(ForEach(entries(parent: parent)) { e in
            switch e {
            case .group(let g):
                let open = model.expanded.contains(g.id)
                row(.group(g.id), open ? "folder.fill" : "folder", g.name, nil, level: level, chevron: open)
                    .modifier(SidebarMove(model: model, target: .group(g.id), item: .group(g.id), anchor: (g.parent ?? "", g.id)))
                    .contextMenu {
                        Button(L("side.newCollection")) { creating = ("collection", g.id); newName = "" }
                        Button(L("side.newGroup")) { creating = ("group", g.id); newName = "" }
                        Button(L("common.rename")) { renaming = .group(g.id); renameText = g.name }
                        Button(L("side.sep.add")) { model.addSeparator(parent: g.parent ?? "", after: g.id) }
                        Divider()
                        Button(L("common.delete"), role: .destructive) { model.deleteSidebar(.group(g.id)) }
                    }
                if open { tree(parent: g.id, level: level + 1) }
            case .collection(let c):
                row(.collection(c.id), c.kind == .portal ? "globe" : "photo.on.rectangle", c.name, c.count, level: level)
                    .modifier(CollectionDrop(model: model, collection: c))
                    .modifier(SidebarMove(model: model, target: .group(c.group), item: .collection(c.id), anchor: (c.group ?? "", c.id)))
                    .contextMenu {
                        Button(L("common.rename")) { renaming = .collection(c.id); renameText = c.name }
                        Button(L("side.sep.add")) { model.addSeparator(parent: c.group ?? "", after: c.id) }
                        Menu(L("side.moveTo")) {
                            Button(L("side.root")) { model.lib.moveCollection(c.id, to: nil); model.refreshSidebar() }
                            ForEach(model.groups) { g in Button(g.name) { model.lib.moveCollection(c.id, to: g.id); model.refreshSidebar() } }
                        }
                        Divider()
                        Button(L("common.delete"), role: .destructive) { model.deleteSidebar(.collection(c.id)) }
                    }
            case .sep(let sp):
                SeparatorRow(sep: sp, level: level)
                    .onDrag { model.sepDrag = sp.id; return NSItemProvider(object: "iconiq-separator" as NSString) }
                    .contextMenu {
                        Button(L("side.sep.rename")) { renamingSep = sp; sepName = sp.name }
                        Button(L("side.sep.delete"), role: .destructive) { model.deleteSeparator(sp.id) }
                    }
            }
        })
    }

    private func row(_ item: SidebarItem, _ symbol: String, _ title: String, _ count: Int?, level: Int = 0, chevron: Bool? = nil) -> some View {
        SideRow(symbol: symbol, title: title, count: count, level: level, chevron: chevron, selected: model.item == item,
                tint: SideTint.of(item, micone: symbol == "app.badge")) {
            if case .group(let id) = item {
                if model.expanded.contains(id) { model.expanded.remove(id) } else { model.expanded.insert(id) }
            }
            model.item = item
        }
    }
}

/// Réorganisation à la main : un groupe ou une collection se glisse sur un groupe (il y entre), sur une collection
/// (il se range à côté, dans le même groupe) ou sur l'en-tête « Bibliothèque » (à la racine).
struct SidebarMove: ViewModifier {
    enum Target { case root, group(String?) }
    let model: AppModel
    let target: Target?
    let item: SidebarItem?
    var anchor: (parent: String, id: String)?
    @State private var over = false

    private var destination: String?? {
        switch target { case .root: return .some(nil); case .group(let g): return .some(g); case nil: return nil }
    }

    func body(content: Content) -> some View {
        content
            .overlay(RoundedRectangle(cornerRadius: Socle.M.radius).stroke(Socle.C.accent, lineWidth: over ? 2 : 0).allowsHitTesting(false))
            .modifier(Drag(model: model, item: item))
            .onDrop(of: [.plainText], delegate: Drop(model: model, destination: destination, selfItem: item, anchor: anchor, over: $over))
    }

    /// Seuls les groupes et les collections ordinaires se glissent.
    struct Drag: ViewModifier {
        let model: AppModel
        let item: SidebarItem?
        func body(content: Content) -> some View {
            if let item {
                content.onDrag {
                    model.sideDrag = item
                    return NSItemProvider(object: "iconiq-sidebar" as NSString)
                }
            } else { content }
        }
    }

    struct Drop: DropDelegate {
        let model: AppModel
        let destination: String??
        let selfItem: SidebarItem?
        let anchor: (parent: String, id: String)?
        @Binding var over: Bool
        func validateDrop(info: DropInfo) -> Bool {
            (model.sepDrag != nil && anchor != nil) || (model.sideDrag != nil && destination != nil && model.sideDrag != selfItem)
        }
        func dropEntered(info: DropInfo) { over = validateDrop(info: info) }
        func dropExited(info: DropInfo) { over = false }
        func dropUpdated(info: DropInfo) -> DropProposal? { DropProposal(operation: .move) }
        func performDrop(info: DropInfo) -> Bool {
            over = false
            if let sep = model.sepDrag, let a = anchor { model.moveSeparator(sep, parent: a.parent, after: a.id); return true }
            guard let item = model.sideDrag, let dest = destination else { return false }
            model.moveSidebar(item, into: dest)
            return true
        }
    }
}

/// Une collection de la barre latérale reçoit les icônes glissées depuis la grille.
struct CollectionDrop: ViewModifier {
    let model: AppModel
    let collection: IconCollection
    @State private var over = false
    func body(content: Content) -> some View {
        content
            .overlay(RoundedRectangle(cornerRadius: Socle.M.radius).stroke(Socle.C.accent, lineWidth: over ? 2 : 0).allowsHitTesting(false))
            .onDrop(of: [IconDrag.type], delegate: Target(model: model, collection: collection, over: $over))
    }
    struct Target: DropDelegate {
        let model: AppModel
        let collection: IconCollection
        @Binding var over: Bool
        func validateDrop(info: DropInfo) -> Bool { info.hasItemsConforming(to: [IconDrag.type]) }
        func dropEntered(info: DropInfo) { over = true }
        func dropExited(info: DropInfo) { over = false }
        func dropUpdated(info: DropInfo) -> DropProposal? { DropProposal(operation: .move) }
        func performDrop(info: DropInfo) -> Bool { over = false; model.moveDragged(to: collection); return true }
    }
}

/// Séparateur visuel : un filet, avec un nom facultatif à gauche.
struct SeparatorRow: View {
    let sep: Separator
    let level: Int
    var body: some View {
        ZStack(alignment: .leading) {
            Rectangle().fill(Socle.C.borderControl.opacity(0.85)).frame(height: 1)
            if !sep.name.isEmpty {
                Text(sep.name.uppercased()).socle(Socle.T.eyebrow).foregroundStyle(Socle.C.textSubtle).lineLimit(1)
                    .padding(.trailing, Socle.M.space2).background(Socle.C.surfaceRaised)
            }
        }
        .padding(.leading, Socle.M.space2_5 + CGFloat(level) * 14).padding(.trailing, Socle.M.space2_5)
        .frame(maxWidth: .infinity).frame(height: 22).contentShape(Rectangle())
    }
}

struct SideRow: View {
    let symbol: String, title: String
    let count: Int?
    let level: Int
    let chevron: Bool?
    let selected: Bool
    let tint: SideTint
    let action: () -> Void
    @State private var hover = false
    var body: some View {
        // Pas de Button : il capte la souris et empêche de glisser la ligne (réorganisation à la main).
        HStack(spacing: Socle.M.space2) {
                if let chevron { Image(systemName: chevron ? "chevron.down" : "chevron.right").font(.system(size: 8, weight: .bold)).foregroundStyle(Socle.C.textSubtle).frame(width: 8) }
                Image(systemName: symbol).font(.system(size: 12)).frame(width: 16).foregroundStyle(tint.color)
                Text(title).socle(Socle.T.body).foregroundStyle(selected ? Socle.C.textStrong : Socle.C.text).lineLimit(1)
                Spacer(minLength: 4)
                if let count { Text("\(count)").socle(Socle.T.caption).foregroundStyle(Socle.C.textSubtle) }
            }
            .padding(.leading, Socle.M.space2_5 + CGFloat(level) * 14).padding(.trailing, Socle.M.space2_5)
            .frame(height: 30)
            .background(selected ? Socle.C.surfaceSelected : (hover ? Socle.C.surfaceHover : .clear), in: RoundedRectangle(cornerRadius: Socle.M.radius))
            .contentShape(Rectangle())
        .onTapGesture(perform: action)
        .onHover { hover = $0 }
        .accessibilityElement(children: .combine).accessibilityAddTraits(.isButton)
    }
}
