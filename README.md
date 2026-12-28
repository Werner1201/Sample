# Sample

**A Blood Android Native UI Framework**

**English** · [Português do Brasil](README.pt-BR.md) · [API](API.md) · [Roadmap](#roadmap) · [Build status](https://github.com/Werner1201/Sample/actions/workflows/android.yml)

Build local-first Android apps in [Blood](https://github.com/anomalyco/blood). Sample is for tools that should keep working in airplane mode, from a field notebook to a personal ledger. The example starts without an account, a server or an internet permission.

A tap travels from Android’s `NativeActivity` to a Blood message. Your update function returns the next state, and [ui.android](https://github.com/anomalyco/blood/tree/v0.0.26/pkg/ui/android) draws the screen with Vulkan. The APK contains native ARM64 code. It ships without a WebView, HTML, JavaScript or DEX.

> **Experimental · v0.2.0** — The counter is a working example of one screen. Its state fits in a single `u64`. Android can restore that value when it recreates the activity. Durable storage for user data is still on the roadmap.

## A screen in Blood

This is the [counter](example/counter.blood) without its test. The same `update` function can be tested on the desktop without starting an emulator.

```blood
namespace sample_app

@derive(Copy, Eq)
enum Msg { Add, Reset }

fn draw(count: u64, mut v: ui.View<Msg>) {
    page(mut v) { mut v =>
        heading(mut v, "title", "Sample")
        metric(mut v, "count", "$count")
        primary(mut v, "add", "Somar 1", .Add)
        secondary(mut v, "reset", "Zerar", .Reset)
    }
}

fn update(count: u64, msg: Msg) -> u64 {
    match msg {
        .Add => if count == std.u64.MAX { count } else { count + 1u64 }
        .Reset => 0u64
    }
}
```

Tap **Somar 1** twice to see 2, then **Zerar** to return to 0. Change the labels or add a message to try your own interaction.

## Build the Android example

| Component | Tested configuration |
| --- | --- |
| Build machine | Windows x64, PowerShell, Git |
| Compiler | [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26) with its standard library and `blood.exe` on PATH |
| Android tools | SDK Platform 35, Build Tools 35.0.0, NDK r28c, JDK 21 on PATH for signing |
| Device | Android 9+ with ARM64 and Vulkan 1.1. Tested on an Android 15 emulator with ARM64 translation |

Run these commands in PowerShell. The second checkout supplies the official Blood packages and C host. Adjust the SDK path if yours is elsewhere.

```powershell
git clone --branch v0.2.0 --depth 1 https://github.com/Werner1201/Sample.git
git clone --branch v0.0.26 --depth 1 -c core.autocrlf=false https://github.com/anomalyco/blood.git blood-026
cd Sample
$env:BLOOD_SOURCE = (Resolve-Path ..\blood-026).Path
$env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"
$env:ANDROID_NDK_HOME = "$env:ANDROID_HOME\ndk\28.2.13676358"
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

The build tests the example, compiles `libsample.so`, then signs and verifies `build/android/sample.apk`. Install on a test device with `adb install -r build/android/sample.apk`. The demo uses `br.dev.bloodsample` and a local debug key. Choose your own ID and signing setup before shipping an app.

Use `-App .\my-screen.blood` to supply a different screen. See [API](API.md) for the widget and lifecycle contracts. The upstream host calls Android services through JNI. You write no Java or Kotlin and need no Gradle project.

## Use the core in a Blood project

Run the following in an existing Blood project. [Blood resolves third-party packages from Git tags](https://github.com/anomalyco/blood/blob/v0.0.26/docs/guide/packages.md). Commit the resulting `package.lock` with your project.

```sh
blood pkg add github:Werner1201/Sample@v0.2.0 --name sample
```

```blood
test "map a value to pixels" {
    assert sample.position(25, 0, 100, 200) == 50
}
```

This imports the pure `sample` package for state snapshots, scaling and chart layout. For Android screens and APK packaging, use the full checkout above. The GitHub repository and [releases](https://github.com/Werner1201/Sample/releases) distribute source only. [CI](CI.md) builds and verifies the APK on a temporary runner.

## Roadmap

| Priority | Work | How we will evaluate it |
| --- | --- | --- |
| 1 · Local data | Compare Blood’s SQLite implementation with Android SQLite through the native host. Add migrations, export and recovery. | Save a record offline, kill the process, upgrade the schema and restore an export without losing data. |
| 2 · Everyday screens | Replace the single integer with typed state. Add navigation, lists, editable fields and keyboard handling. | Complete a multi-screen edit with Back, rotation and process recreation. |
| 3 · Accessibility | Explore the upstream accessibility bridge and Android platform alternatives. | Check screen-reader labels, focus order, large text and reduced motion on a physical device. |
| 4 · Performance | Aim for the responsiveness of a native Blood program. Compare equivalent workloads on the same device. | Publish cold-start time, frame times, peak memory and APK size with reproducible tests. No performance parity has been measured yet. |
| 5 · Portability | Evaluate a non-Vulkan fallback, Linux builds and more Android ABIs. | Track which device and toolchain combinations pass rendering and touch tests. |

Sample is independent of Anomaly. [MIT license](LICENSE) · [Blood license](https://github.com/anomalyco/blood/blob/v0.0.26/LICENSE)
