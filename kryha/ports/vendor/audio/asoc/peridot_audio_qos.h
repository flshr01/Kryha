/* SPDX-License-Identifier: GPL-2.0-only */
/*
 * Peridot: coordinate the existing audio PM_QOS Vote with modular WALT.
 * Included by msm_common.c and by a separate test module that never ships.
 */
#ifndef PERIDOT_AUDIO_QOS_H
#define PERIDOT_AUDIO_QOS_H
#include <linux/arch_topology.h>
#include <linux/cpu.h>
#include <linux/cpumask.h>
#include <linux/mutex.h>
#include <linux/pm_qos.h>
#if !IS_REACHABLE(CONFIG_SCHED_WALT)
#error "This peridot configuration needs the WALT module"
#endif
#include <linux/sched/walt.h>

struct peridot_audio_state {
	struct dev_pm_qos_request req[2];
	bool registered[2];
	bool ready;
	bool reserved;
	unsigned int users;
	cpumask_t mask;
};

static struct peridot_audio_state audio_qos;
static DEFINE_MUTEX(audio_qos_lock);

/*
 * The first cluster in the peridot DT is CPUs 0 to 2.  The core_sibling
 * mask is package-wide on ARM64. Never reserve the package as a fallback.
 * The independent latency requests still cover at most two CPUs.
 */
static bool peridot_audio_cluster(const struct cpumask *mask)
{
	return cpumask_weight(mask) == 3 && cpumask_test_cpu(0, mask) &&
	       cpumask_test_cpu(1, mask) && cpumask_test_cpu(2, mask);
}

static void msm_audio_add_qos_request(void)
{
	unsigned int i;
	struct device *dev;
	int ret;

	mutex_lock(&audio_qos_lock);
	if (audio_qos.ready)
		goto out;
	for (i = 0; i < ARRAY_SIZE(audio_qos.req); i++) {
		if (i >= nr_cpu_ids || !cpu_possible(i))
			continue;
		dev = get_cpu_device(i);
		if (!dev)
			continue;
		ret = dev_pm_qos_add_request(dev, &audio_qos.req[i],
					    DEV_PM_QOS_RESUME_LATENCY,
					    PM_QOS_CPU_LATENCY_DEFAULT_VALUE);
		if (ret < 0)
			pr_warn_ratelimited("audio: latency request CPU%u: %d\n", i, ret);
		else
			audio_qos.registered[i] = true;
	}
	audio_qos.ready = true;
out:
	mutex_unlock(&audio_qos_lock);
}

static void peridot_audio_latency(s32 value)
{
	unsigned int i;
	int ret;

	for (i = 0; i < ARRAY_SIZE(audio_qos.req); i++) {
		if (!audio_qos.registered[i])
			continue;
		ret = dev_pm_qos_update_request(&audio_qos.req[i], value);
		if (ret < 0)
			pr_warn_ratelimited("audio: latency update CPU%u: %d\n", i, ret);
	}
}

/* The global WALT mask may already contain votes belonging to other clients.
 * Take and release our own reference exactly once, using the same snapshot.
 */
static void peridot_audio_reserve(void)
{
	int ret;

	if (audio_qos.reserved)
		return;
	cpumask_copy(&audio_qos.mask, topology_cluster_cpumask(0));
	if (!peridot_audio_cluster(&audio_qos.mask))
		return;
	ret = walt_set_cpus_taken(&audio_qos.mask);
	if (!ret)
		audio_qos.reserved = true;
	else
		pr_warn_ratelimited("audio: WALT vote failed: %d\n", ret);
}

static void peridot_audio_release(void)
{
	int ret;

	if (!audio_qos.reserved)
		return;
	ret = walt_unset_cpus_taken(&audio_qos.mask);
	if (!ret)
		audio_qos.reserved = false;
	else
		pr_warn_ratelimited("audio: WALT release failed: %d\n", ret);
}

static int peridot_audio_vote(unsigned int enable)
{
	int ret = 0;

	if (enable > 1)
		return -EINVAL;
	mutex_lock(&audio_qos_lock);
	if (!audio_qos.ready) {
		ret = -ENODEV;
	} else if (enable) {
		if (audio_qos.users == UINT_MAX) {
			ret = -EOVERFLOW;
			goto out;
		}
		if (!audio_qos.users++)
			peridot_audio_latency(MSM_LL_QOS_VALUE);
		peridot_audio_reserve();
	} else {
		if (audio_qos.users && !--audio_qos.users)
			peridot_audio_latency(PM_QOS_CPU_LATENCY_DEFAULT_VALUE);
		if (!audio_qos.users)
			peridot_audio_release();
	}
out:
	mutex_unlock(&audio_qos_lock);
	return ret;
}

static unsigned int peridot_audio_active(void)
{
	unsigned int active;

	mutex_lock(&audio_qos_lock);
	active = !!audio_qos.users;
	mutex_unlock(&audio_qos_lock);
	return active;
}

static void msm_audio_remove_qos_request(void)
{
	unsigned int i;

	mutex_lock(&audio_qos_lock);
	audio_qos.ready = false;
	audio_qos.users = 0;
	peridot_audio_release();
	for (i = 0; i < ARRAY_SIZE(audio_qos.req); i++) {
		if (!audio_qos.registered[i])
			continue;
		dev_pm_qos_remove_request(&audio_qos.req[i]);
		audio_qos.registered[i] = false;
	}
	mutex_unlock(&audio_qos_lock);
}
#endif
