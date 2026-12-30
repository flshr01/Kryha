// SPDX-License-Identifier: GPL-2.0-only
/*
 * Copyright (c) 2011, 2014-2016, 2018, 2020-2021, The Linux Foundation. All rights reserved.
 * Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
 */

/*
 * Peridot 6.12 diagnostic port. The Cliffs DT has a GICv3 distributor but
 * no separate show-resume-irqs platform device. Never restore interrupt
 * state here. The irqchip driver owns it. Only sample on explicit request.
 */
#include <linux/bitops.h>
#include <linux/sizes.h>
#include <linux/cpu.h>
#include <linux/cpuidle.h>
#include <linux/io.h>
#include <linux/irqchip/arm-gic-v3.h>
#include <linux/module.h>
#include <linux/of_address.h>
#include <linux/syscore_ops.h>
#include <trace/hooks/cpuidle_psci.h>

static void __iomem *base;
static int debug_mask;
module_param(debug_mask, int, 0664);
MODULE_PARM_DESC(debug_mask, "Report pending enabled SPIs on resume (default off)");

static void msm_show_resume_irqs(void)
{
	unsigned int i, nr;
	u32 pending, enabled;

	if (!READ_ONCE(debug_mask))
		return;

	nr = min_t(unsigned int, GICD_TYPER_SPIS(readl_relaxed(base + GICD_TYPER)), 1020);
	for (i = 32; i < nr; i += 32) {
		enabled = readl_relaxed(base + GICD_ISENABLER + i / 8);
		pending = readl_relaxed(base + GICD_ISPENDR + i / 8) & enabled;
		while (pending) {
			unsigned int irq = i + __ffs(pending);

			if (irq < nr)
				pr_info("msm_show_resume_irqs: HWIRQ %u\n", irq);
			pending &= pending - 1;
		}
	}
}

static atomic_t cpus_in_s2idle = ATOMIC_INIT(0);

static void gic_s2idle_enter(void *unused, struct cpuidle_device *dev, bool s2idle)
{
	if (s2idle)
		atomic_inc(&cpus_in_s2idle);
}

static void gic_s2idle_exit(void *unused, struct cpuidle_device *dev, bool s2idle)
{
	if (s2idle && atomic_dec_return(&cpus_in_s2idle) == num_online_cpus() - 1)
		msm_show_resume_irqs();
}

static struct syscore_ops gic_syscore_ops = {
	.resume = msm_show_resume_irqs,
};

static int __init msm_show_resume_init(void)
{
	struct device_node *np;
	struct resource dist;
	int ret;

	if (!of_machine_is_compatible("qcom,cliffs"))
		return -ENODEV;
	np = of_find_compatible_node(NULL, NULL, "arm,gic-v3");
	if (!np)
		return -ENODEV;
	if (!of_device_is_available(np) || !of_property_read_bool(np, "interrupt-controller")) {
		of_node_put(np);
		return -ENODEV;
	}
	ret = of_address_to_resource(np, 0, &dist);
	of_node_put(np);
	if (ret)
		return ret;
	if (resource_size(&dist) < SZ_4K)
		return -EINVAL;
	base = ioremap(dist.start, SZ_4K);
	if (!base)
		return -ENOMEM;

	ret = register_trace_prio_android_vh_cpuidle_psci_enter(gic_s2idle_enter, NULL, INT_MAX);
	if (ret)
		goto unmap;
	ret = register_trace_prio_android_vh_cpuidle_psci_exit(gic_s2idle_exit, NULL, INT_MAX);
	if (ret)
		goto unregister_enter;
	register_syscore_ops(&gic_syscore_ops);
	pr_info("msm_show_resume_irq: Cliffs GICv3 read-only diagnostics ready\n");
	return 0;

unregister_enter:
	unregister_trace_android_vh_cpuidle_psci_enter(gic_s2idle_enter, NULL);
	tracepoint_synchronize_unregister();
unmap:
	iounmap(base);
	return ret;
}

static void __exit msm_show_resume_exit(void)
{
	unregister_syscore_ops(&gic_syscore_ops);
	unregister_trace_android_vh_cpuidle_psci_exit(gic_s2idle_exit, NULL);
	unregister_trace_android_vh_cpuidle_psci_enter(gic_s2idle_enter, NULL);
	tracepoint_synchronize_unregister();
	iounmap(base);
}

module_init(msm_show_resume_init);
module_exit(msm_show_resume_exit);
MODULE_DESCRIPTION("Peridot GICv3 resume IRQ diagnostics");
MODULE_LICENSE("GPL");
