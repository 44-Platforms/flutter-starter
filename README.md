# Flutter in containers

A starter for building Flutter apps for Android with only Docker on your computer. It gives you:

- **Flutter**, at the version your project asks for, through [FVM](https://fvm.app)
- **Android emulators**, from Android 12 to 17
- **A page showing the emulators' screens**, where you can tap and type
- **A dev container**, so VS Code can run and debug your app with all of this

You need Linux, or Windows with WSL 2, on an Intel or AMD computer with:

- Docker with Compose
- Hardware virtualization (`ls /dev/kvm` should find it)
- About 25 GB of free disk space for one Android release, plus 6 to 13 GB for each extra one
- 16 GB of memory for one Android release

## Get started

### 1. Copy the starter

On [GitHub](https://github.com/44-platforms/flutter-starter), choose **Use this template**, then clone the repository it creates. Or copy it without GitHub:

```bash
git clone https://github.com/44-platforms/flutter-starter.git my_app
cd my_app
rm -rf .git && git init
```

To add it to an app you already have, copy these into the app's folder instead: `.devcontainer`, `docker`, `docker-compose.yml`, `.env`, `.fvmrc` and `.gitattributes`. Add `.fvm/` to your `.gitignore`.

### 2. Choose your Flutter version

Set it in `.fvmrc`:

```json
{
  "flutter": "3.50.4"
}
```

Use any version from the [Flutter releases](https://docs.flutter.dev/install/archive), or a channel such as `stable`. An exact version is safer, because everyone on the project then gets the same one.

### 3. Choose your Android releases

List the ones to run in `.env`, separated by commas:

```bash
COMPOSE_PROFILES=android-17,android-12
```

| Name | Android API level | Memory limit |
| --- | --- | --- |
| `android-17` | 37 | 6 GB |
| `android-16` | 36 | 4 GB |
| `android-15` | 35 | 4 GB |
| `android-14` | 34 | 4 GB |
| `android-13` | 33 | 4 GB |
| `android-12` | 31 | 4 GB |

A good pair is the newest release and the oldest one your app supports. Each emulator also uses up to 2 CPU cores.

### 4. Start it

**With VS Code:** install the [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) extension, open the folder, and run **Dev Containers: Reopen in Container**. Run the commands below in its terminal, without the `docker compose exec flutter` part. If you started the containers from a terminal before, run `docker compose --profile "*" down` first, so VS Code can create its own.

**With a terminal:**

```bash
docker compose up -d --wait
```

The first start downloads and builds everything, which can take 10 to 20 minutes. Later starts take about a minute, most of it Android booting.

### 5. Create and run your app

Skip the first command if you already have an app. It keeps this README and the starter's other files. The first `flutter` command downloads Flutter, and the first run also downloads Android build tools, so expect several more minutes.

```bash
docker compose exec flutter flutter create --platforms android --project-name my_app .
docker compose exec flutter flutter run
```

If more than one emulator is running, Flutter asks which to use. To choose one yourself, add `-d android-17:5555`.

Open <http://localhost:8006> and click **connect** next to the emulator to see your app. The screen is blank until the app starts, because these emulators have no home screen. In the terminal, press `r` to reload after a change and `q` to quit.

In VS Code, you can press F5 instead of using `flutter run`, and set breakpoints as usual.

## Everyday commands

| To do this | Run |
| --- | --- |
| Open a terminal with Flutter | `docker compose exec flutter bash` |
| Run the tests | `docker compose exec flutter flutter test` |
| Build an APK | `docker compose exec flutter flutter build apk` |
| Stop, keeping apps on the emulators | `docker compose stop` |
| Remove the containers, with the apps on the emulators | `docker compose --profile "*" down` |

## Change versions later

**Flutter:** run this, which also updates `.fvmrc`:

```bash
docker compose exec flutter fvm use 3.50.3
```

FVM stops if the version is too old for your app. An app needs at least the Dart version on the `sdk:` line of its `pubspec.yaml`, which `flutter create` sets to the one it was created with.

Versions you have used stay installed, so switching back is quick. `fvm list` shows them and `fvm remove <version>` deletes one. In VS Code, reload the window after switching.

**Android:** edit `.env`, then run these. In VS Code, run **Dev Containers: Rebuild Container** instead.

```bash
docker compose --profile "*" stop
docker compose up -d --wait
```

## Good to know

- **The emulators are for testing.** They use Google's automated test images, which leave out the Play Store, Chrome and the Settings app to save memory.
- **Only your computer can open the screen page.** It has no login. To use another port, change `VIEWER_PORT` in `.env`.
- **If your Linux user ID isn't 1000**, add `HOST_UID` and `HOST_GID` to `.env` with the output of `id -u` and `id -g`, then run `docker compose build flutter`. Otherwise you may not be able to edit files that Flutter creates.
- **Running several projects at once?** Give each its own `VIEWER_PORT`.

## Credits

The emulator setup began as [HQarroum/docker-android](https://github.com/HQarroum/docker-android) by Halim Qarroum. MIT licensed, see [LICENSE](LICENSE).
