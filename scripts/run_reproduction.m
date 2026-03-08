%% 论文复现总入口（MATLAB R2021a）
% 目标：
% 1) 自动创建 Simulink 模型
% 2) 建立专用模糊规则库
% 3) 基于图9/10/11目标数据优化缩放因子
% 4) 输出复现图

clear; clc;

modelName = 'PaperReproductionModel';
stopTime = 20;
Ts = 0.01;

fprintf('--- Step 1: 构建 Simulink 模型 ---\n');
build_simulink_model(modelName, stopTime, Ts);

fprintf('--- Step 2: 创建模糊规则库 ---\n');
fis = create_fuzzy_rulebase();

fprintf('--- Step 3: 载入目标数据并优化参数 ---\n');
[paramsOpt, optInfo] = optimize_fuzzy_scaling(modelName, fis, Ts);

fprintf('--- Step 4: 运行三组场景并绘图 ---\n');
simResults = simulate_scenarios(modelName, fis, paramsOpt, Ts, stopTime);
plot_fig9_10_11(simResults, optInfo.targetCurves);

if ~exist('results', 'dir')
    mkdir('results');
end
save(fullfile('results', 'optimization_summary.mat'), 'paramsOpt', 'optInfo', 'simResults');

fprintf('\n复现完成。结果已保存到 results/。\n');
