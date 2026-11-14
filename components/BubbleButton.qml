import Quickshell
import QtQuick
import "./"
import "../"

Bubble {
	id: root
	required property string label 
	required property var onClick
	required property var bg_color
	width: 30
	height: 30
	anchors.verticalCenter: undefined

	color: hover.hovered ? Colors.hoverC : bg_color
	Text {
		anchors.centerIn: parent
		text: label
		font.family: "JetBrainsMono Nerd Font"
		color: Colors.shadowC
	}
	MouseArea {
		anchors.fill: parent 
		onClicked: onClick()
	}
	HoverHandler {
		id: hover 
	}
}	
