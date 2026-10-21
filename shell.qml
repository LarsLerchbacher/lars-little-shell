//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Networking
import Niri
import "."
import "components"

Scope {
	id: root
	property string time
	property string networkState
	property var networks: []
	function updateNetworks() {
		let result = [];

		for (let i = 0; i < Networking.devices.values.length; i++) {
			let device = Networking.devices.values[i];

			if (device.type !== DeviceType.Wifi)
				continue;

			device.scannerEnabled = true;
			for (let j = 0; j < device.networks.values.length; j++) {
				result.push(device.networks.values[j]);
			}

			networks = result;
		}
	}
	Component.onCompleted: updateNetworks()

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

				Bubble {
					id: clock
					anchors.centerIn: parent
					width: 80
					height: 40
					Text {
						anchors.centerIn: parent
						text: time
						color: Colors.foregroundC
						font.pointSize: 16
						font.bold: true
					}

					MouseArea {
						anchors.fill: clock
						// Calendar is broken
						onClicked: calendar.visible = !calendar.visible
					}
				}
				
				Bubble {
					id: power 
					anchors.right: parent.right
					anchors.margins: 20
					width: 40
					height: 40

					Rectangle {
						anchors.centerIn: parent
						width: parent.width / 3 * 2
						height: parent.height / 3 * 2
						radius: parent.radius
						color: powerHover.hovered ? Colors.hoverC : Colors.backgroundC
						Text {
							anchors.centerIn: parent
							text: "⏻"
							color: powerHover.hovered ? Colors.backgroundC : Colors.foregroundC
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

				Bubble {
					id: network 
					anchors.right: power.left
					anchors.margins: 10
					width: 40
					height: 40

					Rectangle {
						anchors.centerIn: parent
						width: parent.width / 3 * 2
						height: parent.height / 3 * 2
						radius: parent.radius
						color: netHover.hovered ? Colors.hoverC : Colors.backgroundC
						Text {
							id: networkText
							anchors.centerIn: parent
							text: networkState
							font.family: "JetBrainsMono Nerd Font"
							color: netHover.hovered ? Colors.backgroundC : Colors.foregroundC
							font.pointSize: 16
							font.bold: true
						}
					}

					HoverHandler {
						id: netHover
					}

					MouseArea {
						id: netMouse 
						anchors.fill: network 
						onClicked: networkMenu.visible = !networkMenu.visible
					}
				}


				Bubble {
					id: workspaceBubble
					anchors.left: parent.left 
					anchors.margins: 20
					width: workspaceBar.width + 50
					height: 40
					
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
								color: model.isActive ? Colors.shadowC : Colors.hoverC
								MouseArea {
									anchors.fill: parent
									cursorShape: Qt.PointingHandCursor
									onClicked: niri.focusWorkspaceById(model.id)
							    }

							}

						}
					}	

				}

				Bubble {
					id:systemTray 
					visible: trayRepeater.count > 0
					anchors.right: network.left 
					anchors.margins: 10
					width: systemTrayRow.width + 50
					height: 40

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
					id: calendar 
					anchor.window: bar 
					anchor.rect.x: parentWindow.width / 2 - width / 2
					anchor.rect.y: parentWindow.height
					implicitWidth: 500
					implicitHeight: 300
					visible: false 
					color: "transparent"
					Bubble {
						id: calendarBox
						anchors.centerIn: parent
						width: parent.width - 9
						height: parent.height - 9
						Rectangle {
							id: calendarContent
							anchors.centerIn: parent
							color: "transparent"
							Text {
								anchors.centerIn: parent
								text: "Calendar"
							}
						}
					}
				}

				PopupWindow {
					id: networkMenu
					anchor.window: bar 
					anchor.rect.x: parentWindow.width - width - 10
					anchor.rect.y: parentWindow.height + 10
					implicitWidth: 250
    					implicitHeight: networkContentColumn.implicitHeight + 10
					visible: false 
					color: "transparent"
					Rectangle {
						id: networkContent 
						anchors.centerIn: parent
						color: "transparent"
						ColumnLayout{
							id: networkContentColumn 
							anchors {
								horizontalCenter: parent.horizontalCenter
								verticalCenter: parent.verticalCenter
							}
							spacing: 5

							Repeater{
								model: networks
								delegate: Item {
									id: networkDelegate
									implicitWidth: networkBubble.width
									implicitHeight: networkBubble.height

									required property var modelData
									property var network: modelData
									property bool deleteUnlocked: false
									Bubble {
										id: networkBubble
										anchors.centerIn: parent
										implicitWidth: networkBubbleText.width + 2 * 40
										implicitHeight: networkBubbleText.height + 2 * 10
										color: networkBubbleHoverHandler.hovered ? Colors.hoverC : parent.network.connected ? Colors.connected : parent.network.stateChanging ? Colors.connecting: parent.deleteUnlocked ? Colors.deleteUnlocked : Colors.backgroundC
										Text {
											id: networkBubbleText
											anchors {
											    left: parent.left
											    right: parent.right
											    verticalCenter: parent.verticalCenter
											    leftMargin: 10
											    rightMargin: 10
											}
											color: Colors.shadowC
											text: network.name
											elide: Text.ElideRight
                									horizontalAlignment: Text.AlignLeft
										}

										HoverHandler {
											id: networkBubbleHoverHandler
										}

										MouseArea {
											id: networkBubbleMouseArea
											anchors.fill: parent 
											acceptedButtons: Qt.LeftButton | Qt.RightButton
											onClicked: (mouse) => {
												if (mouse.button === Qt.LeftButton)
												{
													if (networkDelegate.deleteUnlocked) {networkDelegate.network.forget();networkDelegate.deleteUnlocked = false;}
													else if (networkDelegate.network.connected) networkDelegate.network.disconnect();
													else networkDelegate.network.connect();												}
												else if (mouse.button === Qt.RightButton) 
												{
													networkDelegate.deleteUnlocked = !networkDelegate.deleteUnlocked;
												}
											}
										}
									}

								}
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

	Timer {
		interval: 1000
		running: true
		repeat: true
		onTriggered: root.updateNetworks();
	}


	// Network
	Timer {
		interval: 2000
		running: true
		repeat: true
		onTriggered: () => {
			Networking.checkConnectivity()
			if (Networking.connectivity === NetworkConnectivity.None)
			{
				networkState = "󰖪";
			}
			else
			{
				let ethernetConnected = false;
				let activeWifiNetworks = {};
				let bestWifiStrength = 0;
				for (let i = 0; i < Networking.devices.values.length; i++)
				{
					let device = Networking.devices.values[i];
					if (device.connected === true)
					{
						if (device.type === DeviceType.Wired) ethernetConnected = true;
						else
						{
							for (let j = 0; j < device.networks.values.length; j++)
							{
								let network = device.networks.values[j];
								if (network.connected && network.signalStrength > bestWifiStrength) bestWifiStrength = network.signalStrength;
							}
						}
					}

				}

				if (bestWifiStrength > 0) 
				{
					if (bestWifiStrength > 0.75) networkState = "󰤨";
					else if (bestWifiStrength > 0.5) networkState = "󰤥";
					else if (bestWifiStrength > 0.25) networkState = "󰤢";
					else networkState = "󰤟" ;
				}
				else if (ethernetConnected) networkState = "󰈀";
			}
		}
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
