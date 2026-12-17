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
import QtQuick.Layouts

Page {
    id: mainPage

    imageSource: "qrc:/mainPageImage"
    text: qsTr("Select Image Source")

    readonly property string restoreLabel: drives.restoreableDrives.length === 1
        ? qsTr("Restore <b>%1</b>")
        : qsTr("Restore a USB drive (%1 available)")

    MnemonicRadioButton {
        checked: selectedOption == Units.MainSelect.Download
        mnemonicText: qsTr("Download automatically")
        onClicked: {
            selectedOption = Units.MainSelect.Download
        }
    }

    MnemonicRadioButton {
        mnemonicText: qsTr("Select .iso file")
        onClicked: {
            selectedOption = Units.MainSelect.Write
            releases.selectLocalFile("")
        }
    }

    MnemonicRadioButton {
        visible: drives.restoreableDrives.length > 0
        mnemonicText: drives.restoreableDrives.length === 1 ? restoreLabel.arg(drives.restoreableDrives[0].name) : restoreLabel.arg(drives.restoreableDrives.length)
        mnemonicSource: restoreLabel
        onClicked: {
            selectedOption = Units.MainSelect.Restore
        }
    }

    // HACK: enforces all the items above to move up and make smaller
    // space between the image and the heading
    Item {
        Layout.fillHeight: true
    }

    previousButtonText: qsTr("About")

    onPreviousButtonClicked: {
        aboutDialog.open()
    }

    onNextButtonClicked: {
        if (selectedOption == Units.MainSelect.Write) {
            if (releases.localFile.iso)
                releases.selectLocalFile()
            selectedPage = Units.Page.DrivePage
        } else if (selectedOption == Units.MainSelect.Restore)
            selectedPage = Units.Page.RestorePage
        else
            selectedPage = Units.Page.VersionPage
    }
}
