# 理想 CBW SAR ADC 测量说明

[返回 README](../readme.md) · [采样电路源图](../drawing/ideal-cbw.svg)

![4 位单端 CBW 采样电路](../drawing/ideal-cbw.png)

## 输入与转换

令 K = 2ᴺ，ΔV = Vref,p − Vref,n，q = ΔV / K。阵列从 MSB 到 LSB 排列，末尾为 C₀。Cᵢ = 2ⁱ⁻¹ Cᵤ（i ≥ 1），C₀ = Cᵤ，总电容为 K Cᵤ。

1. 采样时顶板接地，所有底板接 Vin。
2. 保持时顶板浮置，所有底板接 Vref,n，顶板电压为 Vref,n − Vin。
3. [逐次逼近模型](../models/abstractSarADC.m) 从 MSB 开始逐位试接 Vref,p。设 r 为接高参考的电容占总电容的比例，比较前 Vtop = Vref,n + r ΔV − Vin。Vtop ≤ 0 时保留当前位。C₀ 在转换时始终接 Vref,n。
4. [理想 DAC](../function/reconstructVoltage.m) 按 Vrec = Vref,n + Dq 重构。第一个跳变自然出现在 Vref,n + q。

[顶板图](../drawing/top-plate-waveform.png) 包含采样、保持和 N 次比较前的试探电压，横轴为阶段编号。4 位、0～1 V、Vin = 0.68 V 时，顶板电压依次为 0、−0.68、−0.18、0.07、−0.055、0.0075 V。输出为 1010，重构电压为 0.625 V。模型未引入噪声、失配、寄生或有限建立时间。

## 动态测试

[动态入口](../testbench/simulateDynamicTest.m) 使用 M = fftLen 个样本，输入频率为 toneBin × fs / M。选择与 M 互质、位于 0 和 M/2 之间的整数 toneBin。峰值幅度为 ΔV / 2 × 10^(levelDBFS / 20)。

[computeSNDR](../function/computeSNDR.m) 对原始输出码去均值，直接做相干 FFT。复谱除以 M 后取模平方，除直流和 Nyquist 外的单边功率乘 2。图中 dBFS 表示每个频点相对于满幅正弦功率 K² / 8 的功率。

- SNDR 的分母为除直流与基波外的总功率，包含谐波。
- SFDR 使用同一范围内的最大单个杂散功率，单位为 dBc。
- ENOB = (SNDR − 1.76 − levelDBFS) / 6.02，包含非满幅输入修正。

## 静态测试

[静态入口](../testbench/simulateStaticTest.m) 返回两套 [线性度结果](../function/computeLinearity.m)。DNL 对应内部码 1 到 K − 2，INL 对应跳变 1 到 K − 1。INL 从零开始累计 DNL，再减去端点连线。

| 字段 | 方法 | 默认最大绝对 DNL | 默认最大绝对 INL |
| --- | --- | ---: | ---: |
| `s.ramp` | Back-to-Back，0.01 LSB 步进 | 0 LSB | 0 LSB |
| `s.histogram` | 1% 过驱正弦，17 周期，2²⁰ 点 | 0.002988 LSB | 0.001549 LSB |

[传输曲线](../drawing/transfer-function.png) 使用 Ramp 扫描。步长小于 1 LSB，在 Vin − Vrec 下降处取相邻输入的中点作为跳变估计。相邻跳变电压之差除以 q 再减 1 得到 DNL。黑色虚线为连续参考 (Vin − Vref,n) / q。

[线性度图](../drawing/static-linearity.png) 使用正弦码密度法。设正弦中心为 B、峰值为 A，理想阈值 Tₖ = Vref,n + kq。累计概率为 F(Tₖ) = 1/2 + asin((Tₖ − B) / A) / π。相邻累计概率之差乘记录长度给出期望计数。内部码的实测计数除以期望计数再减 1 得到 DNL。有限样本下理想 ADC 也可能测得很小的非零偏差。

## CDAC 功耗

[功耗入口](../testbench/simulateCdacPower.m) 取 Vin[k] = Vref,n + (k + 0.5)q，每码采样一次。[能量计算](../function/computeCdacPower.m) 使用逐位判决还原底板状态。采样转保持时所有底板和浮置顶板同步平移，电容两端电压不变。

令 bⱼ 为切换后的底板电压，Δbⱼ 为该次变化，Cₜ 为总电容。

- ΔVtop = Σ Cⱼ Δbⱼ / Cₜ
- ΔQⱼ = Cⱼ (Δbⱼ − ΔVtop)
- Eᵢ = Σ bⱼ ΔQⱼ
- E[k] = Σ Eᵢ，P = fs × mean(E)

统计到最后一次试探为止，排除复位、下一次采样、比较器、逻辑与输入驱动功耗。只相差 LSB 的相邻偶数码和奇数码具有相同的试探序列和能量。默认全码扫描的平均能量为 6.816670 pJ，平均功耗为 68.166699 µW。

## 参考文献

1. McCreary and Gray, [All-MOS Charge Redistribution Analog-to-Digital Conversion Techniques—Part I](https://doi.org/10.1109/JSSC.1975.1050629), 1975, Section II.
2. Analog Devices, *Analog-Digital Conversion*, Chapter 5, *Testing Data Converters*, pp. 5.31–5.33, equations 5.16–5.18 and 5.22–5.23.
3. Saberi et al., [Analysis of Power Consumption and Linearity in Capacitive Digital-to-Analog Converters Used in Successive Approximation ADCs](https://doi.org/10.1109/TCSI.2011.2107214), 2011, Sections II-A and II-D.
