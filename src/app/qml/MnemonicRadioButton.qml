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
import QtQuick.Controls as QQC2

QQC2.RadioButton {
    id: control

    property alias mnemonicText: handler.mnemonicText
    property alias mnemonicSource: handler.mnemonicSource
    property alias shortcutActive: handler.shortcutActive

    signal mnemonicActivated()

    text: handler.displayText
    // The underlined label would leak its markup into the accessible name
    Accessible.name: handler.mnemonicText
    onMnemonicActivated: control.click()

    MnemonicHandler {
        id: handler
        target: control
    }
}
