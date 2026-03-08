function plot_fig9_10_11(simResults, targetCurves)
%PLOT_FIG9_10_11 绘制并保存图9~11复现结果

if ~exist('results', 'dir')
    mkdir('results');
end

for i = 1:numel(simResults)
    f = figure('Color', 'w', 'Position', [100 100 900 420]);
    t = simResults(i).t;

    plot(t, simResults(i).ref, 'k--', 'LineWidth', 1.2); hold on;
    plot(t, simResults(i).y, 'b-', 'LineWidth', 1.8);

    if nargin >= 2 && numel(targetCurves) >= i
        tt = targetCurves{i}.t;
        yy = targetCurves{i}.y;
        plot(tt, yy, 'r:', 'LineWidth', 1.3);
        legend({'参考输入','复现输出','论文目标曲线'}, 'Location', 'best');
    else
        legend({'参考输入','复现输出'}, 'Location', 'best');
    end

    grid on;
    xlabel('Time (s)');
    ylabel('Response');
    title(sprintf('Figure %d Reproduction', i+8));

    out = fullfile('results', sprintf('fig%d_reproduction.png', i+8));
    exportgraphics(f, out, 'Resolution', 180);
    close(f);
end
end
