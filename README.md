# ANVIL AI — Phase 2

**Your All-in-One AI Workspace**

ANVIL AI is a responsive, GitHub Pages-compatible frontend for an all-in-one AI workspace. Phase 2 adds an interactive chat interface and browser-local conversation history while preserving the Phase 1 home page, dashboard, tool directory, and settings.

## Download for Android

[**Download the ANVIL AI APK**](https://github.com/ajeetdevx/anvil-ai/releases/download/v2.0.0/ANVIL-AI-debug.apk) · [Release details](https://github.com/ajeetdevx/anvil-ai/releases/tag/v2.0.0)

This debug-signed APK is for direct testing. On Android, open the downloaded APK from your browser's Downloads list or the Files app and approve installation if prompted. If GitHub opens a release page instead of downloading, tap the `ANVIL-AI-debug.apk` asset under **Assets**.

## Run locally

No build step, package manager, or backend is required. Open `index.html` in a browser, or serve this folder with any static file server.

## Pages and interactions

- **Home:** introduction, feature showcase, reasons to choose ANVIL AI, and links into the workspace.
- **Dashboard:** overview, six quick tool cards, recent activity empty state, and quick access links.
- **AI Tools:** all seven tool previews—AI Chat, AI Writer, AI Coding, AI Study, AI Image Generator, AI Translator, and AI Summarizer.
- **AI Chat:** responsive conversation view with send button, Enter to send, Shift+Enter for new lines, timestamps, copy controls, clear conversation, suggested prompts, and an animated demo reply.
- **Demo mode:** responses are fixed preview text and are explicitly identified as not AI-generated. No chat content is sent to an API or server.
- **Chat history:** conversations are titled from their first message and stored in this browser's LocalStorage. Open or delete chats from the sidebar or History page; create new conversations from either location.
- **History:** chat history page with an empty state and per-conversation delete controls.
- **Settings:** dark/light theme selector. The choice is saved locally on the current device when browser storage is available.
- **Other tool previews:** AI Writer, AI Coding, AI Study, AI Image Generator, AI Translator, and AI Summarizer remain interface previews for future phases.

Navigation uses URL hash routes, so links and browser back/forward work on GitHub Pages without server-side routing. The mobile sidebar, chat history, theme controls, responsive menus, footer year, and current dashboard date are interactive. Chat history stays in the browser and is not synced between devices.

## Android APK

The `android/` directory contains a native Android WebView shell for the same frontend. It serves the bundled site from a private HTTPS-style app origin, requires no Internet permission, and keeps chat history in that app's browser storage.

Build a debug-signed APK on Linux with Java, Android SDK platform/build tools, Python 3, and the `smali` assembler installed:

```sh
./android/build-apk.sh
```

The APK is written to `android/build/ANVIL-AI-debug.apk`. The debug signature is for local installation/testing, not Play Store distribution. Release signing and store publishing are not configured.

## Project files

```text
index.html          App markup and all page views
style.css           Responsive design system and page styles
script.js           Hash navigation, tool cards, sidebar, and theme behavior
assets/
  anvil-mark.svg    ANVIL AI brand mark and favicon
android/
  AndroidManifest.xml  Android app identity and launch activity
  build-apk.sh         Local APK packaging/signing script
  src/main/             WebView app shell and app theme/icon
```

## Phase 2 scope

Chat uses an honest demo response; real AI/API integration, authentication, accounts, and cross-device history are not included. The Android package is a debug build of the same offline-capable frontend, not a Play Store release.

## Publish with GitHub Pages

In the repository's **Settings → Pages**, select the `main` branch and `/ (root)` as the publishing source. The project is static and needs no build configuration.
