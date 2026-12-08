// Koi Pond Lock: Omarchy's lock screen with the night koi pond behind it.
// Koi drift under floating paper lanterns, every key you type drops a ripple
// on the water, and a wrong password sends a red one across the pond.
//
// Everything that reads and checks the password is Omarchy's own LockView,
// unchanged: properties, signals, focus handling and the TextInput. Only what
// is drawn around it differs. The pond is a video in media/; it plays from
// KoiVideo.qml through a Loader, so if it cannot play, the lock still works
// over the still frame underneath.
import QtQuick
import QtQuick.Effects
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Item {
  id: root

  property string backgroundPath: ""
  property string videoPosterPath: ""
  property int backgroundVersion: 0
  property string backgroundVersionPrefix: "v"
  property size wallpaperDecodeSize: Qt.size(0, 0)
  property bool fingerprintConfigured: false
  property bool fingerprintUnavailable: false
  property bool authenticatingPassword: false
  property string failureMessage: ""
  property int failedAttempts: 0
  property bool inputEnabled: true
  property bool loadBackground: true
  property string passwordText: ""
  property bool syncingPasswordText: false
  property bool viewReady: false
  // Koi Pond Lock: false while the lock has blanked the displays.
  property bool animate: true
  // Koi Pond Lock: when the lock blanks the displays, shown and chosen in the
  // corner opposite the seal. showBlankHint points at it on the first lock.
  property int blankDelayMs: 5000
  property bool keepDisplayOn: false
  property bool showBlankHint: false
  property bool chooserOpen: false
  // Milliseconds; 0 for never.
  readonly property var blankChoices: [5000, 15000, 30000, 60000, 300000, 0]

  readonly property string placeholderText: Commons.I18n.t("lock.enterPassword")
  readonly property int fieldWidth: 381
  readonly property int fieldHeight: 60
  readonly property int fieldFontSize: Math.round(Style.font.heading * 1.125)
  readonly property int passwordDotFontSize: Math.round(Style.font.heading * 1.33)
  readonly property int passwordDotLetterSpacing: Math.round(Style.font.heading * 0.19)
  // Space to keep clear on each side of the field for the fingerprint icon
  // (icon width plus a gap) so the centered dots never run under it.
  readonly property real fingerprintReserve: fingerprintConfigured ? Math.round(fingerprintIcon.implicitWidth + 12) : 0
  // Shrink the dots to fit once the password outgrows the field, so every
  // keystroke stays visible — otherwise long passwords clip with no feedback.
  readonly property real passwordDotScale: dotMetrics.advanceWidth > 0
    ? Math.min(1, (passwordInput.width - 4) / dotMetrics.advanceWidth)
    : 1
  readonly property bool showPasswordCursor: inputEnabled && !authenticatingPassword && failureMessage.length === 0
  readonly property bool errorState: failureMessage.length > 0

  // The pond's own colours: the scene is always a moonlit night, whatever the
  // theme, so its text is moonlight rather than the theme's lock colours.
  readonly property color moonlight: Qt.rgba(0.86, 0.90, 0.98, 1)
  readonly property color textColor: "#e6dfcf"
  readonly property color placeholderColor: Qt.rgba(0.90, 0.87, 0.81, 0.60)
  readonly property color errorColor: "#f27752"
  readonly property color sealColor: "#c8432b"
  // Ripples and the video only move when motion is welcome and someone can see it.
  readonly property bool motion: root.animate && !Style.reduceMotion
  property bool videoFailed: false
  property date now: new Date()
  property int typedLength: 0

  signal submitPassword(string password)
  signal passwordTextEdited(string password)
  signal clearFailureRequested()
  signal wakeRequested()
  // Koi Pond Lock: a delay picked in the corner (0 for never), and the
  // first-lock hint put away.
  signal blankDelayChosen(int ms)
  signal blankHintDismissed()

  // The few words this plugin adds; Omarchy's own lock strings come from
  // Commons.I18n as before.
  readonly property string koiLanguage: String(Commons.I18n.language || "en").split("-")[0]
  readonly property var koiStrings: ({
    en: {
      after: "Screen off after %1",
      stays: "Screen stays on",
      title: "Turn the screen off after",
      never: "never",
      hint: "Tip: click here to choose when the screen turns off."
    },
    pt: {
      after: "Tela apaga após %1",
      stays: "Tela sempre acesa",
      title: "Apagar a tela após",
      never: "nunca",
      hint: "Dica: clique aqui para escolher quando a tela apaga."
    },
    es: {
      after: "La pantalla se apaga tras %1",
      stays: "Pantalla siempre encendida",
      title: "Apagar la pantalla tras",
      never: "nunca",
      hint: "Consejo: haz clic aquí para elegir cuándo se apaga la pantalla."
    }
  })

  function koiText(key) {
    var strings = koiStrings[koiLanguage] || koiStrings.en
    return strings[key] || koiStrings.en[key]
  }

  function delayText(ms) {
    if (ms <= 0) return koiText("never")
    if (ms >= 60000 && ms % 60000 === 0) return (ms / 60000) + " min"
    return Math.round(ms / 1000) + " s"
  }

  function chooseBlankDelay(ms) {
    root.chooserOpen = false
    root.blankDelayChosen(ms)
    root.forcePasswordFocus()
  }

  function forcePasswordFocus() {
    passwordInput.forceActiveFocus()
  }

  function clearPassword() {
    passwordTextEdited("")
  }

  // Waking a DPMS-blanked display can stall the compositor for seconds while
  // the monitor modesets, so the wake key's release arrives late and client-side
  // key repeat floods the field with that character. A held key has no business
  // typing a password; only holding Backspace/Delete to clear stays useful.
  function dropsAutoRepeat(key) {
    return key !== Qt.Key_Backspace && key !== Qt.Key_Delete
  }

  function syncPasswordText() {
    if (passwordInput.text === passwordText) return
    syncingPasswordText = true
    passwordInput.text = passwordText
    syncingPasswordText = false
  }

  // The field loses focus while a password is checked (it is disabled then),
  // and forcing focus onto it would not stick until the check ends.
  function restorePasswordFocus() {
    if (inputEnabled && passwordInput.enabled && !passwordInput.activeFocus) forcePasswordFocus()
  }

  // Three rings, a breath apart, the way a drop spreads on still water.
  function drop(x, y, spread, tint, peak) {
    if (!root.motion) return
    for (var k = 0; k < 3; k++) {
      var ring = ringComponent.createObject(ripples, {
        cx: x, cy: y, spread: spread * (1 - k * 0.18), peak: peak * (1 - k * 0.3),
        life: 1900 - k * 250, delay: k * 170, tint: tint
      })
    }
  }

  // A key lands somewhere on the open water around the clock, not in one spot.
  function keyDrop() {
    var a = Math.random() * Math.PI * 2
    var rx = root.width * (0.16 + Math.random() * 0.20)
    var ry = root.height * (0.18 + Math.random() * 0.20)
    drop(root.width / 2 + Math.cos(a) * rx, root.height / 2 + Math.sin(a) * ry,
         170 + Math.random() * 170, Qt.rgba(0.86, 0.90, 0.98, 0.9), 0.5)
  }

  function fieldCentre() {
    return inputField.mapToItem(root, inputField.width / 2, inputField.height / 2)
  }

  onPasswordTextChanged: syncPasswordText()
  // Shake on a wrong password, not on initial construction or reset to 0.
  onFailedAttemptsChanged: {
    if (!viewReady) return
    if (failedAttempts > 0 && !Style.reduceMotion) {
      shakeAnimation.restart()
      var p = fieldCentre()
      drop(p.x, p.y, Math.max(root.width, root.height) * 0.9, root.errorColor, 0.55)
    } else {
      shakeAnimation.stop()
      shakeTransform.x = 0
    }
  }
  onInputEnabledChanged: {
    if (inputEnabled) Qt.callLater(forcePasswordFocus)
  }
  // A chooser left open closes with the displays, and after a while untouched.
  onAnimateChanged: if (!animate) chooserOpen = false
  onChooserOpenChanged: if (chooserOpen) chooserTimeout.restart()

  Timer {
    id: chooserTimeout
    interval: 15000
    onTriggered: root.chooserOpen = false
  }

  // A VT switch, which the NVIDIA driver forces around every suspend, takes the
  // keyboard away and Qt drops the field's focus with it. Nothing gives it back
  // when the keyboard returns, so typing went nowhere until the field was clicked.
  Window.onActiveFocusItemChanged: Qt.callLater(restorePasswordFocus)
  Component.onCompleted: {
    viewReady = true
    syncPasswordText()
    if (inputEnabled) Qt.callLater(forcePasswordFocus)
  }

  // Measures the masked password at full size; passwordDotScale compares this
  // against the field width to decide how far the dots must shrink to fit.
  TextMetrics {
    id: dotMetrics
    font.family: Style.font.family
    font.pixelSize: root.passwordDotFontSize
    font.letterSpacing: root.passwordDotLetterSpacing
    text: "●".repeat(passwordInput.text.length)
  }

  Timer {
    interval: 1000
    repeat: true
    running: root.loadBackground
    triggeredOnStart: true
    onTriggered: root.now = new Date()
  }

  Rectangle {
    anchors.fill: parent
    color: "#070f10"

    // The first frame of the pond, under the video: shown until the video's
    // first frame arrives, while the displays are blank, and for good if the
    // video cannot play.
    Image {
      anchors.fill: parent
      source: root.loadBackground ? Qt.resolvedUrl("media/koi-pond-night.jpg") : ""
      fillMode: Image.PreserveAspectCrop
      asynchronous: true
      cache: true
      sourceSize.width: width
      sourceSize.height: height
    }

    Loader {
      id: pond
      anchors.fill: parent
      active: root.loadBackground && !root.videoFailed && !Style.reduceMotion
      source: "KoiVideo.qml"
      onStatusChanged: {
        if (status === Loader.Error) {
          console.warn("koi-pond-lock: the pond video cannot load; showing the still frame")
          root.videoFailed = true
        }
      }
      onLoaded: {
        item.source = Qt.resolvedUrl("media/koi-pond-night.mp4")
        item.playing = Qt.binding(function() { return root.motion })
        item.failed.connect(function() { root.videoFailed = true })
      }
    }

    // Soft darkening top and bottom, and a pool of shade behind the clock and
    // the field, so the text stays readable over a bright koi or lantern.
    Rectangle {
      anchors.fill: parent
      gradient: Gradient {
        GradientStop { position: 0.0; color: Qt.rgba(0.01, 0.02, 0.04, 0.45) }
        GradientStop { position: 0.30; color: Qt.rgba(0.01, 0.02, 0.04, 0.08) }
        GradientStop { position: 0.62; color: Qt.rgba(0.01, 0.02, 0.04, 0.10) }
        GradientStop { position: 1.0; color: Qt.rgba(0.01, 0.02, 0.04, 0.55) }
      }
    }
    // (A blurred layer; where it cannot be drawn it is simply absent.)
    Rectangle {
      anchors.centerIn: parent
      width: Math.min(parent.width * 0.6, 1300)
      height: parent.height * 0.62
      radius: height / 2
      color: Qt.rgba(0.01, 0.03, 0.05, 0.30)
      layer.enabled: true
      layer.effect: MultiEffect { blurEnabled: true; blur: 1.0; blurMax: 64; autoPaddingEnabled: true }
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      onClicked: function(mouse) {
        root.wakeRequested()
        root.forcePasswordFocus()
        root.drop(mouse.x, mouse.y, 300, root.moonlight, 0.55)
      }
      onPositionChanged: root.wakeRequested()
    }

    Item { id: ripples; anchors.fill: parent }

    Component {
      id: ringComponent
      Rectangle {
        id: ring
        property real cx: 0
        property real cy: 0
        property real spread: 260
        property real peak: 0.5
        property int life: 1900
        property int delay: 0
        property color tint: root.moonlight

        x: cx - spread / 2
        y: cy - spread / 2
        width: spread
        height: spread
        radius: spread / 2
        color: "transparent"
        border.width: 1.5
        border.color: tint
        opacity: 0
        scale: 0.05
        antialiasing: true

        SequentialAnimation {
          running: true
          PauseAnimation { duration: ring.delay }
          ParallelAnimation {
            NumberAnimation { target: ring; property: "scale"; from: 0.05; to: 1; duration: ring.life; easing.type: Easing.OutQuad }
            SequentialAnimation {
              NumberAnimation { target: ring; property: "opacity"; from: 0; to: ring.peak; duration: 140 }
              NumberAnimation { target: ring; property: "opacity"; to: 0; duration: ring.life - 140; easing.type: Easing.InQuad }
            }
          }
          ScriptAction { script: ring.destroy() }
        }
      }
    }

    Column {
      id: clockColumn
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.verticalCenter: parent.verticalCenter
      anchors.verticalCenterOffset: -Math.round(root.height * 0.07)
      spacing: 6

      readonly property var formatLocale: Qt.locale(Commons.I18n.formatLocale)

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        textFormat: Text.PlainText
        text: root.now.toLocaleTimeString(clockColumn.formatLocale, Locale.ShortFormat)
        color: root.textColor
        font.family: Style.font.family
        font.pixelSize: Math.round(Style.font.baseSize * 10)
        font.weight: Font.Light
        font.letterSpacing: 4
        // A plain text shadow, not a MultiEffect layer: a layer that cannot be
        // drawn (software rendering) would take the clock with it.
        style: Text.Raised
        styleColor: Qt.rgba(0, 0.02, 0.05, 0.8)
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        textFormat: Text.PlainText
        text: root.now.toLocaleDateString(clockColumn.formatLocale, "dddd, d MMMM").toUpperCase()
        color: Qt.rgba(0.90, 0.87, 0.81, 0.75)
        font.family: Style.font.family
        font.pixelSize: Style.font.title
        font.letterSpacing: 7
        style: Text.Raised
        styleColor: Qt.rgba(0, 0.02, 0.05, 0.8)
      }
    }

    Rectangle {
      id: inputField
      width: root.fieldWidth
      height: root.fieldHeight
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.top: clockColumn.bottom
      anchors.topMargin: Math.round(root.height * 0.06)
      radius: height / 2
      color: Qt.rgba(0.03, 0.07, 0.09, 0.55)
      border.width: root.errorState ? 2 : 1
      border.color: root.errorState ? root.errorColor
        : (passwordInput.activeFocus ? Qt.rgba(0.86, 0.90, 0.98, 0.40) : Qt.rgba(0.86, 0.90, 0.98, 0.22))
      clip: true

      transform: Translate {
        id: shakeTransform

        // A head shaking no: four swings that die down, 250ms in all.
        SequentialAnimation on x {
          id: shakeAnimation
          running: false
          NumberAnimation { to: -14; duration: Style.duration(45); easing.type: Easing.OutQuad }
          NumberAnimation { to: 12; duration: Style.duration(65); easing.type: Easing.InOutSine }
          NumberAnimation { to: -8; duration: Style.duration(55); easing.type: Easing.InOutSine }
          NumberAnimation { to: 4; duration: Style.duration(45); easing.type: Easing.InOutSine }
          NumberAnimation { to: 0; duration: Style.duration(40); easing.type: Easing.OutQuad }
        }
      }

      TextInput {
        id: passwordInput
        anchors.fill: parent
        anchors.topMargin: 2
        // Reserve the fingerprint icon's width on both sides so the centered
        // dots stay symmetric and never slide under the icon as they grow.
        anchors.rightMargin: 20 + root.fingerprintReserve
        anchors.bottomMargin: 2
        anchors.leftMargin: 20 + root.fingerprintReserve
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: TextInput.AlignHCenter
        activeFocusOnPress: true
        clip: true
        enabled: root.inputEnabled && !root.authenticatingPassword
        readOnly: root.authenticatingPassword
        echoMode: TextInput.Password
        passwordCharacter: "●"
        passwordMaskDelay: 0
        color: root.textColor
        selectionColor: Qt.rgba(0.13, 0.25, 0.25, 1)
        selectedTextColor: root.textColor
        font.family: Style.font.family
        font.pixelSize: text.length > 0 ? Math.max(1, Math.floor(root.passwordDotFontSize * root.passwordDotScale)) : root.fieldFontSize
        font.letterSpacing: text.length > 0 ? root.passwordDotLetterSpacing * root.passwordDotScale : 0
        cursorVisible: activeFocus && root.showPasswordCursor && text.length > 0
        cursorDelegate: Rectangle {
          width: 2
          color: root.textColor
          visible: passwordInput.cursorVisible
        }

        onTextChanged: {
          if (!root.syncingPasswordText) root.passwordTextEdited(text)
          if (text.length > 0) {
            root.wakeRequested()
          }
          if (text.length > 0 && root.failureMessage.length > 0) root.clearFailureRequested()
          // Koi Pond Lock: a ripple for each key typed, a small one at the
          // field for each one taken back.
          if (!root.syncingPasswordText) {
            if (text.length > root.typedLength) root.keyDrop()
            else if (text.length < root.typedLength) {
              var p = root.fieldCentre()
              root.drop(p.x, p.y, 140, Qt.rgba(0.86, 0.90, 0.98, 0.7), 0.3)
            }
          }
          root.typedLength = text.length
        }

        onAccepted: {
          var submitted = root.passwordText
          root.passwordTextEdited("")
          if (submitted.length > 0) root.submitPassword(submitted)
        }

        Keys.onPressed: function(event) {
          root.wakeRequested()
          if (event.isAutoRepeat && root.dropsAutoRepeat(event.key)) {
            event.accepted = true
            return
          }
          if (event.key === Qt.Key_Escape || (event.modifiers & Qt.ControlModifier && event.key === Qt.Key_U)) {
            root.passwordTextEdited("")
            if (event.key === Qt.Key_Escape) root.chooserOpen = false
            event.accepted = true
          }
        }
      }

      Text {
        textFormat: Text.PlainText
        anchors.fill: passwordInput
        text: root.authenticatingPassword ? Commons.I18n.t("lock.checking") : (root.failureMessage.length > 0 ? root.failureMessage : root.placeholderText)
        visible: passwordInput.text.length === 0
        color: root.authenticatingPassword ? root.textColor : (root.failureMessage.length > 0 ? root.errorColor : root.placeholderColor)
        font.family: Style.font.family
        font.pixelSize: root.fieldFontSize
        font.italic: !root.authenticatingPassword && root.failureMessage.length > 0
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
      }

      // Fingerprint hint pinned inside the field's right edge when a sensor is
      // enrolled, so the user knows they can touch to unlock instead of typing.
      // A reader the shell cannot reach crosses out rather than disappears, so
      // it stops inviting touches that can never unlock.
      Text {
        id: fingerprintIcon
        objectName: "fingerprintIndicator"
        textFormat: Text.PlainText
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        visible: root.fingerprintConfigured
        text: root.fingerprintUnavailable ? "󰺱" : "󰈷"
        color: root.fingerprintUnavailable ? root.errorColor : root.placeholderColor
        font.family: Style.font.family
        font.pixelSize: Math.round(root.fieldFontSize * 1.1)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
      }
    }

    // The crossed-out icon has no meaning to a user who has never seen it — it
    // is not intuitive that it signals a broken reader — so the words carry the
    // explanation and the icon only reinforces it.
    Text {
      objectName: "fingerprintUnavailableNotice"
      textFormat: Text.PlainText
      anchors.top: inputField.bottom
      anchors.topMargin: 18
      anchors.horizontalCenter: inputField.horizontalCenter
      visible: root.fingerprintConfigured && root.fingerprintUnavailable
      text: Commons.I18n.t("lock.fingerprintUnavailable")
      color: root.errorColor
      font.family: Style.font.family
      font.pixelSize: Style.font.heading
      font.italic: true
      horizontalAlignment: Text.AlignHCenter
    }

    // Koi Pond Lock: when the screen turns off, quiet in the corner opposite
    // the seal. Mouse only: the password field keeps the keyboard throughout.
    Column {
      id: blankControl
      anchors.left: parent.left
      anchors.bottom: parent.bottom
      anchors.leftMargin: Math.round(root.width * 0.03)
      anchors.bottomMargin: Math.round(root.height * 0.06)
      spacing: 12

      // The first lock points at the corner once; opening the chooser or
      // unlocking puts the hint away for good.
      Rectangle {
        id: blankHint
        visible: opacity > 0
        opacity: root.showBlankHint && root.inputEnabled && !root.chooserOpen && hintDelay.done ? 1 : 0
        width: hintText.implicitWidth + 28
        height: hintText.implicitHeight + 16
        radius: 10
        color: Qt.rgba(0.03, 0.07, 0.09, 0.78)
        border.width: 1
        border.color: Qt.rgba(0.86, 0.90, 0.98, 0.30)
        Behavior on opacity { NumberAnimation { duration: Style.duration(600); easing.type: Easing.OutCubic } }

        Timer {
          id: hintDelay
          property bool done: false
          interval: 1200
          running: root.showBlankHint && root.inputEnabled
          onTriggered: done = true
        }

        Text {
          id: hintText
          anchors.centerIn: parent
          textFormat: Text.PlainText
          text: root.koiText("hint")
          color: root.textColor
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
        }

        MouseArea {
          anchors.fill: parent
          enabled: root.inputEnabled
          cursorShape: Qt.PointingHandCursor
          onClicked: {
            root.wakeRequested()
            root.chooserOpen = true
            root.blankHintDismissed()
            root.forcePasswordFocus()
          }
        }
      }

      Row {
        id: blankChoicesRow
        visible: opacity > 0
        opacity: root.chooserOpen ? 1 : 0
        spacing: 16
        Behavior on opacity { NumberAnimation { duration: Style.duration(200) } }

        Text {
          textFormat: Text.PlainText
          text: root.koiText("title")
          color: Qt.rgba(0.86, 0.90, 0.98, 0.55)
          font.family: Style.font.family
          font.pixelSize: Style.font.title
          style: Text.Raised
          styleColor: Qt.rgba(0, 0.02, 0.05, 0.8)
        }

        Repeater {
          model: root.blankChoices
          Text {
            required property int modelData
            readonly property bool current: modelData === 0 ? root.keepDisplayOn
              : (!root.keepDisplayOn && modelData === root.blankDelayMs)
            textFormat: Text.PlainText
            text: root.delayText(modelData)
            color: Qt.rgba(0.86, 0.90, 0.98, current || choiceArea.containsMouse ? 0.95 : 0.55)
            font.family: Style.font.family
            font.pixelSize: Style.font.title
            font.underline: current
            style: Text.Raised
            styleColor: Qt.rgba(0, 0.02, 0.05, 0.8)

            MouseArea {
              id: choiceArea
              anchors.fill: parent
              anchors.margins: -6
              enabled: root.inputEnabled && root.chooserOpen
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onPositionChanged: root.wakeRequested()
              onClicked: {
                root.wakeRequested()
                root.chooseBlankDelay(parent.modelData)
              }
            }
          }
        }
      }

      Text {
        id: blankLabel
        textFormat: Text.PlainText
        text: "󰤄  " + (root.keepDisplayOn ? root.koiText("stays")
          : root.koiText("after").arg(root.delayText(root.blankDelayMs)))
        color: Qt.rgba(0.86, 0.90, 0.98,
          labelArea.containsMouse || root.chooserOpen || blankHint.opacity > 0 ? 0.85 : 0.38)
        font.family: Style.font.family
        font.pixelSize: Style.font.title
        font.letterSpacing: 1
        style: Text.Raised
        styleColor: Qt.rgba(0, 0.02, 0.05, 0.8)
        Behavior on color { ColorAnimation { duration: Style.duration(200) } }

        MouseArea {
          id: labelArea
          anchors.fill: parent
          anchors.margins: -8
          enabled: root.inputEnabled
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onPositionChanged: root.wakeRequested()
          onClicked: {
            root.wakeRequested()
            root.chooserOpen = !root.chooserOpen
            if (root.showBlankHint) root.blankHintDismissed()
            root.forcePasswordFocus()
          }
        }
      }
    }

    // A hanko seal in the corner: 錦鯉, nishikigoi, the brocade carp.
    Item {
      width: 64
      height: 92
      anchors.right: parent.right
      anchors.bottom: parent.bottom
      anchors.rightMargin: Math.round(root.width * 0.03)
      anchors.bottomMargin: Math.round(root.height * 0.06)
      rotation: -4
      opacity: 0.88

      Rectangle {
        anchors.fill: parent
        radius: 7
        color: root.sealColor
        border.width: 2
        border.color: Qt.darker(root.sealColor, 1.25)
      }
      Rectangle {
        anchors.fill: parent
        anchors.margins: 5
        radius: 4
        color: "transparent"
        border.width: 1.5
        border.color: Qt.rgba(1, 0.95, 0.9, 0.85)
      }
      Column {
        anchors.centerIn: parent
        spacing: -4
        Repeater {
          model: ["錦", "鯉"]
          Text {
            required property string modelData
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.PlainText
            text: modelData
            color: Qt.rgba(1, 0.96, 0.92, 0.95)
            font.family: "Noto Serif CJK JP"
            font.pixelSize: 30
            font.weight: Font.Bold
          }
        }
      }
    }
  }
}
