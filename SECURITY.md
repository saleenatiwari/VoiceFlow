# Security

## API key

- **The app does not store your API key in the repo or in any committed file.**
- The Anthropic API key is stored only in the **iOS Keychain** on the device (see `APIKeyManager.swift`). It is set by the user in **Settings → API Settings** inside the app.
- **Do not** commit any file that contains an API key, `.env` files, or `*Secrets*` configs. These are listed in `.gitignore`.

## Running the project

1. Clone the repo.
2. Open `VoiceFlow.xcodeproj` in Xcode.
3. Build and run on a simulator or device.
4. In the app, open **Settings** (gear icon) and enter your Anthropic API key. It is saved only in the device Keychain.
