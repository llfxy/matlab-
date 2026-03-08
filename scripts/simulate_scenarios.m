function simResults = simulate_scenarios(modelName, fis, paramsOpt, Ts, stopTime)
%SIMULATE_SCENARIOS 运行与图9/10/11对应的三组工况

t = (0:Ts:stopTime)';
Ke = paramsOpt(1); Kde = paramsOpt(2); Ku = paramsOpt(3);

refList = {
    ones(size(t)), ...                         % 图9: 阶跃
    0.5 + 0.5*sign(sin(0.2*pi*t)), ...         % 图10: 方波
    sin(0.4*pi*t) ...                          % 图11: 正弦
};

nameList = {'fig9', 'fig10', 'fig11'};

simResults = struct([]);
for i = 1:3
    r = refList{i};
    y = run_local_loop(r, fis, Ke, Kde, Ku, Ts);

    simResults(i).name = nameList{i}; %#ok<AGROW>
    simResults(i).t = t;
    simResults(i).ref = r;
    simResults(i).y = y;
    simResults(i).modelName = modelName;
end
end

function y = run_local_loop(r, fis, Ke, Kde, Ku, Ts)
N = numel(r);
x1 = 0; x2 = 0;
ePrev = 0;
y = zeros(size(r));

for i = 1:N
    e = r(i) - x1;
    de = (e - ePrev)/Ts;

    un = evalfis(fis, [sat(Ke*e), sat(Kde*de)]);
    u = Ku * un;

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
