function [paramsOpt, optInfo] = optimize_fuzzy_scaling(modelName, fis, Ts)
%OPTIMIZE_FUZZY_SCALING 优化模糊缩放参数
% params = [Ke, Kde, Ku]

[targetCurves, tCommon] = load_target_curves(Ts);

costFcn = @(p) total_cost(p, fis, targetCurves, tCommon);
p0 = [1.0, 0.5, 1.0];

opts = optimset('Display', 'iter', 'TolX', 1e-3, 'TolFun', 1e-3, 'MaxIter', 60);
paramsOpt = fminsearch(costFcn, p0, opts);

optInfo = struct();
optInfo.modelName = modelName;
optInfo.targetCurves = targetCurves;
optInfo.tCommon = tCommon;
optInfo.cost = costFcn(paramsOpt);
end

function J = total_cost(p, fis, targetCurves, t)
Ke = p(1); Kde = p(2); Ku = p(3);

J = 0;
for k = 1:numel(targetCurves)
    r = targetCurves{k}.ref;
    y = local_fuzzy_sim(r, fis, Ke, Kde, Ku, t);
    e = y - targetCurves{k}.y;
    J = J + trapz(t, e.^2);
end
end

function y = local_fuzzy_sim(r, fis, Ke, Kde, Ku, t)
N = numel(t);
Ts = t(2) - t(1);

% 与 Simulink Plant 一致的二阶系统离散近似
% x1_dot = x2
% x2_dot = -x1 -1.5*x2 + u
x1 = 0; x2 = 0;

ePrev = 0;
y = zeros(size(t));

for i = 1:N
    e = r(i) - x1;
    de = (e - ePrev)/Ts;

    uNorm = evalfis(fis, [Ke*sat(e), Kde*sat(de)]);
    u = Ku * uNorm;

    x1dot = x2;
    x2dot = -x1 - 1.5*x2 + u;

    x1 = x1 + Ts*x1dot;
    x2 = x2 + Ts*x2dot;
    y(i) = x1;
    ePrev = e;
end
end

function v = sat(x)
v = max(-1, min(1, x));
end

function [targetCurves, t] = load_target_curves(Ts)
if ~exist('paper_data', 'dir')
    mkdir('paper_data');
end

t = (0:Ts:20)';
files = {'target_fig9.csv','target_fig10.csv','target_fig11.csv'};
refs = {@(tt) ones(size(tt)), @(tt) 0.5 + 0.5*sign(sin(0.2*pi*tt)), @(tt) sin(0.4*pi*tt)};

targetCurves = cell(1,3);
for i = 1:3
    f = fullfile('paper_data', files{i});
    if exist(f, 'file')
        T = readtable(f);
        targetCurves{i}.t = T.time;
        targetCurves{i}.y = T.value;
        targetCurves{i}.ref = interp1(T.time, T.value, t, 'linear', 'extrap');
    else
        ref = refs{i}(t);
        % 没有论文数据时，给一个可运行的目标模板
        targetCurves{i}.t = t;
        targetCurves{i}.y = ref;
        targetCurves{i}.ref = ref;
    end
end
end
