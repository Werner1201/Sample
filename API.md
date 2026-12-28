# API reference

Sample targets Android apps whose screens and state are written in Blood. It builds on the official ui, ui.kit, and ui.android packages and builds an ARM64 NativeActivity with Vulkan. There is no Java or Kotlin code in a Sample app.

## Add the package to a Blood app

From Blood 0.0.26, add the tagged package to the consumer workspace:

~~~powershell
blood pkg add github:Werner1201/Sample@v0.2.0 --name sample
~~~

This imports the pure Blood package named sample, including the geometry helpers documented below. It does not install the Android NDK, the official Blood source tree, or the NativeActivity build script. To create an APK, use the full Sample SDK archive from the matching GitHub release and follow the root README.

## Write a screen

The NativeActivity adapter expects one Blood app file in namespace sample_app. Define a copyable message enum, a draw function, and an update function. The included [counter example](example/counter.blood) is the smallest complete screen.

~~~blood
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
~~~

Each control carries a Msg value. The host routes pointer events through ui.android.route_with and redraws the scene after an action. Stable view keys preserve scene identity between frames. The included page, heading, metric, primary, and secondary functions are examples from platform/android/widgets.blood. They remain in the app namespace and can be extended with the standard ui.View APIs.

## State and Android lifecycle

The surface is `ui.android.Surface<Msg>`. Sample creates it from blood_android_open, delivers Android host events through blood_android_event, and closes its generational handle through blood_android_close. The current demo stores one u64 state value in an eight-byte little-endian snapshot. Android may provide that snapshot when recreating the Activity. It is saved instance state, not durable application storage.

Apps with larger state should serialize their own data with a bounded, versioned format and pass it through the same snapshot contract. Persistent local-first data such as a ledger or preferences still needs an app-level storage solution. Android back handling, touch routing, frame scheduling, text atlas drawing, and Vulkan surfaces come from the pinned official ui.android host.

## Pure package helpers

The tag also exposes the pure Blood package named sample.

| Function | Result |
| --- | --- |
| sample.position(value, low, high, extent) | Clamps a signed value and maps it to an integer extent. A flat range or nonpositive extent returns zero. |
| sample.selected_point(touch, width, count) | Maps a touch position to the nearest point index. A negative touch selects the latest point. |
| sample.chart(values, width, trend, touch) | Returns numeric drawing operations for shared-baseline bars or a signed line plot. Empty input returns [-1]. |
| sample.save(value, out) and sample.restore(data) | Write and restore the eight-byte little-endian u64 demo state. Invalid snapshot sizes restore zero. |

Chart values are integer units such as cents. Formatting, database access, and domain rules belong to the app. The chart string is a lightweight geometry protocol for consumers that need numeric drawing operations. The official ui.android Sample demo renders its controls through ui.View and Vulkan.

## Windows build command

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -App .\example\counter.blood -BloodSource C:\src\blood-v0.0.26 -Sdk C:\Android\Sdk -Ndk C:\Android\Sdk\ndk\28.2.13676358 -Compiler C:\tools\blood\bin\blood.exe
~~~

BloodSource must match Blood 0.0.26. The default app is example/counter.blood. The output goes to build/android, including libsample.so and sample.apk. The script runs the app's Blood VM tests, checks for ANativeActivity_onCreate, packages Android's native activity manifest, verifies the APK signature and 16 KB alignment, and confirms the archive has no DEX.

Android APK construction currently targets Windows x64 and Android ARM64 with Vulkan 1.1. The app SDK itself contains no Java, but the upstream C host uses Android JNI interfaces. A JDK is needed for APK signing tools.
