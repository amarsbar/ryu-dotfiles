pragma ComponentBehavior: Bound
import QtQuick
import qs.utils

Item {
    id: root

    property real targetWidth: 1440
    property real targetHeight: 40

    width: targetWidth
    height: targetHeight
    opacity: CleaveConfig.isActive && cleaveLoader.status === Loader.Ready ? 1 : 0

    Loader {
        id: cleaveLoader

        anchors.fill: parent
        active: CleaveConfig.isActive
        source: active ? "CleaveVizNative.qml" : ""
        onStatusChanged: {
            if (status === Loader.Error) {
                console.warn("[CleaveViz] Cleave module unavailable; visualizer disabled");
                CleaveConfig.deactivate();
            }
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: 600
            easing.type: Easing.OutCubic
        }
    }
}
