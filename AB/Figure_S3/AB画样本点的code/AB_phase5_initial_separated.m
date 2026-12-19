% Phase 5 initial samples; standalone plotting copy of AB_sample0406.m.
% Coordinates are [chi,f], copied from the j==5 initial-point block.
% Blue: 13 sparse-grid points. Orange: 23 initial boundary points.
here=fileparts(mfilename('fullpath'));
outdir=fullfile(here,'Result_phase5_initial');
if ~isfolder(outdir), mkdir(outdir); end
sparse_points=[
    .14 .30;
    .17 .18; .17 .30; .17 .42;
    .25 .15; .25 .18; .25 .30; .25 .42; .25 .45;
    .34 .18; .34 .30; .34 .42;
    .37 .30];
% Edit orange boundary points here: each row is [chi, f].
% boundary_points = [
%     0.34, 0.10;
%     0.34, 0.14;
%     0.34, 0.12;
%     0.25, 0.165;
%     0.17, 0.24;
%     0.17, 0.275;
%     0.17, 0.225;
%     0.40, 0.126;
%     0.40, 0.116;
%     0.40, 0.121;
%     0.37, 0.125;
%     0.37, 0.115;
%     0.37, 0.12;
%     0.14, 0.285;
%     0.14, 0.2925;
%     0.10, 0.339;
%     0.10, 0.50
% ];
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
    0.40, 0.11875;
    0.40, 0.125;
    
    0.37, 0.125;
    0.37, 0.1125;
    0.37, 0.1;
    0.14, 0.27;
    0.14, 0.285;
    0.10, 0.3;
    0.10, 0.42;
    0.10, 0.50
    0.135,0.42;
    0.1175,0.42;
     0.1175,0.5;
     0.10875,0.5;
    
];
assert(size(unique(sparse_points,'rows'),1)==13);
assert(size(unique(boundary_points,'rows'),1)==23);
assert(isempty(intersect(sparse_points,boundary_points,'rows')));
c_sparse=[.10 .25 .85]; c_boundary=[1 .55 0];
fig=figure('Color','white','Position',[100 100 680 558]);
ax=axes(fig,'Position',[.155 .23 .79 .70]); hold(ax,'on');
scatter(ax,sparse_points(:,2),sparse_points(:,1),70,'o','filled', ...
    'MarkerEdgeColor',c_sparse,'MarkerFaceColor',c_sparse,'LineWidth',1);
scatter(ax,boundary_points(:,2),boundary_points(:,1),70,'o','filled', ...
    'MarkerEdgeColor',c_boundary,'MarkerFaceColor',c_boundary,'LineWidth',1);
xlim(ax,[.1 .5]); ylim(ax,[.1 .4]);
set(ax,'Box','on','Layer','top','FontName','Times New Roman', ...
    'FontSize',35,'LineWidth',2.5,'XTick',[.2 .3 .4 .5], ...
    'YTick',[.1 .2 .3 .4],'TickLength',[0 0], ...
    'XMinorTick','off','YMinorTick','off');
xlabel(ax,'$f$','Interpreter','latex','FontSize',35);
yh=ylabel(ax,'$\chi$','Interpreter','latex','FontSize',35,'Rotation',0);
set(yh,'Units','normalized','Position',[-.15 .5 0]);
stem=fullfile(outdir,'phase5_initial_sparse_boundary');
exportgraphics(fig,[stem '.png'],'Resolution',300);
savefig(fig,[stem '.fig']);
writetable(array2table(sparse_points,'VariableNames',{'chi','f'}),fullfile(outdir,'sparse_13_points.csv'));
writetable(array2table(boundary_points,'VariableNames',{'chi','f'}),fullfile(outdir,'boundary_23_points.csv'));
save(fullfile(outdir,'phase5_initial_points.mat'),'sparse_points','boundary_points');
fprintf('Phase 5 initial samples: 13 sparse + 23 boundary = 36 points.\n%s\n',outdir);
% hold on
% ht_boundary
% xlim([0.1,0.5])

% midpoint=[0.4,0.11875
%           0.37,0.11875
%           0.34,0.13125
%           0.25,0.175
%           0.17,0.2475
%           0.14,0.2925
%           0.10875,0.42
%           0.104375,0.5];
% 
% % PCHIP: interpolate f(chi) with delta chi = 0.02.
% midpoint_sorted=sortrows(midpoint,1);
% deltachi=0.02;
% chi_interp=(0.1:deltachi:0.4)';
% f_interp=interp1(midpoint_sorted(:,1),midpoint_sorted(:,2),chi_interp,'pchip','extrap');
% % Only chi=0.10 is extrapolated below the first supplied chi=0.10875.
% hold on;
% plot(f_interp,chi_interp,'k-o','LineWidth',2,'MarkerSize',4,'MarkerFaceColor','k');
% interpolated_points=[chi_interp,f_interp];
% writetable(array2table(interpolated_points,'VariableNames',{'chi','f'}), ...
%     fullfile(outdir,'midpoint_pchip_dchi002.csv'));
exportgraphics(gcf,fullfile(outdir,'phase5_initial_with_pchip.png'),'Resolution',300);
savefig(gcf,fullfile(outdir,'phase5_initial_with_pchip.fig'));
