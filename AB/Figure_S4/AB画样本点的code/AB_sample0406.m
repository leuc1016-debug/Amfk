% 和 untitled11_TRAIN0107 匹配不同区域都进行了选点更新
% 不存在点手动%lin122以下
close all; clc;
%S = load('./Step2/AB0209_step2.mat');
%S = load('./Step2/ABSUM_step2.mat');
S = load('ABSUM0407_STEP2.mat');
giveb = S.SUM;

% findL = [0.125; 0.16875; 0.275; 0.375; 0.475];
% findR = 1 - findL;

% 这些颜色配置保留（测试点/背景点仍用你原来的逻辑）
tr_colorp = [ ...
    0,   1, 1;
    0,   1, 1;
    0,   1, 1;
    0,   1, 1;
    0,   1, 1 ];

colorp = [ ...
    250, 128, 114;
    255, 0, 0;
    50, 205, 50;
    0, 255, 0;
    204, 153, 204] ./ 255;

alltrain_chi = [0.4;0.37; 0.34;0.25; 0.17;0.14;  0.10875;0.105];
findL = [0.115625;0.11875;0.13125; 0.1725; 0.2475; 0.2925; 0.42;0.475];
findR = 1 - findL;

markerList = {'o','o','o','d','o'};
sizeList = [70, 70, 70, 0, 70];
lineWidthList = [1, 1, 1, 1, 1];

% ====== 只新增：两种颜色（旧/新）+ 两种标记（有效/无效）======
c_old = [0.10, 0.25, 0.85];   % 旧点：蓝
c_new = [1.00, 0.55, 0.00];   % 新点：橙
mk_valid   = 'o';             % 有效点：圆
mk_invalid = 'o';             % 无效点：叉
%mk_invalid = 'o';             % 0118日修改成无效点：圆，只考虑样本点位置
% ===============================================================

Kiter = size(giveb, 1);
S_T_PARA = cell(Kiter, 5);

for k = 1:Kiter
    sum_train_para = giveb{k, 1};
    for j = [1:3, 5]
        S_T_PARA{k, j} = sum_train_para{j};
    end
end

target_k = [1, 6, Kiter];      % 3 stages
outdir = fullfile(fileparts(mfilename('fullpath')), 'Result1015');
if ~exist(outdir, 'dir'); mkdir(outdir); end

for k_idx = 1:2
    k = target_k(k_idx);

    for j = [1:3,5]
        figure('Position', [100, 100, 680, 558]);
        set(gcf, 'Color', [1 1 1 0.95]);
        hold on;

        % -------- Train samples for this phase --------
        sS_T_PARA = [];
        before_sS_T_PARA = [];

        for kk = 1:target_k(k_idx+1)
            if ~isempty(S_T_PARA{kk, j})
                sS_T_PARA = [sS_T_PARA; S_T_PARA{kk, j}];
            end
        end
        for kk = 1:target_k(k_idx)
            if ~isempty(S_T_PARA{kk, j})
                before_sS_T_PARA = [before_sS_T_PARA; S_T_PARA{kk, j}];
            end
        end

        if isempty(sS_T_PARA)
            continue;
        end

        sS_T_PARA = unique(sS_T_PARA, 'rows');
        before_sS_T_PARA = unique(before_sS_T_PARA, 'rows');

        newPts = setdiff(sS_T_PARA, before_sS_T_PARA, 'rows');

        % Phase 5 uses the saved SUM history above: region 1 adds 2 points,
        % region 2 adds 4. Do not replace it with the later 3+3 variant.
        % Preserve the existing display overrides for the other phases.
        if k_idx == 2 && j ~= 5
            switch j
                case 1  % L: R1
                    newPts = [0.26 0.39; 0.20 0.37; 0.23 0.37];
                case 2  % DG: R1
                    newPts = [0.26 0.34; 0.23 0.39; 0.23 0.32];
                case 3  % BCC: R2
                    newPts = [0.16 0.35; 0.14 0.32; 0.16 0.30];
            end
            sS_T_PARA = unique([before_sS_T_PARA; newPts], 'rows');
        end

        % half-domain (你原来的逻辑保持)
        sS_T_PARA2 = sS_T_PARA;
        sS_T_PARA2(:,2) = 1 - sS_T_PARA2(:,2);
        combined = [sS_T_PARA; sS_T_PARA2];
        ind = combined(:,2) <= 0.5;
        combined = combined(ind,:);

        % newPts 也需要做同样 half-domain 镜像裁剪（只改点的颜色/形状，不改逻辑）
        newPts2 = newPts;
        newPts2(:,2) = 1 - newPts2(:,2);
        newCombined = [newPts; newPts2];
        ind2 = newCombined(:,2) <= 0.5;
        newCombined = newCombined(ind2,:);

        currentSize = sizeList(j);
        currentLW = lineWidthList(j);

        ztrain = zeros(size(combined,1),1) + j*2;

        % ===== 旧有效点：蓝色 + 圆 =====
        h = scatter3(combined(:,2), combined(:,1), ztrain, ...
            currentSize, mk_valid, 'LineWidth', currentLW);
        set(h, 'MarkerEdgeColor', [0,0,0]);
        set(h, 'MarkerFaceColor', c_old);

        % ===== 新有效点：橙色 + 圆 =====
        if ~isempty(newCombined)
            znew = zeros(size(newCombined,1),1) + j*2;
            hnew = scatter3(newCombined(:,2), newCombined(:,1), znew, ...
                currentSize, mk_valid, 'LineWidth', currentLW);
            set(hnew, 'MarkerEdgeColor', c_new);
            set(hnew, 'MarkerFaceColor', c_new);
        end

        % ====== 以下所有“无效点 noexist/np/边界无效点”的绘制
        % =====================================================================================
        % % 不存在点单独画（原逻辑不动，只改颜色/形状）
        if j==1 && k_idx==1
            noexist = [ 0.2900    0.2600;0.1300    0.3400;0.1100    0.4500];
            z = zeros(size(noexist,1),1) + j*2;
            % 原来“黑点+黄圈” => 新无效点
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', c_new,'MarkerFaceColor',c_new);
        elseif j==1 && k_idx==2
            noexist = [ 0.2900    0.2600;0.1300    0.3400;0.1100    0.4500];
            z = zeros(size(noexist,1),1) + j*2;
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', [0,0,0],'MarkerFaceColor',c_old);


            % noexist2 = [0.1100    0.4500];
            % z = zeros(size(noexist,1),1) + j*2;
            % scatter3(noexist2(:,2), noexist2(:,1), z, ...
            %     currentSize, mk_invalid, 'LineWidth', currentLW, ...
            %     'MarkerEdgeColor', c_new,'MarkerFaceColor',c_new);
        end


        % 不存在点单独画（原逻辑不动，只改颜色/形状）
        if j==2 && k_idx==1
            noexist = [ 0.1100    0.4500;0.1800    0.2500; 0.1400    0.3100;0.2000    0.2100;0.4000    0.1300];
            z = zeros(size(noexist,1),1) + j*2;
            % 原来“黑点+黄圈” => 新无效点
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', c_new,'MarkerFaceColor',c_new);
        elseif j==2 && k_idx==2
            noexist = [ 0.1100    0.4500;0.1800    0.2500; 0.1400    0.3100;0.2000    0.2100;0.4000    0.1300];
            z = zeros(size(noexist,1),1) + j*2;
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', [0,0,0],'MarkerFaceColor',c_old);

            % %noexist2 = [0.1600    0.2800;0.1400    0.3100;0.1100    0.4500];
            % noexist2 = [0.1600    0.2800];
            % z2 = zeros(size(noexist2,1),1) + j*2;
            % scatter3(noexist2(:,2), noexist2(:,1), z2, ...
            %     currentSize, mk_invalid, 'LineWidth', currentLW, ...
            %     'MarkerEdgeColor', c_new,'MarkerFaceColor',c_new);
        end

        % 不存在点单独画（原逻辑不动，只改颜色/形状）
        if j==3 && k_idx==1
            noexist =  [ 0.1500    0.3700; 0.1800    0.3700;0.2500    0.3800;0.2100    0.3700;0.1800    0.3700;0.1800    0.3700];%[ 0.2500    0.3800; 0.2100    0.3700;0.1800    0.3700;0.1500    0.3700];
            z = zeros(size(noexist,1),1) + j*2;
            % 原来“黑点+黄圈” => 新无效点
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', c_new,'MarkerFaceColor',c_new);
        elseif j==3 && k_idx==2
            noexist = [ 0.1500    0.3700; 0.1800    0.3700;0.2500    0.3800;0.2100    0.3700;0.1800    0.3700;0.1800    0.3700];
            z = zeros(size(noexist,1),1) + j*2;
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', [0,0,0],'MarkerFaceColor',c_old);
            % noexist2 = [0.1400    0.3700];
            % z2 = zeros(size(noexist2,1),1) + j*2;
            % scatter3(noexist2(:,2), noexist2(:,1), z2, ...
            %     currentSize, mk_invalid, 'LineWidth', currentLW, ...
            %     'MarkerEdgeColor', c_new,'MarkerFaceColor',c_new);
        end

        % 不存在点单独画（原逻辑不动，只改颜色/形状）
        if j==5 && k_idx==1
            noexist = [  0.1100    0.4500];
            z = zeros(size(noexist,1),1) + j*2;
            % 原来“黑点+黄圈” => 新无效点
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', c_new,'MarkerFaceColor',c_new);
        elseif j==5 && k_idx==2
            noexist = [ 0.1100    0.4500];
            z = zeros(size(noexist,1),1) + j*2;
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', [0,0,0],'MarkerFaceColor',c_old);
            % noexist2 = [0.1300    0.4500];
            % z2 = zeros(size(noexist2,1),1) + j*2;
            % scatter3(noexist2(:,2), noexist2(:,1), z2, ...
            %     currentSize, mk_invalid, 'LineWidth', currentLW, ...
            %     'MarkerEdgeColor', c_new,'MarkerFaceColor',c_new);
        end

        %画不存在的稀疏点====================================================================================
        % 你原来的这组分支（保持坐标数据不动，只改样式）
        if j==1
            %初始的不存在点
            %noexist = [0.14 0.3;];
            noexist = [0.1400    0.3000
     0.1700    0.1800
     0.1700    0.3000
     0.1700    0.4200
     0.2500    0.1500
     0.2500    0.1800
     0.2500    0.3000
     0.2500    0.4200
     0.2500    0.4500
     0.3400    0.1800
     0.3400    0.3000
     0.3400    0.4200
     0.3700    0.3000];
            z = zeros(size(noexist,1),1) + j*2;
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', [0,0,0],'MarkerFaceColor',c_old);

        elseif j==2
            %noexist = [0.25 0.19;0.37 0.15];
             noexist = [0.1400    0.3000
     0.1700    0.1800
     0.1700    0.3000
     0.1700    0.4200
     0.2500    0.1500
     0.2500    0.1800
     0.2500    0.3000
     0.2500    0.4200
     0.2500    0.4500
     0.3400    0.1800
     0.3400    0.3000
     0.3400    0.4200
     0.3700    0.3000];
            z = zeros(size(noexist,1),1) + j*2;
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', [0,0,0],'MarkerFaceColor',c_old);


        elseif j==3
             noexist = [0.1400    0.3000
     0.1700    0.1800
     0.1700    0.3000
     0.1700    0.4200
     0.2500    0.1500
     0.2500    0.1800
     0.2500    0.3000
     0.2500    0.4200
     0.2500    0.4500
     0.3400    0.1800
     0.3400    0.3000
     0.3400    0.4200
     0.3700    0.3000];
           z = zeros(size(noexist,1),1) + j*2;
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', [0,0,0],'MarkerFaceColor',c_old);
        elseif j==5
            % 画边界不存在点（无效点）

            noexist = [0.1400    0.3000
     0.1700    0.1800
     0.1700    0.3000
     0.1700    0.4200
     0.2500    0.1500
     0.2500    0.1800
     0.2500    0.3000
     0.2500    0.4200
     0.2500    0.4500
     0.3400    0.1800
     0.3400    0.3000
     0.3400    0.4200
     0.3700    0.3000];
           z = zeros(size(noexist,1),1) + j*2;
            scatter3(noexist(:,2), noexist(:,1), z, ...
                currentSize, mk_invalid, 'LineWidth', currentLW, ...
                'MarkerEdgeColor', [0,0,0],'MarkerFaceColor',c_old);
            % % 画边界不存在点（无效点）
            % no_phase_chi = [0.4, 0.25, 0.15, 0.15, 0.12, 0.12, 0.12, 0.1, 0.1, 0.1];
            % no_phase_f   = [0.1, 0.15, 0.2, 0.25, 0.2, 0.3, 0.35, 0.2, 0.4, 0.45];
            % noexist2 = [no_phase_chi', no_phase_f'];
            % %包含多余的无效
            % noexist = noexist2;
            % z = zeros(size(noexist,1),1) + j*2;
            % scatter3(noexist(:,2), noexist(:,1), z, ...
            %     currentSize, mk_invalid, 'LineWidth', currentLW, ...
            %     'MarkerEdgeColor', [0,0,0],'MarkerFaceColor',c_old);
            % 
            % % 画边界存在点（有效点)
            % Boundary coordinates [chi, f] from AB_sample0406_phase5_boundary22.m
            boundary_points = [
                0.34, 0.10;
                0.34, 0.1375;
                0.34, 0.125;
                0.34, 0.15;
                0.25, 0.165;
                0.17, 0.24;
                0.17, 0.27;
                0.17, 0.255;
                0.40, 0.1125;
                0.40, 0.11875; % User-added boundary point [chi, f]
                0.40, 0.125;
                0.37, 0.125;
                0.37, 0.1125;
                0.37, 0.1;
                0.14, 0.27;
                0.14, 0.285;
                0.10, 0.3;
                0.10, 0.42;
                0.10, 0.50;
                0.135, 0.42;
                0.1175, 0.42;
                0.1175, 0.5;
                0.10875, 0.5;
            ];
            newphase_chi = boundary_points(:,1)';
            newphase_f = boundary_points(:,2)';
            exist2 = boundary_points;
            % phase_chi    = [0.4, 0.4, 0.25, 0.25, 0.25, 0.15, 0.15, 0.12, 0.1];
            % phase_f      = [0.2, 0.15, 0.3, 0.225, 0.1875,  0.4, 0.3, 0.4, 0.5];
            % exist2 = [phase_chi', phase_f'];
            zexist = zeros(size(exist2,1),1) + j*3;
            %属于step0的点
            % Figure S4 omits the 23 boundary-search sampling locations.
            % Keep their coordinates for reference; do not overlay them.
%             hbd = scatter3(exist2(:,2), exist2(:,1), zexist, ...
%                 currentSize, mk_valid, 'LineWidth', currentLW,'MarkerEdgeColor', [0,0,0],'MarkerFaceColor', c_old);
        end





    %end
    %end

    trainj = j;

    % -------- Test samples (points in valid region) --------
    sum_test_para = giveb{k, 3};
    sum_test_H = giveb{k, 4};

    for background_phase = [1:3, 5]
        alltest_para = sum_test_para{background_phase};
        alltest_H = sum_test_H{background_phase};

        if isempty(alltest_para)
            continue;
        end

        alltest_chi = unique(alltest_para(:,1));
        alltest_f = unique(alltest_para(:,2));

        test_chi = alltest_chi(alltest_chi <= max(alltrain_chi) & alltest_chi >= min(alltrain_chi));
        L = interp1(alltrain_chi, findL, test_chi, 'pchip');
        R = interp1(alltrain_chi, findR, test_chi, 'pchip');

        alltest_f = round(alltest_f, 4);
        L = round(L, 4);
        R = round(R, 4);

        test_para = [];
        for ik = 1:numel(test_chi)
            test_f = alltest_f(alltest_f <= R(ik) & alltest_f >= L(ik));
            test_para = [test_para; test_chi(ik) * ones(numel(test_f), 1), test_f];
        end

        alltest_para_r = round(alltest_para, 4);
        test_para = round(test_para, 4);
        [stest_para, idx_alltest] = intersect(alltest_para_r, test_para, 'rows');
        stest_H = alltest_H(idx_alltest,:);

        if isempty(stest_para)
            continue;
        end

        baseColor = colorp(background_phase,:);
        lightColor = baseColor + (1 - baseColor) * 0.7;

        plot3(stest_para(:,2), stest_para(:,1), -stest_H, '.', 'Color', lightColor);
    end

    % Fill newly allowed background coordinates as user-assigned S structure.
    % Display only: no fitted energies or training samples are created.
    bg_existing = zeros(0,2);
    bg_energy = [];
    for bg_phase = [1:3, 5]
        bg_existing = [bg_existing; sum_test_para{bg_phase}(:,1:2)];
        bg_energy = [bg_energy; giveb{k,4}{bg_phase}(:)];
    end
    bg_existing = unique(round(bg_existing,4), 'rows');
    % Use the original row coordinates and coverage envelope, not exact-point gaps.
    [bg_chi,~,bg_row] = unique(bg_existing(:,1));
    bg_old_left = accumarray(bg_row,bg_existing(:,2),[],@min);
    bg_old_right = accumarray(bg_row,bg_existing(:,2),[],@max);
    bg_df = 0.002; % S-extension spacing in f
    bg_f = round((0.1:bg_df:0.5)',4);
    [bg_F,bg_Chi] = meshgrid(bg_f,bg_chi);
    bg_left = interp1(alltrain_chi,findL,bg_chi,'pchip',NaN);
    bg_right = interp1(alltrain_chi,findR,bg_chi,'pchip',NaN);
    bg_inside = bg_F >= round(bg_left,4) & bg_F <= round(bg_right,4);
    bg_blank = bg_F < bg_old_left-bg_df/2 | bg_F > bg_old_right+bg_df/2;
    bg_add = bg_inside & bg_blank & bg_F >= 0.1 & bg_F <= 0.5;
    S_extension_points = round([bg_Chi(bg_add),bg_F(bg_add)],4); % [chi, f]
    S_extension_labels = repmat({'S'},size(S_extension_points,1),1);
    %S_extension_color = colorp(4,:) + (1-colorp(4,:))*0.7;
    S_extension_color = colorp(3,:) + (1-colorp(3,:))*0.7;
    if ~isempty(S_extension_points)
        bg_z = min(-bg_energy(isfinite(bg_energy))) - 1;
        hS = plot3(S_extension_points(:,2),S_extension_points(:,1), ...
            repmat(bg_z,size(S_extension_points,1),1),'.', ...
            'Color',S_extension_color,'DisplayName','S (assigned extension)', ...
            'Tag','S_background_extension');
        hS.UserData = struct('phase','S','source','user-assigned extension');
    end

    % -------- Unified plotting style (box on, no manual border lines) --------
    xmin = 0.1; xmax = 0.5;
    ymin = 0.1; ymax = 0.4;

    ax = gca;
    xlim([xmin xmax]); ylim([ymin ymax]);
    view([0 90]);

    ax.Box = 'on';
    ax.Layer = 'top';
    ax.Clipping = 'on';
    ax.FontName = 'Times New Roman';
    ax.FontSize = 35;
    ax.LineWidth = 2.5;

    ax.XTick = [0.2 0.3 0.4 0.5];
    ax.XTickLabel = {'0.2','0.3','0.4','0.5'};
    %ax.XTick = [0.2 0.4 0.6 0.8];
    ax.YTick = [0.1 0.2 0.3 0.4];
    %ax.XTickLabel = {'0.2','0.4','0.6','0.8'};
    ax.YTickLabel = {'0.1','0.2','0.3','0.4'};
    ax.TickLength = [0 0];
    ax.XMinorTick = 'off';
    ax.YMinorTick = 'off';

    xlabel('$f$', 'Interpreter','latex', 'FontName','Times New Roman', 'FontSize',35);
    yh = ylabel('$\chi$', 'Interpreter','latex', 'FontName','Times New Roman', 'FontSize',35, 'Rotation',pi/2);
    set(yh, 'Position', get(yh,'Position') + [-0.0095, 0, 0]);

    drawnow;
    pos0 = ax.Position;
    ax.PositionConstraint = 'innerposition';
    ax.ActivePositionProperty = 'position';
    ax.Position = pos0;

    dx = 0.03;
    ax.Position(1) = ax.Position(1) + dx;

    ax.Color = [1 1 1 0.8];

    %% 保存图片
    name1 = fullfile(outdir, ['trainlabel' num2str(k_idx) '-' num2str(trainj) '.png']);
    grid off
    exportgraphics(gcf, name1, 'Resolution', 300);
    end % phase loop
    % disp('所有图片生成完成！');
end

disp('All figures saved.');
%f=0.12,chi=0.25
%f=0.25,chi=0.25
%f=0.19, chi=0.14