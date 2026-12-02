//@ pragma UseQApplication
import "."
import "components"
import Niri
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import QtMultimedia
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Notifications
import Quickshell.Services.Mpris 
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
 import Quickshell.Services.Polkit
import Quickshell.Wayland

Scope {
	id: root
	property string time
	property string networkState
	property string bltState
	property var networks: []
	property var bltDevices: []
	property bool dnd: false 
	property var notifications: []
	property var previewNotifies: []
	property var sinks: []
	property string soundState
	property var dates: []
	property int year: 2026
	property int month: 12
	property var months: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "Ocotber", "November", "December"]
	function updateNetworks() {
		let result = [];

		for (let i = 0; i < Networking.devices.values.length; i++) {
			let device = Networking.devices.values[i];

			if (device.type !== DeviceType.Wifi)
				continue;

			device.scannerEnabled = true;
			for (let j = 0; j < device.networks.values.length; j++) {
				if (device.networks.values[j] !== null)
					result.push(device.networks.values[j]);
			}
			
			result.sort((a,b) => {
				if (a.known !== b.known)
				{
					if (a.known)
						return -1;
					else
						return 1;
				}
				if (a.connected !== b.connected)
				{
					if (a.connected)
						return -1;
					else
						return 1;
				}
				if (a.strength !== b.strength) return a.strength - b.strength;
				if (a.ssid !== undefined && b.ssid !== undefined)
					return a.ssid.localCompare(b.ssid);
				else return 0;
			});
			networks = result;
		}
	}
	
	function updateSinks() {
		let result = []

		for (let i = 0; i < Pipewire.nodes.values.length; i++) {
			let node = Pipewire.nodes.values[i];

			if (!node.isSink || node.isStream)
				continue;

			result.push(node);

		}
		sinks = result;
		
		sinkTracker.objects.values = [Pipewire.defaultSink, Pipewire.preferredDefaultAudioSink];
		let volume = Pipewire.preferredDefaultAudioSink?.audio?.volume ?? 0;
		let muted = Pipewire.preferredDefaultAudioSink?.audio?.muted ?? true;
		soundState = muted ? "󰖁" : volume >= 0.5 ? "󰕾" : volume >= 0.25 ? "󰖀" : volume > 0 ? "󰕿" : "󰖁";

	}

	function updateCalendar() 
	{

		if (month > 12)
		{
			month -= 12;
			year++;
		}
		else if (month < 1)
		{
			month += 12;
			year--;
		}

		const today = new Date();

		const calendarDate = new Date(year, month - 1, 1);

		let newDates = [[], [], [], [], [], [], []]

		for (let wd = 0; wd < 7; wd++)
		{
			let newDate = new Date(year, month - 1, 1);
			newDate.setDate(newDate.getDate() + (wd - newDate.getDay()));
			newDates[wd][0] = new Date(newDate.getFullYear(), newDate.getMonth(), newDate.getDate());
			for (let i = 1; i < 6; i++)
			{
				newDate.setDate(newDates[wd][i - 1].getDate() + 7);
				newDates[wd][i] = new Date(newDate.getFullYear(), newDate.getMonth(), newDate.getDate());
			}
		}
		
		dates = newDates;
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
						font.family: "Jetbrains Mono"
						font.pointSize: 14
						font.bold: true
					}

					MouseArea {
						anchors.fill: clock
						onClicked: {soundMenu.visible = false; powerMenu.visible = false; networkMenu.visible = false; bltMenu.visible = false; netPswdMenu.visible = false; multiPurpPopup.visible = !multiPurpPopup.visible; }
					}
				}

				BubbleButton {
					id: power
					anchors.verticalCenter: parent.verticalCenter
					anchors.right: parent.right
					anchors.margins: 20
					width: 40
					height: 40	
					label: "⏻"
					fontSize: 12
					fontColor: Colors.foregroundC
					bg_color: Colors.backgroundC
					onClick: () => {soundMenu.visible = false; netPswdMenu.visible = false; networkMenu.visible = false; bltMenu.visible = false; multiPurpPopup.visible = false;powerMenu.visible = !powerMenu.visible;}
				}
				
				BubbleButton {
					id: network
					anchors.right: power.left
					anchors.verticalCenter: parent.verticalCenter
					width: 40
					height: 40
					anchors.margins: 10
					label: networkState
					fontSize: 16
					fontColor: Colors.foregroundC
					bg_color: Colors.backgroundC
					onClick: () => {soundMenu.visible = false; netPswdMenu.visible = false; powerMenu.visible = false; bltMenu.visible = false; multiPurpPopup.visible = false; networkMenu.visible = !networkMenu.visible;}
				}				

				BubbleButton {
					id: bluetooth
					anchors.right: network.left
					anchors.margins: 10
					width: 40
					height: 40
					label: bltState
					bg_color: Colors.backgroundC
					fontSize: 14
					fontColor: Colors.foregroundC
					anchors.verticalCenter: parent.verticalCenter
					onClick: (event) => {
						if (event.button === Qt.LeftButton) 
						{
							soundMenu.visible = false; netPswdMenu.visible = false; networkMenu.visible = false; powerMenu.visible = false; multiPurpPopup.visible = false; bltMenu.visible = !bltMenu.visible;
						}
						else 
						{
							Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;		
							root.bltDeivces = [];
						}
					}
				}				
				
				BubbleButton {
					id: sound 
					anchors.right: bluetooth.left
					width: 40
					height: 40
					anchors.margins: 10
					label: soundState
					fontSize: 14
					fontColor: Colors.foregroundC
					bg_color: Colors.backgroundC
					anchors.verticalCenter: parent.verticalCenter
					onClick: () => {bltMenu.visible = false; netPswdMenu.visible = false; networkMenu.visible = false; powerMenu.visible = false; multiPurpPopup.visible = false; soundMenu.visible = !soundMenu.visible;}
					
				}
				
				BubbleButton {
					id: dndButton
					anchors.right: sound.left
					width: 40
					height: 40
					anchors.margins: 10
					label: !root.dnd ? "" : ""
					fontSize: 14
					fontColor: Colors.foregroundC
					bg_color: Colors.backgroundC
					anchors.verticalCenter: parent.verticalCenter
					onClick: (event) => { if (event.button === Qt.LeftButton) root.dnd = !root.dnd; }
				}

				Bubble {
					id: battery 
					anchors.right: dndButton.left
					anchors.margins: 10
					width: batteryText.width + 2 * 10
					height: 40

					Rectangle {
						anchors.centerIn: parent
						width: parent.width / 3 * 2
						height: parent.height / 3 * 2
						radius: parent.radius
						color: Colors.backgroundC
						Text {
							id: batteryText 
							anchors.centerIn: parent
							text: UPower.displayDevice.state === UPowerDeviceState.Charging || UPower.displayDevice.state == UPowerDeviceState.PendingCharge ? "\ueea1  " + Math.round(UPower.displayDevice.percentage * 100) + "%" : UPower.displayDevice.percentage >= 0.75 ? "\uf240  " + Math.round(UPower.displayDevice.percentage * 100) + "%" : UPower.displayDevice.percentage >= 0.5 ? "\uf241  " + Math.round(UPower.displayDevice.percentage * 100) + "%" : UPower.displayDevice.percentage >= 0.25 ? "\uf243  " + Math.round(UPower.displayDevice.percentage * 100) + "%": "\uf244  " + Math.round(UPower.displayDevice.percentage * 100) + "%"
							font.family: "JetBrainsMono Nerd Font"
							color: UPower.displayDevice.state === UPowerDeviceState.Charging || UPower.displayDevice.state == UPowerDeviceState.PendingCharge ? Colors.connected : UPower.displayDevice.percentage < 0.25 ? Colors.dangerC : Colors.foregroundC
							font.bold: true
						}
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
					anchors.right: battery.left 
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
					id: multiPurpPopup 
					anchor.window: bar 
					grabFocus: true
					anchor.rect.x: parentWindow.width / 2 - (width / 2)
					anchor.rect.y: parentWindow.height
					implicitWidth: 710
					implicitHeight: 800
					visible: false 
					color: "transparent"
					Rectangle {
						id: multiPurpContent
						implicitHeight: 800
						implicitWidth: 700
						color: "transparent"
						ColumnLayout {
							id: multiPurpTop
							implicitHeight: 600
							implicitWidth: 700
							spacing: 10

							RowLayout {
								id: multiPurpColumn
								implicitHeight: 350
								implicitWidth: 700

								spacing: 10
								ColumnLayout {
									Layout.alignment: AlignLeft
									implicitWidth: 350
									implicitHeight: 350
									spacing: 10
									Bubble {
										id: calendarBubble
										Layout.alignment: Qt.AlignCenter
										width: parent.width - 9
										height: parent.height - 9
										ColumnLayout {
											anchors.fill: parent
											width: parent.width
											height: parent.height - 20
											spacing: 10
											RowLayout {
												Layout.alignment: Qt.AlignCenter
												width: parent.width
												height: 30
												Layout.topMargin: 10
												BubbleButton {
													Layout.alignment: Qt.AlignCenter
													label: "<"	
													onClick: () => {root.month--;root.updateCalendar();}
													bg_color: Colors.backgroundC
												}
												BubbleButton {
													Layout.alignment: Qt.AlignCenter
													bg_color: Colors.backgroundC
													label: `${root.months[root.month - 1]} ${root.year}`
													onClick: () => {root.month = new Date().getMonth(); root.year = new Date().getFullYear(); updateCalendar();}
													width: 160
													height: 30
												}
												BubbleButton {
													Layout.alignment: Qt.AlignCenter
													label: ">"	
													onClick: () => {root.month++;root.updateCalendar();}
													bg_color: Colors.backgroundC
												}
											}
											Rectangle {
												anchors.centerIn: parent
												width: parent.parent.width - 100
												height: parent.parent.height - 150
												color: "transparent"
												RowLayout {
													id: calRow
													anchors.fill: parent
													Repeater {
														anchors.fill: parent
														model: [0, 1, 2, 3, 4, 5, 6] 
														delegate: Item {
															height: parent.height
															width: parent.width / 9
															required property var modelData
															ColumnLayout {
																id: calCol
																anchors.centerIn: parent
																width: parent.width
																height: calRow.width
																Text {
																	height: 10
																	Layout.alignment: Qt.AlignHCenter
																	property var days: ["S", "M", "T", "W", "T", "F", "S"]
																	text: days[modelData]
																	horizontalAlignment: Text.AlignCenter
																	color: Colors.foregroundC
																	width: parent.width
																	font.family: "Jetbraisn Mono"
																	font.bold: true
																}
																Repeater {
																	Layout.alignment: Qt.AlignHCenter
																	height: 10
																	model: root.dates[modelData]
																	delegate: Item {
																		Layout.alignment: Qt.AlignCenter
																		height: 10
																		width: parent.width
																		required property var modelData
																		Text {
																			anchors.centerIn: parent
																			horizontalAlignment: Text.AlignCenter
																			font.family: "Jetbraisn Mono"
																			text: modelData.getDate()
																			font.bold: modelData.getFullYear() === new Date().getFullYear() && modelData.getMonth() === new Date().getMonth() && modelData.getDate() === new Date().getDate() && new Date().getMonth() === root.month - 1
																			color: font.bold ? Colors.connected : Colors.foregroundC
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
								
								Bubble {	
									width: 350
									height: 340
									z: -1
									Layout.topMargin: 10
									
									Text {
										text: "YOU HAVE NO NOTIFICATIONS"
										anchors.centerIn: parent
										visible: notificationServer.trackedNotifications.values.length === 0
										font.pointSize: 14
										font.family: "Jetbrains Mono"
										color: Colors.foregroundC
										font.bold: true
									}

									ScrollView {
										anchors.fill: parent
										id: notificationScroll

										Layout.preferredWidth: 330
										Layout.preferredHeight: 280
										Layout.minimumHeight: 0

										clip: true
										contentWidth: notifColumn.width
										contentHeight: notifColumn.height

										anchors.margins: 10

										ColumnLayout {
											id: notifColumn
											spacing: 5
											width: notificationScroll.availableWidth
											Layout.alignment: Qt.AlignCenter

											Repeater {
												model: notificationServer.trackedNotifications
												delegate: Item {
													Layout.alignment: Qt.AlignLeft
													required property var modelData
													height: 65
													width: 310
													Bubble {
														id: notificationBubble
														Layout.alignment: Qt.AlignCenter
														width: 310
														height: 65
														Rectangle {
															color: "transparent"
															anchors.fill: parent
															anchors.margins: {
																left: 10
																right: 10
															}
															RowLayout {
																anchors.fill: parent
																spacing: 10
																Image {
																	id: notifImg
																	source: modelData.appIcon
																	sourceSize.width: modelData.appIcon != "" ? 50 : 0
																	sourceSize.height: modelData.appIcon != "" ? 50 : 0
																}
																
																ColumnLayout {
																	RowLayout {
																		Layout.preferredWidth: 300 - (notifImg.sourceSize.width || 0)
																		Layout.alignment: Qt.AlignTop
																		
																		Text {
																			text: modelData.appName												
																			color: Colors.foregroundC
																			Layout.alignment: Qt.AlignLeft
																		}
																		Rectangle {
																			id: closeBtn
																			Layout.alignment: Qt.AlignRight
																			anchors.margins: 5
																			color: notCloseHover.hovered? Colors.dangerC : Colors.backgroundC
																			border.color: Colors.dangerC
																			border.width: 2
																			radius: 6
																			implicitWidth: 20
																			implicitHeight: 20
																			Text {
																				id: closeNot
																				anchors.centerIn: parent
																				text: "X"
																				color: notCloseHover.hovered? Colors.backgroundC : Colors.dangerC
																			}
																			MouseArea {
																				anchors.fill: closeBtn 
																				onClicked: modelData.dismiss()
																			}
																			
																			HoverHandler {
																				id: notCloseHover
																			}
																		}
																	}
																	Text {
																		color: Colors.foregroundC
																		text: modelData.summary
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
							Bubble {
								id: mediaPlayer
								width: 700
								height: 150
								Layout.alignment: Qt.AlignBottom
								anchors.verticalCenter: undefined
								Text {
									id: nothingPlaying
									text: "NOTHING IS PLAYING"
									color: Colors.foregroundC
									font.pointSize: 14
									font.family: "Jetbrains Mono"
									font.bold: true
									anchors.centerIn: parent
									visible: Mpris.players.values.length === 0
								}	
								
								ColumnLayout {
									anchors.fill: parent
									Layout.alignment: Qt.AlignVCenter
									visible: !nothingPlaying.visible
									spacing: 5
									Text {
										Layout.margins: {
											top: 5
										}
										text: Mpris.players.values[0].trackTitle + " - " + Mpris.players.values[0].trackArtist	
										anchors.horizontalCenter: parent.horizontalCenter
										font.family: "Jetbrains Mono"
										font.pointSize: 14
										font.bold: true
										color: Colors.foregroundC
										elide: Text.ElideRight
										horizontalAlignment: Text.AlignHCenter
									}
									
									RowLayout {
										spacing: 5
										Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
										height: 10
										
										Text {
											id: musicPos
											color: Colors.foregroundC
											text: "00:00"
										}

										Slider {
											id: musicControl
											from: 0
											to: Mpris.players.values[0].length
											stepSize: 1
											Layout.alignment: Qt.AlignHCenter
											background: Bubble {
												anchors.verticalCenter: undefined
												x: musicControl.leftPadding
												y: musicControl.topPadding + musicControl.availableHeight / 2 - height / 2
												implicitWidth: 350
												implicitHeight: 20
												width: musicControl.availableWidth
												height: implicitHeight
												
												Rectangle {
													width: musicControl.visualPosition * parent.width
													height: parent.height
													color: Colors.connected
													border.color: Colors.shadowC
													border.width: 2
													radius: 6
												}
											}
											
											handle: Bubble {
												anchors.verticalCenter: undefined
												x: musicControl.leftPadding + musicControl.visualPosition * (musicControl.availableWidth - width)
												y: musicControl.topPadding + musicControl.availableHeight / 2 - height / 2
												implicitWidth: 26
												implicitHeight: 26	
												color: musicControl.pressed ? Colors.hoverC : Colors.backgroundC
											}
											
											onMoved: { Mpris.players.values[0].position = position * Mpris.players.values[0].length;}
											
											Timer {
												interval: Mpris.players.values[0].isPlaying ? 500 : 2000
												running: !nothingPlaying.visible && multiPurpPopup.visible
												repeat: true
												onTriggered: {
													musicControl.value = Mpris.players.values[0].position;
													musicPos.text = String(Math.floor(Mpris.players.values[0].position / 60)).padStart(2, '0') + ":" + String(Math.round(Mpris.players.values[0].position % 60, 2)).padStart(2, '0');
													musicLength.text = String(Math.floor(Mpris.players.values[0].length / 60)).padStart(2, '0') + ":" + String(Math.round(Mpris.players.values[0].length % 60, 2)).padStart(2, '0');
												}
											}
										}
										
										Text {
											id: musicLength
											text: "00:00"
											color: Colors.foregroundC
											Layout.leftMargin: 5
										}
									}
									
									RowLayout {
										anchors.fill: parent

										BubbleButton {
											id: prevBtn
											label: "󰒮"
											anchors.right: pauseBtn.left
											anchors.top: parent.top
											anchors.margins: {
												bottom: 100
											}
											bg_color: Colors.backgroundC
											onClick: Mpris.players.values[0].previous
										}

										BubbleButton {
											id: pauseBtn
											anchors.horizontalCenter: parent.horizontalCenter
											anchors.top: parent.top
											anchors.margins: {
												bottom: 100
											}
											label: Mpris.players.values[0].isPlaying ? "󰏤": "󰐊"
											bg_color: Colors.backgroundC
											onClick: Mpris.players.values[0].togglePlaying 
										}

										BubbleButton {
											id: nextBtn 
											label: "󰒭"
											anchors.left: pauseBtn.right
											anchors.top: parent.top
											anchors.margins: {
												bottom: 100
											}
											bg_color: Colors.backgroundC
											onClick: Mpris.players.values[0].next
										}
									}
								}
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
					
					Connections {
						target: netPswdMenu.net
						function onConnectionFailed(reason)
						{
							netPswdMenu.visible = true;
						}
					}

					PasswordBubble {
						id: netPswdBox
						msg: "Please enter the password for '" + netPswdMenu.net.name + "'" 
						error: "Wrong password! Please try again!"
						submitText: "Connect"
						isError: false
						onCancel: netPswdMenu.visible = false;
						onSubmit: (pswd) => {
							netPswdBox.isError = true;
							netPswdMenu.manualConnect = true;
							netPswdMenu.visible = false; 
							netPswdMenu.net.connectWithPsk(pswd);
						}
					}
					
				}
				
				PanelWindow {
					id: polkitAuthMenu 
					property var req: ({name: "Unknown request"})
					implicitWidth: 500
					implicitHeight: 300
					WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
					visible: polkit.isActive && !polkit.flow.isSuccessfull
					color: "transparent"
					
					PasswordBubble {
						id: polkitPswdBox
						msg: polkit.flow.message 
						submitText: "Authenticate"
						error: "Wrong password! Please try again!"
						isError: polkit.flow.failed
						hasSelection: true
						selection: polkit.flow.identities
						onSelect: (selection) => {polkit.flow.selectedIdentity = selection};
						onCancel: () => {
							polkit.flow.cancelAuthenticationRequest();
							polkitAuthMenu.visible = false;
						}
						onSubmit: (pswd) => {
							polkit.flow.submit(pswd);
						}
					}
					
				}	

				PopupWindow {
					id: notifPreview
					implicitWidth: 280
					implicitHeight: 350
					anchor.window: bar
					anchor.rect.x: parentWindow.width - width - 10
					anchor.rect.y: parentWindow.height + 10
					visible: root.previewNotifies.length > 0 && !root.dnd

					color: "transparent"

					ScrollView {
						anchors.fill: parent
						id: notificationPrevScroll

						Layout.preferredWidth: 280
						Layout.preferredHeight: 280
						Layout.minimumHeight: 0

						clip: true
						contentWidth: notifPrevColumn.width
						contentHeight: notifPrevColumn.height

						anchors.margins: 10

						ColumnLayout {
							id: notifPrevColumn
							spacing: 5
							width: notificationPrevScroll.availableWidth

							Repeater {
								model: root.previewNotifies
								delegate: Item {
									Layout.alignment: Qt.AlignLeft
									required property var modelData
									height: 65
									width: 250

									Bubble {
										id: notificationPrevBubble
										Layout.alignment: Qt.AlignCenter
										width: 250
										height: 65
										Timer {
										    interval: 10000
										    running: true
										    repeat: false
										    onTriggered: {
											root.previewNotifies = root.previewNotifies.filter(
											    notification => notification !== modelData
											)
										    }
										}
										Rectangle {
											color: "transparent"
											anchors.fill: parent
											anchors.margins: {
												left: 10
												right: 10
											}
											RowLayout {
												anchors.fill: parent
												spacing: 10
												Image {
													id: notifPrevImg
													source: modelData.appIcon
													sourceSize.width: modelData.appIcon != "" ? 50 : 0
													sourceSize.height: modelData.appIcon != "" ? 50 : 0
												}
												
												ColumnLayout {
													RowLayout {
														Layout.preferredWidth: 300 - notifPrevImg.sourceSize.width
														Layout.alignment: Qt.AlignTop
														
														Text {
															text: modelData.appName												
															color: Colors.foregroundC
															Layout.alignment: Qt.AlignLeft
														}
														Rectangle {
															id: prevCloseBtn
															Layout.alignment: Qt.AlignRight
															anchors.margins: 5
															color: prevNotCloseHover.hovered? Colors.dangerC : Colors.backgroundC
															border.color: Colors.dangerC
															border.width: 2
															radius: 6
															implicitWidth: 20
															implicitHeight: 20
															Text {
																id: prevCloseNot
																anchors.centerIn: parent
																text: "X"
																color: prevNotCloseHover.hovered? Colors.backgroundC : Colors.dangerC
															}
															MouseArea {
																anchors.fill: prevCloseBtn 
																onClicked: () => { root.previewNotifies = root.previewNotifies.filter(notification => notification !== modelData) }

															}
															
															HoverHandler {
																id: prevNotCloseHover
															}
														}
													}
													Text {
														color: Colors.foregroundC
														text: modelData.summary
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

				PopupWindow {
					id: networkMenu
					anchor.window: bar 
					grabFocus: true
					anchor.rect.x: parentWindow.width - width - 10
					anchor.rect.y: parentWindow.height + 10
					implicitWidth: 160
					implicitHeight: 400
					visible: false 
					color: "transparent"
					ScrollView {
						id: networkContent 
						anchors.fill: parent
						anchors.margins: 5
						clip: true
						contentHeight: networkContentColumn.height
						contentWidth: networkContentColumn.width
						ColumnLayout{
							id: networkContentColumn 
							anchors.centerIn: parent
							width: networkContent.availableWidth
							spacing: 5

							
							Bubble {
								id: noNetwork
								width: 160
								height: 40
								visible: networks.length === 0
								Text {
									anchors.centerIn: parent
									font.family: "Jetbrains Mono"
									font.pointSize: 8
									text: "No network available"
									color: Colors.shadowC
								}	
							}

							Repeater{
								model: networks //networks.length > 10 ? networks.slice(0, 10) : networks.length > 10 ? networks.slice(0, 10) : networks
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
										color: parent.deleteUnlocked ? Colors.dangerC :parent.network.connected ? Colors.connected : parent.network.stateChanging ? Colors.connecting: parent.deleteUnlocked ? Colors.dangerC : networkBubbleHoverHandler.hovered ? Colors.hoverC : Colors.backgroundC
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
											font.family: "Jetbrains Mono"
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
														networkMenu.visible = false;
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
					grabFocus: true
					anchor.rect.x: parentWindow.width - width - 62.5
					anchor.rect.y: parentWindow.height + 10
					implicitWidth: 160
    					implicitHeight: 400
					visible: false 
					color: "transparent"
					ScrollView {
						id: bltContent 
						anchors.fill: parent
						anchors.margins: 5
						clip: true
						contentHeight: bltContentColum.height
						contentWidth: bltContentColum.width
						ColumnLayout{
							id: bltContentColumn 
							anchors {
								horizontalCenter: parent.horizontalCenter
								verticalCenter: parent.verticalCenter
							}
							spacing: 5
							
							Bubble {
								id: noBltDevice
								width: 140
								height: 40
								visible: Bluetooth.devices.values.length === 0
								Text {
									anchors.centerIn: parent
									font.family: "Jetbrains Mono"
									font.pointSize: 7
									color: Colors.foregroundC
									text: "No blt device available"
								}	
							}
							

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
										color: parent.deleteUnlocked ? Colors.dangerC :parent.device.connected ? Colors.connected : parent.device.pairing ? Colors.connecting: parent.deleteUnlocked ? Colors.dangerC : bltBubbleHoverHandler.hovered ? Colors.hoverC : Colors.backgroundC
										Text {
											id: bltBubbleText
											anchors {
											    left: parent.left
											    right: parent.right
											    verticalCenter: parent.verticalCenter
											    leftMargin: 10
											    rightMargin: 10
											}
											color: Colors.foregroundC
											font.family: "Jetbrains Mono"
											text: bltDelegate.device.connected ? bltDelegate.device.name + " " + bltDelegate.device.battery * 100 + "%" || bltDelegate.device.deviceName: bltDelegate.device.name || bltDelegate.device.deviceName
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
					id: soundMenu
					anchor.window: bar 
					grabFocus: true
					anchor.rect.x: parentWindow.width - (soundContent.implicitWidth + 90) / 2
					anchor.rect.y: parentWindow.height + 10
					implicitWidth: soundContent.implicitWidth
    				implicitHeight: soundContent.implicitHeight + 10
					visible: false 
					color: "transparent"
					Rectangle {
						id: soundContent 
						color: "transparent"
						implicitHeight: Math.max(
							soundContentColumn.implicitHeight,
							volumeSliderBubble.implicitHeight
						) + 20
						implicitWidth: soundContentColumn.width + 30 + volumeSliderBubble.width

						Bubble {
							id: volumeSliderBubble
							anchors.verticalCenter: undefined
							anchors.top: parent.top
							anchors.left: parent.left
							anchors.margins: 10
							visible: sinks.length > 0
							width: volumeControl.implicitWidth + 20
							height: volumeControl.implicitHeight + 20
							implicitWidth: volumeControl.implicitWidth + 20
							implicitHeight: volumeControl.implicitHeight + 20
							Slider {
								id: volumeControl
								implicitHeight: sliderBackground.implicitHeight
								implicitWidth: sliderBackground.implicitWidth
								anchors.centerIn: parent
								background: Bubble {
									id: sliderBackground
									anchors.verticalCenter: undefined
									x: volumeControl.leftPadding
									y: volumeControl.topPadding + volumeControl.availableHeight / 2 - height / 2
									implicitWidth: 250
									implicitHeight: 20
									width: volumeControl.availableWidth
									height: implicitHeight
									
									Rectangle {
										width: volumeControl.visualPosition * parent.width
										height: parent.height
										color: Colors.connected
										border.color: Colors.shadowC
										border.width: 2
										radius: 6
									}
								}
								
								handle: Bubble {
									anchors.verticalCenter: undefined
									x: volumeControl.leftPadding + volumeControl.visualPosition * (volumeControl.availableWidth - width)
									y: volumeControl.topPadding + volumeControl.availableHeight / 2 - height / 2
									implicitWidth: 26
									implicitHeight: 26	
									color: volumeControl.pressed ? Colors.hoverC : Colors.backgroundC
								}
								
								onMoved: { Pipewire.preferredDefaultAudioSink.audio.volume = position; }
								
								Timer {
									interval: 100
									running: volumeControl.visible
									repeat: true
									onTriggered: {
										volumeControl.value = Pipewire.preferredDefaultAudioSink.audio.volume;
									}
								}
							}	
						}

						ColumnLayout{
							id: soundContentColumn 
							implicitWidth: soundBubble.width
							anchors {
								verticalCenter: parent.verticalCenter
								left: sinks.length > 0? volumeSliderBubble.right : undefined
								centerIn: sinks.length === 0? parent : undefined
								margins: 5
							}
							spacing: 5

							Bubble {
								id: noSoundDevice
								Layout.alignment: Qt.AlignCenter

								width: 160
								height: 40
								visible: sinks.length === 0
								Text {
									anchors.centerIn: parent
									font.family: "Jetbrains Mono"
									font.pointSize: 7
									color: Colors.foregroundC
									text: "No sound device available"
								}	
							}	
							

							Repeater{
								model: sinks.length > 10 ? sinks.slice(0,10) : sinks
								delegate: Item {
									id: soundDelegate
									required property var modelData
									property var sink: modelData
									BubbleButton {
										id: soundBubble
										Layout.alignment: Qt.AlignHCenter
										width: 125
										height: 40
										bg_color: soundDelegate.sink === Pipewire.preferredDefaultAudioSink ? Colors.connected : Colors.backgroundC
										label: soundDelegate.sink.nickname || soundDelegate.sink.description || soundDelegate.sink.name
										fontSize: 8
										fontColor: Colors.shadowC
										onClick: () => Pipewire.preferredDefaultAudioSink = sink;
									}
									implicitWidth: soundBubble.width
									implicitHeight: soundBubble.height

								}
							}
						}
							
					}
				}	
				

				PopupWindow {
					id: powerMenu 
					grabFocus: true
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
									{text: "Logout    󰍃", func: () => {logoutProc.running = true;}},
									{text: "Shut down 󰐥", func: () => {powerOffProc.running = true;}},
									{text: "Reboot    󰜉", func: () => {rebootProc.running = true;}},
									{text: "Lock      󰌾", func: () => {lockProc.running = true;}},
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
										implicitWidth: 100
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
											color: Colors.foregroundC
											font.family: "Jetbrains Mono"
											font.pointSize: 8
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

	Timer {
		interval: 1000
		running: true
		repeat: true
		onTriggered: root.updateCalendar();
	}
	
	// Sound
	Timer {
		interval: 1000
		running: true
		repeat: true
		onTriggered: root.updateSinks();
	}	
	
	// Bluetooth 
	Timer {
		id: bltTimer
		interval: 1000
		running: true
		repeat: true
		onTriggered: () => {
			if (!Bluetooth.defaultAdapter.enabled)
			{
				root.bltDevices = {};
				bltState = "󰂲";
			}
			else
			{
				if (!Bluetooth.defaultAdapter.discovering) Bluetooth.defaultAdapter.discovering = true;
				if (!Bluetooth.defaultAdapter.discoverable) Bluetooth.defaultAdapter.discoverable = true;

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
	
	NotificationServer {
		id: notificationServer
		
		onNotification: notification => {
			notification.tracked = true;
			root.notifications.push(notification);
			root.previewNotifies = [...root.previewNotifies, notification]
			if (!root.dnd) { notificationSound.play(); }
		}

		Component.onCompleted: {
			console.log("NotificationServer initialized")
		}
	}
	
	PwObjectTracker {
		id: sinkTracker
		objects: sinks
	}	
	
	PolkitAgent {
		id: polkit
	}
	SoundEffect {
	    id: notificationSound

	    source: "file:///home/lars/.config/quickshell/notification.wav"
	    volume: 0.5
	}
}
