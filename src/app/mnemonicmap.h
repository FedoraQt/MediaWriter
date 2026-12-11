/*
 * Fedora Media Writer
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

#ifndef MNEMONICMAP_H
#define MNEMONICMAP_H

#include <QChar>
#include <QHash>
#include <QString>

// Mnemonic key lookup table generated from the PO translations by
// po/generate-mnemonic-keys.py. The outer key is the locale name as reported
// by QLocale::system().name() or its language code, the inner key is the
// translated label.
const QHash<QString, QHash<QString, QChar>> &mnemonicKeyMap();

#endif // MNEMONICMAP_H
