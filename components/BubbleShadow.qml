import Quickshell
import QtQuick
import QtQuick.Effects
import "../"

RectangularShadow {
	id: root
	required property Item object
	z: -1
	anchors.fill: object 
	visible: object.visible
	offset.x: 2
	offset.y: 2
	blur: 0
	radius: object.radius
	color: Colors.shadowC
}

