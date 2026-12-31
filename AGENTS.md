# Sample development

- Start with example/counter.blood. Keep the screen API in Blood. Do not add app-specific code, Java, Kotlin, DEX or a WebView to this SDK.
- native/ is the pure sample package. Run blood test --engine vm in the root. Keep calculations testable without an Android device.
- storage/src owns versioned JSON and atomic writes. Test example/persistent and a legacy two-line project. Reject invalid backups without touching the current model.
- platform/android/widgets.blood provides controls. surface.blood implements the upstream AndroidApp.h contract, including session lifetime and state recovery. Keep the pinned Blood compiler and source revision aligned.
- android/src validates the ID and builds the manifest. cli/src uses native Blood services and launches executables with argument arrays. Keep the SDK independent of shell scripts.
- Run blood test --engine vm and blood build sample.cli.main -o sample.exe. Test sample setup, new, build and run in a separate project. Check the APK and touch interactions on a Vulkan emulator.
- Keep binaries, credentials and personal data out of Git. Update English and Brazilian Portuguese documentation together. Use RTK in Windows shells when available.
- Batch validation after implementation. Run workspace tests and compile the CLI once, then use that CLI to build the affected templates and consumer apps. Re-run only failed or changed checks. Push the version tag and main atomically for releases so one Windows build covers both.
