%% Figure S2: sensitive subregions for the first two AMFK updates.
close all; clc;
script_dir = fileparts(mfilename('fullpath'));
data = load(fullfile(script_dir, 'ABSUM0407_STEP2.mat'), 'SUM');
giveb = data.SUM;

% Background before each update: initial prediction, then first update.
iter_steps = [1, 6];
assert(size(giveb,1) >= max(iter_steps), 'The saved history must contain rows 1 and 6.');
phase_ids = [1, 2, 3, 5];
alltrain_chi = [0.4; 0.25; 0.15; 0.12; 0.105];
findL = [0.125; 0.16875; 0.275; 0.375; 0.475];
findR = 1 - findL;
base_colors = [250,128,114;255,0,0;50,205,50;0,0,0;204,153,204]/255;
background_fade = 0.70;
colorp = base_colors + (1-base_colors)*background_fade;

% Original algorithmic subregions: [f_min, chi_min, f_width, chi_height].
regions = {
    [0.12,0.20,0.12,0.20; 0.24,0.13,0.08,0.12; ...
     0.32,0.10,0.13,0.08; 0.32,0.18,0.08,0.07; 0.25,0.25,0.11,0.15]
    [0.32,0.20,0.08,0.06; 0.30,0.13,0.052,0.03]
};
% Keep the rectangle drawing order used for Figure S2, without text labels.
region_order = {[1,5,2,4,3], [1,2]};
outdir = fullfile(script_dir, 'Result_S2');
if ~isfolder(outdir), mkdir(outdir); end

figure_handles = gobjects(1,2);
axes_handles = gobjects(1,2);
background_points = cell(1,2);
background_labels = cell(1,2);
for panel = 1:2
    k = iter_steps(panel);
    sum_test_para = giveb{k,3};
    sum_test_H = giveb{k,4};
    points = zeros(0,2); energies = zeros(0,1); labels = zeros(0,1);
    for j = phase_ids
        alltest_para = sum_test_para{j};
        alltest_H = sum_test_H{j};
        if isempty(alltest_para), continue; end
        alltest_chi = unique(alltest_para(:,1));
        alltest_f = unique(alltest_para(:,2));
        test_chi = alltest_chi(alltest_chi<=max(alltrain_chi) & alltest_chi>=min(alltrain_chi));
        L = round(interp1(alltrain_chi,findL,test_chi,'pchip'),4);
        R = round(interp1(alltrain_chi,findR,test_chi,'pchip'),4);
        valid_para = zeros(0,2);
        for ik = 1:numel(test_chi)
            test_f = alltest_f(alltest_f<=R(ik) & alltest_f>=L(ik));
            valid_para = [valid_para; test_chi(ik)*ones(numel(test_f),1),test_f]; %#ok<AGROW>
        end
        [~,idx_all] = intersect(round(alltest_para,4),round(valid_para,4),'rows');
        stest_para = alltest_para(idx_all,:);
        stest_H = alltest_H(idx_all);
        finite = isfinite(stest_H);
        points = [points;stest_para(finite,1:2)]; %#ok<AGROW>
        energies = [energies;stest_H(finite)]; %#ok<AGROW>
        labels = [labels;repmat(j,nnz(finite),1)]; %#ok<AGROW>
    end
    % The original top view of -H represents the minimum-energy phase.
    % Select that phase explicitly so 3-D occlusion cannot hide the regions.
    [~,energy_order] = sort(energies,'ascend');
    [xy,first] = unique(round(points(energy_order,:),4),'rows');
    winner = labels(energy_order(first));
    background_points{panel} = xy;
    background_labels{panel} = winner;
    fig = figure('Color','white','Position',[100+60*(panel-1),100,540,420], ...
        'Name',sprintf('Figure S2: update %d',panel),'NumberTitle','off');
    figure_handles(panel) = fig;
    ax = axes('Parent',fig,'Position',[0.20,0.19,0.74,0.74]);
    axes_handles(panel) = ax;
    hold(ax,'on');
    for j = phase_ids
        selected = winner==j;
        plot(ax,xy(selected,2),xy(selected,1),'.','Color',colorp(j,:), ...
            'MarkerSize',4,'Tag',sprintf('background_phase_%d',j));
    end
    for n = 1:numel(region_order{panel})
        source_region = region_order{panel}(n);
        rect = rectangle(ax,'Position',regions{panel}(source_region,:), ...
            'EdgeColor',[1,0,0],'LineWidth',1.5,'LineStyle','-', ...
            'Tag','sensitive_region');
        rect.UserData = struct('display_index',n,'algorithm_region_index',source_region);
    end
    xlim(ax,[0.1,0.5]); ylim(ax,[0.1,0.4]);
    set(ax,'Box','on','Layer','top','LineWidth',1.55,'TickLength',[0,0], ...
        'FontName','Times New Roman','FontSize',22, ...
        'XTick',[0.2,0.3,0.4,0.5],'YTick',[0.1,0.2,0.3,0.4]);
    pbaspect(ax,[4,3,1]);
    xlabel(ax,'$f$','Interpreter','latex','FontSize',22);
    yl = ylabel(ax,'$\chi$','Interpreter','latex','FontSize',22,'Rotation',0);
    set(yl,'Units','normalized','Position',[-0.18,0.5,0], ...
        'HorizontalAlignment','center','VerticalAlignment','middle');
    ax.UserData = struct('background_row',k,'adaptive_iteration',panel);
    drawnow;
    output_name = sprintf('Figure_S2_%c','a'+panel-1);
    exportgraphics(fig,fullfile(outdir,[output_name,'.png']),'Resolution',300);
    savefig(fig,fullfile(outdir,[output_name,'.fig']));
end
fprintf('Figure S2 saved to: %s\n',outdir);
