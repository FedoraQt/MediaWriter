/*
 * Fedora Media Writer
 * Copyright (C) 2024 Jan Grulich <jgrulich@redhat.com>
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
import QtQuick.Controls as QQC2
import QtQuick.Layouts

QQC2.Page {
    id: page

    default property alias content: layout.children

    property alias imageSource: image.source

    property alias text: heading.text
    property alias textLevel: heading.level

    property alias layoutSpacing: layout.spacing

    // Button.Text
    property alias previousButtonText: prevButton.mnemonicText
    property alias nextButtonText: nextButton.mnemonicText

    // Button.Visible
    property alias previousButtonVisible: prevButton.visible
    property alias nextButtonVisible: nextButton.visible

    // Button.Enabled
    property alias previousButtonEnabled: prevButton.enabled
    property alias nextButtonEnabled: nextButton.enabled

    // Button.Clicked
    signal previousButtonClicked()
    signal nextButtonClicked()

    // Whether the mnemonics of this page may react to their shortcuts: this
    // page must be the one currently shown by the stack view and no modal
    // dialog may be open over it
    readonly property bool mnemonicPageActive: stackView.currentItem === page && !mainWindow.modalOpen

    ColumnLayout {
        id: mainLayout
        anchors.fill: parent
        spacing: units.gridUnit

        Image {
            id: image
            Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.maximumWidth: 280
            Layout.maximumHeight: 210
            source: ""
            fillMode: Image.PreserveAspectFit
            sourceSize.width: parent.width
            sourceSize.height: parent.height
            smooth: true
            antialiasing: true
            visible: source != ""
        }

        Heading {
            id: heading
            Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
            Layout.preferredWidth: mainLayout.width
            horizontalAlignment: Text.AlignHCenter
            level: 5
            maximumLineCount: 2
            visible: text
            wrapMode:Text.WordWrap
        }

        ColumnLayout {
            id: layout
            Layout.alignment: Qt.AlignTop
            Layout.fillHeight: true
            Layout.fillWidth: true
            Layout.leftMargin: units.gridUnit * 4
            Layout.rightMargin: units.gridUnit * 4
        }

        RowLayout {
            id: buttonRow

            Layout.alignment: Qt.AlignBottom

            MnemonicButton {
                id: prevButton
                mnemonicText: qsTr("Previous")
                onClicked: previousButtonClicked()
            }

            Item {
                Layout.fillWidth: true
            }

            MnemonicButton {
                id: nextButton
                mnemonicText: qsTr("Next")
                onClicked: nextButtonClicked()
            }
        }
    }
}
