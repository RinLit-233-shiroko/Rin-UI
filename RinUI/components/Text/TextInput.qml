import QtQuick 2.15
import Qt5Compat.GraphicalEffects
import QtQuick.Controls.Basic 2.15
import "../../themes"
import "../../components"


TextInput {
    id: root
    property int typography: Typography.Body
    selectByMouse: true

    color: Theme.currentTheme.colors.textColor
    selectionColor: Theme.currentTheme.colors.primaryColor

    // Menu
    Loader {
        id: contextMenuLoader
        active: false
        sourceComponent: Component {
            TextInputMenu { target: root; parent: root }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        propagateComposedEvents: true
        onPressed: (mouse) => {
            if (mouse.button === Qt.RightButton)
                openContextMenu(Qt.point(mouse.x, mouse.y))
            mouse.accepted = false
        }

        // 鼠标
        cursorShape: Qt.IBeamCursor
    }

    function openContextMenu(position) {
        contextMenuLoader.active = true
        contextMenuLoader.item.popup(root, position)
    }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Menu || (event.key === Qt.Key_F10 && (event.modifiers & Qt.ShiftModifier))) {
            openContextMenu(Qt.point(width / 2, height))
            event.accepted = true
        } else {
            event.accepted = false
        }
    }

    font.pixelSize: {
        switch (typography) {
            case Typography.Display: return Theme.currentTheme.typography.displaySize;
            case Typography.TitleLarge: return Theme.currentTheme.typography.titleLargeSize;
            case Typography.Title: return Theme.currentTheme.typography.titleSize;
            case Typography.Subtitle: return Theme.currentTheme.typography.subtitleSize;
            case Typography.Body: return Theme.currentTheme.typography.bodySize;
            case Typography.BodyStrong: return Theme.currentTheme.typography.bodyStrongSize;
            case Typography.BodyLarge: return Theme.currentTheme.typography.bodyLargeSize;
            case Typography.Caption: return Theme.currentTheme.typography.captionSize;
            default: return Theme.currentTheme.typography.bodySize;
        }
    }
}
