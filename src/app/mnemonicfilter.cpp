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

#include "mnemonicfilter.h"

#include <QCoreApplication>
#include <QDebug>
#include <QEvent>
#include <QKeyEvent>
#include <QLocale>
#include <QStringList>

#include "mnemonicmap.h"

namespace
{

// Option is used to type special characters on macOS instead of acting as
// an accelerator modifier, so the mnemonics are bound to Ctrl there
#ifdef Q_OS_MACOS
constexpr Qt::Key modifierKey = Qt::Key_Control;
#else
constexpr Qt::Key modifierKey = Qt::Key_Alt;
#endif

}

MnemonicFilter::MnemonicFilter(QObject *parent)
    : QObject(parent)
{
    // Resolve the source label of every translated string through the
    // translator installed by main(), using the QML contexts from the POT file.
    const QHash<QString, QStringList> &contexts = mnemonicKeyContexts();
    QStringList sources = contexts.keys();
    sources.sort();

    for (const QString &source : sources) {
        const QByteArray sourceText = source.toUtf8();
        m_sources.insert(source, source);

        for (const QString &context : contexts.value(source)) {
            const QString translated = QCoreApplication::translate(context.toUtf8().constData(), sourceText.constData());
            if (!translated.isEmpty() && translated != source && !m_sources.contains(translated))
                m_sources.insert(translated, source);
        }
    }
}

bool MnemonicFilter::mnemonicModifierPressed() const
{
    return m_mnemonicModifierPressed;
}

QString MnemonicFilter::mnemonicKey(const QString &label) const
{
    const QString source = m_sources.value(label, label);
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
        const auto keyEntry = localeEntry->constFind(source);
        if (keyEntry != localeEntry->constEnd())
            return QString(*keyEntry);
    }

    // An empty key means the label was renamed in the QML sources without
    // regenerating the map, which deserves a complaint over a silent no-op
    if (!label.isEmpty() && !m_warned.contains(label)) {
        m_warned.insert(label);
        qWarning() << "No mnemonic key found for the label" << label;
    }
    return QString();
}

bool MnemonicFilter::eventFilter(QObject *obj, QEvent *event)
{
    const QEvent::Type type = event->type();
    if (type == QEvent::KeyPress) {
        auto *keyEvent = static_cast<QKeyEvent *>(event);
        if (keyEvent->key() == modifierKey && !m_mnemonicModifierPressed) {
            m_mnemonicModifierPressed = true;
            emit mnemonicModifierPressedChanged();
        }
    } else if (type == QEvent::KeyRelease) {
        auto *keyEvent = static_cast<QKeyEvent *>(event);
        if (keyEvent->key() == modifierKey && m_mnemonicModifierPressed) {
            m_mnemonicModifierPressed = false;
            emit mnemonicModifierPressedChanged();
        }
    } else if ((type == QEvent::WindowDeactivate || type == QEvent::ApplicationStateChange) && m_mnemonicModifierPressed) {
        // Switching away from the window (Alt+Tab and friends) swallows the
        // key release, so the pressed state would otherwise get stuck
        m_mnemonicModifierPressed = false;
        emit mnemonicModifierPressedChanged();
    }

    return QObject::eventFilter(obj, event);
}
