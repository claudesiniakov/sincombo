import Foundation

/// Метка успешного запуска для скрипта замены при обновлении.
///
/// Скрипт удаляет метку перед запуском новой версии и ждёт её появления. Приложение пишет
/// метку через несколько секунд после старта: если новая версия не запустилась или упала
/// сразу, метки нет — скрипт возвращает предыдущую версию из резервной копии.
public enum LaunchMarker {
    public static let fileName = "launch-ok"

    public static func url(in directory: URL) -> URL {
        directory.appendingPathComponent(fileName)
    }

    /// Пишет метку с версией и PID. Возвращает `false`, если записать не удалось.
    @discardableResult
    public static func write(version: String, pid: Int32, to url: URL, now: Date = Date()) -> Bool {
        do {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true
            )
            let text = "\(version) \(pid) \(Int(now.timeIntervalSince1970))\n"
            try Data(text.utf8).write(to: url, options: .atomic)
            return true
        } catch {
            return false
        }
    }
}
