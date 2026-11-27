pragma ComponentBehavior: Bound
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import QtQuick.Controls

Item {
    id: root
    property var imageData: null
    signal requestClose()

    anchors.fill: parent
    z: 10
    enabled: root.imageData !== null
    visible: opacity > 0
    opacity: root.imageData !== null ? 1 : 0
    focus: root.imageData !== null

    Behavior on opacity {
        NumberAnimation {
            duration: Appearance.animation.elementMoveFast.duration
            easing.type: Appearance.animation.elementMoveFast.type
            easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
        }
    }

    onImageDataChanged: {
        if (root.imageData === null) {
            fullImage.source = ""
            flickable.zoom = 1.0
            flickable.contentX = 0
            flickable.contentY = 0
        } else {
            flickable.zoom = 1.0
            flickable.contentX = 0
            flickable.contentY = 0
            fullImage.source = root.imageData.file_url ?? ""
            root.forceActiveFocus()
        }
    }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Escape) {
            root.requestClose()
            event.accepted = true
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.imageData !== null
        onActivated: root.requestClose()
    }

    Rectangle {
        anchors.fill: parent
        color: Appearance.colors.colScrim
        radius: Appearance.rounding.small

        MouseArea {
            anchors.fill: parent
            onClicked: root.requestClose()
        }
    }

    Flickable {
        id: flickable
        anchors.fill: parent
        anchors.margins: 8
        clip: true
        interactive: true
        boundsBehavior: Flickable.StopAtBounds

        property real zoom: 1.0
        readonly property real minZoom: 0.5
        readonly property real maxZoom: 8.0

        readonly property real fittedWidth: {
            const sw = fullImage.sourceSize.width
            const sh = fullImage.sourceSize.height
            if (!sw || !sh) return width
            return Math.min(width, height * sw / sh)
        }
        readonly property real fittedHeight: {
            const sw = fullImage.sourceSize.width
            const sh = fullImage.sourceSize.height
            if (!sw || !sh) return height
            return Math.min(height, width * sh / sw)
        }

        contentWidth: Math.max(width, fittedWidth * zoom)
        contentHeight: Math.max(height, fittedHeight * zoom)

        function zoomAt(factor, mouseX, mouseY) {
            const oldZoom = zoom
            const newZoom = Math.max(minZoom, Math.min(maxZoom, oldZoom * factor))
            if (newZoom === oldZoom) return

            const contentPointX = contentX + mouseX
            const contentPointY = contentY + mouseY
            const ratioX = contentPointX / Math.max(1, contentWidth)
            const ratioY = contentPointY / Math.max(1, contentHeight)

            zoom = newZoom

            contentX = Math.max(0, Math.min(contentWidth - width, ratioX * contentWidth - mouseX))
            contentY = Math.max(0, Math.min(contentHeight - height, ratioY * contentHeight - mouseY))
        }

        Item {
            width: flickable.contentWidth
            height: flickable.contentHeight

            AnimatedImage {
                id: fullImage
                anchors.centerIn: parent
                width: flickable.fittedWidth * flickable.zoom
                height: flickable.fittedHeight * flickable.zoom
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                playing: visible
                source: ""
            }
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: (event) => {
                const factor = event.angleDelta.y > 0 ? 1.25 : 0.8
                flickable.zoomAt(factor, event.x, event.y)
                event.accepted = true
            }
        }
    }

    MaterialLoadingIndicator {
        anchors.centerIn: parent
        loading: fullImage.status === Image.Loading
        visible: fullImage.status === Image.Loading
    }

    RippleButton {
        id: closeButton
        anchors {
            top: parent.top
            right: parent.right
            topMargin: 12
            rightMargin: 12
        }
        implicitWidth: 40
        implicitHeight: 40
        buttonRadius: Appearance.rounding.full
        colBackground: ColorUtils.transparentize(Appearance.m3colors.m3surface, 0.3)
        colBackgroundHover: ColorUtils.transparentize(ColorUtils.mix(Appearance.m3colors.m3surface, Appearance.m3colors.m3onSurface, 0.8), 0.2)
        colRipple: ColorUtils.transparentize(ColorUtils.mix(Appearance.m3colors.m3surface, Appearance.m3colors.m3onSurface, 0.6), 0.1)

        onClicked: root.requestClose()

        contentItem: MaterialSymbol {
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            iconSize: Appearance.font.pixelSize.large
            color: Appearance.m3colors.m3onSurface
            text: "close"
        }
    }
}
