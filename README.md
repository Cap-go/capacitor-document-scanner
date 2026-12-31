# Capacitor Document Scanner Plugin: Native Scanner for iOS and Android

<a id="capgocapacitor-document-scanner"></a>

Scan paper documents with the native scanner UI: VisionKit on iOS and Google ML Kit on Android find the page edges, fix the perspective and return clean images. Add receipt, ID or contract capture to your app without building a camera screen.

`@capgo/capacitor-document-scanner` is a Capacitor plugin for iOS and Android, usable in Ionic and plain Capacitor apps.

<a href="https://capgo.app/?ref=plugin_document_scanner"><img src="https://capgo.app/readme-banner.svg?repo=Cap-go/capacitor-document-scanner" alt="Capgo - Build Capacitor apps with AI, ship updates instantly" /></a>

<div align="center">
  <p><b>Capgo</b>: push fixes to your Capacitor users in minutes, build signed iOS and Android apps without a Mac, and roll back in one click.</p>
  <h2><a href="https://capgo.app/register/?ref=plugin_document_scanner">➡️ Get started for free</a></h2>
  <p>14-day unlimited free trial. No credit card required</p>
</div>

> 🤖 **Building with an AI coding agent?** Install [Capgo skills](https://capgo.app/skills/?ref=plugin_document_scanner) so Claude Code, Codex, Cursor, Copilot, or Gemini CLI know how to install and use `@capgo/capacitor-document-scanner` in your Capacitor app: `npx skills add Cap-go/capgo-skills`. Then ask your agent: *"Add @capgo/capacitor-document-scanner to my Capacitor app and wire it up."* [Agent setup guides](https://capgo.app/agents/?ref=plugin_document_scanner) · [Hosted MCP](https://capgo.app/docs/ai/mcp/?ref=plugin_document_scanner)

<p align="center">
  <img src="https://raw.githubusercontent.com/Cap-go/capacitor-document-scanner/main/.github/assets/readme-demo.webp" alt="Example app on iOS scanning a handwritten page: the scanner finds the page edges and the scanned image appears in the app" width="300" />
</p>

## Built and maintained with AI

We build, improve and fix our plugins with heavy use of AI, so issues usually get fixed in under a day and pull requests get feedback the same day. A human still reviews, tests and merges 50+ pull requests daily.

- Most plugin issues get a fix pull request the same day, often within a couple of hours, and are usually resolved in one to two days.
- Every pull request goes through our AI review system, usually within minutes.
- Our AI pre-checks tests, code review, conventions and security, then a human reviews, tests and merges.
- A human, Martin, reviews, tests and merges 50+ pull requests every day.
- In the last 90 days, 95% of plugin issues were resolved.

[Learn more about how we build with AI](https://capgo.app/docs/plugins/ai-engineering/)

## Key features

- **Foldable ready**: example app tested on iPhone Duo. See [Foldables, tablets and split screen](#foldables-tablets-and-split-screen).
- **Native scanner UI**: `scanDocument()` opens the VisionKit document camera on iOS and the ML Kit document scanner on Android, with automatic edge detection and perspective correction.
- **Multi-page scans**: capture up to 24 pages in one session, or pass `maxNumDocuments: 1` for single-page mode. Android stops after that page. On iOS the camera stops only when `iosVisionKitSwizzle` is enabled; the default binary drops the extra pages after Save.
- **Crop and review**: Android always offers crop and rotate. On iOS, VisionKit shows its review screen before Save. Forcing the editor after every capture is an opt-in swizzle. See [iOS App Store review](#ios-app-store-review-and-the-visionkit-swizzle).
- **Image cleanup**: tune `brightness` and `contrast` on both platforms. On Android, `scannerMode` adds filters and ML cleaning that removes stains and fingers.
- **Flexible output**: get file paths or base64 strings with `responseType`, plus a `success` or `cancel` status.
- **Platforms**: iOS and Android. Web is not supported: `scanDocument()` rejects as unimplemented.

## Documentation

Read the full [Capacitor Document Scanner plugin documentation](https://capgo.app/docs/plugins/document-scanner/) on the Capgo docs, or start with the [Capacitor Document Scanner getting started guide](https://capgo.app/docs/plugins/document-scanner/getting-started/).

<a id="compatibility"></a>

## Capacitor version compatibility

| Plugin version | Capacitor compatibility | Maintained |
| -------------- | ----------------------- | ---------- |
| v9.\*.\* | v9.\*.\* | ✅ |
| v8.\*.\* | v8.\*.\* | On demand |
| v7.\*.\*       | v7.\*.\*                | On demand   |
| v6.\*.\*       | v6.\*.\*                | ❌          |
| v5.\*.\*       | v5.\*.\*                | ❌          |

> **Note:** The major version of this plugin follows the major version of Capacitor. Use the version that matches your Capacitor installation (e.g., plugin v9 for Capacitor 9). Only the latest major version is actively maintained.

Upgrading an existing app from v8? Read [Migrating from v8 to v9](#migrating-from-v8-to-v9) before you run the install command, because v9 needs Capacitor 9 installed in the same step.

## Foldables, tablets and split screen

The example app fits the folded cover screen and the unfolded inner screen, and the Android review preview adapts to the live window size.

- **iPhone Duo**: the example app was tested with a simulator scanner harness on the iPhone Duo simulator (iOS 27.2): folded cover screen, unfolded inner screen and a live fold and unfold. The native VisionKit scanner needs a real device and was not part of that run.
- **Android foldables (Galaxy Z Fold, Pixel Fold), tablets and multi-window**: the optional review dialog preview (`reviewCapturedDocument`) follows the live window size and scrolls on short windows such as a folded cover screen in landscape. The ML Kit scanner screen itself is drawn by Google.

<a id="install"></a>

## Install the Capacitor Document Scanner plugin

You can use our AI-Assisted Setup to install the plugin. Add the Capgo skills to your AI tool using the following command:

```bash
npx skills add https://github.com/cap-go/capacitor-skills --skill capacitor-plugins
```

Then use the following prompt:

```text
Use the `capacitor-plugins` skill from `cap-go/capacitor-skills` to install the `@capgo/capacitor-document-scanner` plugin in my project.
```

If you prefer Manual Setup, install the plugin by running the following commands and follow the platform-specific instructions below:

```bash
npm install @capgo/capacitor-document-scanner
npx cap sync
```

## Important Notes

### Android Emulator Limitations

The ML Kit Document Scanner **does not work on Android emulators**. This is a limitation of Google Play Services and ML Kit on emulated devices. When testing your app:

- ✅ Use a **physical Android device** for testing document scanning
- ❌ Android emulators will show an error: "Document scanner is not supported on Android emulators"

This limitation is due to:
- Google Play Services compatibility issues with emulator environments
- ML Kit Document Scanner requiring actual hardware camera capabilities
- Emulators lacking the necessary ML Kit runtime components

**For development and testing, always use a real Android device.**

### iOS App Store review and the VisionKit swizzle

The default iOS binary does not include the private VisionKit swizzle. Those calls load `VNDocumentCameraViewController_InProcess` with `NSClassFromString` and exchange `documentCameraController:canAddImages:` through `method_exchangeImplementations`. The same code reads private UIKit gesture state so it can open the crop editor. The iPhoneOS 27.1 SDK still has no public page-limit or per-capture callback on `VNDocumentCameraViewController`.

This follows `@capgo/capacitor-social-login`: the swizzle stays out of the build unless the app opts in.

With the default build:

- Scanning uses the public `VNDocumentCameraViewController` API.
- `maxNumDocuments` trims the pages returned after Save. The camera can still capture up to VisionKit's 24-page system limit.
- `letUserAdjustCrop` and `reviewCapturedDocument` do not force the editor after each capture. VisionKit's own review screen before Save is unchanged.
- Android behavior is unchanged.

Enable the swizzle when you need that iOS behavior back:

```typescript
import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  plugins: {
    DocumentScanner: {
      iosVisionKitSwizzle: true,
    },
  },
};

export default config;
```

Then run `bunx cap sync`. That command writes the flag into `Package.swift` and `CapgoCapacitorDocumentScanner.podspec` in the installed plugin, and the next iOS build compiles `CAPGO_DOCUMENT_SCANNER_VISIONKIT_SWIZZLE`. Remove the flag and run `bunx cap sync` again to ship the default binary.

With the swizzle compiled in:

- `maxNumDocuments` stops the camera when the limit is reached. VisionKit's own cap is still 24.
- `letUserAdjustCrop` opens the VisionKit editor after each capture.
- `reviewCapturedDocument` shows the current page before the next capture, and the editor still opens when the limit is reached.
- The binary contains `method_exchangeImplementations`, the private class lookup, and the private gesture reads. Android is unchanged.

That can make App Store review harder. Static analysis may name `method_exchangeImplementations`. You can still explain the use in the review notes: the swizzle only caps the page count and opens the editor inside Apple's document scanner. It does not read private user data, and it does not change anything outside that screen. Some submissions get a question and are approved after that explanation. Others go through with no mention of the symbol. Approval is per submission, so a previous pass does not decide the next binary.

<a id="demo"></a>

## Document scanner demo on iOS and Android

### Scanning one note

| iOS | Android |
|:---:|:-------:|
| <img src="videos/ios.gif" alt="Capacitor document scanner on iOS: VisionKit finds the edges of one note and returns the scanned page" width="300" /> | <img src="videos/android.gif" alt="Capacitor document scanner on Android: ML Kit finds the edges of one note and returns the scanned page" width="300" /> |

## Migrating from v8 to v9

v9 of `@capgo/capacitor-document-scanner` targets Capacitor 9. Update Capacitor and this plugin together, then sync the native projects:

```bash
npm install @capacitor/core@^9.0.0 @capacitor/cli@^9.0.0 @capacitor/ios@^9.0.0 @capacitor/android@^9.0.0 @capgo/capacitor-document-scanner@^9.0.0
npx cap sync
```

Capacitor 9 needs Node.js 24+, iOS 16+ (Xcode 27) and Android minSdk 26 / compileSdk 37. Follow the official [Capacitor 9 update guide](https://capacitorjs.com/docs/updating/9-0) for the app side changes.

No plugin API was removed: the JavaScript API of v9 is the same as v8.

<!-- capgo-related-plugins:start -->
## Related Capgo Plugins

### Related & complementary Capgo plugins

- [`@capgo/camera-preview`](https://github.com/Cap-go/capacitor-camera-preview) ([docs](https://capgo.app/docs/plugins/camera-preview/)) — Camera-based document page capture with auto edge detection, cropping, and ML image cleanup (VisionKit / ML Kit). Pairs directly with `capacitor-ocr` for scan-to-text pipelines; use `capacitor-camera-preview` if you need a custom HTML camera UI instead of the native document scanner sheet.
- [`@capgo/capacitor-ocr`](https://github.com/Cap-go/capacitor-ocr) ([docs](https://capgo.app/docs/plugins/ocr/)) — Pair document page capture (`capacitor-document-scanner`) with offline on-device text recognition (`capacitor-ocr`) to turn scanned pages into searchable text.

<!-- capgo-related-plugins:end -->

<a id="api"></a>

## Capacitor Document Scanner plugin API

<docgen-index>

* [`scanDocument(...)`](#scandocument)
* [Interfaces](#interfaces)
* [Type Aliases](#type-aliases)
* [Enums](#enums)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

### scanDocument(...)

```typescript
scanDocument(options?: ScanDocumentOptions | undefined) => Promise<ScanDocumentResponse>
```

Opens the device camera and starts the document scanning experience.

| Param         | Type                                                                |
| ------------- | ------------------------------------------------------------------- |
| **`options`** | <code><a href="#scandocumentoptions">ScanDocumentOptions</a></code> |

**Returns:** <code>Promise&lt;<a href="#scandocumentresponse">ScanDocumentResponse</a>&gt;</code>

--------------------


### Interfaces


#### ScanDocumentResponse

| Prop                | Type                                                                              | Description                                            |
| ------------------- | --------------------------------------------------------------------------------- | ------------------------------------------------------ |
| **`scannedImages`** | <code>string[]</code>                                                             | Scanned images in the requested response format.       |
| **`status`**        | <code><a href="#scandocumentresponsestatus">ScanDocumentResponseStatus</a></code> | Indicates whether the scan completed or was cancelled. |

| Method               | Signature                                    | Description                             |
| -------------------- | -------------------------------------------- | --------------------------------------- |
| **getPluginVersion** | () =&gt; Promise&lt;{ version: string; }&gt; | Get the native Capacitor plugin version |


#### ScanDocumentOptions

| Prop                         | Type                                                  | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  | Default                                 |
| ---------------------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------- |
| **`croppedImageQuality`**    | <code>number</code>                                   | Android only: quality of the cropped image from 0 - 100 (100 is best).                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       | <code>100</code>                        |
| **`letUserAdjustCrop`**      | <code>boolean</code>                                  | Allow the user to adjust the detected crop before saving. On iOS, VisionKit already shows its own review screen before Save. Forcing that editor after every capture needs the private VisionKit swizzle, which is not compiled into the default binary. Set `plugins.DocumentScanner.iosVisionKitSwizzle` to true and run `bunx cap sync` to include it. See the README. On Android, crop/rotate is always part of the ML Kit UI in every <a href="#scannermode">ScannerMode</a>; use `scannerMode` to control filters and ML cleaning instead.             | <code>true</code>                       |
| **`reviewCapturedDocument`** | <code>boolean</code>                                  | When enabled, shows the current scanned page before continuing so the user can review it and explicitly continue or finish the flow. On iOS this forces the native VisionKit preview/editor between captures only when `plugins.DocumentScanner.iosVisionKitSwizzle` is compiled in. The default binary leaves the system review screen before Save unchanged. On Android this switches to a one-page-at-a-time flow between ML Kit sessions. With the iOS swizzle enabled, the review/editor screen is still shown when the scan limit is reached.          | <code>false</code>                      |
| **`maxNumDocuments`**        | <code>number</code>                                   | Maximum number of documents to scan. On iOS the default binary uses public VisionKit and trims the returned pages to this limit after Save. VisionKit itself still allows up to 24 captures. Stopping the camera at a lower limit requires `plugins.DocumentScanner.iosVisionKitSwizzle`. On Android: customizable limit; defaults to 20 for performance (clamped 1-24). Set to 1 for single-scan mode. Android stops after one document. On iOS the camera stops after one document only when `plugins.DocumentScanner.iosVisionKitSwizzle` is compiled in. | <code>20 on Android, 24 on iOS</code>   |
| **`responseType`**           | <code><a href="#responsetype">ResponseType</a></code> | Format to return scanned images in (file paths or base64 strings).                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           | <code>ResponseType.ImageFilePath</code> |
| **`brightness`**             | <code>number</code>                                   | Brightness adjustment applied to scanned images. Range: -255 to 255 (0 = no change, positive = brighter, negative = darker) Useful for compensating low-light scans.                                                                                                                                                                                                                                                                                                                                                                                         | <code>0</code>                          |
| **`contrast`**               | <code>number</code>                                   | Contrast adjustment applied to scanned images. Range: 0.0 to 10.0 (1.0 = no change, &gt;1 = more contrast, &lt;1 = less contrast) Helps improve text clarity in poorly lit scans.                                                                                                                                                                                                                                                                                                                                                                            | <code>1.0</code>                        |
| **`scannerMode`**            | <code><a href="#scannermode">ScannerMode</a></code>   | Android only: scanner mode that controls ML Kit features and filters. Independent of `letUserAdjustCrop` (crop/rotate is available in all modes). - 'base': Basic scan with crop/rotate, no filters or ML cleaning - 'base_with_filter': Adds grayscale and auto-enhancement filters - 'full': All features including ML-based image cleaning (erases stains, fingers, etc.)                                                                                                                                                                                 | <code>ScannerMode.Full</code>           |


### Type Aliases


#### ResponseType

<code>'basic' | 'cors' | 'default' | 'error' | 'opaque' | 'opaqueredirect'</code>


### Enums


#### ScanDocumentResponseStatus

| Members       | Value                  | Description                       |
| ------------- | ---------------------- | --------------------------------- |
| **`Success`** | <code>'success'</code> | The scan completed successfully.  |
| **`Cancel`**  | <code>'cancel'</code>  | The user cancelled the scan flow. |


#### ResponseType

| Members             | Value                        | Description                                      |
| ------------------- | ---------------------------- | ------------------------------------------------ |
| **`Base64`**        | <code>'base64'</code>        | Return scanned images as base64-encoded strings. |
| **`ImageFilePath`** | <code>'imageFilePath'</code> | Return scanned images as file paths on disk.     |


#### ScannerMode

| Members              | Value                           | Description                                                                                                     |
| -------------------- | ------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| **`Base`**           | <code>'base'</code>             | Basic document scanning with crop and rotate features only. No filters or ML-based enhancements.                |
| **`BaseWithFilter`** | <code>'base_with_filter'</code> | Basic features plus automatic filters (grayscale, auto-enhancement).                                            |
| **`Full`**           | <code>'full'</code>             | Full feature set including ML-based image cleaning. Automatically removes stains, fingers, and other artifacts. |

</docgen-api>

## credits

This plugin is a re implementation of the original https://document-scanner.js.org
Thanks for the original work, we recoded it with more modern SDK but explodes the same API
