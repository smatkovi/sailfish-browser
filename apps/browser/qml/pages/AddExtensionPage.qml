/****************************************************************************
**
** Copyright (c) 2026 Sebastian Matkovich
**
****************************************************************************/

/* This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this file,
 * You can obtain one at http://mozilla.org/MPL/2.0/. */

import QtQuick 2.0
import Sailfish.Silica 1.0
import SailfishNext153.WebEngine 1.0

// Gegenstueck zu EmbedLiteAddonsHandler: "search" fragt die oeffentliche
// addons.mozilla.org-API ab, "installFromURL" nimmt die Datei-URL aus dem
// Ergebnis entgegen.
Page {
    id: page

    property bool searching
    property string failedUrl

    function search() {
        var query = searchField.text.trim()
        if (!query) {
            resultsModel.clear()
            return
        }
        page.failedUrl = ""
        page.searching = true
        WebEngine.notifyObservers("embedui:addons", { msg: "search", query: query })
    }

    Component.onCompleted: WebEngine.addObserver("embed:addons")

    ListModel { id: resultsModel }

    SilicaListView {
        id: listView

        anchors.fill: parent
        model: resultsModel
        currentIndex: -1

        header: Column {
            width: listView.width

            PageHeader {
                //% "Add extension"
                title: qsTrId("sailfish_browser-he-add_extension")
            }

            SearchField {
                id: searchField

                width: parent.width
                //% "Search addons.mozilla.org"
                placeholderText: qsTrId("sailfish_browser-ph-search_addons")
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                EnterKey.iconSource: "image://theme/icon-m-enter-accept"
                EnterKey.onClicked: {
                    focus = false
                    page.search()
                }
            }
        }

        delegate: ListItem {
            id: item

            contentHeight: row.height + Theme.paddingMedium * 2
            enabled: !page.searching

            onClicked: {
                page.failedUrl = ""
                WebEngine.notifyObservers("embedui:addons",
                                          { msg: "installFromURL", url: model.url })
                pageStack.pop()
            }

            Row {
                id: row

                x: Theme.horizontalPageMargin
                y: Theme.paddingMedium
                width: parent.width - Theme.horizontalPageMargin * 2
                spacing: Theme.paddingMedium

                Image {
                    id: icon

                    width: Theme.iconSizeMedium
                    height: width
                    sourceSize.width: width
                    sourceSize.height: width
                    fillMode: Image.PreserveAspectFit
                    source: model.iconURL ? model.iconURL
                                          : "image://theme/icon-m-browser-extensions"
                    onStatusChanged: {
                        if (status === Image.Error) {
                            source = "image://theme/icon-m-browser-extensions"
                        }
                    }
                }

                Column {
                    width: parent.width - icon.width - parent.spacing

                    Label {
                        width: parent.width
                        text: model.name
                        truncationMode: TruncationMode.Fade
                        color: item.highlighted ? Theme.highlightColor : Theme.primaryColor
                    }

                    Label {
                        width: parent.width
                        text: model.summary
                        visible: !!text
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        font.pixelSize: Theme.fontSizeExtraSmall
                        color: item.highlighted ? Theme.secondaryHighlightColor
                                                : Theme.secondaryColor
                    }

                    Label {
                        width: parent.width
                        //: %1 is the number of users, %2 the average rating
                        //% "%1 users · %2★"
                        text: qsTrId("sailfish_browser-la-extension_users_rating")
                              .arg(model.users).arg(model.rating.toFixed(1))
                        visible: model.users > 0
                        font.pixelSize: Theme.fontSizeExtraSmall
                        color: item.highlighted ? Theme.secondaryHighlightColor
                                                : Theme.secondaryColor
                    }
                }
            }
        }

        ViewPlaceholder {
            enabled: !page.searching && resultsModel.count === 0
            text: page.failedUrl
                  //% "Installation failed"
                  ? qsTrId("sailfish_browser-la-extension_install_failed")
                    //% "Search for an extension by name"
                  : qsTrId("sailfish_browser-la-search_for_extension")
            //% "Extensions come from addons.mozilla.org and are installed directly"
            hintText: qsTrId("sailfish_browser-la-search_for_extension_hint")
        }

        VerticalScrollDecorator {}
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.searching
    }

    Connections {
        target: WebEngine
        onRecvObserve: {
            if (message !== "embed:addons") {
                return
            }
            if (data.msg === "searchResults") {
                page.searching = false
                resultsModel.clear()
                for (var i = 0; i < data.addons.length; ++i) {
                    resultsModel.append(data.addons[i])
                }
            } else if (data.msg === "installFailed") {
                page.failedUrl = data.url
            }
        }
    }
}
