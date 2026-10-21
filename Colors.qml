pragma Singleton
import QtQuick

QtObject {
	property bool isDark: false 
	property string backgroundC: isDark ? "black": "white"
	property string foregroundC: isDark ? "white": "dimgrey"
	property string shadowC: isDark ? "white": "dark"
	//property string accentC: "peachpuff"
	property string accentC: shadowC
	property string hoverC: "#AAAAAA"
	property string connected: "#74A179"
	property string connecting: "#7493A1"
	property string deleteUnlocked: "#B33E3E"
}
