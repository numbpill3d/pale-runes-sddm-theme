import QtQuick 2.15
import QtQuick.Controls 2.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#e9e7ea"

    property int sessionIndex: session.index
    property string runeLine: " ᚠ ᚢ ᚦ ᚱ ᚲ ᚷ ᚹ ᚺ ᚾ ᛁ ᛃ ᛈ ᛉ ᛋ ᛏ ᛒ ᛖ ᛗ ᛚ ᛜ ᛟ ᛞ ⟡ ⟁ ◇ ⌁ ∴ ∵ "
    property int cols: 88
    property int rows: 50
    property var cells: []
    property string hexBand: " 0f a1 03 b7 cc 13 7e 88 5a d0 19 2e 44 91 ac e0  ";

    function idx(x, y) {
        return y * cols + x
    }

    function seedCells() {
        var a = []
        for (var y = 0; y < rows; ++y) {
            for (var x = 0; x < cols; ++x) {
                var centerBias = (Math.abs(x - cols / 2) < cols * 0.18 && Math.abs(y - rows / 2) < rows * 0.18)
                var chance = centerBias ? 0.22 : 0.12
                a.push(Math.random() < chance ? 1 : 0)
            }
        }
        cells = a
    }

    function stepCells() {
        if (!cells || cells.length !== cols * rows) {
            seedCells()
            return
        }
        var next = []
        for (var y = 0; y < rows; ++y) {
            for (var x = 0; x < cols; ++x) {
                var alive = 0
                for (var oy = -1; oy <= 1; ++oy) {
                    for (var ox = -1; ox <= 1; ++ox) {
                        if (ox === 0 && oy === 0)
                            continue
                        var nx = x + ox
                        var ny = y + oy
                        if (nx < 0 || ny < 0 || nx >= cols || ny >= rows)
                            continue
                        alive += cells[idx(nx, ny)] > 0 ? 1 : 0
                    }
                }
                var current = cells[idx(x, y)] > 0
                var out = 0
                if (current) {
                    out = (alive === 2 || alive === 3 || alive === 4) ? 2 : 0
                } else {
                    out = (alive === 3 || alive === 6) ? 1 : 0
                }
                if (out === 0 && Math.random() < 0.0018)
                    out = 1
                next.push(out)
            }
        }
        cells = next
    }

    Component.onCompleted: seedCells()

    TextConstants { id: textConstants }

    Connections {
        target: sddm
        function onLoginSucceeded() {}
        function onLoginFailed() {
            password.text = ""
            password.forceActiveFocus()
            errorMessage.visible = true
            errorTimer.restart()
        }
    }

    Timer {
        id: errorTimer
        interval: 3200
        repeat: false
        onTriggered: errorMessage.visible = false
    }

    Timer {
        id: automataTimer
        interval: 320
        repeat: true
        running: true
        onTriggered: root.stepCells()
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#efedf0" }
            GradientStop { position: 0.5; color: "#e8e6e9" }
            GradientStop { position: 1.0; color: "#dfdde1" }
        }
    }

    Item {
        id: automataField
        anchors.fill: parent
        opacity: 0.7

        Repeater {
            model: root.cols * root.rows
            delegate: Rectangle {
                property int cx: index % root.cols
                property int cy: Math.floor(index / root.cols)
                property int state: (root.cells && root.cells.length > index) ? root.cells[index] : 0
                x: cx * (root.width / root.cols)
                y: cy * (root.height / root.rows)
                width: Math.ceil(root.width / root.cols) + 1
                height: Math.ceil(root.height / root.rows) + 1
                color: state === 2 ? "#c2bec6" : (state === 1 ? "#d0ccd3" : "#e8e6e9")
                opacity: state === 2 ? 0.34 : (state === 1 ? 0.20 : 0.0)
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 1
        border.color: "#cdc8d0"
    }

    Rectangle {
        id: topBar
        anchors.top: parent.top
        width: parent.width
        height: 28
        color: "#e6e3e8"
        opacity: 0.96
        clip: true

        Text {
            id: topMarqueeA
            y: 6
            text: root.runeLine + root.runeLine + root.runeLine + root.runeLine + root.runeLine
            color: "#d8d3dc"
            opacity: 0.86
            font.family: "monospace"
            font.pixelSize: 13
        }
        Text {
            id: topMarqueeB
            y: 6
            x: topMarqueeA.width
            text: topMarqueeA.text
            color: "#d8d3dc"
            opacity: 0.86
            font.family: "monospace"
            font.pixelSize: 13
        }
        SequentialAnimation {
            running: true
            loops: Animation.Infinite
            NumberAnimation { target: topMarqueeA; property: "x"; from: 0; to: -topMarqueeA.width; duration: 56000; easing.type: Easing.Linear }
            ScriptAction { script: topMarqueeA.x = 0 }
        }
        SequentialAnimation {
            running: true
            loops: Animation.Infinite
            NumberAnimation { target: topMarqueeB; property: "x"; from: topMarqueeA.width; to: 0; duration: 56000; easing.type: Easing.Linear }
            ScriptAction { script: topMarqueeB.x = topMarqueeA.width }
        }
    }

    Rectangle {
        id: bottomBar
        anchors.bottom: parent.bottom
        width: parent.width
        height: 28
        color: "#e4e1e6"
        opacity: 0.96
        clip: true

        Text {
            id: bottomMarqueeA
            y: 6
            x: -width
            text: root.runeLine + root.runeLine + root.runeLine + root.runeLine + root.runeLine
            color: "#d4cfda"
            opacity: 0.86
            font.family: "monospace"
            font.pixelSize: 13
        }
        Text {
            id: bottomMarqueeB
            y: 6
            x: 0
            text: bottomMarqueeA.text
            color: "#d4cfda"
            opacity: 0.86
            font.family: "monospace"
            font.pixelSize: 13
        }
        SequentialAnimation {
            running: true
            loops: Animation.Infinite
            NumberAnimation { target: bottomMarqueeA; property: "x"; from: -bottomMarqueeA.width; to: 0; duration: 61000; easing.type: Easing.Linear }
            ScriptAction { script: bottomMarqueeA.x = -bottomMarqueeA.width }
        }
        SequentialAnimation {
            running: true
            loops: Animation.Infinite
            NumberAnimation { target: bottomMarqueeB; property: "x"; from: 0; to: bottomMarqueeB.width; duration: 61000; easing.type: Easing.Linear }
            ScriptAction { script: bottomMarqueeB.x = 0 }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 24
        anchors.top: parent.top
        anchors.topMargin: 66
        text: "> daemon.sector[9]  uplink: latent\n> chamber.static = grey-bloom\n> witness glyphstream :: armed"
        color: "#5e536a"
        opacity: 0.72
        font.family: "monospace"
        font.pixelSize: 12
        lineHeight: 1.25
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 26
        anchors.top: parent.top
        anchors.topMargin: 74
        horizontalAlignment: Text.AlignRight
        text: "sigil bus : listening\nmembrane : open\nritual clock : 13 cycles"
        color: "#6b6076"
        opacity: 0.68
        font.family: "monospace"
        font.pixelSize: 12
        lineHeight: 1.25
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 102
        text: "[ terminal core / ritual link ]"
        color: "#5f4c78"
        opacity: 0.95
        font.family: "monospace"
        font.pixelSize: 20
        font.letterSpacing: 2.6
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 138
        text: "ᚺ ᛟ ᚱ ᛗ   ::   0x0f 0x13 0x1a   ::   ⟁   ::   witness layer"
        color: "#715d87"
        opacity: 0.88
        font.family: "monospace"
        font.pixelSize: 14
        font.letterSpacing: 1.7
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: -112
        anchors.verticalCenter: parent.verticalCenter
        rotation: -90
        text: root.hexBand + root.hexBand + root.hexBand
        color: "#c3bec8"
        opacity: 0.58
        font.family: "monospace"
        font.pixelSize: 12
        font.letterSpacing: 1.4
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: -120
        anchors.verticalCenter: parent.verticalCenter
        rotation: 90
        text: root.hexBand + root.hexBand + root.hexBand
        color: "#c3bec8"
        opacity: 0.58
        font.family: "monospace"
        font.pixelSize: 12
        font.letterSpacing: 1.4
    }

    Item {
        id: sigilFrame
        width: 520
        height: 360
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 38

        Rectangle {
            anchors.centerIn: parent
            width: 464
            height: 300
            color: "transparent"
            border.width: 1
            border.color: "#5f4777"
            opacity: 0.26
        }
        Rectangle {
            anchors.centerIn: parent
            width: 452
            height: 288
            color: "transparent"
            border.width: 1
            border.color: "#83708f"
            opacity: 0.18
        }
        Rectangle {
            anchors.centerIn: parent
            width: 438
            height: 274
            color: "transparent"
            border.width: 1
            border.color: "#bdb5c0"
            opacity: 0.2
        }

        Rectangle { x: 0; y: parent.height/2 - 1; width: 74; height: 1; color: "#7e6a8e"; opacity: 0.44 }
        Rectangle { x: parent.width - 74; y: parent.height/2 - 1; width: 74; height: 1; color: "#7e6a8e"; opacity: 0.44 }
        Rectangle { x: parent.width/2 - 1; y: 0; width: 1; height: 54; color: "#7e6a8e"; opacity: 0.44 }
        Rectangle { x: parent.width/2 - 1; y: parent.height - 54; width: 1; height: 54; color: "#7e6a8e"; opacity: 0.44 }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 10
            text: "⟁────∴────◇────∵────⟁"
            color: "#79668a"
            opacity: 0.76
            font.family: "monospace"
            font.pixelSize: 15
            font.letterSpacing: 1.2
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            text: "⟁────∵────◇────∴────⟁"
            color: "#79668a"
            opacity: 0.76
            font.family: "monospace"
            font.pixelSize: 15
            font.letterSpacing: 1.2
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            rotation: -90
            text: "ᚲ   ᚺ   ᛟ   ᚱ   ᛖ"
            color: "#79668a"
            opacity: 0.72
            font.family: "monospace"
            font.pixelSize: 14
            font.letterSpacing: 1.3
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            rotation: 90
            text: "ᚹ   ᛁ   ᛏ   ᚺ   ᛖ   ᚱ"
            color: "#79668a"
            opacity: 0.72
            font.family: "monospace"
            font.pixelSize: 14
            font.letterSpacing: 1.3
        }
    }

    Rectangle {
        id: loginPanel
        width: 338
        height: 208
        anchors.horizontalCenter: sigilFrame.horizontalCenter
        anchors.verticalCenter: sigilFrame.verticalCenter
        anchors.horizontalCenterOffset: -22
        anchors.verticalCenterOffset: 10
        color: "#efedf0"
        border.width: 1
        border.color: "#c1bbc5"
    }

    Rectangle {
        anchors.fill: loginPanel
        anchors.margins: 8
        color: "transparent"
        border.width: 1
        border.color: "#d7d2d9"
    }

    Rectangle {
        anchors.left: loginPanel.left
        anchors.leftMargin: 10
        anchors.top: loginPanel.top
        anchors.topMargin: 10
        width: loginPanel.width - 20
        height: 1
        color: "#d0cad3"
    }

    Text {
        anchors.left: loginPanel.left
        anchors.leftMargin: 18
        anchors.top: loginPanel.top
        anchors.topMargin: 18
        text: "> invoke identity"
        color: "#534b59"
        font.family: "monospace"
        font.pixelSize: 12
        font.letterSpacing: 1.4
    }

    Text {
        anchors.right: loginPanel.right
        anchors.rightMargin: 18
        anchors.top: loginPanel.top
        anchors.topMargin: 18
        text: "[ rite 13 ]"
        color: "#7c688d"
        opacity: 0.82
        font.family: "monospace"
        font.pixelSize: 12
        font.letterSpacing: 1.3
    }

    Column {
        id: formColumn
        width: loginPanel.width - 52
        anchors.horizontalCenter: loginPanel.horizontalCenter
        anchors.top: loginPanel.top
        anchors.topMargin: 50
        spacing: 8

        Text {
            text: "username"
            color: "#58515f"
            font.family: "monospace"
            font.pixelSize: 11
            font.letterSpacing: 1.1
        }

        Rectangle {
            width: parent.width
            height: 30
            color: "#e9e6eb"
            border.width: 1
            border.color: username.activeFocus ? "#5c4576" : "#c8c2cb"
            Rectangle { anchors.left: parent.left; width: 2; height: parent.height; color: username.activeFocus ? "#5c4576" : "#b9b2bc" }
            TextInput {
                id: username
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                text: userModel.lastUser
                color: "#2d2832"
                font.family: "monospace"
                font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter
                selectionColor: "#b19bc5"
                selectedTextColor: "#ffffff"
                focus: true
                Keys.onReturnPressed: password.forceActiveFocus()
                Keys.onEnterPressed: password.forceActiveFocus()
            }
            MouseArea { anchors.fill: parent; onClicked: username.forceActiveFocus() }
        }

        Text {
            text: "password"
            color: "#58515f"
            font.family: "monospace"
            font.pixelSize: 11
            font.letterSpacing: 1.1
        }

        Rectangle {
            width: parent.width
            height: 30
            color: "#e9e6eb"
            border.width: 1
            border.color: password.activeFocus ? "#5c4576" : "#c8c2cb"
            Rectangle { anchors.left: parent.left; width: 2; height: parent.height; color: password.activeFocus ? "#5c4576" : "#b9b2bc" }
            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                color: "#2d2832"
                font.family: "monospace"
                font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                selectionColor: "#b19bc5"
                selectedTextColor: "#ffffff"
                Keys.onReturnPressed: sddm.login(username.text, password.text, sessionIndex)
                Keys.onEnterPressed: sddm.login(username.text, password.text, sessionIndex)
            }
            MouseArea { anchors.fill: parent; onClicked: password.forceActiveFocus() }
        }

        Row {
            spacing: 8
            Rectangle {
                id: loginButton
                width: 168
                height: 32
                color: loginArea.pressed ? "#4f3e60" : "#2f2b34"
                border.width: 1
                border.color: "#735793"
                Text {
                    anchors.centerIn: parent
                    text: "enter"
                    color: "#f6f4f8"
                    font.family: "monospace"
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 1.8
                }
                MouseArea { id: loginArea; anchors.fill: parent; onClicked: sddm.login(username.text, password.text, sessionIndex) }
            }

            Rectangle {
                width: parent.width - 176
                height: 32
                color: sessionArea.pressed ? "#dfdbe1" : "#e6e2e8"
                border.width: 1
                border.color: "#c7c0cb"
                Text {
                    anchors.centerIn: parent
                    text: sessionModel.count > 0 ? sessionModel.get(session.index).name : "session"
                    color: "#4d4654"
                    font.family: "monospace"
                    font.pixelSize: 10
                    font.letterSpacing: 1.0
                }
                MouseArea {
                    id: sessionArea
                    anchors.fill: parent
                    onClicked: {
                        if (sessionModel.count > 0)
                            session.index = (session.index + 1) % sessionModel.count
                    }
                }
            }
        }
    }

    Column {
        anchors.left: loginPanel.right
        anchors.leftMargin: 18
        anchors.top: loginPanel.top
        anchors.topMargin: 28
        spacing: 9

        Text {
            text: "phase"
            color: "#6d6278"
            opacity: 0.82
            font.family: "monospace"
            font.pixelSize: 10
            font.letterSpacing: 1.2
        }
        Rectangle { width: 82; height: 8; color: "#d4ced7" ; border.width: 1; border.color: "#c4bcc8"
            Rectangle { width: 52; height: 6; x:1; y:1; color: "#6d567f"; opacity: 0.45 }
        }
        Text {
            text: "veil: thin"
            color: "#6b6274"
            opacity: 0.72
            font.family: "monospace"
            font.pixelSize: 10
        }
        Text {
            text: "link: stable"
            color: "#6b6274"
            opacity: 0.72
            font.family: "monospace"
            font.pixelSize: 10
        }
        Text {
            text: "noise: blessed"
            color: "#6b6274"
            opacity: 0.72
            font.family: "monospace"
            font.pixelSize: 10
        }
    }

    Row {
        spacing: 6
        anchors.horizontalCenter: loginPanel.horizontalCenter
        anchors.bottom: loginPanel.bottom
        anchors.bottomMargin: 12

        Repeater {
            model: [
                { label: "sleep", enabled: sddm.canSuspend, action: function() { sddm.suspend() } },
                { label: "restart", enabled: sddm.canReboot, action: function() { sddm.reboot() } },
                { label: "shutdown", enabled: sddm.canPowerOff, action: function() { sddm.powerOff() } }
            ]
            delegate: Rectangle {
                width: 82
                height: 21
                color: powerArea.pressed ? "#dcd7df" : "#e8e5ea"
                border.width: 1
                border.color: modelData.enabled ? "#c7bfca" : "#d5cfd7"
                opacity: modelData.enabled ? 1.0 : 0.45
                Text {
                    anchors.centerIn: parent
                    text: modelData.label
                    color: "#4e4854"
                    font.family: "monospace"
                    font.pixelSize: 9
                    font.letterSpacing: 1.0
                }
                MouseArea { id: powerArea; anchors.fill: parent; enabled: modelData.enabled; onClicked: modelData.action() }
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 28
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 76
        text: "> static remembers every failed name"
        color: "#6a6370"
        opacity: 0.68
        font.family: "monospace"
        font.pixelSize: 12
        font.letterSpacing: 1.4
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 26
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 78
        horizontalAlignment: Text.AlignRight
        text: "node / chamber / witness / skin"
        color: "#6a6370"
        opacity: 0.64
        font.family: "monospace"
        font.pixelSize: 12
        font.letterSpacing: 1.4
    }

    Text {
        id: errorMessage
        anchors.top: loginPanel.bottom
        anchors.topMargin: 10
        anchors.horizontalCenter: loginPanel.horizontalCenter
        text: "login failed"
        color: "#644d81"
        font.family: "monospace"
        font.pixelSize: 12
        visible: false
    }
}
