# Scratchcard

A SwiftUI app for revealing a scratch card code and activating the card.

## Screenshots

| Overview | Unscratched card | Scratching in progress |
| :---: | :---: | :---: |
| <img src="./docs/screenshots/01-overview.png" width="210" alt="Home screen showing an unscratched card"> | <img src="./docs/screenshots/02-unscratched-card.png" width="210" alt="Scratch screen with intact foil at 0%"> | <img src="./docs/screenshots/03-scratching-in-progress.png" width="210" alt="Foil partially cleared at 43%"> |
| **Revealed code** | **Ready to activate** | **Activated card** |
| <img src="./docs/screenshots/04-revealed-code.png" width="210" alt="Card code visible after scratching"> | <img src="./docs/screenshots/05-ready-to-activate.png" width="210" alt="Scratched card with the Activate Code button enabled"> | <img src="./docs/screenshots/06-activated-card.png" width="210" alt="Activated card with the Activate Code button disabled"> |

## Run locally

Open `Scratchcard.xcodeproj` in Xcode 27 or later, select the `Scratchcard` scheme, and run on an iPhone simulator. The app targets iOS 17.6 or later. SwiftLint is optional.

## Scratch and activation

I wasn't sure whether the two-second delay in the assignment was meant for generating the UUID or for revealing the code. I applied a two-second delay to both UUID preparation and the button-driven reveal.

Opening the scratch screen starts a two-second UUID preparation so the code can sit beneath the foil before the first swipe.

The finger-scratching interaction is inspired by the O2 app. Lift your finger after clearing at least 80% of the foil to reveal the full code. Alternatively, tap **Scratch Card** once the code is ready. The button shows a loading indicator for two seconds before revealing the card.

Going back during either wait cancels the operation and leaves the card unscratched.

Activation sends the revealed UUID to the API. If you go back while the request is in progress, it continues and the main screen reflects the result.

## O2 Slovakia iOS home assignment

> Create an iOS application in Swift (minimum iOS version is at your discretion, libraries are allowed, framework choices - if any - are up to you as well). The application should model a scratch card and its usage. The scratch card is initially unscratched, then gets scratched (revealing the code), and subsequently needs to be activated (i.e. 3 states).
>
> The UI should be as follows:
>
> On the main screen, always display
>
> a) the current state of the scratch card,
>
> b) a button that navigates to the scratch screen,
>
> c) a button that navigates to the activation screen.
>
> On the scratch screen, there should be a button whose click changes the state of the card to scratched. Scratching off the card means to reveal a code (just generate a random UUID). Let's pretend this is a heavy operation and takes 2 seconds. The operation should be cancelled if the user closes the screen (back button) and the operation has not yet successfully completed. On the activation screen, there should be a button whose click activates the scratch card. Activation means sending the revealed code to an API.
>
> Definition of the service:
>
> url "[https://api.o2.sk/version](https://api.o2.sk/version)",
>
> parameter "code",
>
> method "GET",
>
> no authentication,
>
> example response: { "ios": "6.24" }
>
> If the value of "ios" is greater than 6.1, then the card in the app changes to an activated state, otherwise, an error modal should be displayed. If the user closes the screen during this operation, the operation should not be cancelled. Critical parts of the application should be covered by unit tests.
>
> Publish the source code on github.com or a similar service, and send us the URL to the repository.
