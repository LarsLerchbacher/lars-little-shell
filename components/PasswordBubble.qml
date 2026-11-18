import Quickshell
import QtQuick
import QtQuick.Layouts
import "./"
import "../"

Bubble {
	id: root
	anchors.centerIn: parent
	width: parent.width - 9
	height: parent.height - 9
	required property string msg
	required property string error
	required property string submitText
	signal submit(string pswd)
	signal cancel()
	signal select(string selection)
	property bool isError
	property bool hasSelection
	property var selection
	property int idx: 0


	Rectangle {
		id: content 
		anchors.centerIn: parent
		color: "transparent"
		ColumnLayout {
			anchors {
				horizontalCenter: parent.horizontalCenter
				verticalCenter: parent.verticalCenter
			}
			spacing: 5
			
			RowLayout {
				id: selectionList
				visible: hasSelection && selection.length > 0
				Layout.alignment: Qt.AlignCenter
				BubbleButton {
					id: prev
					label: "<"
					bg_color: Colors.backgroundC
					fontColor: Colors.foregroundC
					fontSize: 12
					onClick: () => { if (idx > 0) idx--; }
				}
				Bubble {
					width: 80
					height: 40
					Text {
						anchors.centerIn: parent
						text: selection[idx].displayName || "Unknown";
						font.family: "Jetbrains Mono"
						font.pointSize: 8
					}
				}
				BubbleButton {
					id: next 
					label: ">"
					bg_color: Colors.backgroundC
					fontColor: Colors.foregroundC
					fontSize: 12
					onClick: () => { if (idx < selection.size - 1) idx++; }
				}
			}

			Text {
				Layout.alignment: Qt.AlignCenter
				font.family: "Jetbrains Mono"
				text: msg

			}
			Text {
				id: wrongPswd
				Layout.alignment: Qt.AlignCenter
				visible: isError
				font.family: "Jetbrains Mono"
				text: error
				color: Colors.dangerC
			}
			
			Bubble {
				Layout.alignment: Qt.AlignCenter
				anchors.verticalCenter: undefined
				implicitWidth: passwordInput.width + 20
				implicitHeight: passwordInput.height + 2 * 7.5
				border.color: Colors.shadowC
				border.width: 2
				radius: 6
				TextInput {
					anchors.centerIn: parent
					id: passwordInput
					width: parent.parent.width - 20
					echoMode: TextInput.Password
					font.pointSize:12
					passwordCharacter: "*"
					color: Colors.shadowC	
					activeFocusOnPress: true
					activeFocusOnTab: true
					focus: panel.visible
					Component.onCompleted: () => {
						passwordInput.forceActiveFocus()
					}
				}
			}
			
			RowLayout {
				Layout.alignment: Qt.AlignCenter
				BubbleButton {
					implicitHeight: 25
					implicitWidth: 100
					border.color: Colors.shadowC
					border.width: 2
					radius: 6
					bg_color: Colors.backgroundC
					label: submitText
					onClick: () => submit(passwordInput.text)
				}

				BubbleButton {
					implicitHeight: 25
					implicitWidth: 100
					label: "Cancel"
					bg_color: Colors.dangerC
					onClick: cancel
				}
			}
		}
	}
}
