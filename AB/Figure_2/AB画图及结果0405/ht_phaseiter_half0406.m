%% AMFK-gPC 迭代相图生成
close all; clc;

% --- 1. 参数初始化 ---
%giveb = load('./Step2/AB0209_step2.mat').SUM;
giveb = load('ABSUM0407_STEP2.mat').SUM;
findL = [0.125; 0.16875; 0.275; 0.375; 0.475];
findR = 1 - findL;
alltrain_chi = [0.4; 0.25; 0.15; 0.12; 0.105];

% 颜色
colorp=[250,128,114;255,0,0;50,205,50;0,0,0;204,153,204]./255;

% --- 2. 迭代绘图 ---
iter_steps = [1, 6, size(giveb, 1)];
for k = iter_steps
    sum_train_para = giveb{k,1}; sum_train_H = giveb{k,2};
    sum_test_para  = giveb{k,3}; sum_test_H  = giveb{k,4};

    figure('Position', [100, 100, 680*0.62, 558*0.62], 'Color', 'w');
    hold on;

    for j = [1:3, 5]
        % 提取数据
        SUB_train_para=sum_train_para{j};
        SUB_train_H=sum_train_H{j};
        alltest_para=sum_test_para{j};
        alltest_H=sum_test_H{j};
        alltest_chi=unique(alltest_para(:,1));
        alltest_f=unique(alltest_para(:,2));

        % 计算边界约束
        test_chi = alltest_chi(alltest_chi <= max(alltrain_chi) & alltest_chi >= min(alltrain_chi));
        L = round(interp1(alltrain_chi, findL, test_chi, 'pchip'), 4);
        R = round(interp1(alltrain_chi, findR, test_chi, 'pchip'), 4);

        % 筛选有效点
        valid_para = [];
        for ik = 1:length(test_chi)
            idx_f = alltest_f(alltest_f <= R(ik) & alltest_f >= L(ik));
            valid_para = [valid_para; test_chi(ik) * ones(length(idx_f), 1), idx_f];
        end

        % 匹配测试点数据
        [~, idx_all] = intersect(round(alltest_para, 4), round(valid_para, 4), 'rows');
        stest_para = alltest_para(idx_all, :);
        stest_H    = alltest_H(idx_all, :);

        % 绘制相图点 (包含镜像点)
        plot3(stest_para(:,2),   stest_para(:,1), -stest_H, '.', 'Color', colorp(j,:));
        %plot3(1-stest_para(:,2), stest_para(:,1), -stest_H, '.', 'Color', colorp(j,:));
    end

    % --- 3. 真实相边界 ---
    ht_boundary08_half;

    %% --- 图形格式化与美化 (来自 untitled9) ---
    % --- 绘制坐标轴框线 (来自 untitled9) ---
    
    yh1 = plot3([0.5, 0.5], [0.1, 0.4005], [0, 0], 'k-', 'LineWidth', 2.5*0.62);
    yh2 = plot3([0.1, 0.5], [0.4, 0.4], [0, 0], 'k-', 'LineWidth', 2.5*0.62);
    xlabel('$f$', 'Interpreter', 'latex', 'FontName', 'Times New Roman', 'FontSize', 35*0.62);
    yh = ylabel('$\chi$', 'Interpreter', 'latex', 'FontName', 'Times New Roman', ...
                'FontSize', 35*0.62, 'Rotation', pi/2);
    set(yh, 'Position', get(yh, 'Position') + [-0.0095, 0, 0]);

    xlim([0.1, 0.5]);
    ylim([0.10, 0.4]);
    set(gca, 'FontSize', 35*0.62, 'FontName', 'Times New Roman', ...
             'LineWidth', 2.5*0.62, ...
             'XTick', [0.2 0.3 0.4 0.5 ], ...
             'YTick', [0.1 0.2 0.3 0.4], ...
             'XTickLabel', {'0.2','0.3','0.4','0.5'}, ...
             'YTickLabel', {'0.1','0.2','0.3','0.4'});
%    xlim([0.1, 0.9]);
% ylim([0.10, 0.4]);
view([0,90])

ax = gca;
ax.FontSize = 35*0.62;
ax.FontName = 'Times New Roman';
ax.LineWidth = 2.5*0.62;

% 1) 先按你“原始效果”算一次（不加 box）
ax.Box = 'off';
drawnow;
pos0 = ax.Position;     % 记录原始 axes 位置

% 2) 再打开 box，但强制用原始位置
ax.Box = 'on';
ax.Layer = 'top';

ax.PositionConstraint = 'innerposition';
ax.ActivePositionProperty = 'position';
ax.Position = pos0;     % 固定回原始效果

dx = 0.05;                      % 向右平移量（0.02~0.05 之间微调）
ax.Position(1) = ax.Position(1) + dx;
ax.TickLength = [0 0];
    % --- 4. 保存 ---
    
    save_name = sprintf('./Result0405/phase_iter0108_%d.png', k);
    exportgraphics(gcf, save_name, 'Resolution', 300);
end