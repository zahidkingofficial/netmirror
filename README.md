# Harry Flix

- Unofficial Flutter client based on the NetMirror source project; it is not affiliated with the streaming services shown in the app.
- Built using [Flutter](https://flutter.dev/).

- **Features**
  - otts: Netflix, Prime Video, Disney+
  - Play movies online
  - Download movies
  - watch list

![Netmirror](images/netmirror.png)

## Android updates

The app checks the latest published release in this repository when it starts. To offer an update, publish a GitHub Release with a higher `version` than the installed app and attach an APK named `app-release.apk`. The app asks the user before downloading and opening Android's installer.

Every update must use the same private Android signing key as the installed app. Never commit the keystore or its passwords. Debug APKs are for testing and are not a production update channel.
