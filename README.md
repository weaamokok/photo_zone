# Photo Zone

Progress photos get lost in the camera roll, between screenshots and
everything else, so you can never line them up and see how far you have come.

Photo Zone keeps each progress in its own album (skin, gym, a balcony
garden, a renovation) as a timeline, reminds you when the next photo is due,
and helps you compare.

## What it does today

- **Albums as timelines.** Each album is a folder with a color, a photo count,
  the date it started and when the next photo is due.
- **Capture straight into an album.** The camera inside an album adds to that
  timeline. Anywhere else, a new photo goes to a short "file this photo"
  screen: pick the album, fix the date (for photos imported from the library)
  and add a note.
- **Reminder cadence per album:** none, daily, weekly, every two weeks or
  monthly.
- **Viewer** with zoom, swipe, the photo's album, date and note.
- **Select, move and delete** in any gallery.
- Light and dark themes. Everything stays on the device.

Next up: side-by-side and slider comparison, reminder notifications,
Arabic and English with right-to-left layout.

## How it is built

| Layer | What lives there |
| --- | --- |
| `lib/domain` | Plain Dart types: `Album`, `ProgressPhoto`, `PhotoScope`, `ReminderCadence`. No Flutter. |
| `lib/core` | Drift database, `PhotoFileStore`, theme, shared widgets, `CoreDeps`. |
| `lib/data` | `AlbumRepository` and `PhotoRepository`, which return live streams, plus `DataDeps`. |
| `lib/features/*` | One folder per feature (albums, gallery, viewer, capture, shell), each with its own `*Deps` class. |
| `lib/app` | The app widget, the router and `AppRoutes`. |

A few decisions worth knowing:

- **Photos are copied into app storage** and stored by file name only. The
  camera's output is a temporary file, and iOS moves the app's container on
  every update, so storing absolute or temporary paths loses photos.
- **Riverpod, no globals.** Every dependency is a provider declared in the
  `Deps` class of the feature that owns it, so tests can swap any of them.
  The router is a provider too.
- **Routes carry ids, not objects.** `PhotoScope` round-trips through the URL
  (`/gallery/all`, `/gallery/unsorted`, `/gallery/12`).
- **Values that will grow are named values**: reminder cadences, capture
  sources and photo scopes are enums or sealed classes, so a new one is one
  addition.

## Running it

```sh
flutter pub get
dart run build_runner build   # Drift code
flutter run
```

## Tests

```sh
flutter test                  # repositories, controllers, widgets
```

The end-to-end flow (create an album, capture, file, view, delete, select)
runs on a simulator or device with a fake camera and saves screenshots to
`build/screenshots`:

```sh
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/flows_test.dart -d <device-id>
```
