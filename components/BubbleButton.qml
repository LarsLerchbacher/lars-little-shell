import Quickshell
import QtQuick
import "./"
import "../"

Bubble {
	id: root
	required property string label 
	required property var onClick
	required property var bg_color
	property int fontSize
	property var fontColor
	property bool isLeft
	property double setWidth
	property double setHeight
	width: setWidth || 30
	height: setHeight || 30
	anchors.verticalCenter: undefined

	color: hover.hovered ? Colors.hoverC : bg_color
	Text {
		id: textWidget
		anchors.centerIn: parent
		text: label
		font.family: "JetBrainsMono Nerd Font"
		elide: Text.ElideRight
		font.pointSize: fontSize
		color: fontColor || Colors.foregroundC
		horizontalAlignment: isLeft? Text.AlignLeft : Text.AlignCenter 
	}
	MouseArea {
		anchors.fill: parent 
		acceptedButtons: Qt.LeftButton | Qt.RightButton
		onClicked: (event) => {
			try {
				root.onClick(event);
			}
			catch (e)
			{
				root.onClick();
			}
		}

	}
	HoverHandler {
		id: hover 
	}
}	
