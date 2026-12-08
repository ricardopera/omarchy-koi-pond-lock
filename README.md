# Koi Pond Lock

Omarchy's lock screen over an animated night koi pond. Koi drift under the
moon and floating paper lanterns. Every key you type drops a ripple on the
water and Backspace drops a small one at the field. A wrong password sends a
red ring across the pond.

![Koi Pond Lock](preview.png)

It goes with the [Koi Pond theme](https://github.com/ricardopera/omarchy-koi-pond-theme),
but it does not need it: the pond is part of the plugin and works with any theme.

## Install

```bash
omarchy plugin add https://github.com/ricardopera/omarchy-koi-pond-lock --enable
```

The pond replaces Omarchy's built-in lock right away. Lock as usual
(`omarchy system lock`, or let the idle timer do it). To look at it without
locking, open the preview and close it again:

```bash
omarchy-shell lock preview
omarchy-shell lock hidePreview
```

Only one lock screen can be active. If you already use another lock plugin
(Lock Explorer, for example), turn it off first:

```bash
omarchy plugin list                # find its id
omarchy plugin disable <its id>
```

## When the screen turns off

Omarchy's lock turns the displays off 5 seconds after the last key or mouse
movement. Koi Pond Lock keeps that default and lets you change it: click
"Screen off after 5 s" in the bottom-left corner of the lock screen and pick
5 s, 15 s, 30 s, 1 min, 5 min or never. The first time you lock, a tip points
there. Any key or the mouse wakes a blanked screen, and the pond carries on
where it stopped.

The same from a terminal:

```bash
omarchy-shell lock setBlankDelay 1m       # also 30s, 5min, 60000 (ms) or never
omarchy-shell lock setKeepDisplayOn true  # never; false goes back to the last delay
omarchy-shell lock blankDelay             # prints the current setting
```

The choice is kept in `~/.config/omarchy/koi-pond-lock.json`, so it survives
disabling and re-enabling the plugin. Anyone at the locked computer can change
it, but it unlocks nothing. With "never" the pond keeps playing for as long as
the lock is up, which keeps the GPU busy.

These few words follow Omarchy's language, with a translation for every
language Omarchy ships (`KoiStrings.js`); the rest of the lock screen uses
Omarchy's own translations.

## Remove

```bash
omarchy plugin remove io.github.ricardopera.koi-pond-lock
```

Omarchy's own lock comes back as soon as the plugin is disabled or removed.
To keep the plugin but go back to the built-in lock, run
`omarchy plugin disable io.github.ricardopera.koi-pond-lock`. The screen-off
setting stays in `~/.config/omarchy/koi-pond-lock.json`; delete that file too
if you remove the plugin for good.

## What it changes, and what it does not

The lock itself is Omarchy's: `Service.qml` and `FingerprintModel.js` are the
built-in lock service from Omarchy 4.6. Password checks through PAM, the
fingerprint reader, idle blanking and the Wayland session lock all work as
they do in the built-in lock. The changes to `Service.qml` are all marked
`Koi Pond Lock`. There are four:

- the views get an `animate` flag, off while the lock has blanked the
  displays, so the video pauses instead of decoding frames nobody sees;
- no still poster is made of a video wallpaper, because this lock draws its
  own pond and never shows the wallpaper;
- the wait before the lock blanks the displays, a fixed 5 s in Omarchy, is a
  setting (see [When the screen turns off](#when-the-screen-turns-off)),
  saved to its own file and offered through three more `lock` commands;
- it does not ask the shell for the desktop background service. The built-in
  lock borrows that service's decoded wallpaper, but a third-party plugin can
  reach only its own service, so the lookup always came back empty and the
  lock decoded its own copy, as it still does.

`LockView.qml` keeps the built-in password field and its keyboard handling:
Enter submits, Esc or Ctrl+U clears, held keys do not repeat into the field,
and there are the fingerprint icon and the "checking" and failure messages.
What changes is what is drawn around them: the pond, the clock and date, the
ripples, a hanko seal (錦鯉, *nishikigoi*) and the screen-off choice in the
corner. That choice is mouse only, so the keyboard always types into the
password field.

The pond is `media/koi-pond-night.mp4`, a 45-second seamless loop at
2560×1080. `media/koi-pond-night.jpg` is shown under it while the video
starts, and stays on screen if the video cannot play. With Hyprland
animations turned off, the lock shows the still frame and draws no ripples.

Plugins run unsandboxed, and a lock screen guards your session, so read the
code before you install it. It makes no network requests and installs
nothing. The only commands it runs are the ones the built-in lock runs:
Omarchy's `omarchy-brightness-display` / `omarchy-brightness-keyboard` to
blank the displays, `omarchy-system-wake` to wake them,
`omarchy-hyprland-session-lock-stranded` to recover a stuck session lock,
`fprintd-list` to check for an enrolled fingerprint, and `readlink`/`stat`
on the current wallpaper link.

## Requirements

Omarchy 4.6 or newer. It also needs `qt6-multimedia` for the video and the
Noto CJK fonts for the seal. Both come with Omarchy.

Because the lock service is a copy, fixes Omarchy makes to its built-in lock
reach this plugin when the plugin is updated. A running lock keeps the code
it started with, so restart the shell after updating, while unlocked:

```bash
omarchy plugin update io.github.ricardopera.koi-pond-lock
omarchy restart shell
```

## Credits

The pond is rendered from a WebGL shader written for the Koi Pond theme.
The lock service and the password field come from
[Omarchy](https://github.com/omacom/omarchy). MIT licensed; see
[LICENSE](LICENSE).
