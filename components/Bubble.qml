import Quickshell
import QtQuick
import "./"
import "../"

Rectangle {
	id: root
	anchors.verticalCenter: parent.verticalCenter
	border.width: 2
	border.color: Colors.accentC
	color: Colors.backgroundC
	radius: 6
	Behavior on width {
		NumberAnimation {
			duration: 250
			easing.type: Easing.OutCubic
		}
	}
	Behavior on visible {
		NumberAnimation {
			duration: 250
			easing.type: Easing.OutCubic
		}
	}

	BubbleShadow {
		id: shadow
		object: root
	}
}

