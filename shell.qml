//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.SystemTray
import Niri
import "."
import "components"

Scope {
	id: root
	property string time
	property string networkState
	property string bltState
	property var networks: []
	property var bltDevices: []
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
						onClicked: powerMenu.visible = !powerMenu.visible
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
					id: bluetooth 
					anchors.right: network.left
					anchors.margins: 10
					width: 40
					height: 40

					Rectangle {
						anchors.centerIn: parent
						width: parent.width / 3 * 2
						height: parent.height / 3 * 2
						radius: parent.radius
						color: bltHover.hovered ? Colors.hoverC : Colors.backgroundC
						Text {
							id: bltText 
							anchors.centerIn: parent
							text: bltState 
							font.family: "JetBrainsMono Nerd Font"
							color: bltHover.hovered ? Colors.backgroundC : Colors.foregroundC
							font.pointSize: 16
							font.bold: true
						}
					}

					HoverHandler {
						id: bltHover
					}

					MouseArea {
						id: bltMouse 
						anchors.fill: bluetooth 
						onClicked: bltMenu.visible = !bltMenu.visible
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
					anchors.right: bluetooth.left 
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

				PanelWindow {
					id: netPswdMenu 
					property var net: ({name: "Unknown network"})
					property bool manualConnect: false
					implicitWidth: 500
					implicitHeight: 300
					WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
					visible: false
					color: "transparent"
					onVisibleChanged: {
						if (visible) {
							passwordInput.forceActiveFocus()
						}
					}
					
					Connections {
						target: netPswdMenu.net
						function onConnectionFailed(reason)
						{
							if (reason === ConnectionFailReason.NoSecrets) {
								netPswdMenu.visible = true
								if (netPswdMenu.manualConnect) wrongPswd.visible = true; else wrongPswd.visible = false;
							}
						}
					}

					Bubble {
						id: netPswdBox 
						anchors.centerIn: parent
						width: parent.width - 9
						height: parent.height - 9
						Rectangle {
							id: netPswdContent 
							anchors.centerIn: parent
							color: "transparent"
							ColumnLayout {
								anchors {
									horizontalCenter: parent.horizontalCenter
									verticalCenter: parent.verticalCenter
								}
								spacing: 5

								Text {
									anchors.horizontalCenter: parent.horizontalCenter
									text: "Please enter the password for '" + netPswdMenu.net.name + "'"

								}
								Text {
									id: wrongPswd
									anchors.horizontalCenter: parent.horizontalCenter
									visible: false
									text: "Wrong password! Please try again!"
									color: Colors.dangerC
								}
								
								Rectangle {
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
										focus: networkMenu.visible
									}
								}
								
								RowLayout {
									anchors.horizontalCenter: parent.horizontalCenter
									Rectangle {
										implicitHeight: 25
										implicitWidth: 100
										border.color: Colors.shadowC
										border.width: 2
										radius: 6
										color: Colors.backgroundC
										Text {
											anchors.centerIn: parent
											text: "Connect"
										}
										
										MouseArea {
											anchors.fill: parent
											onClicked: () => 
											{
												wrongPswd.visible = false;
												netPswdMenu.manualConnect = true;
												netPswdMenu.net.connectWithPsk(passwordInput.text);
												netPswdMenu.visible = false;
											}
										}
									}

									Rectangle {
										implicitHeight: 25
										implicitWidth: 100
										border.color: Colors.shadowC
										border.width: 2
										color: Colors.dangerC
										radius: 6
										Text {
											anchors.centerIn: parent
											text: "Cancel"
										}
										MouseArea {
											anchors.fill: parent
											onClicked: netPswdMenu.visible = false
										}
									}
								}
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
										color: parent.deleteUnlocked ? Colors.dangerC :parent.network.connected ? Colors.connected : parent.network.stateChanging ? Colors.connecting: parent.deleteUnlocked ? Colors.dangerC : networkBubbleHoverHandler.hovered ? Colors.hoverC : Colors.backgroundC//parent.network.connected ? Colors.connected : parent.network.stateChanging ? Colors.connecting: parent.deleteUnlocked ? Colors.dangerC : Colors.backgroundC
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
													let net = networkDelegate.network;
													if (networkDelegate.deleteUnlocked) {net.forget();networkDelegate.deleteUnlocked = false;}
													else if (net.connected) net.disconnect();
													else {
														if (net.security === WifiSecurityType.Open) net.connect();
														else {
															netPswdMenu.net = net;
															netPswdMenu.manualConnect = false;
															net.connect();
														}
													}
												}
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
				
				PopupWindow {
					id: bltMenu
					anchor.window: bar 
					anchor.rect.x: parentWindow.width - width - 10
					anchor.rect.y: parentWindow.height + 10
					implicitWidth: 250
    					implicitHeight: bltContentColumn.implicitHeight + 10
					visible: false 
					color: "transparent"
					Rectangle {
						id: bltContent 
						anchors.centerIn: parent
						color: "transparent"
						ColumnLayout{
							id: bltContentColumn 
							anchors {
								horizontalCenter: parent.horizontalCenter
								verticalCenter: parent.verticalCenter
							}
							spacing: 5

							Repeater{
								model: Bluetooth.devices.values
								delegate: Item {
									id: bltDelegate
									implicitWidth: bltBubble.width
									implicitHeight: bltBubble.height

									required property var modelData
									property var device: modelData
									property bool deleteUnlocked: false
									Bubble {
										id: bltBubble
										anchors.centerIn: parent
										implicitWidth: bltBubbleText.width + 2 * 40
										implicitHeight: bltBubbleText.height + 2 * 10
										color: parent.deleteUnlocked ? Colors.dangerC :parent.device.connected ? Colors.connected : parent.device.pairing ? Colors.connecting: parent.deleteUnlocked ? Colors.dangerC : bltBubbleHoverHandler.hovered ? Colors.hoverC : Colors.backgroundC//parent.blt.connected ? Colors.connected : parent.blt.stateChanging ? Colors.connecting: parent.deleteUnlocked ? Colors.dangerC : Colors.backgroundC
										Text {
											id: bltBubbleText
											anchors {
											    left: parent.left
											    right: parent.right
											    verticalCenter: parent.verticalCenter
											    leftMargin: 10
											    rightMargin: 10
											}
											color: Colors.shadowC
											text: bltDelegate.device.connected ? bltDelegate.device.name + " " + bltDelegate.device.battery * 100 + "%": bltDelegate.device.name
											elide: Text.ElideRight
                							horizontalAlignment: Text.AlignLeft
										}

										HoverHandler {
											id: bltBubbleHoverHandler
										}

										MouseArea {
											id: bltBubbleMouseArea
											anchors.fill: parent 
											acceptedButtons: Qt.LeftButton | Qt.RightButton
											onClicked: (mouse) => {
												if (mouse.button === Qt.LeftButton)
												{
													let device = bltDelegate.device;
													if (bltDelegate.deleteUnlocked) {device.forget();bltDelegate.deleteUnlocked = false;}
													else if (device.connected) device.disconnect();
													else if (device.paired) device.connect(); 
													else {device.pair(); device.connect();}
												}
												else if (mouse.button === Qt.RightButton) 
												{
													bltDelegate.deleteUnlocked = !bltDelegate.deleteUnlocked;
												}
											}
										}
									}

								}
							}
						}
					}
				}	

				PopupWindow {
					id: powerMenu 
					anchor.window: bar 
					anchor.rect.x: parentWindow.width
					anchor.rect.y: parentWindow.height
					implicitWidth: 140
    					implicitHeight: powerColumn.implicitHeight + 10
					visible: false 
					color: "transparent"
					Rectangle {
						id: powerContent 
						anchors.centerIn: parent
						color: "transparent"
						ColumnLayout{
							id: powerColumn 
							anchors {
								horizontalCenter: parent.horizontalCenter
								verticalCenter: parent.verticalCenter
							}
							spacing: 5

							Repeater{
								model: [
									{text: "Logout         󰍃", func: () => {logoutProc.running = true;}},
									{text: "Shut down   󰐥", func: () => {powerOffProc.running = true;}},
									{text: "Reboot        󰜉", func: () => {rebootProc.running = true;}},
									{text: "Lock            󰌾", func: () => {lockProc.running = true;}},
								]
								delegate: Item {
									id: powerDelegate 
									implicitWidth: powerOptionBubble.width
									implicitHeight: powerOptionBubble.height

									required property var modelData
									property var powerOption: modelData
									property bool deleteUnlocked: false
									Bubble {
										id: powerOptionBubble
										anchors.centerIn: parent
										implicitWidth: 100//powerOptionBubbleText.width + 2 * 20
										implicitHeight: powerOptionBubbleText.height + 2 * 10
										color: powerOptionBubbleHoverHandler.hovered ? Colors.hoverC : Colors.backgroundC
										Text {
											id: powerOptionBubbleText
											anchors {
											    left: parent.left
											    right: parent.right
											    verticalCenter: parent.verticalCenter
											    leftMargin: 10
											    rightMargin: 10
											}
											color: Colors.shadowC
											text: powerDelegate.powerOption.text
											elide: Text.ElideRight
                							horizontalAlignment: Text.AlignCenter
										}

										HoverHandler {
											id: powerOptionBubbleHoverHandler
										}

										MouseArea {
											id: powerOptionBubbleMouseArea
											anchors.fill: parent 
											acceptedButtons: Qt.LeftButton | Qt.RightButton
											onClicked: () => {powerDelegate.powerOption.func();}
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
		interval: 30000
		running: true
		repeat: true
		onTriggered: dateProc.running = true
	}

	
	// Networking
	Timer {
		interval: 1000
		running: true
		repeat: true
		onTriggered: root.updateNetworks();
	}

	Timer {
		interval: 1000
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
	
	// Bluetooth 

	Timer {
		id: bltTimer
		interval: 1000
		running: true
		repeat: true
		onTriggered: () => {
			Bluetooth.defaultAdapter.discovering = true;
			Bluetooth.defaultAdapter.discoverable = true;

			let activeAdapter = false;
			for (let i = 0; i < Bluetooth.adapters.values.length; i++)
			{
				let device = Bluetooth.adapters.values[i];
				if (device.enabled === true)
				{
					activeAdapter = true;
				}

			}

			if (activeAdapter) 
			{
				bltState = "󰂯";
				Bluetooth.defaultAdapter.discovering = true;
				Bluetooth.defaultAdapter.discoverable = true;
			}
			else  bltState = "󰂲";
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

	Process {
		id: logoutProc
  		running: false
  		command: [ "niri", "msg", "action", "quit", "-s" ]
	}

	Process {
		id: powerOffProc
  		running: false
  		command: [ "loginctl", "poweroff" ]
	}

	Process {
		id: rebootProc
  		running: false
  		command: [ "loginctl", "reboot" ]
	}

	Process {
		id: lockProc
  		running: false
  		command: [ "hyprlock" ]
	}

}
