% Standalone copy for iteration 0, phase 2 (Sme).
% Sparse coordinates from Step0/ht_step0_11new.m; boundary points supplied by user.
% Sparse coordinates below are [f_B, chi]; boundary coordinates are [chi,f_B].
% Run this script directly. Outputs are saved beside it in output/iter0_phase2_separated.
here = fileparts(mfilename('fullpath'));
out = fullfile(here,'output','iter0_phase2_separated');
if ~isfolder(out), mkdir(out); end

sparse_fb_chi = [
    .40 .26; .40 .29; .40 .35; .40 .41; .40 .44;
    .23 .29; .17 .35; .23 .35; .63 .35; .57 .35;
    .23 .41; .57 .41; .57 .29];
sparse_points = sparse_fb_chi(:,[2 1]); % [chi,f_B]
bdy = [
    .46 .1; .46 .7;
    .35 .1; .35 .7; .29 .1; .29 .7;
    .26 .1; .26 .7; .26 .63; .26 .665; .26 .6475;
    .24 .7; .24 .63; .24 .57; .24 .4; .24 .485; .24 .5275;
    .24 .50625; .24 .516875; .24 .1; .24 .17; .24 .23;
    .24 .2; .24 .185];
boundary_points = bdy; % Preserve full supplied precision: [chi,f_B].
assert(size(unique(sparse_points,'rows'),1)==13);
assert(size(unique(boundary_points,'rows'),1)==24);
assert(isempty(intersect(sparse_points,boundary_points,'rows')));

fig = figure('Color','white','Position',[100 100 720 560]);
ax = axes(fig,'Position',[.17 .17 .78 .66]); hold(ax,'on');
hs = scatter(ax,sparse_points(:,2),sparse_points(:,1),60,'o','filled', ...
    'MarkerFaceColor',[0 .35 .85],'MarkerEdgeColor',[0 .35 .85]);
hb = scatter(ax,boundary_points(:,2),boundary_points(:,1),65,'^','filled', ...
    'MarkerFaceColor',[.85 .1 .1],'MarkerEdgeColor',[.85 .1 .1]);
% Small padding keeps markers at the parameter-domain edges fully visible.
xlim(ax,[.085 .715]); ylim(ax,[.20 .47]);
set(ax,'XTick',.1:.2:.7,'YTick',[.24 .36 .46], ...
    'FontName','Times New Roman','FontSize',24,'Box','on', ...
    'LineWidth',1.5,'TickLength',[0 0],'Layer','top');
xlabel(ax,'$f_B$','Interpreter','latex','FontSize',30);
ylabel(ax,'$\chi$','Interpreter','latex','FontSize',30,'Rotation',0);
legend(ax,[hs hb],{'Sparse grid (13)','Bisection boundary (24)'}, ...
    'Location','northoutside','Orientation','horizontal','FontSize',14,'Box','off');
title(ax,'Sme: iteration 0','FontSize',18);
exportgraphics(fig,fullfile(out,'iter0_phase2_separated.png'),'Resolution',300);
savefig(fig,fullfile(out,'iter0_phase2_separated.fig'));
writetable(array2table(sparse_points,'VariableNames',{'chi','f_B'}), ...
    fullfile(out,'sparse_13_points.csv'));
writetable(array2table(boundary_points,'VariableNames',{'chi','f_B'}), ...
    fullfile(out,'bisection_24_points.csv'));
fprintf('Sme iteration 0: 13 sparse points + 24 boundary points = 37 points.\n%s\n',out);

hold on

ht_T_boundary_new

% bdy=[0.46,0.1;
%     0.46,0.7;
%     0.35,0.1;
%     0.35,0.7;
%     0.29,0.1;
%     0.29,0.7;
%     0.26,0.1;
%     0.26,0.7;
%     0.26,0.63;
%     0.26,0.665;
%     0.26,0.6475;
%     0.24,0.7;
%     0.24,0.63;
%     0.24,0.57;
%     0.24,0.4;
%     0.24,0.485;
%     0.24,0.5275;
%     0.24,0.50625;
%     0.24,0.516875;
%     0.24,0.1;
%     0.24,0.17;
%     0.24,0.23;
%     0.24,0.2;
%     0.24,0.185];
