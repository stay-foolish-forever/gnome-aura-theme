// Copyright (C) 2023 Jan Grulich <jgrulich@redhat.com>
// Copyright (C) 2023 The Qt Company Ltd.
// SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only
// Modified in 2026 by GNOME Aura Theme contributors for the Aura decoration plugin.

#include <QtWaylandClient/private/qwaylanddecorationplugin_p.h>

#include "qwaylandauradecoration_p.h"

QT_BEGIN_NAMESPACE

using namespace Qt::StringLiterals;

namespace QtWaylandClient {

class QWaylandAuraDecorationPlugin : public QWaylandDecorationPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QWaylandDecorationFactoryInterface_iid FILE "aura.json")
public:
    QWaylandAbstractDecoration *create(const QString &key, const QStringList &params) override;
};

QWaylandAbstractDecoration *QWaylandAuraDecorationPlugin::create(const QString &key, const QStringList &params)
{
    Q_UNUSED(params);
    if (!key.compare("aura"_L1, Qt::CaseInsensitive))
        return new QWaylandAuraDecoration();
    return nullptr;
}

}

QT_END_NAMESPACE

#include "main.moc"
