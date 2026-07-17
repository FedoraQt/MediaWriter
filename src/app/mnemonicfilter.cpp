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

#include "mnemonicfilter.h"

#include <QKeyEvent>
#include <QLocale>
#include <QStringList>

#include "mnemonicmap.h"

MnemonicFilter::MnemonicFilter(QObject *parent)
    : QObject(parent)
{
}

bool MnemonicFilter::altPressed() const
{
    return m_altPressed;
}

QString MnemonicFilter::mnemonicKey(const QString &label) const
{
    const QHash<QString, QHash<QString, QChar>> &map = mnemonicKeyMap();
    const QLocale locale = QLocale::system();
    const QStringList candidates = {
        locale.name(),
        locale.name().section(QLatin1Char('_'), 0, 0),
        QStringLiteral("en"),
    };

    for (const QString &candidate : candidates) {
        const auto localeEntry = map.constFind(candidate);
        if (localeEntry == map.constEnd())
            continue;
        const auto keyEntry = localeEntry->constFind(label);
        if (keyEntry != localeEntry->constEnd())
            return QString(*keyEntry);
    }

    return QString();
}

bool MnemonicFilter::eventFilter(QObject *obj, QEvent *event)
{
    if (event->type() == QEvent::KeyPress) {
        auto *keyEvent = static_cast<QKeyEvent *>(event);
        if (keyEvent->key() == Qt::Key_Alt && !m_altPressed) {
            m_altPressed = true;
            emit altPressedChanged();
        }
    } else if (event->type() == QEvent::KeyRelease) {
        auto *keyEvent = static_cast<QKeyEvent *>(event);
        if (keyEvent->key() == Qt::Key_Alt && m_altPressed) {
            m_altPressed = false;
            emit altPressedChanged();
        }
    }

    return QObject::eventFilter(obj, event);
}
