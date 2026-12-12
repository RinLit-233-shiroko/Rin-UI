import QtQuick 2.15
import QtQuick.Controls.Basic 2.15
import Qt5Compat.GraphicalEffects
import "../../themes"
import "../../components"


ComboBox {
    id: root

    // 属性 / Properties
    property real controlRadius: Theme.currentTheme.appearance.buttonRadius
    property string placeholderText: ""
    property int maximumHeight: 300
    readonly property var menu: popup
    property string headerText: ""

    implicitWidth: Math.max(contentItem.implicitWidth + 50, 60)
    // implicitHeight: contentItem.implicitHeight + 12

    padding: 0

    // accessibility
    FocusIndicator {
        Indicator {
            id: focusIndicator
            anchors.left: parent.left
            anchors.leftMargin: 2
            anchors.verticalCenter: parent.verticalCenter
        }
        anchors.margins: -1
        control: parent
    }


    // 背景 / Background //
    background: Rectangle {
        id: background
        anchors.fill: parent
        color: Theme.currentTheme.colors.controlColor
        radius: Theme.currentTheme.appearance.buttonRadius

        border.width: Theme.currentTheme.appearance.borderWidth  // 边框宽度 / Border Width
        border.color: Theme.currentTheme.colors.controlBorderColor

        // 仅裁切底部指示条；smooth:false 避免 HiDPI 下边缘发糊
        layer.enabled: true
        layer.smooth: false
        layer.mipmap: false
        layer.effect: OpacityMask {
            maskSource: Rectangle {
                width: background.width
                height: background.height
                radius: background.radius
            }
        }

        // 底部border
        Rectangle {
            id: indicator
            width: parent.width
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            height: Theme.currentTheme.appearance.borderWidth

            color: Theme.currentTheme.colors.controlBottomBorderColor
        }

        Behavior on color { ColorAnimation { duration: Utils.appearanceSpeed; easing.type: Easing.OutQuart } }
        opacity: flat && !hovered ? 0 : 1
    }

    // 指示器 / Indicator //
    indicator: ToolButton {
        id: dropIndicator
        flat: true
        width: 32
        height: 24
        focusPolicy: editable ? Qt.StrongFocus : Qt.NoFocus
        anchors.right: parent.right
        anchors.margins: 4
        anchors.verticalCenter: parent.verticalCenter
        icon.name: "ic_fluent_chevron_down_20_regular"
        size: 14
        color: Theme.currentTheme.colors.textSecondaryColor
        hoverable: editable

        onClicked: root.openPopup()
    }

    // 清空按钮（仅可编辑时显示，位于下拉图标左侧）
    ToolButton {
        id: clearButton
        flat: true
        width: 24
        height: 24
        focusPolicy: root.editable ? Qt.StrongFocus : Qt.NoFocus
        anchors.right: dropIndicator.left
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        icon.name: "ic_fluent_dismiss_20_regular"
        size: 14
        color: Theme.currentTheme.colors.textSecondaryColor
        hoverable: root.editable
        visible: root.editable && root.displayText.length > 0

        onClicked: {
            root.editText = ""
            root.currentIndex = -1
        }
    }


    contentItem: TextField {
        id: text
        anchors.fill: parent
        text: root.displayText
        editable: root.editable
        frameless: true
        placeholderText: root.placeholderText
        clearEnabled: false
    }

    function syncMenuCurrentIndex() {
        if (menu && menu.currentIndex !== root.currentIndex)
            menu.currentIndex = root.currentIndex
    }

    function ensurePopup() {
        return root.popup
    }

    function openPopup() {
        ensurePopup().open()
    }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return ||
                event.key === Qt.Key_Enter || event.key === Qt.Key_F4 ||
                (event.key === Qt.Key_Down && (event.modifiers & Qt.AltModifier))) {
            openPopup()
            event.accepted = true
            return
        }
        event.accepted = false
    }

    Keys.onReleased: (event) => {
        event.accepted = event.key === Qt.Key_Space || event.key === Qt.Key_Return ||
            event.key === Qt.Key_Enter || event.key === Qt.Key_F4 ||
            (event.key === Qt.Key_Down && (event.modifiers & Qt.AltModifier))
    }

    // Keep an already-open popup in sync when the ComboBox is changed externally.
    onCurrentIndexChanged: syncMenuCurrentIndex()

    // 弹出菜单 / Menu //
    popup: ContextMenu {
        property int indexBeforeActivation: -1
        parent: root
        minimumWidth: root.width
        maximumHeight: root.maximumHeight
        model: root.delegateModel
        textRole: root.textRole
        onContentActivating: indexBeforeActivation = root.currentIndex
        onContentActivated: {
            root.currentIndex = indexBeforeActivation
            root.syncMenuCurrentIndex()
        }

        // 每次打开时把高亮同步到当前选中项。
        // 不能依赖常驻绑定 currentIndex: root.currentIndex：
        // 点击/键盘会直接改写 ListView.currentIndex 从而打断该绑定，
        // 导致下次打开时弹出列表的高亮与 ComboBox.currentIndex 失步。
        // 注意：必须先同步索引再 relayout，否则定位会用过期索引计算（未选中时会错算成选中态布局）
        onAboutToShow: {
            root.syncMenuCurrentIndex()
            menu.relayout()
        }

        function handleItemSelected(index) {
            root.currentIndex = index
            root.activated(index)
            return true
        }
        onItemSelected: (index) => handleItemSelected(index)
    }

    // 动画
    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutQuart } }
    Behavior on implicitWidth { NumberAnimation { duration: 100; easing.type: Easing.InOutQuart } }


    // 状态变化
    states: [
        State {
        name: "disabled"
            when: !enabled
            PropertyChanges {  // 禁用时禁止改变属性
                target: root;
                opacity: 0.4
            }
        },
        State {
            name: "pressed"
            when: pressed
            PropertyChanges {
                target: root;
                opacity: 0.7
            }
            PropertyChanges {
                target: background;
                color: Theme.currentTheme.colors.controlTertiaryColor
            }
        },
        State {
            name: "hovered"
            when: hovered
            PropertyChanges {
                target: background;
                opacity: 1
                color: Theme.currentTheme.colors.controlSecondaryColor
            }
        }
    ]
}
