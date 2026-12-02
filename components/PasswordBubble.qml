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
					height: 30
					Text {
						anchors.centerIn: parent
						text: selection[idx].displayName || "Unknown";
						color: Colors.foregroundC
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

			Rectangle {
				width: root.width - 20
				height: 40
				color: "transparent"
				Text {
					anchors.fill: parent
					Layout.alignment: Qt.AlignCenter
					horizontalAlignment: Text.AlignHCenter
					font.family: "Jetbrains Mono"
					color: Colors.foregroundC
					wrapMode: Text.WordWrap
					text: msg

				}

			}
			
			Rectangle {
				visible: isError
				width: root.width - 20
				height: 20
				color: "transparent"
				Text {
					id: wrongPswd
					anchors.fill: parent
					Layout.alignment: Qt.AlignCenter
					horizontalAlignment: Text.AlignHCenter
					visible: isError
					font.family: "Jetbrains Mono"
					wrapMode: Text.WordWrap
					text: error
					color: Colors.dangerC
				}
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
					width: parent.parent.width - 80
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
					Keys.onPressed: (event) => {if (event.key === Qt.Key_Return) submit(passwordInput.text);}
				}
			}
			
			RowLayout {
				Layout.alignment: Qt.AlignCenter
				Layout.topMargin: 25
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
