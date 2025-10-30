# Multistate_models


## 一、多状态模型简介与总结

**在线学习资料**
1. [Chris Jackson 的 msm 官方文档 + 教程](https://chjackson.github.io/msm/) 
作者是 msm 包的开发者，资源最权威
2. [《Multi-State Models for the Analysis of Life History Data》](https://www.taylorfrancis.com/books/mono/10.1201/9781315119731/multistate-models-analysis-life-history-data-richard-cook-jerald-lawless)
首次全面阐述了多状态建模和分析，包括适用于多种生命史数据的参数化、非参数化和半参数化方法。书中不仅考虑了疾病-死亡、竞争风险和渐进过程等特殊模型，还讨论了更复杂的模型。本书基于健康研究中的随机试验和观察性队列研究数据，提供了理论发展和分析说明。其特点包括：讨论多状态模型的广泛应用；介绍连续和间歇性观察的生命史过程的方法；全面讨论条件独立的审查和观察过程；讨论具有随机效应的模型以及两个或多个多状态过程的联合模型；讨论并说明 R 中可用的多状态分析软件；目标读者包括从事多状态模型研究和应用的人员。[PDF版本](Multistate%20Analysis%20of%20Life%20Histories%20with%20R.pdf)

**推荐阅读**
* Jackson, C. H. (2011). *Multi-State Models for Panel Data: The msm Package for R*. JSS
* Van den Hout, A. et al. (2009). *Estimating life expectancy in health states*
* Izmirlian et al. (2000). *Life expectancy estimation using MSMs*
* Putter, Fiocco, Geskus (2007). Tutorial in biostatistics: competing risks and multi‐state models. Statistics in Medicine. https://doi.org/10.1002/sim.2712
* van den Hout (2016). Multi-State Survival Models for Interval-Censored Data.
* Chapman & Hall/CRC Monographs on Statistics and Applied Probability
---
在此不再介绍，可以参阅上述的参考文献，只记录一下本人的对这个模型的理解和部分问题的思考，并分享自己的一个应用的小实例。

你要明确你的**研究目标**是什么？
* 相对风险（如教育水平对死亡的影响）？
* 绝对概率（到 80 岁仍健康的概率）？
* 健康期望寿命（状态特定生存期望）？
* 模拟未来人口结构变化？
这决定你是否需要：
* **模型可解释性强**（如 Cox）
* **模型外推能力强**（如 Gompertz）
* **能做微观模拟**（如参数 Markov 模型）


---

## 二、多状态模型的五大核心设计/建模问题

| 序号  | 核心问题                                | 简要解释                                |
| --- | ----------------------------------- | ----------------------------------- |
| 1️⃣ | [**数据类型**（data type）](#1数据类型data-structure--observation-process)                 | 连续 vs 间歇观测；是否存在右删失、左截断等问题           |
| 2️⃣ | [**参数估计方法**（estimation method）](#2参数估计方法parametric--semi--nonparametric)       | 参数、半参数、非参数；频率学派 vs 贝叶斯；最大似然 vs EM   |
| 3️⃣ | [**状态定义**（state space definition）](#3状态空间的设计state-space-definition)    | 状态怎么分？是否有吸收状态？是否允许逆转？是否允许复发？        |
| 4️⃣ | [**协变量建模**（covariates specification）](#4协变量建模covariates-specification) | 协变量如何影响转移率？每条路径是否用不同协变量？交互项？        |
| 5️⃣ | [**时间尺度选择**（time scale）](#5时间尺度选择time-scale)              | 使用“历时时间” vs “年龄” vs “事件后时间”？是否时间齐性？ |

---

### 1.数据类型:Data Structure / Observation Process

| 类型              | 示例              | 建模影响                    |
| --------------- | --------------- | ----------------------- |
| **连续时间 + 完整路径** | 医疗记录中有准确的状态转移时间 | 可估计转移率 `Q`（如 `msm`）     |
| **间歇观察（面板）**    | 每2年记录一次状态       | 真实转移时间未知 → 半马尔科夫假设有用    |
| **右删失**         | 人未死亡但研究结束       | 常见于健康寿命研究，需要删失建模        |
| **左截断**         | 只观察已进入系统的人      | 生存偏差问题，需建模初始状态分布        |
| **误分类状态**       | 问卷状态可能有误        | 需要使用观测误差模型（如 `ematrix`） |

---

### 2.参数估计方法:Parametric / Semi / Nonparametric

| 方法类型      | 危险函数/转移率的形式                                |
| --------- | ------------------------------------------ |
| **参数方法**  | 你明确指定了函数形式，比如 Weibull、Gompertz、Exponential |
| **非参数方法** | 不指定函数形式，让数据自己“说话”                          |
| **半参数方法** | 只部分指定形式，例如 Cox 模型：基线危险函数非参数 + 危险比例部分参数化    |

---

#### 2.1 Parametric Methods（参数方法）

**✅ 定义：**
你**完全指定**了转移率或生存函数的**具体数学形式**，比如：

* 指数分布（Exponential）
* Weibull 分布
* Gompertz 分布（人口学常用）
* Log-normal / Log-logistic 分布

**📌 特点：**

| 优点                          | 缺点                   |
| --------------------------- | -------------------- |
| 参数估计效率高，易于外推（extrapolation） | 如果指定的分布形式不对，模型可能严重偏误 |
| 模型推断明确、可计算预期寿命等             | 缺乏灵活性，难以处理复杂时间依赖     |


---

#### 2.2 Nonparametric Methods（非参数方法）

**不指定任何具体函数形式**，而是**直接从数据中估计**时间相关的风险或转移概率。

**典型方法：**
* Kaplan-Meier 估计（单状态）
* Nelson-Aalen 累积风险估计
* Aalen-Johansen 估计（多状态）
> 在多状态模型中，非参数方法一般用于估计 **状态间转移概率矩阵 `P(t)`** 而不是 `Q` 矩阵（转移率矩阵）

**特点：**   
不做假设，适用于探索分析,无法外推、效率低，需要大样本;
更能体现数据本身的模式,难以加入协变量，解释性差.


---

#### 2.3 Semiparametric Methods（半参数方法）

你**只对模型的一部分做参数化假设**，另一部分保持非参数。

**例子：Cox 比例风险模型**

* 危险函数被分为两部分：
  [
  \lambda(t \mid x) = \lambda_0(t) \cdot \exp(\beta^\top x)
  ]

  * ( \lambda_0(t) )：基线风险函数，不指定具体形式（非参数）
  * ( \exp(\beta^\top x) )：协变量作用（参数部分）


---

#### 总结对比表

| 方法  | 是否指定风险函数形式        | 是否可加协变量 | 是否可外推 | 用途适合    |
| --- | ----------------- | ------- | ----- | ------- |
| 参数  | ✅ 明确指定（如 Weibull） | ✅       | ✅     | 推断 + 模拟 |
| 非参数 | ❌ 完全不指定           | ❌       | ❌     | 描述性分析   |
| 半参数 | ✅ 部分指定（协变量部分）     | ✅       | ⚠️ 限制 | 相对风险分析  |


---

### 3.状态空间的设计（State Space Definition）

**你如何定义“状态”直接决定模型结构复杂度与可解释性：**

| 决策         | 示例                      | 建模含义                  |
| ---------- | ----------------------- | --------------------- |
| **状态数目**   | 健康 / 轻度 / 重度 / 死亡 = 4状态 | 状态越多，估计越复杂，越需要大样本     |
| **状态顺序结构** | 是否只允许前进（单向）？            | 是则构建**进展性模型**         |
| **可逆转**    | 可以从疾病 → 健康？             | 否则用吸收状态建模（不可逆）        |
| **多重路径**   | 有竞争风险？（A死因 vs B死因）      | 需要 competing risks 框架 |
| **复发状态**   | 疾病可能重复？                 | 模型要支持“循环路径”           |

---

### 4.协变量建模（Covariates Specification）

* 你必须决定：
* - 哪些协变量进模型？（性别、教育、社会阶层……）
* - 每条路径用相同协变量，还是转移特异？
* - 是否存在交互项？
* - 是否时间变化协变量？（如年龄、收入）

---

### 5.时间尺度选择（Time Scale）

**❓ 时间是以“日历时间”计算？还是“年龄”？还是“事件后时间”？**

| 时间尺度       | 适用情境                      |
| ---------- | ------------------------- |
| **年龄**     | 最常用于健康寿命、人群老龄化研究          |
| **调查时间**   | 如果数据按调查轮数收集（如 CHARLS）     |
| **状态停留时间** | 用于 Semi-Markov 模型建模“记忆”效应 |

* 时间尺度影响转移率的可解释性和外推能力！

---

## 我使用多状态模型对老年健康的分析
主要是在毕业论文中使用MSM估计老老年人的self-perceptions of aging对其晚年健康状态的影响。
具体的结果见我的论文：
Liu L, Mao B, Ji F. From patterns to pathways: Latent class trajectories of self-perceptions of aging and their causal effects on multi-state functional transitions. Arch Gerontol Geriatr. 2025 Jun;133:105827. [doi: 10.1016/j.archger.2025.105827](https://pubmed.ncbi.nlm.nih.gov/40088837/). Epub 2025 Mar 10. PMID: 40088837.

附上我的[代码](./MSM+figure.R),除了模型拟合代码之外还附上了状态转移风险随年龄变化的趋势图的绘制代码。
![图片](msm-figure.jpeg)


