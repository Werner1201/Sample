# Sample development

- Start with example/counter.blood. Keep the screen API in Blood. Do not add app-specific code, Java, Kotlin, DEX or a WebView to this SDK.
- native/ is the pure sample package. Run blood test --engine vm in the root. Keep calculations testable without an Android device.
- platform/android/widgets.blood provides controls. surface.blood implements the upstream AndroidApp.h contract, including session lifetime and state recovery. Keep the pinned Blood compiler and source revision aligned.
- Run build.ps1 from the root. Verify the counter on ARM64 or a compatible emulator. Test increment, reset and rendering with Vulkan. Keep debug keys and generated files out of Git.
- Run package.ps1 and rebuild the extracted ZIP before release. Update README.md, API.md and CI.md when changing the public workflow. Use RTK in Windows shells when available.
