# MATLAB/Simulink 论文复现脚手架（MATLAB R2021a）

该仓库提供一个可直接在 **MATLAB R2021a + Simulink** 中执行的复现框架，覆盖：

1. Simulink 模型自动生成；
2. 图9、图10、图11的数据重算与绘图；
3. 预设专用模糊规则库（FIS）与参数优化流程。

> 说明：当前未包含具体论文原始参数和原始曲线数据。你只需要把论文中的参数和目标数据填入 `paper_data/` 下的 CSV 文件即可完成定制复现。

## 目录结构

- `scripts/run_reproduction.m`：一键执行入口。
- `scripts/build_simulink_model.m`：自动创建 Simulink 模型。
- `scripts/create_fuzzy_rulebase.m`：构建专用模糊规则库。
- `scripts/optimize_fuzzy_scaling.m`：优化模糊控制器缩放因子。
- `scripts/simulate_scenarios.m`：批量仿真三组场景。
- `scripts/plot_fig9_10_11.m`：生成图9/图10/图11。
- `paper_data/target_fig9.csv` 等：论文目标曲线（需你补充）。

## 快速开始

在 MATLAB 命令行执行：

```matlab
cd('你的仓库路径/matlab-');
run('scripts/run_reproduction.m');
```

执行后会：

1. 生成 Simulink 模型 `PaperReproductionModel.slx`；
2. 读取目标数据（若缺失则自动构造示例目标）；
3. 优化模糊缩放参数；
4. 输出三张复现图到 `results/`。

## CSV 数据格式

每个 `target_fig*.csv` 使用两列：

- `time`：时间轴（秒）
- `value`：目标响应

示例：

```text
time,value
0,0
0.1,0.03
...
```

## 如何映射到你的论文

1. 在 `build_simulink_model.m` 中替换被控对象传递函数系数；
2. 在 `create_fuzzy_rulebase.m` 中按论文修改隶属函数与规则；
3. 在 `simulate_scenarios.m` 中定义图9/10/11对应工况（扰动、参考输入、参数变化等）；
4. 将论文原曲线录入 `paper_data/target_fig9.csv` 等文件；
5. 重新运行入口脚本，查看拟合误差与输出图像。

## 结果输出

- `results/fig9_reproduction.png`
- `results/fig10_reproduction.png`
- `results/fig11_reproduction.png`
- `results/optimization_summary.mat`

