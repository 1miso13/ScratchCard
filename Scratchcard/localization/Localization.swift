import Foundation

enum Localization {
    static let scratchCard: String.LocalizationValue = "scratchCard"
    static let activateCode: String.LocalizationValue = "activateCode"
    static let scratch: String.LocalizationValue = "scratch"
    static let activate: String.LocalizationValue = "activate"
    static let preparingCard: String.LocalizationValue = "preparingCard"
    static let revealingCard: String.LocalizationValue = "revealingCard"
    static let cardCode: String.LocalizationValue = "cardCode"
    static let scratchFoil: String.LocalizationValue = "scratchFoil"
    static let swipeToScratch: String.LocalizationValue = "swipeToScratch"
    static let areaScratched: String.LocalizationValue = "areaScratched"
    static let cardStatus: String.LocalizationValue = "cardStatus"
    static let unscratched: String.LocalizationValue = "unscratched"
    static let scratched: String.LocalizationValue = "scratched"
    static let activated: String.LocalizationValue = "activated"
    static let activatingCard: String.LocalizationValue = "activatingCard"
    static let activationFailed: String.LocalizationValue = "activationFailed"
    static let activationFailedMessage: String.LocalizationValue = "activationFailedMessage"
    static let confirm: String.LocalizationValue = "confirm"

    static func localize(_ key: String.LocalizationValue) -> String {
        String(localized: key)
    }
}
