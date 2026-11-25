pragma Singleton
import Quickshell.Io
import QtQuick

QtObject {	
	property FileView jsonFile: FileView {
	  path: Qt.resolvedUrl("./config.json")
	  blockLoading: true
	}

	function loadConfig() {
		try {
			return JSON.parse(jsonFile.text() || "{}")
		} catch (e) {
			console.warn("Invalid config.json:", e)
			return {
				"background": "white",
				"shadow": "dark",
				"foreground": "dimgrey",
				"accent": "blue",
				"hover": "#AAAAAA",
				"positive": "#74A179",
				"neutral": "#7493a1",
				"negative": "#b33e3e"
			}
		}
	}

	readonly property var jsonData: loadConfig()
	
	//property bool isDark: jsonData.isDark || true
	property string backgroundC: jsonData.background || "white"
	property string foregroundC: jsonData.foreground || "dimgrey"
	property string shadowC: jsonData.shadow || "dark"
	property string accentC: jsonData.accent || "dark"
	property string hoverC: jsonData.hover || "#AAAAAA"
	property string connected: jsonData.positive || "#74A179"
	property string connecting: jsonData.neutral || "#7493A1"
	property string dangerC: jsonData.negative || "#B33E3E"
	
}
