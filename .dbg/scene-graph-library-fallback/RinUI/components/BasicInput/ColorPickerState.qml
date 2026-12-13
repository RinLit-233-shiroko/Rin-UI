import QtQuick 2.15

QtObject {
    id: state
    property color color: Qt.rgba(1, 0, 0, 1)
    property real hue: 0
    property real saturation: 1
    property real value: 1
    property real alpha: 1
    property bool ringMode: false
    property bool collapsed: true
    property bool moreVisible: false
    property bool colorSliderVisible: true
    property bool colorChannelInputVisible: true
    property bool hexInputVisible: true
    property bool alphaSliderVisible: true
    property bool alphaInputVisible: true
    property bool alphaEnabled: false
    property string colorName: getColorName(hue, saturation, value)

    onColorChanged: {
        let nextHue = color.hsvHue * 360;
        if (nextHue >= 0 && Math.abs(hue - nextHue) > 0.05)
            hue = nextHue;
        if (Math.abs(saturation - color.hsvSaturation) > 0.005)
            saturation = color.hsvSaturation;
        if (Math.abs(value - color.hsvValue) > 0.005)
            value = color.hsvValue;
        if (Math.abs(alpha - color.a) > 0.005)
            alpha = color.a;
    }

    function updateColor() {
        let nextColor = Qt.hsva(hue / 360, saturation, value, alpha);
        if (!Qt.colorEqual(color, nextColor))
            color = nextColor;
    }

    function getColorName(hue, saturation, value) {
        if (value < 0.1)
            return "Black";
        if (saturation < 0.08)
            return value > 0.9 ? "White" : "Gray";
        if (value > 0.8 && saturation < 0.45) {
            if (hue < 35)
                return "Light orange";
            if (hue < 65)
                return "Light yellow";
            if (hue < 140)
                return "Light green";
            if (hue < 205)
                return "Light turquoise";
            if (hue < 230)
                return "Sky blue";
            if (hue < 255)
                return "Light blue";
        }
        if (saturation < 0.45) {
            if (hue >= 255 && hue < 290)
                return "Lavender";
            if (hue >= 290 && hue < 345)
                return "Rose";
        }
        if (hue < 15 || hue >= 345)
            return "Red";
        if (hue < 35)
            return "Orange";
        if (hue < 50)
            return "Gold";
        if (hue < 70)
            return "Lime";
        if (hue < 140)
            return "Green";
        if (hue < 165)
            return "Teal";
        if (hue < 185)
            return "Aqua";
        if (hue < 205)
            return "Turquoise";
        if (hue < 255)
            return "Blue";
        if (hue < 290)
            return "Purple";
        return "Pink";
    }
}
