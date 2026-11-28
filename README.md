# 🔥 Sith Fireplace TV

**Turn your living-room TV into a crackling Sith yule log, built by AI from a single prompt.**

Sith Fireplace TV is a tiny, fully offline Android TV / Google TV / **Fire TV** app that plays a
seamless, full-screen fireplace loop forever. It needs no network, no ads and no account,
and it keeps the screen on until you press **Back** or **Home**. The same loop also plays
full screen on **Linux, macOS and Windows** PCs.

The twist: the whole project, from downloading and encoding the video to the Java app,
Gradle build, signing and installing on a real TV, was built in one conversation with
**Claude Code** (Anthropic's AI coding agent). The exact prompts are included below.

> ⚠️ **This repository contains no video, images or APKs.** It contains only original
> source code and a build script. See [Copyright & trademarks](#%EF%B8%8F-copyright--trademarks).

---

## ✨ Highlights

| | |
|---|---|
| 📺 **Made for the big screen** | Leanback launcher banner, landscape, immersive full screen, D-pad friendly |
| ✈️ **100 % offline** | The video is bundled in the APK. The app requests **zero permissions**, not even Internet |
| ♾️ **Seamless loop** | One exact 60-second picture cycle with an equal-power audio crossfade, so there's no visible or audible seam |
| 🖼️ **Edge-to-edge** | Letterbox bars are cropped out so the fire fills the whole 16:9 screen |
| 🪶 **Tiny** | About **17 MB**, down from **191 MB** in the first build (see below) |
| 🌙 **Screensaver too** | Optional silent screensaver (Android `DreamService`), set over adb |
| 🔁 **Remembers its place** | Pauses in `onPause`, resumes where it left off in `onResume` |
| 🧰 **No dependencies** | Plain Java, `MediaPlayer` + `SurfaceView`, no third-party libraries |
| 🔥 **Fire TV Stick too** | The same APK runs on Amazon Fire TV (Fire OS 5 and later) |
| 🖥️ **Plays on PCs too** | `play-local.sh` (Linux, macOS) and `play-local.cmd` (Windows) play the same loop full screen |
| 🧠 **Optional AI upscaling** | `UPSCALE=1` sharpens the picture with Real-ESRGAN on a free cloud GPU (APK 17.6 MB) |
| 🛠️ **One-command rebuild** | `./build.sh [TV_IP[:PORT]]` runs the whole pipeline and can install on your TV |

## 📉 From 191 MB to 17 MB: the "creative loop" trick

| Build | Video | APK size |
|---|---|---|
| v1: 5-minute clip, H.264 CRF 21 | 1920×1080, letterboxed | 151 MB |
| v2: cropped to fill the screen | same, upscaled crop | 191 MB |
| v3: **one 60 s seamless loop**, HEVC CRF 23 | H.265 Main@4.1 | 21.5 MB |
| v4: HEVC CRF 26 | H.265 Main@4.1 | **16.8 MB** |

While analysing the source, Claude found that the 8-hour video's picture is a
**single 60-second clip repeated** (period 1,800 frames at 30 fps, after a ~24 s intro).
Shipping one cycle looks identical to shipping eight hours. The soundtrack *doesn't*
repeat, so the audio loop is stitched with a 2-second equal-power crossfade.

Going from CRF 23 to CRF 26 changed SSIM against the source from 0.9785 to 0.9776.
That's a 22 % smaller video with no visible difference on moving fire.

## 🎬 Video source

The fireplace footage comes from this YouTube video, which `build.sh` downloads
**on your own machine at build time**:

**"Darth Vader Yule Log 8 Hours"**: <https://www.youtube.com/watch?v=CRbiqM6kif8>

Only the first ~2 minutes are fetched (`yt-dlp --download-sections`), and only one
60-second cycle ends up in the APK.

## 🚀 Build it yourself

Requirements: Linux/macOS, JDK 17+, Android SDK (`$ANDROID_HOME` or `~/Android/Sdk`),
`ffmpeg` with `libx265`, and `yt-dlp` (installed via `pipx` if missing).
Only want the PC video? You don't need the JDK or the Android SDK. See
[Play it on Linux, macOS or Windows](#%EF%B8%8F-play-it-on-linux-macos-or-windows).
The optional AI upscale also needs a free Kaggle or Google account.

```bash
git clone https://github.com/crash101g/sith-fireplace-tv.git
cd sith-fireplace-tv
./build.sh                       # build only → SithFireplace.apk
./build.sh 192.168.1.50          # build + install via adb (port 5555)
./build.sh 192.168.1.50:37123    # build + install via Wireless debugging port
```

On the TV, enable **Developer options → USB/Wireless debugging** and accept the
"Allow debugging" prompt the first time.

## 🖥️ Play it on Linux, macOS or Windows

`NO_APK=1 ./build.sh` makes just **`SithFireplace.mp4`**, the same seamless 60-second loop
that's in the APK, with no Android tools needed. (A full `./build.sh` makes it too.)
Add `UPSCALE=1` for the [AI-upscaled](#-optional-ai-upscaling-real-esrgan-on-a-free-gpu) picture.
The player scripts play it full screen forever, keep the screen from sleeping, and
quit with **Esc** or **q**.

| | Get the tools | Make the video | Play it |
|---|---|---|---|
| 🐧 **Linux** (Pop!_OS, Ubuntu…) | `sudo apt install ffmpeg mpv pipx` | `NO_APK=1 ./build.sh` | `./play-local.sh` |
| 🍎 **macOS** | `brew install ffmpeg yt-dlp` (+ `brew install --cask iina` or VLC, optional) | `NO_APK=1 ./build.sh` | `./play-local.sh` |
| 🪟 **Windows** | [Git for Windows](https://git-scm.com/download/win), then `winget install Gyan.FFmpeg yt-dlp.yt-dlp VideoLAN.VLC` | in **Git Bash**: `NO_APK=1 ./build.sh` | double-click **`play-local.cmd`** |

Options (Windows uses `play-local.ps1 -Mute`, `-Install` and `-Uninstall`):

```bash
./play-local.sh --mute         # no crackle
./play-local.sh --install      # add "Sith Fireplace" to the app launcher
                               # (macOS: ~/Applications; Windows: the Start menu)
./play-local.sh --uninstall    # remove it again
```

Players are tried in this order: **mpv**, **VLC**, **IINA** (macOS), **ffplay**. With none
installed:
- **macOS** falls back to the built-in **QuickTime Player** (looping, full screen).
- **Windows** opens the video in your default player, which won't loop on its own,
  so install VLC or mpv.

Two notes for PCs:
- The loop is HEVC (H.265). mpv, VLC, IINA, ffplay and QuickTime all play it. Windows'
  own Media Player needs Microsoft's HEVC Video Extensions, so use VLC or mpv there.
- `SithFireplace.mp4` contains the third-party footage, like the APK. It's for your own
  screens: don't share or upload it.

### 🔥 Install on a Fire TV Stick

Fire OS is Android underneath, so the **same `SithFireplace.apk`** runs on Fire TV Sticks,
Fire TV Cubes and Fire TV smart TVs that run **Fire OS 5 or later** (Android 5.1+). It
shows up under **Your Apps & Channels → See all**; move it to the front row from there.

1. **Turn on Developer options:** **Settings → My Fire TV → About**, then press **OK** on
   the device name 7 times. (On older menus: **Settings → Device**.)
2. **Allow installs:** in **Settings → My Fire TV → Developer options**, turn on
   **ADB debugging** and **Apps from Unknown Sources** (or **Install unknown apps**).
3. **Find its IP address:** **Settings → My Fire TV → About → Network**.
4. **Build and install** from your computer. Fire TV uses the classic adb port 5555:
   ```bash
   ./build.sh <FIRE-TV-IP>              # or: UPSCALE=1 ./build.sh <FIRE-TV-IP>
   ```
   The first time, accept the **Allow USB debugging?** prompt on the TV (tick *Always allow*).

**No adb? Use the Downloader app instead.** Serve the APK on your home network only:
`python3 -m http.server 8000` in the project folder. Then, in Amazon's free **Downloader**
app on the Fire TV, open `http://<YOUR-PC-IP>:8000/SithFireplace.apk` and press Install.
Stop the server (Ctrl+C) when done. Don't put the APK on the public internet, because it
contains the third-party footage.

Fire TV notes:
- **Vega OS devices can't run it.** Some newer Fire TV models (such as the 2025 Fire TV
  Stick 4K Select) run Amazon's Vega OS, which doesn't install Android APKs at all.
- **The loop is HEVC (H.265).** Every Fire TV Stick from the 2nd generation (2016) onward
  decodes it in hardware. The original 2014 stick has no HEVC decoder.
- **Screensaver: untested.** Fire OS only offers Amazon's own screensaver, so the adb
  screensaver setting below may have no effect on Fire TV.

### 🌙 Use it as your screensaver

Besides the app, the APK includes an Android screensaver (`SithDreamService`) that plays
the same seamless loop, **with the sound off**, whenever the TV goes idle. Press any
button on the remote to wake the TV.

Google TV's **Settings** menu only offers Google's own Ambient Mode and hides third-party
screensavers, so you switch screensavers from a computer with `adb`. Nothing needs to be
rooted, and the app itself never changes any settings.

#### 1. Connect to the TV

On the TV, turn on **Developer options → Wireless debugging** (or USB debugging), then:

```bash
adb connect <TV-IP>:<PORT>      # e.g. 192.168.1.50:5555
adb devices                     # the TV should be listed as "device"
```

#### 2. Note your current screensaver

Save this so you can return to exactly what you had before:

```bash
adb shell settings get secure screensaver_components
```

On most Google TVs this prints Google's Ambient Mode component or `null`.

#### 3. Make Sith Fireplace the screensaver

```bash
adb shell settings put secure screensaver_enabled 1
adb shell settings put secure screensaver_components com.crash101g.sithfire/.SithDreamService
```

Or let the build script install the app and select the screensaver in one step:

```bash
SCREENSAVER=1 ./build.sh <TV-IP>:<PORT>
```

It starts after the TV's usual screensaver idle time.

#### 4. Go back to the Google TV default

- If step 2 printed a component name, put that value back:
  ```bash
  adb shell settings put secure screensaver_components <value-from-step-2>
  ```
- If it printed `null`, delete the setting and the TV falls back to Ambient Mode:
  ```bash
  adb shell settings delete secure screensaver_components
  ```
- Uninstalling the app (`adb uninstall com.crash101g.sithfire`) also sends the TV back
  to its default screensaver.

#### Notes

- A Google TV system update can reset the screensaver setting. If that happens, run
  step 3 again.
- The screensaver needs no permissions. The `BIND_DREAM_SERVICE` line in the manifest
  only lets the system start it.
- To hear the fire in the screensaver, set `PLAY_AUDIO = true` in
  `SithDreamService.java` and rebuild.

### 🧠 Optional: AI upscaling (Real-ESRGAN on a free GPU)

**Off by default.** A plain `./build.sh` makes the original video. Add `UPSCALE=1` to
get an AI-enhanced picture instead.

The YouTube source is a soft 2.6 Mbps VP9 stream, and filling a 16:9 screen means
cropping and enlarging it 1.35×. The optional AI pass runs every frame of the loop
through [Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN) **x4plus**, which
removes compression blur and sharpens edges such as the helmet rim, the vents and
the sparks. The video stays 1080p, so the APK only grows from 16.8 MB to **17.6 MB**.

x4plus takes ~5 minutes per frame on an Intel iGPU (6+ days for the loop). To speed it
up, the crop is halved to 712×400 before upscaling. That makes the model 4× faster and
looks almost the same at 1080p. It then runs on a free cloud GPU: **about 55 minutes**
on Kaggle's Tesla T4 (1.8 s per frame).

#### Easiest: Kaggle, all from the terminal

Needs a free Kaggle account **with a verified phone number** (without one, Kaggle runs
jobs without a GPU) and the Kaggle CLI:

```bash
pipx install kaggle && kaggle auth login
UPSCALE=1 ./build.sh <TV-IP>:<PORT>
```

The first `UPSCALE=1` build uploads the half-size loop as a **private** Kaggle dataset,
runs `kaggle/kernel.py` as a private GPU notebook (using about 1 of Kaggle's 30 free
weekly GPU hours), downloads `work/sith_upscaled.mp4` and builds the APK. Later
`UPSCALE=1` builds reuse that file, so they take minutes.

#### Or: Google Colab, in the browser

1. `PREP_UPSCALE=1 ./build.sh` writes `work/upscale_input.mkv` (~145 MB, lossless).
2. Upload it to Google Drive as `My Drive/sith_upscale/upscale_input.mkv`.
3. Open [`colab/upscale.ipynb` in Colab](https://colab.research.google.com/github/crash101g/sith-fireplace-tv/blob/main/colab/upscale.ipynb),
   pick **Runtime → Change runtime type → T4 GPU**, then **Runtime → Run all**.
   The notebook saves its work in 150-frame chunks, so after a disconnect you just run it again.
4. Download `My Drive/sith_upscale/out/sith_upscaled.mp4` to `work/sith_upscaled.mp4`.
5. `UPSCALE=1 ./build.sh [TV_IP[:PORT]]`

`colab/upscale.py` also runs anywhere with PyTorch and ffmpeg, e.g. on a PC with an
NVIDIA GPU. To go back to the original picture, build without `UPSCALE=1`.

### Pipeline

```mermaid
flowchart LR
    A[YouTube source] -->|yt-dlp, first ~2 min| B[work/source.mp4]
    B -->|ffmpeg: crop letterbox, 1 × 60 s cycle,<br/>audio crossfade, x265 CRF 26| C[res/raw/sith_fire.mp4]
    B -.->|UPSCALE=1: half-size crop| U[Kaggle / Colab T4<br/>Real-ESRGAN x4plus]
    U -.->|work/sith_upscaled.mp4| C
    B -->|frame grab| D[banner 320×180 + icon]
    C -->|copy| P[SithFireplace.mp4]
    P -->|play-local.sh / .cmd| L[🖥️ Linux · macOS · Windows]
    C --> E[Gradle 9.8.2 / AGP 9.5.0<br/>assembleRelease]
    D --> E
    E --> F[SithFireplace.apk]
    F -->|adb install -r| G[📺 Google TV · 🔥 Fire TV]
```

### Tech specs

- Shows on the TV as **Sith Fireplace** (app row and screensaver name)
- Package `com.crash101g.sithfire`, minSdk 22 (Fire OS 5 / Android 5.1), targetSdk 35, compileSdk 36
- Gradle 9.8.2 + Android Gradle Plugin 9.5.0, debug-signed release build
- `androidResources { noCompress 'mp4' }`, so the video is stored uncompressed and played straight from the APK
- `LEANBACK_LAUNCHER` + `LAUNCHER`; `leanback`, `touchscreen` and `screen.landscape` features all `required=false`
- `FLAG_KEEP_SCREEN_ON`, immersive mode, `MediaPlayer.setLooping(true)` on a `SurfaceView`
- Tested on an onn 4K Pro (Google TV), which uses the hardware HEVC decoder. Not yet tested on a real Fire TV

## 🤖 Built with Claude Code: the prompts

These are the prompts used, in order, unedited apart from the TV's LAN address.
Everything else (debugging the toolchain, finding the 60-second loop, fixing an
ffmpeg audio bug, measuring quality) was done by Claude Code.

<details>
<summary><b>Prompt 1: the spec</b> (the project was originally called "Vader Fireplace")</summary>

```text
Build me a Google TV (Android TV) APK called "Vader Fireplace" that plays a local,
offline 1080p video full screen and loops it until I press Back or Home.

Source video: https://www.youtube.com/watch?v=CRbiqM6kif8

Steps:
1. Create the project in ~/Downloads/vader-fireplace-tv.
2. Download the video with yt-dlp at 1080p or lower (install it with pipx if it's missing).
3. Use ffmpeg to cut a 5-minute clip: 1920x1080, 30 fps, H.264 high profile level 4.1,
   CRF 21, preset veryfast, AAC 160k stereo, +faststart. If the source is shorter than
   5 minutes, loop it to fill 5 minutes. Save it as app/src/main/res/raw/vader_fire.mp4.
4. App requirements:
   - Plain Java, no third-party libraries. Use MediaPlayer on a SurfaceView with
     setLooping(true), playing the clip from res/raw. No network permission at all.
   - Full screen and immersive, FLAG_KEEP_SCREEN_ON, landscape only.
   - Manifest: LEANBACK_LAUNCHER and LAUNCHER categories, leanback and touchscreen
     features with required=false, a 320x180 banner made from a frame of the clip,
     and an app icon.
   - Stop playback in onPause and pick up where it left off in onResume.
   - In Gradle, set androidResources noCompress 'mp4' so the video isn't compressed in the APK.
   - Package com.crash101g.vaderfire, minSdk 24, targetSdk 35, the AGP version that
     matches my installed Gradle, signed with the debug key.
5. Use my SDK at ~/Android/Sdk (or $ANDROID_HOME), build it, and copy the result to
   ~/Downloads/vader-fireplace-tv/VaderFireplace.apk.
6. Fix any build errors until assembleRelease succeeds.
7. Ask me for my TV's IP, then install with adb connect <IP>:5555, adb install -r,
   and launch it.
8. Also write a build.sh that runs this whole pipeline again, and a .gitignore that
   keeps out the video, the work/ folder and build outputs.
```
</details>

**Follow-ups:**

2. `wireless debugging is enabled.  <TV-IP>:<PORT>`
3. `can you make it fill the entire screen`
4. `what is the size of the APK?`
5. `encode with HEVC/H.265.  Is there a way to use less space by using creative loops and morphing?`
6. `try CRF 26 to make it smaller`
7. `when finished tell how big is the APK now?  Can anyone tell the difference in video quality?`
8. `Do a marketing write up on this, be cautious of any potential movie copyright takedowns, refererence the youtube source, and the Claude AI prompts to make it.  Post to my github`
9. `rename it to Sith Fireplace TV`
10. `Can this be made into a google tv screensaver?`
11. `how would I select this as the screensaver or go back to the previous?`
12. `can the app have an option to set this as the screensaver or return back to the google tv default`
    (Claude started adding an in-app switch, which needs a one-time adb permission grant. This was dropped in favour of the next prompt.)
13. `do a write up on how to this could be set as a screensaver in github but don't do it in the app`
14. `merge the PR`
15. `the app on my google tv says "Sith Fireplace TV" change it to just "Sith Fireplace"`
16. `yes commit and push it`
17. `merge the PR`
18. `install it on my TV` → `<TV-IP>:<PORT>`
19. `update github`
20. `can you leverage AI to upscale the quality and perceived resoluiton of the video results to make it look more realistic (higher quality)?`
21. `how much would a cloud GPU cost?  would another pop os computer with nvidia 1050ti help?` (also: keep 1080p rather than 4K)
22. `Try the free google colab option`
23. `do all those steps for me` (Claude had no access to the browser for Colab, so it switched to Kaggle's CLI)
24. `kaggle.json is in place, go ahead` → `ok it's in place now, try again` → `try again` (signed in with `kaggle auth login`)
25. `install it on my TV when it's done`
26. `how long will it take?` / `is it done yet?`
27. `give me the s comparison video of before and after the AI upscaling` (kept local, since it contains the footage)
28. `update github but make the ai upscaling enhancement optional`
29. `just like (https://github.com/crash101g/fireplace-tv), can you make the video playable as a stand-alone for linux, but also make it work for macOS and windows`
30. `merge the PR`
31. `play it on my linux desktop`
32. `install it to my app launcher`
33. `update github`
34. `play it on my linux desktop`
35. `make it also work on fire tv stick`

## ⚖️ Copyright & trademarks

- **Fan project, not affiliated with or endorsed by Lucasfilm Ltd., The Walt Disney
  Company, Google, or the YouTube uploader.** *Star Wars*, *Darth Vader* and *Sith* are
  trademarks of Lucasfilm Ltd. They're used here only to describe the content.
- **No copyrighted media is in this repository.** No video (including
  `SithFireplace.mp4`), audio, frames, banner, icon or APK is committed or released. `.gitignore` excludes all of them.
  They exist only on the machine of whoever runs `build.sh`.
- The footage belongs to its respective rights holders. Before running the build,
  make sure you have the right to download and use it, and follow
  [YouTube's Terms of Service](https://www.youtube.com/t/terms) and your local laws.
  Builds are for **personal, private use only**. Please don't redistribute the
  resulting APK or video.
- Rights holders: if you have a concern, please
  [open an issue](https://github.com/crash101g/sith-fireplace-tv/issues) and it will be
  addressed promptly.
- You can swap in **any fireplace video you have rights to** by changing `URL`
  (and, if needed, `LOOP_START` / `LOOP_LEN` / `CROP`) at the top of `build.sh`.

## 📄 License

The original source code and build scripts are released under the [MIT License](LICENSE).
The license covers the code only, not any third-party video, audio or imagery.
