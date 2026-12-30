/* SPDX-License-Identifier: GPL-2.0-only */
#ifndef _QCOM_PANEL_EVENT_STATE_H
#define _QCOM_PANEL_EVENT_STATE_H

#include <linux/soc/qcom/panel_event_notifier.h>

/* Built together with the Peridot notifier. Never exported by GKI. */
enum panel_event_notification_type
panel_event_notifier_get_state(enum panel_event_notifier_tag tag,
			       struct drm_panel *panel);
void panel_event_notifier_forget_panel(struct drm_panel *panel);

#endif
