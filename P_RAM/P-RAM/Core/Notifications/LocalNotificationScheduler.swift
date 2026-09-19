//
//  LocalNotificationScheduler.swift
//  P-RAM
//
//  Created by Zehra Arslan on 19.09.2026.
//

import Foundation
import UserNotifications

protocol LocalNotificationScheduling: AnyObject {
    func schedule(for item: MemoryItem) async
    func cancel(for item: MemoryItem)
}

@MainActor
final class LocalNotificationScheduler: LocalNotificationScheduling {

    private let center: UNUserNotificationCenter

    init(
        center: UNUserNotificationCenter = .current()
    ) {
        self.center = center
    }

    private var isNotificationTestMode: Bool {
#if DEBUG
        return ProcessInfo.processInfo.arguments.contains(
            "-P-RAMNotificationTestMode"
        )
#else
        return false
#endif
    }

    func schedule(for item: MemoryItem) async {

        guard item.type == .reminder else {
            return
        }

        guard let deadline = item.deadline else {
            return
        }

        let offsets = Array(
            Set(
                item.reminderOffsetsInDays.filter {
                    $0 >= 0
                }
            )
        )
        .sorted(by: >)

        guard !offsets.isEmpty else {
            return
        }

        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {

        case .notDetermined:

            do {
                let granted = try await center.requestAuthorization(
                    options: [.alert, .sound, .badge]
                )

                guard granted else {
                    print(
                        "P-RAM: Notification permission denied."
                    )
                    return
                }

            } catch {
                print("P-RAM NOTIFICATION AUTH ERROR:")
                print(error)
                return
            }

        case .authorized, .provisional:
            break

        default:
            print(
                "P-RAM: Notifications are not authorized."
            )
            return
        }

        cancel(for: item)

        let calendar = Calendar.current
        let now = Date()

        for offset in offsets {

            let identifier =
                "memory.\(item.id.uuidString).offset.\(offset)"

            let content = UNMutableNotificationContent()

            content.title = item.title

            if offset == 0 {
                content.body = "Son tarih bugün."
            } else if offset == 1 {
                content.body = "Son tarihe 1 gün kaldı."
            } else {
                content.body =
                    "Son tarihe \(offset) gün kaldı."
            }

            content.sound = .default
            content.threadIdentifier = item.id.uuidString
            content.userInfo = [
                "memoryItemID": item.id.uuidString
            ]

            let trigger: UNNotificationTrigger

            if isNotificationTestMode {

                trigger = UNTimeIntervalNotificationTrigger(
                    timeInterval: 120,
                    repeats: false
                )

                print(
                    "P-RAM: Notification TEST MODE - " +
                    "\(identifier) scheduled in 120 seconds"
                )

            } else {

                let deadlineDay = calendar.dateComponents(
                    [.year, .month, .day],
                    from: deadline
                )

                guard let normalizedDeadline = calendar.date(
                    from: deadlineDay
                ) else {
                    print(
                        "P-RAM: Could not normalize deadline."
                    )
                    continue
                }

                guard let notificationDay = calendar.date(
                    byAdding: .day,
                    value: -offset,
                    to: normalizedDeadline
                ) else {
                    continue
                }

                var components = calendar.dateComponents(
                    [.year, .month, .day],
                    from: notificationDay
                )

                components.hour = 9
                components.minute = 0
                components.second = 0

                guard let scheduledDate = calendar.date(
                    from: components
                ) else {
                    continue
                }

                guard scheduledDate > now else {
                    continue
                }

                trigger = UNCalendarNotificationTrigger(
                    dateMatching: components,
                    repeats: false
                )

                print(
                    "P-RAM: Scheduled notification " +
                    "\(identifier)"
                )
            }

            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )

            do {
                try await center.add(request)

            } catch {
                print("P-RAM NOTIFICATION ERROR:")
                print(error)
            }
        }
    }

    func cancel(for item: MemoryItem) {

        let identifiers = item.reminderOffsetsInDays.map {
            "memory.\(item.id.uuidString).offset.\($0)"
        }

        guard !identifiers.isEmpty else {
            return
        }

        center.removePendingNotificationRequests(
            withIdentifiers: identifiers
        )

        print(
            "P-RAM: Cancelled notifications for \(item.id)"
        )
    }
}
