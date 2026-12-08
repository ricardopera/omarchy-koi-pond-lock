// The pond video for Koi Pond Lock. LockView loads this through a Loader, so
// a missing QtMultimedia or a video that will not play leaves the lock working
// over the still frame instead of breaking it.
import QtQuick
import QtMultimedia

Item {
  id: video

  property url source
  property bool playing: true
  // Shown once the first frame is in, and kept while paused (displays blank),
  // so waking the screen shows the pond where it stopped.
  readonly property bool showing: player.hasVideo && player.playbackState !== MediaPlayer.StoppedState

  signal failed()

  function sync() {
    if (String(video.source) === "") return
    if (video.playing) player.play()
    else player.pause()
  }

  onSourceChanged: sync()
  onPlayingChanged: sync()

  MediaPlayer {
    id: player
    source: video.source
    videoOutput: output
    loops: MediaPlayer.Infinite
    onErrorOccurred: function(error, errorString) {
      console.warn("koi-pond-lock: cannot play " + video.source + ": " + errorString)
      video.failed()
    }
  }

  VideoOutput {
    id: output
    anchors.fill: parent
    fillMode: VideoOutput.PreserveAspectCrop
    opacity: video.showing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
  }
}
