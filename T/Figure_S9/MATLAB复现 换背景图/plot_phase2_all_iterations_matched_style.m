function plot_phase2_all_iterations_matched_style(base,out)
% Sme (phase2), iterations 0:4, using the revised 24 boundary points.
% Run without arguments from MATLAB. Original MAT files are read only.
% Optional base/out arguments allow an independent verification run.
here=fileparts(mfilename('fullpath'));
if nargin < 1 || isempty(base)
    base = fileparts(here);
end
if nargin<2, out=fullfile(here,'output','phase2_all_iterations_matched_style'); end
if ~isfolder(out), mkdir(out); end
sparse_fb_chi=[.40 .26;.40 .29;.40 .35;.40 .41;.40 .44;
    .23 .29;.17 .35;.23 .35;.63 .35;.57 .35;.23 .41;.57 .41;.57 .29];
sparse_points=sparse_fb_chi(:,[2 1]);
bdy=[.46 .1;.46 .7;.35 .1;.35 .7;.29 .1;.29 .7;
    .26 .1;.26 .7;.26 .63;.26 .665;.26 .6475;
    .24 .7;.24 .63;.24 .57;.24 .4;.24 .485;.24 .5275;
    .24 .50625;.24 .516875;.24 .1;.24 .17;.24 .23;.24 .2;.24 .185];
% Full precision is retained, particularly 0.516875 and 0.50625.
initial=unique([sparse_points;bdy],'rows');
assert(size(initial,1)==37);
sets=cell(5,1); new_sets=cell(5,1); raw_history=zeros(0,2);
history=initial; previous_SUM=[]; stats=zeros(5,4);
for it=0:4
    if it==0, folder='Step0'; else, folder=sprintf('Step%d_1229',it); end
    data=load(fullfile(base,folder,sprintf('TSUM0912_%d.mat',it)),'SUM');
    S=data.SUM; raw=zeros(0,2);
    for r=1:size(S,1)
        for c=[1 6]
            if size(S,2)>=c && iscell(S{r,c}) && numel(S{r,c})>=2 && ~isempty(S{r,c}{2})
                a=S{r,c}{2}; raw=[raw;a(:,1:2)]; %#ok<AGROW>
            end
        end
    end
    raw=unique(round(raw,4),'rows'); % Same matching convention as original code.
    if it==0
        added=initial; old=zeros(0,2); current=initial;
    else
        % Only later additions are inherited; the original initial set is replaced.
        additions=setdiff(raw,raw_history,'rows');
        added=additions(~ismembertol(additions,history,1e-9,'ByRows',true,'DataScale',1),:);
        old=history; current=unique([history;added],'rows');
    end
    raw_history=unique([raw_history;raw],'rows');
    sets{it+1}=current; new_sets{it+1}=added;
    f=figure('Visible','on','Color','white','Position',[100 100 640 480],'Renderer','opengl');
    ax=axes(f,'Position',[.20 .20 .76 .74]); hold(ax,'on');
    if it>0, draw_background(ax,previous_SUM); end
    scatter(ax,old(:,2),old(:,1),40,'o','filled', ...
        'MarkerFaceColor',[0 0 1],'MarkerEdgeColor',[0 0 1]);
    if it==0
        scatter(ax,sparse_points(:,2),sparse_points(:,1),40,'o','filled', ...
            'MarkerFaceColor',[1 0 0],'MarkerEdgeColor',[1 0 0]);
        scatter(ax,bdy(:,2),bdy(:,1),40,'o','filled', ...
            'MarkerFaceColor',[0 0 0],'MarkerEdgeColor',[0 0 0]);
    else
        scatter(ax,added(:,2),added(:,1),40,'o','filled', ...
            'MarkerFaceColor',[1 0 0],'MarkerEdgeColor',[1 0 0]);
    end
    xlim(ax,[.1 .7]); ylim(ax,[.2 .46]);
    set(ax,'XTick',.1:.2:.7,'YTick',[.24 .36 .46],'FontName','Times New Roman', ...
        'FontSize',24,'Box','on','LineWidth',1.5,'TickLength',[0 0],'Layer','top');
    xlabel(ax,'$f_B$','Interpreter','latex','FontSize',30);
    yl=ylabel(ax,'$\chi$','Interpreter','latex','FontSize',30,'Rotation',0, ...
        'HorizontalAlignment','right','VerticalAlignment','middle');
    set(yl,'Units','normalized','Position',[-.19 .5 0]);
    stem=fullfile(out,sprintf('iter%d_phase2',it));
    set(f,'PaperPositionMode','auto','InvertHardcopy','off');
    print(f,[stem '.png'],'-dpng','-r300'); savefig(f,[stem '.fig']); 
    %close(f);
    kind=repmat("previous",size(current,1),1);
    kind(ismembertol(current,sparse_points,1e-9,'ByRows',true,'DataScale',1))="initial_sparse";
    kind(ismembertol(current,bdy,1e-9,'ByRows',true,'DataScale',1))="initial_boundary";
    if ~isempty(added), kind(ismembertol(current,added,1e-9,'ByRows',true,'DataScale',1))="new"; end
    T=array2table(current,'VariableNames',{'chi','f_B'}); T.category=kind;
    writetable(T,[stem '_coordinates.csv']);
    stats(it+1,:)=[it size(old,1) size(current,1)-size(old,1) size(current,1)];
    history=current; previous_SUM=S;
    fprintf('k=%d: previous=%d, new=%d, total=%d\n',stats(it+1,:));
end
writetable(array2table(stats,'VariableNames',{'iteration','previous','new','total'}),fullfile(out,'statistics.csv'));
save(fullfile(out,'point_sets.mat'),'sets','new_sets','sparse_points','bdy');
fprintf('Saved to %s\n',out);
end

function draw_background(ax,S)
xy=zeros(0,2); h=zeros(0,1); phase=zeros(0,1);
for j=1:9
    if numel(S{end,3})<j || isempty(S{end,3}{j}), continue; end
    p=S{end,3}{j}; v=S{end,4}{j};
    xy=[xy;p(:,1:2)]; h=[h;v(:)]; phase=[phase;repmat(j,size(p,1),1)]; %#ok<AGROW>
end
[~,ord]=sort(h,'ascend'); xy=xy(ord,:); phase=phase(ord);
[~,first]=unique(round(xy,6),'rows','stable'); xy=xy(first,:); phase=phase(first);
% Filter background only; coordinates are [chi, f_B].
% Match reproduce_training_samples: no extrapolation below chi=0.24.
chi_bg=xy(:,1); fb_bg=xy(:,2);
tol=1e-10;
keep=chi_bg>=0.24-tol;
left_sel=chi_bg>=0.24-tol & chi_bg<0.26;
left_fb=pchip([0.24,0.26],[0.1775,0.1],chi_bg(left_sel));
keep(left_sel)=keep(left_sel) & fb_bg(left_sel)>=left_fb-tol;
right_sel=chi_bg>=0.24-tol & chi_bg<0.29;
right_fb=pchip([0.24,0.25,0.26,0.29],[0.522,0.622,0.65625,0.7],chi_bg(right_sel));
keep(right_sel)=keep(right_sel) & fb_bg(right_sel)<=right_fb+tol;
xy=xy(keep,:); phase=phase(keep);
colors=[57 117 54;255 210 105;106 27 154;255 50 155;0 51 153;129 115 155;249 128 101;0 255 120;0 201 232]/255;
colors=colors+(1-colors)*.75;
for j=1:9
    sel=phase==j;
    plot(ax,xy(sel,2),xy(sel,1),'.','Color',colors(j,:),'MarkerSize',5,'HandleVisibility','off');
end
end
