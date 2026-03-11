# App Store & Play Store Submission Guide

This guide outlines the final steps required for a production-grade release of the Bubble Shooter game.

## 1. Store Metadata Checklist
- [ ] **App Name**: Bubble Shooter: Master Edition (max 30 chars).
- [ ] **Short Description**: High-fidelity bubble popping action with bosses and challenges!
- [ ] **Full Description**: (Include keywords: bubble shooter, puzzle game, casual, bosses, leaderboard).
- [ ] **Keywords**: (max 100 chars, comma-separated).
- [ ] **Support URL**: (Link to a website or contact email).
- [ ] **Privacy Policy**: (Link to a hosted PDF or webpage - REQUIRED for production).

## 2. Visual Assets Required
- [ ] **App Icon**: 1024x1024px (used to generate all sizes via `flutter_launcher_icons`).
- [ ] **Feature Graphic**: 1024x500px (Google Play).
- [ ] **Promotional Video**: 15-30s gameplay footage showing visual juice and boss fights.
- [ ] **Screenshots**:
    - [ ] World Map (showing progression).
    - [ ] Boss Fight (showing multi-hit bubbles).
    - [ ] Game HUD (showing high-quality UI/stars).
    - [ ] Leaderboard (showing social engagement).

## 3. Technical Configuration
- [ ] **Bundle ID**: `com.emicrolabs.bubbleshooter` (Ensure this is consistent).
- [ ] **Version Number**: Start at `1.0.0+1`.
- [ ] **Keystore Generation**: Create an upload key for Google Play and store it securely.
- [ ] **App Store Connect**: Create a record and set up certificates/profiles.

## 4. Final Polish Checklist
- [ ] **Splash Screen**: Use `flutter_native_splash` for a smooth entry.
- [ ] **Performance Profile**: Ensure 60 FPS on mid-range devices.
- [ ] **Ad Verification**: Verify AdMob App ID is correctly set in AndroidManifest/Info.plist.
- [ ] **EULA**: Define terms of use for social features.

---
*Created as part of Phase 5: Final Polish & Submission Readiness.*
