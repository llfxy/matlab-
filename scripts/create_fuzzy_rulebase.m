function fis = create_fuzzy_rulebase()
%CREATE_FUZZY_RULEBASE 创建专用模糊规则库（2输入1输出）
% 输入1: e (误差)
% 输入2: de (误差变化率)
% 输出: du (控制增量)

fis = mamfis('Name', 'PaperFuzzyController', ...
    'AndMethod', 'min', ...
    'OrMethod', 'max', ...
    'ImplicationMethod', 'min', ...
    'AggregationMethod', 'max', ...
    'DefuzzificationMethod', 'centroid');

fis = addInput(fis, [-1 1], 'Name', 'e');
fis = addInput(fis, [-1 1], 'Name', 'de');
fis = addOutput(fis, [-1 1], 'Name', 'du');

labels = {'NB','NM','NS','ZO','PS','PM','PB'};
centers = linspace(-1, 1, 7);

for i = 1:7
    c = centers(i);
    left = max(-1, c - 0.35);
    right = min(1, c + 0.35);
    fis = addMF(fis, 'e', 'trimf', [left c right], 'Name', labels{i});
    fis = addMF(fis, 'de', 'trimf', [left c right], 'Name', labels{i});
    fis = addMF(fis, 'du', 'trimf', [left c right], 'Name', labels{i});
end

% 专用规则：偏保守型（抑制超调）
% rule format: [e de du weight operator]
rules = [
    1 1 1 1 1;
    1 2 1 1 1;
    1 3 2 1 1;
    1 4 2 1 1;
    1 5 3 1 1;
    1 6 4 1 1;
    1 7 4 1 1;
    2 1 1 1 1;
    2 2 2 1 1;
    2 3 2 1 1;
    2 4 3 1 1;
    2 5 4 1 1;
    2 6 4 1 1;
    2 7 5 1 1;
    3 1 2 1 1;
    3 2 2 1 1;
    3 3 3 1 1;
    3 4 4 1 1;
    3 5 4 1 1;
    3 6 5 1 1;
    3 7 6 1 1;
    4 1 2 1 1;
    4 2 3 1 1;
    4 3 4 1 1;
    4 4 4 1 1;
    4 5 4 1 1;
    4 6 5 1 1;
    4 7 6 1 1;
    5 1 3 1 1;
    5 2 4 1 1;
    5 3 4 1 1;
    5 4 5 1 1;
    5 5 5 1 1;
    5 6 6 1 1;
    5 7 6 1 1;
    6 1 4 1 1;
    6 2 4 1 1;
    6 3 5 1 1;
    6 4 6 1 1;
    6 5 6 1 1;
    6 6 6 1 1;
    6 7 7 1 1;
    7 1 4 1 1;
    7 2 5 1 1;
    7 3 6 1 1;
    7 4 6 1 1;
    7 5 6 1 1;
    7 6 7 1 1;
    7 7 7 1 1;
];

fis = addRule(fis, rules);
end
