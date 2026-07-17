/*
 * Fedora Media Writer
 * Copyright (C) 2021-2022 Evžen Gasta <evzen.ml@seznam.cz>
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License
 * as published by the Free Software Foundation; either version 2
 * of the License, or (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.
 */

import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: mainWindow
    visible: true
    background: Rectangle {
        color: Qt.platform.os === "windows" && stackView.currentItem
            ? stackView.currentItem.palette.window
            : mainWindow.palette.window
    }
    minimumWidth: Math.max(640, units.gridUnit * 32)
    maximumWidth: Math.max(640, units.gridUnit * 32)
    minimumHeight: Math.max(480, units.gridUnit * 25)
    maximumHeight: Math.max(480, units.gridUnit * 25)

    property int selectedPage: Units.Page.MainPage
    property int selectedVersion: Units.Source.Product
    property int selectedOption: Units.MainSelect.Download
    property bool eraseVariant: false
    property bool mnemonicModifierPressed: mnemonicFilter.mnemonicModifierPressed

    // Whether any modal dialog is currently open; the mnemonics of the page
    // below it are suspended while one is, so only its own shortcuts react
    readonly property bool modalOpen: aboutDialog.visible || cancelDialog.visible || deviceWarningDialog.visible

    // Returns the index of the first case-insensitive occurrence of the key
    // letter outside markup tags, or -1 when the letter is not part of the
    // label. Characters are compared one by one, because lowercasing the
    // whole text first could change its length and shift the result, as it
    // happens for letters such as "İ".
    function mnemonicIndex(text, key) {
        if (key.length !== 1)
            return -1
        var needle = key.toLowerCase()
        var inTag = false
        for (var i = 0; i < text.length; ++i) {
            var letter = text.charAt(i)
            if (letter === "<") {
                inTag = true
                continue
            }
            if (letter === ">") {
                inTag = false
                continue
            }
            if (!inTag && letter.toLowerCase() === needle)
                return i
        }
        return -1
    }

    // Underlines the mnemonic key letter in the label while the mnemonic
    // modifier is held. The key letter is deliberately kept out of the
    // translatable string: the first case-insensitive occurrence outside
    // markup tags is underlined and the label is left untouched when the
    // letter is not present, so no translation can ever be broken by this.
    function mnemonic(text, key) {
        if (!mnemonicModifierPressed)
            return text
        var pos = mnemonicIndex(text, key)
        if (pos === -1)
            return text
        return text.slice(0, pos) + "<u>" + text.charAt(pos) + "</u>" + text.slice(pos + 1)
    }
    
    StackView {
        id: stackView
        initialItem: "MainPage.qml"

        anchors {
            fill: parent
            margins: units.gridUnit * 2
        }

        pushEnter: Transition {
            XAnimator {
                from: mainWindow.width
                to: 0
                duration: 250
            }
        }
        pushExit: Transition {
            XAnimator {
                from: 0
                to: -mainWindow.width
                duration: 250
            }
        }
        popEnter: Transition {
            XAnimator {
                from: -mainWindow.width
                to: 0
                duration: 250
            }
        }
        popExit: Transition {
            XAnimator {
                from: 0
                to: mainWindow.width
                duration: 250
            }
        }
        
        states: [
            State {
                name: "mainPage"
                when: selectedPage == Units.Page.MainPage
                PropertyChanges { 
                    target: mainWindow
                    title: qsTr("Fedora Media Writer") 
                }

                StateChangeScript {
                    script: {
                        //reset of source on versionPage
                        selectedOption = Units.MainSelect.Download
                        releases.filterSource = 0
                        if (stackView.depth > 1)  {
                            while (stackView.depth != 1) {
                                stackView.pop()
                            }
                        }
                    }
                }
            },
            State {
                name: "versionPage"
                when: selectedPage == Units.Page.VersionPage
                PropertyChanges { target: mainWindow; title: qsTr("Select Fedora Version") }
                StateChangeScript {
                    script: {
                        //state was pushing same page when returing from drivePage
                        if (stackView.depth <= 1)  
                            stackView.push("VersionPage.qml")
                    }
                }
            },
            State {
                name: "drivePage"
                when: selectedPage == Units.Page.DrivePage
                PropertyChanges { 
                    target: mainWindow
                    title: qsTr("Select Drive") 
                }
                StateChangeScript { 
                    script: { 
                        stackView.push("DrivePage.qml") 
                        eraseVariant = false
                    }
                }
            },
            State {
                name: "downloadPage"
                when: selectedPage == Units.Page.DownloadPage
                PropertyChanges {
                    target: mainWindow
                    title: releases.variant ? releases.variant.statusString : qsTr("Fedora Media Writer")
                }
                StateChangeScript {
                    script: { stackView.push("DownloadPage.qml") }
                }
            },
            State {
                name: "restorePage"
                when: selectedPage == Units.Page.RestorePage
                PropertyChanges {
                    target: mainWindow
                    title: qsTr("Restore")
                }
                StateChangeScript {
                    script: { stackView.push("RestorePage.qml") }
                }
            }
        ]
    }

    Units {
        id: units
    }
    
    AboutDialog {
        id: aboutDialog
    }
    
    CancelDialog {
        id: cancelDialog
    }

    DeviceWarningDialog {
        id: deviceWarningDialog
    }
}
