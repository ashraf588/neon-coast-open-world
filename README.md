# Neon Coast: Open World (Android-ready Godot project)

This is an original, mobile-friendly 3D open-world prototype. It is **not** a copy of GTA assets, maps, characters, missions, or branding.

## Included in this first playable build
- Procedurally generated city blocks, roads, buildings, beach, water and palm trees
- Third-person player capsule with movement and run controls
- Touchscreen movement buttons
- Follow camera
- Simple reach-the-coast objective
- Compatibility renderer selected for broader Android GPU support

## Open and test
1. Install **Godot Engine 4.x** (standard build, not .NET).
2. Extract this ZIP.
3. In Godot, choose **Import** and select the `project.godot` file.
4. Open the project and press **F6/F5** (or the Play button).
5. On a desktop, the on-screen buttons can be clicked with a mouse. On a phone, they are touch controls.

## Android export
1. Open the project in Godot.
2. Install the matching export templates from **Editor > Manage Export Templates**.
3. Set up Android SDK/JDK as required by your Godot version.
4. Open **Project > Export**, add an Android preset, then export a debug APK for device testing.
5. For Google Play, export a signed AAB with your own release keystore. Keep the keystore private and backed up.

Official guide: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html

## Important scope note
This ZIP is a playable foundation/prototype, not a finished AAA game. It does not yet include drivable vehicles, combat, police AI, voice acting, save system, or a large authored story campaign. Those are later development milestones after the first build is tested on your phone.
