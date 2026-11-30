import UIKit

/// Tab "Khám phá": Nghe lại, Hit viral, Thịnh hành, Nhạc mới
final class ExploreViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let tableView = UITableView(frame: .zero, style: .grouped)
    private var shelves: [Shelf] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L("Khám phá")
        view.backgroundColor = Theme.background

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = Theme.background
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(ShelfCell.self, forCellReuseIdentifier: ShelfCell.reuseId)
        tableView.separatorStyle = .none
        tableView.allowsSelection = false
        tableView.tableFooterView = UIView()
        tableView.estimatedSectionHeaderHeight = 0
        tableView.estimatedSectionFooterHeight = 0
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        loadExploreData()
    }

    private func loadExploreData() {
        // Tải các section Apple Music
        var list: [Shelf] = []
        
        // Nghe lại - từ lịch sử
        var listenAgain: [Song] = []
        var seen = Set<String>()
        for entry in Library.shared.history.prefix(10) {
            if seen.insert(entry.song.videoId).inserted { listenAgain.append(entry.song) }
        }
        if listenAgain.count >= 3 {
            list.append(Shelf(title: L("Nghe lại"), songs: listenAgain))
        }

        // Các section khác từ HomeFeed
        let hidden = ["vì bạn nghe", "bạn đã nghe", "because you", "listen again"]
        for shelf in HomeFeed.shared.shelves {
            let t = shelf.title.lowercased()
            let shouldInclude = !hidden.contains { t.contains($0) }
            if shouldInclude {
                // Đổi tên section theo Apple Music
                let title = mapToAppleMusicStyle(shelf.title)
                list.append(Shelf(title: title, songs: shelf.songs))
            }
        }

        shelves = list
        tableView.reloadData()
    }

    private func mapToAppleMusicStyle(_ title: String) -> String {
        let t = title.lowercased()
        if t.contains("hit") || t.contains("viral") { return L("Bài hát hit viral") }
        if t.contains("hot") || t.contains("thịnh hành") { return L("Thịnh hành") }
        if t.contains("mới") || t.contains("new") { return L("Nhạc mới trong tuần") }
        if t.contains("gợi ý") || t.contains("top") { return L("Được yêu thích nhất trong năm") }
        return title
    }

    // MARK: - TableView

    func numberOfSections(in tableView: UITableView) -> Int {
        return shelves.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return SongCardCell.size.height + 8
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 54
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { return 0.01 }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { return UIView() }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let container = UIView()
        container.backgroundColor = Theme.background
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        label.textColor = Theme.primaryText
        label.text = shelves[section].title
        label.frame = CGRect(x: 16, y: 16, width: tableView.bounds.width - 32, height: 28)
        label.autoresizingMask = [.flexibleWidth]
        container.addSubview(label)
        return container
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ShelfCell.reuseId, for: indexPath) as! ShelfCell
        let songs = shelves[indexPath.section].songs
        cell.configure(songs: songs)
        cell.onSelect = { index in
            PlayerEngine.shared.play(queue: songs, index: index)
        }
        return cell
    }
}
