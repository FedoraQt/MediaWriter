/*
 * Fedora Media Writer
 * Copyright (C) 2024 Jan Grulich <jgrulich@redhat.com>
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

Item {
    id: handler

    // Translated label without any mnemonic markup, e.g. qsTr("Close")
    property string mnemonicText: ""

    // Label used to look the mnemonic key up; only differs from mnemonicText
    // when the displayed text contains arguments filled in with .arg()
    property string mnemonicSource: mnemonicText

    // Explicit mnemonic key override; when empty, the key is resolved from
    // the generated per-locale map for mnemonicSource
    property string mnemonicKey: ""

    property bool shortcutActive: true
    property var target: null

    readonly property string effectiveKey: mnemonicKey !== "" ? mnemonicKey : mnemonicFilter.mnemonicKey(mnemonicSource)
    readonly property string shortcutSequence: effectiveKey.length === 1 ? "Alt+" + effectiveKey.toUpperCase() : ""
    readonly property string displayText: mainWindow.mnemonic(mnemonicText, effectiveKey)

    Shortcut {
        sequence: handler.shortcutSequence
        enabled: handler.shortcutSequence !== ""
                 && handler.shortcutActive
                 && handler.target
                 && handler.target.visible
                 && handler.target.enabled
        onActivated: handler.target.mnemonicActivated()
    }
}
