<p align="center">
  <img src="assets/sample.svg" width="148" height="148" alt="A circular blood sample on a smartphone-shaped microscope slide">
</p>
<h1 align="center">Sample</h1>

<p align="center"><strong>A Blood Android Native UI Framework</strong></p>

**English** · [Português do Brasil](README.pt-BR.md) · [API](API.md) · [Roadmap](#roadmap) · [Build status](https://github.com/Werner1201/Sample/actions/workflows/android.yml)

Build local-first Android apps in [Blood](https://github.com/anomalyco/blood). Sample is for tools that should keep working in airplane mode, from a field notebook to a personal ledger. The example starts without an account, a server or an internet permission.

A tap travels from Android’s `NativeActivity` to a Blood message. Your update function returns the next state, and [ui.android](https://github.com/anomalyco/blood/tree/v0.0.26/pkg/ui/android) draws the screen with Vulkan. The APK contains native ARM64 code. It ships without a WebView, HTML, JavaScript or DEX.

> **Experimental · v0.6.0** — Try `sample new dashboard --charts` to create an interactive dashboard. This version adds route history and fixed-height virtual lists.

## A screen in Blood

The [counter](example/counter.blood) starts at zero. Each tap sends a message to `update`, which you can test on the desktop without an emulator.

<table>
<tr>
<td valign="middle" width="70%">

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

</td>
<td align="center" valign="middle" width="30%">
  <img src="assets/counter.svg" width="220" alt="Android counter showing 2 after two taps on Somar 1, with a Zerar button below">
</td>
</tr>
</table>

Tap **Somar 1** twice to match the preview, then **Zerar** to return to zero. The preview is a vector recreation of the emulator screenshot.

## Create, build and run from the terminal

The CLI is written in Blood. Install it from the tagged source archive without cloning Sample or running a PowerShell script.

| Package | Responsibility |
| --- | --- |
| `sample` | Snapshots, money, calendar and chart geometry |
| `sample.charts` | Chart ranges, hit testing and proportions |
| `sample.android` | Project validation and Android manifest generation |
| `sample.storage` | Versioned JSON documents, atomic writes and migration |
| `sample.cli` | Project creation, compilation, signing and ADB launch |

**Prerequisites** — Windows x64 with [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26), the standard library, Clang, lld-link, MSVC and the Windows SDK to [build Blood programs on Windows](https://github.com/anomalyco/blood/blob/v0.0.26/docs/windows-bootstrap.md). Install JDK 21 on PATH, Android SDK Platform 35, Build Tools 35.0.0, platform-tools and NDK r28c. Set `ANDROID_HOME` and `ANDROID_NDK_HOME` for nonstandard paths.

Run these commands in a fresh folder using Windows Command Prompt (cmd.exe). For the last line, connect an ARM64 Android 9+ device with Vulkan 1.1 or a compatible emulator.

```bat
curl.exe -fL https://github.com/Werner1201/Sample/archive/refs/tags/v0.6.0.tar.gz -o sample-src.tar.gz
mkdir sample-sdk
tar.exe -xf sample-src.tar.gz -C sample-sdk --strip-components 1
cd sample-sdk
blood test --engine vm
blood build sample.cli.main -o sample.exe
set "PATH=%CD%;%PATH%"
sample setup
cd ..
sample new counter
cd counter
sample build
sample run
```

The PATH change lasts for this terminal. For permanent use, add the sample-sdk folder to PATH and keep sample.exe beside the sources. Setup downloads the official Blood packages once. To use an existing 0.0.26 source tree, set `BLOOD_SOURCE` and skip setup.

Edit `main.blood` and the two lines of `sample.txt` (application ID and display name). Build creates `build/app.apk` and a local debug key. Run rebuilds, installs and launches the app. Set `ANDROID_SERIAL` to select one of several devices. See the [API](API.md).

## Charts

```bat
sample new dashboard --charts
cd dashboard
sample run
```

Drag across the line to select a point. The marker and bar animate as the selection changes. The donut uses proportional segments and accepts zero values. See the [Blood example](example/charts/main.blood) and [API](API.md#charts-and-navigation).

## Forms with the Android keyboard

```bat
sample new contacts --forms
cd contacts
sample run
```

In the [example](example/forms/main.blood), tap **Edit name**, then tap the field. Type with the Android keyboard and confirm with **OK**. **Save** persists the name. System Back lets you leave the form without saving.

Blood draws the main screen through Vulkan. Editing opens a single-line Android dialog through a small C/JNI bridge. The APK ships without Java or Kotlin classes. The `--forms` template includes local storage. [Widgets and events](API.md#forms).

## Local data

```bat
sample new notes --storage
cd notes
sample run
```

In the [persistent example](example/persistent/main.blood), tap **Add 1**, close the app and open it again. The value stays on the device. To copy it to your computer, tap **Save backup** and run `sample export notes.backup.json`. To send a file back, run `sample import notes.backup.json --replace-backup`. The active state changes only after you confirm **Restore** in the app.

JSON has no application-level encryption. The backup lives in the app-specific external directory and is removed on uninstall. Keep a safe copy off the device. Documents are limited to 1 MiB and I/O is synchronous. See the [persistence contract](API.md#persistence).

## Use the core in a Blood project

Run the following in an existing Blood project. [Blood resolves third-party packages from Git tags](https://github.com/anomalyco/blood/blob/v0.0.26/docs/guide/packages.md). Commit the resulting `package.lock` with your project.

```sh
blood pkg add github:Werner1201/Sample@v0.6.0 --name sample
blood pkg add github:Werner1201/Sample@v0.6.0 --path android --name sample.android
blood pkg add github:Werner1201/Sample@v0.6.0 --path charts --name sample.charts
blood pkg add github:Werner1201/Sample@v0.6.0 --path storage --name sample.storage --caps Fs
```

```blood
test "map a value to pixels" {
    assert sample.position(25, 0, 100, 200) == 50
}
```

This imports the pure `sample` package for state snapshots, scaling and chart layout. For Android screens and APK packaging, install the CLI as shown above. The GitHub repository and [releases](https://github.com/Werner1201/Sample/releases) distribute source only. [CI](CI.md) builds and verifies the APK on a temporary runner.

## Roadmap

| Priority | Work | How we will evaluate it |
| --- | --- | --- |
| 1 · Local data | Evaluate transactional storage for larger datasets and move writes off the UI thread. | Measure write latency, recovery from interruption and migrations against representative test data. |
| 2 · Forms and navigation | Evaluate inline text editing, draft recovery and variable-height rows. | Test draft recovery and touch response with thousands of rows. |
| 3 · Accessibility | Explore the upstream accessibility bridge and Android platform alternatives. | Check screen-reader labels, focus order, large text and reduced motion on a physical device. |
| 4 · Performance | Aim for the responsiveness of a native Blood program. Compare equivalent workloads on the same device. | Publish cold-start time, frame times, peak memory and APK size with reproducible tests. No performance parity has been measured yet. |
| 5 · Portability | Evaluate a non-Vulkan fallback, Linux builds and more Android ABIs. | Track which device and toolchain combinations pass rendering and touch tests. |

Sample is independent of Anomaly. [MIT license](LICENSE) · [Blood license](https://github.com/anomalyco/blood/blob/v0.0.26/LICENSE)
