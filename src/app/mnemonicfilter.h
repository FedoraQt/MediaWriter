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

#ifndef MNEMONICFILTER_H
#define MNEMONICFILTER_H

#include <QHash>
#include <QObject>
#include <QSet>
#include <QString>

class MnemonicFilter : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool mnemonicModifierPressed READ mnemonicModifierPressed NOTIFY mnemonicModifierPressedChanged)

public:
    explicit MnemonicFilter(QObject *parent = nullptr);

    bool mnemonicModifierPressed() const;

    Q_INVOKABLE QString mnemonicKey(const QString &label) const;

signals:
    void mnemonicModifierPressedChanged();

protected:
    bool eventFilter(QObject *obj, QEvent *event) override;

private:
    bool m_mnemonicModifierPressed = false;

    // Displayed label -> source label, built from the installed translator so
    // if a translation is corrected, the letter assigned to its label survives.
    QHash<QString, QString> m_sources;

    // Labels whose missing mnemonic key has already been reported
    mutable QSet<QString> m_warned;
};

#endif // MNEMONICFILTER_H
