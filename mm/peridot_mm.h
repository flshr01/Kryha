/* SPDX-License-Identifier: GPL-2.0-only */
#ifndef PERIDOT_MM_H
#define PERIDOT_MM_H

#include <linux/percpu.h>

/* Keep the GKI vm_event_item indices and the normal vmstat output intact. */
struct peridot_mm_stats {
	unsigned long buddy_retry_ok_order0;
	unsigned long buddy_retry_fail_order0;
	unsigned long buddy_retry_ok_higher;
	unsigned long buddy_retry_fail_higher;
	unsigned long swap_write_unsupported;
	unsigned long swap_write_retry;
	unsigned long swap_bio_write_ok;
	unsigned long swap_bio_write_error;
	unsigned long swap_bio_read_error;
	unsigned long direct_reclaim;
	unsigned long direct_reclaim_over_120hz;
	unsigned long direct_reclaim_over_60hz;
	unsigned long direct_reclaim_over_50ms;
};

DECLARE_PER_CPU(struct peridot_mm_stats, peridot_mm);

/* Account only the immediate retry, before any HIGHATOMIC rescue. */
static inline void peridot_count_retry(unsigned int order, bool ok)
{
	if (!order) {
		if (ok)
			this_cpu_inc(peridot_mm.buddy_retry_ok_order0);
		else
			this_cpu_inc(peridot_mm.buddy_retry_fail_order0);
	} else {
		if (ok)
			this_cpu_inc(peridot_mm.buddy_retry_ok_higher);
		else
			this_cpu_inc(peridot_mm.buddy_retry_fail_higher);
	}
}

#endif /* PERIDOT_MM_H */
