//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Niri

Scope {
	id: root
	property string time
	property bool isDark: false 
	property string backgroundC: isDark ? "black": "white"
	property string foregroundC: isDark ? "white": "dimgrey"
	property string shadowC: isDark ? "white": "dark"
	property string accentC: "peachpuff"
	property string hoverC: "#AAAAAA"
	Variants {
		model: Quickshell.screens;

		delegate: Component {
			PanelWindow {
				id: bar
				required property var modelData
				screen: modelData
				color: "transparent"

				anchors {
					top: true
					left: true
					right: true
				}

				implicitHeight: 50

				RectangularShadow {
					anchors.fill: clock
					offset.x: 5
					offset.y: 5
					blur: 0
					radius: clock.radius
					color: shadowC
				}

				Rectangle {
					id: clock
					anchors.verticalCenter: parent.verticalCenter
					anchors.centerIn: parent
					border.width: 2
					border.color: accentC
					width: 80
					height: 40
					color: backgroundC
					radius: height / 6
					Text {
						anchors.centerIn: parent
						text: time
						color: foregroundC
						font.pointSize: 16
						font.bold: true
					}

					MouseArea {
						anchors.fill: clock
						// Calendar is broken
						//onClicked: mediaMenu.visible = !mediaMenu.visible
					}
				}
				
				RectangularShadow {
					anchors.fill: power 
					offset.x: 5
					offset.y: 5
					blur: 0
					radius: power.radius
					color: shadowC
				}

				Rectangle {
					id: power 
					anchors.verticalCenter: parent.verticalCenter
					anchors.right: parent.right
					anchors.margins: 20
					border.width: 2
					border.color: accentC
					width: 40
					height: 40
					radius: height / 6
					color: backgroundC

					Rectangle {
						anchors.centerIn: parent
						width: parent.width / 3 * 2
						height: parent.height / 3 * 2
						radius: parent.radius
						color: powerHover.hovered ? hoverC : backgroundC
						Text {
							anchors.centerIn: parent
							text: "⏻"
							color: powerHover.hovered ? backgroundC : foregroundC
							font.pointSize: 16
							font.bold: true
						}
					}

					HoverHandler {
						id: powerHover
					}

					MouseArea {
						id: powerMouse
						anchors.fill: power 
						onClicked: logoutMenu.running = true
					}
				}



				RectangularShadow {
					anchors.fill: workspaceBubble
					offset.x: 5
					offset.y: 5
					blur: 0
					radius: clock.radius
					color: shadowC
				}

				RectangularShadow {
					anchors.fill: systemTray 
					visible: systemTray.visible
					offset.x: 5
					offset.y: 5
					blur: 0
					radius: clock.radius
					color: shadowC
				}



				Rectangle {
					id: workspaceBubble
					anchors.left: parent.left 
					anchors.verticalCenter: parent.verticalCenter
					border.width: 2
					border.color: accentC
					anchors.margins: 20
					width: workspaceBar.width + 50
					height: 40
					color: backgroundC
					radius: height / 6
					Behavior on width {
    						NumberAnimation {
							duration: 250
							easing.type: Easing.OutCubic
						}
					}

					RowLayout {
						id: workspaceBar
						anchors {
							verticalCenter: parent.verticalCenter
							horizontalCenter: parent.horizontalCenter
            					}
            					spacing: 5

						Repeater {
							model: niri.workspaces

							Rectangle {
								visible: index < 11
								width: 15
								height: 15
								radius: 4
								color: model.isActive ? foregroundC : "peachpuff"
								MouseArea {
									anchors.fill: parent
									cursorShape: Qt.PointingHandCursor
									onClicked: niri.focusWorkspaceById(model.id)
							    }

							}

						}
					}	

				}

				Rectangle {
					id:systemTray 
					visible: trayRepeater.count > 0
					anchors.right: power.left 
					anchors.verticalCenter: parent.verticalCenter
					border.width: 2
					border.color: accentC 
					anchors.margins: 20
					width: systemTrayRow.width + 50
					height: 40
					color: backgroundC
					radius: height / 6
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


					RowLayout {
						id: systemTrayRow
						anchors {
							verticalCenter: parent.verticalCenter
							horizontalCenter: parent.horizontalCenter
            					}
            					spacing: 5

						Repeater {
							id: trayRepeater
							model: SystemTray.items
							delegate: Item{
								id: trayDelegate
								required property var modelData
								property var trayItem: modelData
								implicitWidth: 20
                						implicitHeight: 20

								Image {
									width: 15
									height: 15
									source: trayDelegate.modelData.icon
									anchors.fill: parent
									MouseArea {
										anchors.fill: parent
										cursorShape: Qt.PointingHandCursor
										acceptedButtons: Qt.LeftButton | Qt.RightButton
										onClicked: (mouse) => {
											if (mouse.button === Qt.LeftButton) trayDelegate.modelData.activate();
											else trayPopup.open();
										}
								    }

								}

								QsMenuAnchor {
									id: trayPopup
									menu: trayDelegate.trayItem.menu
									anchor.item: trayDelegate
									anchor.edges: Edges.Bottom
									anchor.gravity: Edges.Bottom
								}
							}

						}
					}	

					WindowModel {
						id: trayMenu
					}

				}

				PopupWindow {
					id: mediaMenu 
					anchor.window: bar 
					anchor.rect.x: parentWindow.width / 2 - width / 2
					anchor.rect.y: parentWindow.height
					visible: false 
					color: "transparent"
					RectangularShadow {
						anchors.fill: mediaMenuBox 
						visible: mediaMenuBox.visible
						offset.x: 5
						offset.y: 5
						blur: 0
						radius: mediaMenuBox.radius
						color: shadowC
					}
					Rectangle {
						id: mediaMenuBox
						anchors.verticalCenter: parent.verticalCenter
						anchors.centerIn: parent
						border.width: 2
						border.color: accentC
						width: mediaMenuContent.width + 30
						height: mediaMenuContent.height + 30
						color: backgroundC
						radius: clock.height / 6
						Rectangle {
							id: mediaMenuContent
							anchors.centerIn: parent
							color: "transparent"
							Text {
								anchors.centerIn: parent
								text: "Calendar"
							}
						}
					}
				}


			}
		}
	}

	Process {
		id: dateProc
		command: ["date", "+%H:%M"]
		running: true
		stdout: StdioCollector { 
			onStreamFinished: root.time = this.text 
		}
	}

	Timer {
		interval: 1000
		running: true
		repeat: true
		onTriggered: dateProc.running = true
	}

	Niri {
		id: niri
		Component.onCompleted: connect()

		onConnected: console.info("Connected to niri")
		onErrorOccurred: function(error) {
		    console.error("Niri error:", error)
        	}
    	}

	Process {
		id: logoutMenu
  		running: false
  		command: [ "wlogout" ]
	}

}
