import QtQuick
import QtQuick3D
import QtQuick3D.AssetUtils
import QtQuick.Effects

Item {
    id: root
    implicitWidth: 180
    implicitHeight: 180
    property bool coding: false
    property real gaze: 0

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: "#090b1b"
    }
    Item {
        id: nebula
        anchors.fill: parent
        visible: false
        Rectangle {
            width: parent.width * 0.9; height: width
            x: -width * 0.25; y: -height * 0.15
            radius: width / 2
            color: "#45307c"
        }
        Rectangle {
            width: parent.width * 0.8; height: width
            x: parent.width - width * 0.55; y: parent.height - height * 0.75
            radius: width / 2
            color: "#b04ba5"
        }
        Rectangle {
            width: parent.width * 0.55; height: width
            x: parent.width * 0.25; y: parent.height * 0.22
            radius: width / 2
            color: "#1c87ad"
        }
    }
    MultiEffect {
        anchors.fill: parent
        source: nebula
        blurEnabled: true
        blur: 1.0
        blurMax: 64
        opacity: 0.72
    }

    Timer {
        interval: 1800
        running: true
        repeat: true
        onTriggered: root.gaze = -9 + Math.random() * 18
    }

    View3D {
        anchors.fill: parent
        environment: SceneEnvironment {
            backgroundMode: SceneEnvironment.Transparent
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.High
        }
        PerspectiveCamera {
            position: Qt.vector3d(0, 0.1, 2.5)
            clipNear: 0.1
            clipFar: 100
        }
        DirectionalLight {
            eulerRotation: Qt.vector3d(-35, -20, 0)
            brightness: 1.0
        }
        PointLight {
            position: Qt.vector3d(-1.1, 1.3, 2)
            color: "#9f8cff"
            brightness: 2
        }
        Node {
            id: owl
            eulerRotation: Qt.vector3d(root.coding ? -7 : 0, root.gaze, 0)
            position.y: root.coding ? -0.13 : 0
            Behavior on eulerRotation { Vector3dAnimation { duration: 650; easing.type: Easing.InOutQuad } }
            Behavior on position.y { NumberAnimation { duration: 300 } }
            SequentialAnimation on position.y {
                running: !root.coding
                loops: Animation.Infinite
                NumberAnimation { to: 0.06; duration: 1900; easing.type: Easing.InOutSine }
                NumberAnimation { to: -0.02; duration: 1900; easing.type: Easing.InOutSine }
            }
            RuntimeLoader {
                source: Qt.resolvedUrl("assets/neon-nightwatcher.glb")
            }
        }
    }
}
