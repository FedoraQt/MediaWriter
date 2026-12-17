/*
 * Fedora Media Writer
 * Copyright (C) 2026 Akashdeep Dhar <akashdeep.dhar@gmail.com>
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

    property bool shortcutActive: true
    property var target: null

    // Option is used to type special characters on macOS instead of acting
    // as an accelerator modifier, hence Ctrl there and Alt everywhere else
    readonly property string modifierName: Qt.platform.os === "osx" ? "Ctrl" : "Alt"

    readonly property string effectiveKey: mnemonicFilter.mnemonicKey(mnemonicSource)

    // A key letter that is not part of the displayed label would enable an
    // invisible shortcut, so a label without its letter has none at all
    readonly property bool keyVisible: mainWindow.mnemonicIndex(mnemonicText, effectiveKey) !== -1

    readonly property string shortcutSequence: {
        if (effectiveKey.length !== 1 || !keyVisible)
            return ""
        return modifierName + "+" + effectiveKey.toUpperCase()
    }
    readonly property string displayText: mainWindow.mnemonic(mnemonicText, effectiveKey)

    // Item.visible is a local property, so a control whose page or layout is
    // hidden still reports it as true. Whether a shortcut may react is
    // therefore decided by walking the visual parent chain: the control and
    // every ancestor have to be visible, and a control that lives in a page
    // only reacts while that page is the one shown by the stack view and no
    // modal dialog is open over it. The controls of a dialog are not bound
    // to a page, so their own visibility is what gates them.
    readonly property bool scopeActive: {
        var item = handler.target
        var pageActive = true
        while (item) {
            if (!item.visible)
                return false
            if (typeof item.mnemonicPageActive !== "undefined")
                pageActive = item.mnemonicPageActive
            item = item.parent
        }
        return pageActive
    }

    Shortcut {
        sequence: handler.shortcutSequence
        enabled: handler.shortcutSequence !== ""
                 && handler.shortcutActive
                 && handler.scopeActive
                 && handler.target
                 && handler.target.enabled
        onActivated: handler.target.mnemonicActivated()
    }
}
