# API reference

Sample targets Android apps whose screens and state are written in Blood. It builds on the official ui, ui.kit, and ui.android packages and builds an ARM64 NativeActivity with Vulkan. There is no Java or Kotlin code in a Sample app.

## Add the package to a Blood app

From Blood 0.0.26, add the tagged package to the consumer workspace:

~~~sh
blood pkg add github:Werner1201/Sample@v0.3.0 --name sample
~~~

The pure package is independent of Android. To compile an APK, install the CLI as shown in the [README](README.md).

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

## CLI project

Use `sample new myapp` in a writable directory. Names begin with a lowercase letter and accept lowercase ASCII letters, numbers and underscores. The CLI refuses existing directories. Edit main.blood and sample.txt in the new directory. The first configuration line is an application ID such as dev.sample.myapp. The second is the display name.

`sample build` tests the app and creates build/app.apk. `sample run` also installs with adb install -r and starts the NativeActivity. Keep build/debug.keystore to update the same test installation. Never distribute the key. Production signing requires a separate setup.
