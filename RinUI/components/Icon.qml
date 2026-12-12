import QtQuick 2.15
import Qt5Compat.GraphicalEffects
import "../components"
import "../themes"
import "../utils"
// import "../assets/fonts/FluentSystemIcons-Index.js" as Icons


Item {
    id: root
    property string icon: ""  // 字体图标（如 "\uf103"）
    property alias name: root.icon  // 兼容
    property alias bold: text.font.bold  // 补充
    property alias weight: text.font.weight  // 补充alias
    property string source: ""  // 图片路径（如 "icons/image.png"）
    property alias color: text.color
    // property string fontSource: Qt.resolvedUrl("../assets/fonts/" + Theme.currentTheme.typography.fontIcon)
    // property string fontSource: Qt.resolvedUrl("../assets/fonts/FluentSystemIcons-Resizable.ttf")  // 字体图标路径

    property int size: 16  // 默认尺寸
    property bool enableColorOverlay: false  // 颜色覆盖层(用于 SVG 图标主题色适配)

    // 计算是否是字体图标
    property bool isUnicode: icon.length === 1  // 判断是否为单字符（字体图标通常是单个字符）
    property bool isFontIcon: source === ""  // 判断是否为字体图标
    property bool isSvg: source.toString().toLowerCase().endsWith(".svg")  // 判断是否为 SVG 图标

    // 匹配尺寸
    implicitWidth: size
    implicitHeight: size

    Text {
        id: text
        anchors.centerIn: parent

        // 主题切换动画
        Behavior on color {
            ColorAnimation {
                duration: 250
                easing.type: Easing.OutQuart
            }
        }
        // text: isFontIcon ? icon : ""  // 仅当 `icon` 是单字符时显示
        text: {
            if (!root.icon || root.icon.trim().length === 0) return ""
            if (root.isUnicode) return root.icon
            let codepoint = Utils.fontIconIndex[root.icon]
            return codepoint === undefined ? "" : String.fromCharCode(codepoint)
        }
        font.family: Utils.iconFontFamily
        font.pixelSize: size
        lineHeight: size
    }

    Image {
        id: iconImage
        anchors.centerIn: parent
        source: root.source  // 仅当 `icon` 不是字体图标时加载图片
        width: size
        height: size
        mipmap: true
        fillMode: Image.PreserveAspectFit  // 适配图片大小
        visible: !isSvg || !enableColorOverlay  // 启用颜色覆盖时使用 ColorOverlay 显示
    }

    // SVG 图标颜色覆盖层,使 SVG 图标适配主题颜色
    Loader {
        anchors.fill: iconImage
        active: root.isSvg && root.enableColorOverlay
        sourceComponent: Component {
            ColorOverlay {
                source: iconImage
                color: root.color
            }
        }
    }
}
