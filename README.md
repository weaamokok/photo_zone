# Photo Zone

Progress photos get lost in the camera roll, between screenshots and
everything else, so you can never line them up and see how far you have come.

Photo Zone keeps each progress in its own album (skin, gym, a balcony
garden, a renovation) as a timeline, reminds you when the next photo is due,
and helps you compare.

<p align="center">
  <img src="docs/screenshots/1_albums.png" width="200" alt="Albums as folders, with the latest photos peeking out">
  <img src="docs/screenshots/5_camera.png" width="200" alt="The camera with the last photo faded over the preview">
  <img src="docs/screenshots/3_compare.png" width="200" alt="Comparing the first and latest photo with a slider">
</p>
<p align="center">
  <img src="docs/screenshots/2_album.png" width="200" alt="An album's timeline">
  <img src="docs/screenshots/4_viewer.png" width="200" alt="A photo with its date and note">
  <img src="docs/screenshots/6_albums_dark.png" width="200" alt="Albums in dark mode">
</p>

## What it does today

- **Albums as timelines.** Each album is a folder with a color, a photo count,
  the date it started and when the next photo is due.
- **A camera that lines you up.** The in-app camera fades the album's last
  photo over the preview (with a slider for how strongly), so each photo
  matches the pose, angle and distance of the one before. It adds a
  rule-of-thirds grid, a 3 or 10 second timer, front and back lenses, and a
  keep-or-retake step. Opened from anywhere, it asks which album first.
- **Import from the library.** Inside an album a picked photo joins the
  timeline; anywhere else it goes to a short "file this photo" screen: pick
  the album, fix the date and add a note.
- **Compare two photos** side by side or with a slider, first against
  latest by default, or any two picked from the timeline.
- **Play your progress.** Every photo in an album, oldest to latest, as a
  flipbook stamped with how far in it is (Day 5, Week 6, Month 3). Pause,
  scrub, change the speed, cut or fade between photos, and compare the one
  you stopped on with the first.
- **Reminder cadence per album:** none, daily, weekly, every two weeks or
  monthly.
- **Viewer** with zoom, swipe, the photo's album, date and note.
- **Select, move and delete** in any gallery.
- Light and dark themes. Everything stays on the device.

Next up: saving the timelapse as a video to share, reminder
notifications, Arabic and English with right-to-left layout.

## How it is built

| Layer | What lives there |
| --- | --- |
| `lib/domain` | Plain Dart types: `Album`, `ProgressPhoto`, `PhotoScope`, `ReminderCadence`. No Flutter. |
| `lib/core` | Drift database, `PhotoFileStore`, theme, shared widgets, `CoreDeps`. |
| `lib/data` | `AlbumRepository` and `PhotoRepository`, which return live streams, plus `DataDeps`. |
| `lib/features/*` | One folder per feature (albums, gallery, viewer, capture, shell), each with its own `*Deps` class. |
| `lib/features/camera` | `CameraSession` hides the camera plugin behind one interface, so tests and the simulator use a stand-in. `ShotController` runs framing, the countdown and keep or retake. |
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

The screenshots above come from seeded albums with drawn photos (a growing
plant, rising sourdough, hair growing out), never real ones:

```sh
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/screenshots_test.dart -d <iOS simulator>
```
