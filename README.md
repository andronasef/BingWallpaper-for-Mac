# Bing Wallpaper for Mac

<p align="center">
  <img width="400" alt="screenshot" src="https://user-images.githubusercontent.com/4823365/181782535-6235edf9-5e70-4861-96df-b4e2719482cf.png">
</p>

BingWallpaper is a menubar app for macOS which automatically downloads the newest [bing wallpaper of the day](https://www.microsoft.com/bing/bing-wallpaper)
and sets it as wallpaper for all your monitors (and spaces!).

> [!NOTE]
> This is a fork of [**BingWallpaper-for-Mac**](https://github.com/2h4u/BingWallpaper-for-Mac) by [**@2h4u**](https://github.com/2h4u), who created the app. All credit for the original work goes to them. This fork adds bug fixes and a signed and notarized installer.

## Install

1. Download the `.dmg` from the [latest release](https://github.com/andronasef/BingWallpaper-for-Mac/releases/latest).
2. Open it and drag **BingWallpaper** to **Applications**.

Requires macOS 14 or later, on Apple silicon or Intel.

## Release a new version

Push a version tag. GitHub Actions builds, signs and notarizes the DMG, then publishes the release:

```sh
git tag v1.1 && git push origin v1.1
```

The workflow needs these repository secrets: `DEVELOPER_ID_P12_BASE64`, `DEVELOPER_ID_P12_PASSWORD`, `NOTARY_APPLE_ID` and `NOTARY_PASSWORD` (an [app-specific password](https://support.apple.com/102654)).
