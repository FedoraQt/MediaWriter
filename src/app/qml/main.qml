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
    property bool altPressed: mnemonicFilter.altPressed

    // Underlines the mnemonic key letter in the label while Alt is held. The
    // key letter is deliberately kept out of the translatable string: the
    // first case-insensitive occurrence outside markup tags is underlined and
    // the label is left untouched when the letter is not present, so no
    // translation can ever be broken by this.
    function mnemonic(text, key) {
        if (altPressed && key.length === 1) {
            var lower = text.toLowerCase()
            var needle = key.toLowerCase()
            var pos = 0
            while (pos < lower.length) {
                var tag = lower.indexOf("<", pos)
                if (tag === -1)
                    tag = lower.length
                var hit = lower.indexOf(needle, pos)
                if (hit !== -1 && hit < tag)
                    return text.slice(0, hit) + "<u>" + text.charAt(hit) + "</u>" + text.slice(hit + 1)
                if (tag >= lower.length)
                    break
                var end = lower.indexOf(">", tag)
                if (end === -1)
                    break
                pos = end + 1
            }
        }
        return text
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
