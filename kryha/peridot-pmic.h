/* SPDX-License-Identifier: GPL-2.0-only */
/* Include only when preprocessing peridot-sm8635-overlay.dts.
 * The Cliffs board supplies PM8550VE_SID before expanding these macros.
 * Values for PM8550VS match the SM8635 DT bindings at ce470d9a23f5. */
#include <dt-bindings/iio/qcom,spmi-adc5-gen3-pm8550vx.h>
#ifndef PM8550VX_ADC5_GEN3_DIE_TEMP
#error "Expected parameterized PM8550VX binding from the pinned 6.12 port"
#endif
#define PM8550VS_C_ADC5_GEN3_DIE_TEMP PM8550VX_ADC5_GEN3_DIE_TEMP(2)
#define PM8550VS_D_ADC5_GEN3_DIE_TEMP PM8550VX_ADC5_GEN3_DIE_TEMP(3)
#define PM8550VS_E_ADC5_GEN3_DIE_TEMP PM8550VX_ADC5_GEN3_DIE_TEMP(4)
#define PM8550VS_G_ADC5_GEN3_DIE_TEMP PM8550VX_ADC5_GEN3_DIE_TEMP(6)
#define PM8550VE_ADC5_GEN3_DIE_TEMP   PM8550VX_ADC5_GEN3_DIE_TEMP(PM8550VE_SID)
