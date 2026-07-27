import Foundation

struct AppEvent: Identifiable, Equatable, Sendable {
  let id: UUID
  let occurredAt: Date
  let messageKey: String
  let arguments: [String]

  init(
    messageKey: String,
    arguments: [String] = [],
    occurredAt: Date = Date(),
    id: UUID = UUID()
  ) {
    self.id = id
    self.occurredAt = occurredAt
    self.messageKey = messageKey
    self.arguments = arguments
  }

  var localizedText: String {
    let time = occurredAt.formatted(
      Date.FormatStyle(date: .omitted, time: .standard)
        .locale(Locale(identifier: L10n.language.rawValue))
    )
    return "\(time)  \(localizedMessage)"
  }

  private var localizedMessage: String {
    switch arguments.count {
    case 0:
      return L10n.text(messageKey)
    case 1:
      return L10n.text(messageKey, arguments[0])
    case 2:
      return L10n.text(messageKey, arguments[0], arguments[1])
    case 3:
      return L10n.text(
        messageKey,
        arguments[0],
        arguments[1],
        arguments[2]
      )
    default:
      return L10n.text(messageKey)
    }
  }
}
