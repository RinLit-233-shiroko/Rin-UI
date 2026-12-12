import QtQuick 2.15
import QtQuick.Controls 2.15
import "../../themes"
import "../../components"

TextField {
    id: input
    property alias suggestions: input.model
    property var model: []
    property bool userInput: true
    property string textRole: ""
    property var filteredSuggestions: []
    property int maximumMenuHeight: 350
    property bool _completed: false
    Component.onCompleted: _completed = true
    signal suggestionChosen(string suggestion)

    function getFilteredSuggestions() {
        if (!suggestions)
            return [];

        let role = textRole || "text";  // 默认 role 为 "text"
        let res = [];

        if (suggestions instanceof ListModel) {
            for (let i = 0; i < suggestions.count; i++) {
                let item = suggestions.get(i);
                if (item[role] && item[role].toLowerCase().includes(input.text.toLowerCase()))
                    res.push(item[role]);
            }
        } else if (Array.isArray(suggestions)) {
            for (let i = 0; i < suggestions.length; i++) {
                let s = suggestions[i];
                if (typeof s === "string") {
                    if (s.toLowerCase().includes(input.text.toLowerCase()))
                        res.push(s);
                } else if (s && s[role]) {
                    if (s[role].toLowerCase().includes(input.text.toLowerCase()))
                        res.push(s[role]);
                }
            }
        }

        return res.length > 0 ? res : [qsTr("No results found")];
    }

    onTextChanged: {
        if (userInput && _completed) {
            filteredSuggestions = getFilteredSuggestions();
            suggestionsLoader.active = true;
            suggestionsLoader.item.suggestionList.currentIndex = -1;
            suggestionsLoader.item.open();
        }
    }

    onAccepted: {
        if (suggestionsLoader.item)
            suggestionsLoader.item.close();
    }

    Loader {
        id: suggestionsLoader
        active: false
        sourceComponent: Component {
            Popup {
                id: suggestionsPopup
                readonly property var suggestionList: filteredModel
                parent: input
                position: Position.None
                width: input.width
                y: input.height
                implicitWidth: 100
                implicitHeight: Math.min(filteredModel.contentHeight + 6, maximumMenuHeight)
                height: Math.min(implicitHeight, Math.max(0, (Overlay.overlay ? Overlay.overlay.height : implicitHeight + 16) - 16))
                padding: 0

                ListView {
                    id: filteredModel
                    model: input.filteredSuggestions
                    anchors.fill: parent
                    anchors.topMargin: 4
                    anchors.bottomMargin: 4
                    clip: true

                    ScrollBar.vertical: ScrollBar {
                        id: scrollBar
                        policy: ScrollBar.AsNeeded
                    }

                    delegate: ListViewDelegate {
                        width: parent.width
                        text: modelData
                        onClicked: {
                            input.userInput = false;
                            input.text = modelData;
                            input.userInput = true;
                            suggestionsPopup.close();
                            input.suggestionChosen(modelData);
                            accepted();
                        }
                    }
                }

                Keys.onPressed: event => {
                    if (!suggestionsPopup.visible)
                        return;
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        event.accepted = true;
                        if (filteredModel.currentIndex >= 0 && filteredModel.currentIndex < filteredModel.count) {
                            let selected = filteredModel.model[filteredModel.currentIndex];
                            input.userInput = false;
                            input.text = selected;
                            input.userInput = true;
                            suggestionsPopup.close();
                            suggestionChosen(selected);
                            accepted();
                        }
                    }
                }
            }
        }
    }

    Keys.onPressed: event => {
        let suggestionsPopup = suggestionsLoader.item;
        if (!suggestionsPopup)
            return;
        if (!suggestionsPopup.visible)
            return;
        let filteredModel = suggestionsPopup.suggestionList;

        if (event.key === Qt.Key_Down) {
            event.accepted = true;
            if (filteredModel.count > 0) {
                filteredModel.currentIndex = Math.min(filteredModel.currentIndex + 1, filteredModel.count - 1);
                // 临时标记不是用户输入，避免触发过滤
                userInput = false;
                text = filteredModel.model[filteredModel.currentIndex];  // 仅改变 text 不触发过滤
                userInput = true;
            }
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (filteredModel.currentIndex >= 0 && filteredModel.currentIndex < filteredModel.count) {
                let selected = filteredModel.model[filteredModel.currentIndex];
                userInput = false;
                text = selected;
                userInput = true;
                suggestionsPopup.close();
                suggestionChosen(selected);
                accepted();
            } else {
                accepted();
            }
            event.accepted = true;
        } else if (event.key === Qt.Key_Up) {
            event.accepted = true;
            if (filteredModel.count > 0) {
                filteredModel.currentIndex = Math.max(filteredModel.currentIndex - 1, 0);
                userInput = false;
                text = filteredModel.model[filteredModel.currentIndex];
                userInput = true;
            }
        }
    }
}
