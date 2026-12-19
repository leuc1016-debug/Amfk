% PCHIP boundary: columns are [chi, f]. Run directly for a standalone plot.
midpoint=[0.4,0.11875
          0.37,0.11875
          0.34,0.13125
          0.25,0.175
          0.17,0.2475
          0.14,0.2925
          0.10875,0.42
          0.10875,0.5];
midpoint=sortrows(midpoint,1);
deltachi=0.02;
chi_interp=(0.1:deltachi:0.4)';
% chi=0.10 is outside the given range and is explicitly extrapolated.
f_interp=interp1(midpoint(:,1),midpoint(:,2),chi_interp,'pchip','extrap');
interpolated_points=[chi_interp,f_interp];
fig=figure('Color','white','Position',[100 100 680 558]);
ax=axes(fig,'Position',[.155 .17 .79 .76]);hold(ax,'on');
plot(ax,f_interp,chi_interp,'k-o','LineWidth',2,'MarkerSize',4,'MarkerFaceColor','k');
scatter(ax,midpoint(:,2),midpoint(:,1),70,'o','filled','MarkerFaceColor',[1 .55 0]);
xlim(ax,[.1 .5]);ylim(ax,[.1 .4]);
set(ax,'Box','on','Layer','top','FontName','Times New Roman','FontSize',35, ...
    'LineWidth',2.5,'XTick',[.2 .3 .4 .5],'YTick',[.1 .2 .3 .4],'TickLength',[0 0]);
xlabel(ax,'$f$','Interpreter','latex','FontSize',35);
ylabel(ax,'$\chi$','Interpreter','latex','FontSize',35,'Rotation',0);
outdir=fullfile(fileparts(mfilename('fullpath')),'Result_midpoint_pchip');
if ~isfolder(outdir),mkdir(outdir);end
exportgraphics(fig,fullfile(outdir,'midpoint_pchip.png'),'Resolution',300);
savefig(fig,fullfile(outdir,'midpoint_pchip.fig'));
writetable(array2table(interpolated_points,'VariableNames',{'chi','f'}),fullfile(outdir,'midpoint_pchip_dchi002.csv'));
disp(interpolated_points);
