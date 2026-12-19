%% 给定训练点下

%figure
plot_dir = fileparts(mfilename('fullpath'));
for iter = 0:3
assert(ismember(iter,0:3),'Choose iter=0,1,2,3 for the four subregion panels.');
giveb = load(fullfile(plot_dir,sprintf('TSUM0912_%d.mat', iter)));
display_P=cell(9,1); display_H=cell(9,1);
giveb=giveb.SUM;
%giveb{4, 6}{9, 1}=[];  
% colorp=[
%     57   117 54  % 深绿色 (#2E7D32)
%     255 210 105 % 浅橙色
%     106  27 154  % 紫色%36   (#9575CD)
%     255 50 155  %52 浅绿色 (#81C784)
%     0, 51, 153  %63宝蓝色
%     129 115 155  % 88浅红色 (#E57373)
%     249, 128, 101  % 521 (#6A1B9A)
%     0, 255, 120%4110
%     0   201 232 %41
% 
% 
%     % 橙色   (#FFB74D)
%     ]/ 255;

color_base = [
    57,117,54; 255,210,105; 106,27,154; 255,50,155; 
    0,51,153; 129,115,155; 249,128,101; 0,255,120; 0,201,232
] / 255;
  alpha_factor = 0.35;
 bg_colors = color_base + (1 - color_base) * (1 - alpha_factor);

 colorp = bg_colors;
S_T_PARA=[];
S_T_H=[];
old_S_T_PARA=[];

alltrain_chi=[0.24;0.28;0.36;0.4;0.46];
findL=[0.1125;0.1;0.1;0.1;0.1];
findR=[0.5875;0.7;0.7;0.7;0.7];








for k=size(giveb,1)
    sum_train_para=giveb{k,1};sum_train_H=giveb{k,2};
    sum_test_para=giveb{k,3};sum_test_H=giveb{k,4};
    %figure
    fig1=figure('Position', [100, 100, 800*0.8, 600*0.8]); % 设置窗口大小，单位为像素
    kj=1;
    for j=1:9%[4,11,36,41,52,63,88,521,4110]
        SUB_train_para=sum_train_para{j};
        SUB_train_H=sum_train_H{j};

        alltest_para=sum_test_para{j};
        alltest_H=sum_test_H{j};
        alltest_chi=unique(alltest_para(:,1));
        alltest_f=unique(alltest_para(:,2));

        bL=findL;bR=findR;
        test_chi=alltest_chi(find(alltest_chi<=max(alltrain_chi)&alltest_chi>=min(alltrain_chi)));
        L=interp1(alltrain_chi,bL,test_chi,'linear');
        R=interp1(alltrain_chi,bR,test_chi,'linear');
        %选择test_para
        test_para=[];
        alltest_f=round(alltest_f,4);R=round(R,4);L=round(L,4);

        stest_para=alltest_para;stest_H=alltest_H;
           
        tol = 1e-10;
        chi_bg = stest_para(:,1);
        fb_bg = stest_para(:,2);

        keep = chi_bg >= 0.24-tol & chi_bg <= 0.46+tol ...
            & fb_bg >= 0.1-tol & fb_bg <= 0.7+tol;

        left_sel = chi_bg >= 0.24-tol & chi_bg < 0.26;
        left_fb = pchip([0.24,0.26], [0.1775,0.1], chi_bg(left_sel));
        keep(left_sel) = keep(left_sel) & fb_bg(left_sel) >= left_fb-tol;

        right_sel = chi_bg >= 0.24-tol & chi_bg < 0.29;
        right_fb = pchip([0.24,0.25,0.26,0.29], ...
            [0.522,0.622,0.65625,0.7], chi_bg(right_sel));
        keep(right_sel) = keep(right_sel) & fb_bg(right_sel) <= right_fb+tol;

        stest_para = stest_para(keep,:);
        stest_H = stest_H(keep);


        if iter==5
            if j==1
                idx=find(stest_para(:,1)<0.25);
                stest_para(idx,:)=[];
                stest_H(idx)=[];
            end
            if j==9
                idx=find(stest_para(:,1)>0.25);
                stest_para(idx,:)=[];
                stest_H(idx)=[];
            end
        end


        hold on
        display_P{j}=stest_para; display_H{j}=stest_H;
        S_T_PARA=[S_T_PARA;SUB_train_para];
        sub_size_para=size(SUB_train_para)
        S_T_H=[S_T_H;SUB_train_H];
        kj=kj+1;
    end
    hold on


end

hold on


% Same local smoothing as ht_T_phase_Smooth, using this iteration's data.
background_SUM=cell(1,4);
background_SUM{1,3}=display_P; background_SUM{1,4}=display_H;
bg=smooth_sampling_background(background_SUM);
figure(fig1); ax= gca; hold(ax,'on');
surface(ax,bg.x,bg.y,zeros(size(bg.x)),bg.rgb, ...
    'FaceColor','texturemap','EdgeColor','none', ...
    'FaceAlpha','texturemap','AlphaData',bg.alpha,'AlphaDataMapping','none');
view(ax,2);

if iter==0
Chi_min = [0.24, 0.24, 0.24];
Chi_max = [0.46, 0.46, 0.46];
F_min = [0.18, 0.4, 0.555];
F_max = [0.36, 0.55, 0.7];%0.36
elseif iter==1
Chi_min = [0.24, 0.24, 0.24,0.35,0.24,0.35];
Chi_max = [0.46, 0.35, 0.46,0.46,0.3,0.46];
F_min = [0.28, 0.44, 0.5,0.445,0.6,0.18];
F_max = [0.4, 0.5, 0.6,0.5,0.65,0.27];%0.36
elseif iter==2
Chi_min = [0.24, 0.291,0.24,0.27,0.24];%0.34
Chi_max = [0.29, 0.46,0.4,0.40,0.27];
F_min = [0.52, 0.549,0.247,0.31,0.303];
F_max = [0.60, 0.609,0.30,0.406,0.40];%0.4
elseif iter==3
Chi_min = [0.25,0.33];
Chi_max = [0.33,0.40];
F_min = [0.31,0.30];
F_max = [0.40,0.383];%0.4
end


for k = 1:numel(Chi_min)
    x = [F_min(k), F_max(k), F_max(k), F_min(k), F_min(k)];
    y = [Chi_min(k), Chi_min(k), Chi_max(k), Chi_max(k), Chi_min(k)];
    z = 10 * ones(size(x));

    plot3(x, y, z, 'r-', 'LineWidth', 2);
end




%ht_T_boundary_new
a=0.1;b=0.7;c=0.20;d=0.46;
% yh1=plot3([b,b],[c,d],[10,10],'k-');
% yh2=plot3([a,b],[d,d],[10,10],'k-');
% yh3=plot3([a,a],[c,d],[10,10],'k-');
xlim([0.1 0.7]);
ylim([0.2 0.46]);
xlabel('$f_B$','Interpreter', 'Latex', 'FontName', 'Times New Roman', 'FontSize', 30);
ylabel('$\chi$','Interpreter', 'Latex', 'FontName', 'Times New Roman',...
    'FontSize', 30,'Rotation', pi/2);
% set(yh1, 'LineWidth', 1.5); % 设置 yh1 的线条粗细
% set(yh2, 'LineWidth', 1.5); % 设置 yh2 的线条粗细
% set(yh3, 'LineWidth', 1.5);
set(gca, 'XTick',[0.1 0.3 0.5 0.7], 'XTickLabel', {'0.1','0.3','0.5','0.7'},'FontName', 'Times New Roman','FontSize',30);
set(gca, 'YTick',[0.24  0.36 0.46 ], 'YTickLabel', {'0.24','0.36','0.46'},'FontName', 'Times New Roman','FontSize',30);
set(gca, 'LineWidth', 1.5);
ax = gca;
box(ax, 'on');            % 显示四周边框
ax.LineWidth = 2;        % 边框粗细，可调整为 1.5、2、3
ax.TickLength = [0 0];   % 去掉短刻度线，保留刻度数字
ax.Layer = 'top';   


%savefig(fig1,['rectangular_sparse_gridphase' num2str(iter) '.fig'])
%exportgraphics(fig1,['rectangular_sparse_gridphase' num2str(iter) '.png']);

% Keep large labels inside the figure, without changing parameter limits.
view(ax,2);
set(fig1,'Color','w'); set(ax,'Units','normalized');
for margin_pass=1:3
    drawnow;
    margins=ax.TightInset+[.025 .025 .025 .025];
    ax.Position=[margins(1:2),1-margins(1)-margins(3),1-margins(2)-margins(4)];
end
% Automatically save this iteration beside the script.
drawnow;
png_path=fullfile(plot_dir,sprintf('rectangular_sparse_gridphase%d_smooth.png',iter));
fig_path=fullfile(plot_dir,sprintf('rectangular_sparse_gridphase%d_smooth.fig',iter));
exportgraphics(fig1,png_path,'Resolution',300,'BackgroundColor','white');
savefig(fig1,fig_path);
assert(isfile(png_path) && isfile(fig_path),'Output files were not saved.');
fprintf('\nSaved PNG: %s\nSaved FIG: %s\n',png_path,fig_path);

end % iter = 0:3

function bg = smooth_sampling_background(S)
% Display-only processing copied from ht_T_phase_Smooth.m.
% Use this iteration's predictions, not the reference script's MAT file.
oldVisible=get(groot,'DefaultFigureVisible');
existing=findall(groot,'Type','figure');
cleanup=onCleanup(@() restore_figures(existing,oldVisible));
set(groot,'DefaultFigureVisible','off');
f=ht_local1_display(S{end,3},S{end,4},[4 11 36 52 63 88 521 4110 41]);
final=getappdata(f,'FinalPhaseFigure');
h=findobj(final,'Type','surface');
assert(numel(h)==1,'Expected one smoothed background surface.');
bg.x=h.XData; bg.y=h.YData;
bg.rgb=h.CData+(1-h.CData)*.65;
bg.alpha=h.AlphaData;
end

function restore_figures(existing,oldVisible)
current=findall(groot,'Type','figure');
close(setdiff(current,existing));
set(groot,'DefaultFigureVisible',oldVisible);
end

function fig=ht_local1_display(P,H,ids)
% Run/F5: visualize existing surrogate energies for phases 4, 11, 36, 521 and 41.
% Display-only smoothing for phases 4/11/36/521/41; raw energies are never overwritten.
if nargin==0
    names={'SC_TEST_PARA','SC_TEST_H','m_list'};
    for q=1:numel(names)
        if ~evalin('base',sprintf('exist(''%s'',''var'')',names{q}))
            error('Local1:MissingData','Missing %s. Load the main-program results first.',names{q});
        end
    end
    P=evalin('base','SC_TEST_PARA'); H=evalin('base','SC_TEST_H');
    ids=evalin('base','m_list');
elseif nargin~=3
    error('Local1:Arguments','Use zero arguments or P,H,ids.');
end
alpha = 1.0; % Blend fraction for display smoothing (0 restores raw energies).
sigma = 2.5;  % Gaussian width in grid intervals.
requested=[4 11 36 521 41]; colors=[57 117 54;255 210 105;106 27 154;249 128 101;0 201 232]/255;
region=[.255 .283 .278 .320]; % chi_min chi_max f_min f_max
fig=figure('Color','w','Name','Local 1 surrogate energy surfaces', ...
    'NumberTitle','off','Position',[80 60 1150 820]);
layout=tiledlayout(fig,2,3,'TileSpacing','compact','Padding','compact');
axs=gobjects(6,1);
for q=1:6, axs(q)=nexttile(layout); hold(axs(q),'on'); end
lo=inf; hi=-inf; overlay=gobjects(0); legends={};
phase_f=linspace(region(3),region(4),601); phase_chi=linspace(region(1),region(2),601);
[phase_F,phase_C]=meshgrid(phase_f,phase_chi);
phase_energy=nan(601,601,numel(requested));
plot_P=P; plot_H=H; % Copies for the downstream phase-display function.
for q=1:numel(requested)
    j=find(ids==requested(q),1);
    assert(~isempty(j),'Phase %d missing from m_list.',requested(q));
    p=P{j}; h=H{j}; h=h(:);
    assert(size(p,1)==numel(h),'Coordinates and energies disagree for phase %d.',requested(q));
    ok=all(isfinite(p(:,1:2)),2)&isfinite(h) & ...
        p(:,1)>=region(1)&p(:,1)<=region(2)&p(:,2)>=region(3)&p(:,2)<=region(4);
    p=round(p(ok,1:2),8); h=h(ok);
    title(axs(q),sprintf('Phase %d',requested(q)));
    if isempty(h)
        text(axs(q),.5,.5,'No prediction data','Units','normalized','HorizontalAlignment','center');
        continue;
    end
    [p,first]=unique(p,'rows'); h=h(first);
    chi=unique(p(:,1)); f=unique(p(:,2));
    [~,r]=ismember(p(:,1),chi); [~,c]=ismember(p(:,2),f);
    values=nan(numel(chi),numel(f)); values(sub2ind(size(values),r,c))=h;
    % Mask-normalized Gaussian filtering, using finite values only.
    % Missing cells stay NaN; finite edge cells are also smoothed.
    if ismember(requested(q),requested) && alpha>0 && sigma>0
        radius=ceil(3*sigma);
        [gx,gy]=meshgrid(-radius:radius,-radius:radius);
        kernel=exp(-(gx.^2+gy.^2)/(2*sigma^2)); kernel=kernel/sum(kernel(:));
        valid=isfinite(values); raw_values=values; filled=values; filled(~valid)=0;
        weight=conv2(double(valid),kernel,'same');
        filtered=conv2(filled,kernel,'same')./max(weight,eps);
        update=valid;
        % Smoothly taper the correction to zero at the Local 1 perimeter.
        % This avoids a hard energy jump when merging into the full phase map.
        [blend_f,blend_chi]=meshgrid(f,chi);
        edge_distance=min(cat(3,blend_f-region(3),region(4)-blend_f, ...
            blend_chi-region(1),region(2)-blend_chi),[],3);
        blend=max(0,min(1,edge_distance/.003));
        blend=alpha*blend.^2.*(3-2*blend);
        values(update)=raw_values(update)+blend(update).*(filtered(update)-raw_values(update));
        values(~valid)=NaN;
        fprintf('Phase %d display smoothing: alpha=%.2f, sigma=%.2f, max |delta H|=%.12g.\n', ...
            requested(q),alpha,sigma,max(abs(values(valid)-raw_values(valid))));
        title(axs(q),sprintf('Phase %d (display smoothed)',requested(q)));
    end
    % Shape-preserving cubic display interpolation after removing the step.
    % Complete grids only: no interpolation across missing-data holes.
    if numel(chi)>=3 && numel(f)>=3 && all(isfinite(values(:))) && alpha>0
        fine_f=linspace(min(f),max(f),5*(numel(f)-1)+1);
        fine_chi=linspace(min(chi),max(chi),5*(numel(chi)-1)+1);
        along_f=interp1(f,values.',fine_f,'pchip').';
        values=interp1(chi,along_f,fine_chi,'pchip');
        f=fine_f; chi=fine_chi;
    end
    [F,C]=meshgrid(f,chi);
    % Replace only Local 1 predictions for this phase in private display copies.
    original_points=P{j}; original_energy=H{j}; original_energy=original_energy(:);
    in_local=original_points(:,1)>=region(1)&original_points(:,1)<=region(2)& ...
        original_points(:,2)>=region(3)&original_points(:,2)<=region(4);
    % Evaluate back on the ORIGINAL coordinates so phases stay aligned.
    if numel(chi)>=2 && numel(f)>=2
        local_rows=find(in_local);
        handoff=interp2(f,chi,values,original_points(local_rows,2), ...
            original_points(local_rows,1),'linear',NaN);
        good_handoff=isfinite(handoff);
        original_energy(local_rows(good_handoff))=handoff(good_handoff);
        plot_H{j}=reshape(original_energy,size(H{j}));
    end
    if numel(chi)>=2 && numel(f)>=2
        phase_energy(:,:,q)=interp2(f,chi,values,phase_F,phase_C,'linear',NaN);
    end
    if numel(chi)>=2 && numel(f)>=2
        surf(axs(q),F,C,values,'FaceColor',colors(q,:),'EdgeColor','none');
        handle=surf(axs(6),F,C,values,'FaceColor',colors(q,:), ...
            'EdgeColor','none','FaceAlpha',.65);
    else
        scatter3(axs(q),p(:,2),p(:,1),h,12,colors(q,:),'filled');
        handle=scatter3(axs(6),p(:,2),p(:,1),h,12,colors(q,:),'filled');
    end
    overlay(end+1)=handle; legends{end+1}=sprintf('Phase %d',requested(q));
    lo=min(lo,min(h)); hi=max(hi,max(h));
    fprintf('Phase %d: %d prediction points; H range [%.12g, %.12g].\n', ...
        requested(q),numel(h),min(h),max(h));
end
title(axs(6),'Overlay of five surrogate surfaces');
if ~isempty(overlay), legend(axs(6),overlay,legends,'Location','best'); end
for q=1:6
    ax=axs(q); view(ax,45,28); grid(ax,'on'); box(ax,'on');
    xlabel(ax,'f_B'); ylabel(ax,'\chi'); zlabel(ax,'H');
    xlim(ax,region(3:4)); ylim(ax,region(1:2));
    if isfinite(lo) && isfinite(hi)
        pad=max((hi-lo)*.05,1e-8); zlim(ax,[lo-pad hi+pad]);
    end
    set(ax,'FontName','Times New Roman','FontSize',13);
end
sgtitle(layout,'Local 1: display-smoothed H for phases 4/11/36/521/41');
rotate3d(fig,'on'); drawnow;
% Same categorical rendering as plot_two_local_phases, but using the
% display-smoothed energies above. Compare ONLY phases 4, 11, 36, 521 and 41.
% Match the original phase plot: compare available finite predictions only.
covered=any(isfinite(phase_energy),3);
comparison=phase_energy; comparison(~isfinite(comparison))=Inf;
[~,phase_winner]=min(comparison,[],3);
phase_rgb=reshape(colors(phase_winner(:),:),[size(phase_F),3]);
phase_fig=figure('Color','w','Name','Local 1 phase map from smoothed energies', ...
    'NumberTitle','off','Position',[180 120 650 600]);
phase_ax=axes(phase_fig); hold(phase_ax,'on');
surface(phase_ax,phase_F,phase_C,zeros(size(phase_F)),phase_rgb, ...
    'FaceColor','texturemap','EdgeColor','none','FaceAlpha','texturemap', ...
    'AlphaData',double(covered),'AlphaDataMapping','none');
view(phase_ax,0,90); box(phase_ax,'on');
xlim(phase_ax,region(3:4)); ylim(phase_ax,region(1:2));
xlabel(phase_ax,'f_B'); ylabel(phase_ax,'\chi');
title(phase_ax,'Local region 1 (smoothed-energy comparison)');
set(phase_ax,'FontName','Times New Roman','FontSize',16,'Layer','top');
phase_handles=gobjects(numel(requested),1);
for q=1:numel(requested)
    phase_handles(q)=plot(phase_ax,nan,nan,'s','MarkerFaceColor',colors(q,:), ...
        'MarkerEdgeColor',colors(q,:),'MarkerSize',9);
end
legend(phase_ax,phase_handles,{'4','11','36','521','41'},'Location','southoutside','Orientation','horizontal');
if ~any(covered(:))
    warning('Local1:NoCommonSupport','No finite prediction data for any of the five phases.');
end
fprintf('Smoothed-energy phase map: %d/%d display locations have available predictions.\n',nnz(covered),numel(covered));
for q=1:numel(requested)
    fprintf('Phase %d: %d winning display locations.\n',requested(q),nnz(covered & phase_winner==q));
end
setappdata(fig,'LocalPhaseMapFigure',phase_fig);
% Explicitly feed smoothed display copies, never the original workspace H.
[final_phase_fig,final_phase_report]=ht_phase_display(plot_P,plot_H,ids);
setappdata(fig,'SmoothedDisplayParameters',plot_P);
setappdata(fig,'SmoothedDisplayEnergies',plot_H);
setappdata(fig,'FinalPhaseFigure',final_phase_fig);
setappdata(fig,'FinalPhaseReport',final_phase_report);
fprintf('plot_phase_local_smooth completed using Local 1 smoothed display energies.\n');
drawnow;
end









function [fig,report] = ht_phase_display(P,H,ids)
% Click Run (F5), or call without arguments, to use the base workspace.
% Explicit three-argument calls remain supported.
if nargin==0
    required={'SC_TEST_PARA','SC_TEST_H','m_list'};
    for input_index=1:numel(required)
        name=required{input_index};
        if ~evalin('base',sprintf('exist(''%s'',''var'')',name))
            error('PhasePlot:MissingWorkspaceData', ...
                'Missing workspace variable %s. Run the main program or load its results first.',name);
        end
    end
    P=evalin('base','SC_TEST_PARA');
    H=evalin('base','SC_TEST_H');
    ids=evalin('base','m_list');
elseif nargin~=3
    error('PhasePlot:InputCount','Use no arguments, or provide P, H and ids.');
end
% Local phase-boundary smoothing for DISPLAY ONLY; no input is modified.
% Usage after the main program:
%   [fig,report] = ht_phase_display(SC_TEST_PARA,SC_TEST_H,m_list);
% Dashed boundary fitting is not used: only colors in narrow local bands change.
% The six boxes approximate the user's marked screenshot neighborhoods.

H=local2_energy_display(P,H,ids); % Local 2 display copies only.
max_shift = 0.003; % Maximum horizontal displacement in f_B.
window = 9;        % Boundary samples in the moving-average window (odd).
% [chi_min chi_max f_min f_max phase_left phase_right]
regions = [ ...
    .390 .415 .300 .325 521 4; ...
    .335 .365 .430 .450 52 63; ...
    .322 .342 .595 .620 88 11; ...
    .282 .308 .550 .575 63 88; ...
    .282 .308 .575 .600 63 11; ...
    .255 .282 .285 .315 36 11];
color_ids=[4 11 36 52 63 88 521 4110 41];
colors=[57 117 54;255 210 105;106 27 154;255 50 155; ...
    0 51 153;129 115 155;249 128 101;0 255 120;0 201 232]/255;
assert(numel(P)==numel(H) && numel(P)==numel(ids),'Phase array sizes disagree.');
xy=[]; energy=[]; phase=[];
for j=1:numel(ids)
    p=P{j}; h=H{j}; h=h(:);
    if isempty(p), continue; end
    assert(size(p,1)==numel(h),'Energy and coordinate sizes disagree.');
    ok=all(isfinite(p(:,1:2)),2)&isfinite(h);
    % Preserve the existing plotting script's phase-4/41 display restriction.
    if ismember(ids(j),[4 41]), ok=ok & p(:,2)>=.3; end
    xy=[xy;round(p(ok,1:2),8)]; energy=[energy;h(ok)];
    phase=[phase;repmat(ids(j),nnz(ok),1)];
end
assert(~isempty(xy),'No finite plotting data.');
[points,~,group]=unique(xy,'rows');
minimum=accumarray(group,energy,[],@min);
winner=accumarray(group,phase.*(energy==minimum(group)),[],@max);
chi=unique(points(:,1)); f=unique(points(:,2));
assert(numel(chi)>2 && numel(f)>2,'A two-dimensional plotting grid is required.');
assert(numel(chi)*numel(f)<3e6,'Plotting grid too large.');
[~,r]=ismember(points(:,1),chi); [~,c]=ismember(points(:,2),f);
raw=zeros(numel(chi),numel(f)); raw(sub2ind(size(raw),r,c))=winner;
display_labels=raw;
report=struct('region',{},'phase_pair',{},'boundary_samples',{}, ...
    'changed_cells',{},'maximum_shift',{},'status',{});
for b=1:size(regions,1)
    z=regions(b,:); left=z(5); right=z(6);
    rows=find(chi>=z(1)&chi<=z(2)); boundary=nan(size(rows));
    for q=1:numel(rows)
        line=raw(rows(q),:);
        cross=find(line(1:end-1)==left & line(2:end)==right);
        midpoint=(f(cross)+f(cross+1))/2;
        good=midpoint>=z(3)&midpoint<=z(4);
        % Skip ambiguous rows, gaps and junctions instead of inventing an edge.
        if nnz(good)==1, boundary(q)=midpoint(good); end
    end
    finite=isfinite(boundary); jumps=diff([false;finite;false]);
    starts=find(jumps==1); stops=find(jumps==-1)-1;
    changes=0; moved=0;
    for segment=1:numel(starts)
        ix=starts(segment):stops(segment);
        if numel(ix)<5, continue; end
        old=boundary(ix); yy=chi(rows(ix));
        smoothed=smoothdata(old,'movmean',min(window,numel(ix)));
        % Keep segment endpoints fixed, including phase-termination points.
        t=(yy-yy(1))/(yy(end)-yy(1)); weight=sin(pi*t).^2;
        delta=weight.*max(-max_shift,min(max_shift,smoothed-old));
        replacement=old+delta;
        moved=max(moved,max(abs(delta)));
        for n=1:numel(ix)
            row=rows(ix(n)); line=display_labels(row,:);
            band=f>=min(old(n),replacement(n)) & f<=max(old(n),replacement(n));
            band=band & f>=z(3) & f<=z(4);
            candidates=find(band & (line(:)==left | line(:)==right));
            new=line;
            new(candidates(f(candidates)<replacement(n)))=left;
            new(candidates(f(candidates)>=replacement(n)))=right;
            changes=changes+nnz(new~=line); display_labels(row,:)=new;
        end
    end
    status='updated'; if changes==0, status='no change (edge absent, junction, or sub-grid shift)'; end
    report(b)=struct('region',z(1:4),'phase_pair',z(5:6), ...
        'boundary_samples',nnz(finite),'changed_cells',changes, ...
        'maximum_shift',moved,'status',status);
    fprintf('Region %d, phases %d/%d: %d boundary samples, %d cells changed, max shift %.5g.\n', ...
        b,left,right,nnz(finite),changes,moved);
end
% Nearest-cell enlargement keeps every non-target cell's phase assignment.
fq=linspace(min(f),max(f),min(2001,3*numel(f)-2));
cq=linspace(min(chi),max(chi),min(1201,3*numel(chi)-2));
[F,C]=meshgrid(fq,cq);
render=interp2(f,chi,display_labels,F,C,'nearest',0);
% Three user-marked tips/junctions: local 2-D rounding in physical coordinates.
% [f_center chi_center f_radius chi_radius]. Outside ellipses is unchanged.
corners=[.300 .266 .013 .013; .562 .292 .018 .019; .586 .290 .014 .014];
sigma_f=.0018; sigma_chi=.0020;
sx=sigma_f/(fq(2)-fq(1)); sy=sigma_chi/(cq(2)-cq(1));
[kx,ky]=meshgrid(-ceil(3*sx):ceil(3*sx),-ceil(3*sy):ceil(3*sy));
kernel=exp(-.5*((kx/sx).^2+(ky/sy).^2)); kernel=kernel/sum(kernel(:));
% Stronger rounding only at the two right-hand rectangular corners.
rx=.0032/(fq(2)-fq(1)); ry=.0035/(cq(2)-cq(1));
[wx,wy]=meshgrid(-ceil(3*rx):ceil(3*rx),-ceil(3*ry):ceil(3*ry));
right_kernel=exp(-.5*((wx/rx).^2+(wy/ry).^2));
right_kernel=right_kernel/sum(right_kernel(:));
% Broader curved transition at the lower-left tip of the gray phase only.
lx=.0050/(fq(2)-fq(1)); ly=.0060/(cq(2)-cq(1));
[ux,uy]=meshgrid(-ceil(3*lx):ceil(3*lx),-ceil(3*ly):ceil(3*ly));
left_kernel=exp(-.5*((ux/lx).^2+(uy/ly).^2));
left_kernel=left_kernel/sum(left_kernel(:));
weight=zeros(size(render));
for b=1:size(corners,1)
    z=corners(b,:);
    radius=sqrt(((F-z(1))/z(3)).^2+((C-z(2))/z(4)).^2);
    blend=max(0,min(1,(1-radius)/.35));
    weight=max(weight,blend.^2.*(3-2*blend));
end
original_render=render; best=-inf(size(render)); rounded=render;
for j=1:numel(color_ids)
    membership=double(original_render==color_ids(j));
    soft=conv2(membership,kernel,'same'); right_soft=conv2(membership,right_kernel,'same'); soft(F>.5)=right_soft(F>.5);
    left_soft=conv2(membership,left_kernel,'same');
    left_radius=sqrt(((F-.562)/.018).^2+((C-.292)/.019).^2);
    left_blend=max(0,min(1,(1-left_radius)/.4));
    left_blend=left_blend.^2.*(3-2*left_blend);
    % Fade out before the right corner, keeping its previous appearance.
    left_blend=left_blend.*max(0,min(1,(.578-F)/.008));
    soft=(1-left_blend).*soft+left_blend.*left_soft;
    score=(1-weight).*membership+weight.*soft;
    take=score>best; rounded(take)=color_ids(j); best(take)=score(take);
end
% Retain the data-domain mask; never fill blank/unsupported locations.
modify=weight>0 & original_render>0;
render(modify)=rounded(modify);
fprintf('Three local corners: %d display pixels changed (display only).\n',nnz(render~=original_render));
% DISPLAY ONLY: bridge the yellow slit with a continuous slanted green edge.
% Interpolate boundary positions; never change energies or the purple phase.
tip_gap_changed=0;
tip_rows=find(cq>=.252 & cq<=.282);
green_edge=nan(size(tip_rows));
for q=1:numel(tip_rows)
    line=render(tip_rows(q),:);
    g=find(line==4 & fq>=.285 & fq<=.340,1,'first');
    if ~isempty(g), green_edge(q)=fq(g); end
end
valid=find(isfinite(green_edge));
if numel(valid)>=4
    % Join the normal green boundary above and below the purple tip.
    a=valid(1); b=valid(end);
    anchor_idx=unique([a,min(a+2,b),max(a,b-2),b]);
    anchor_y=cq(tip_rows(anchor_idx)); anchor_x=green_edge(anchor_idx);
    query_y=cq(tip_rows(a:b));
    slanted=pchip(anchor_y,anchor_x,query_y);
    for n=1:numel(query_y)
        q=a+n-1; row=tip_rows(q);
        if ~isfinite(green_edge(q)), continue; end
        % Bound the adjustment to a narrow band, preserving other phases.
        edge=max(slanted(n),green_edge(q)-.012);
        fill=render(row,:)==11 & fq>=edge & fq<green_edge(q);
        render(row,fill)=4;
        tip_gap_changed=tip_gap_changed+nnz(fill);
    end
end
fprintf('Slanted display bridge at purple tip: %d yellow pixels changed to green.\n',tip_gap_changed);
[visible,ci]=ismember(render,color_ids); ci(~visible)=1;
rgb=reshape(colors(ci(:),:),[size(F),3]);
fig=figure('Color','w','Name','Local boundary smoothing (display only)','NumberTitle','off');
ax=axes(fig);
surface(ax,F,C,zeros(size(F)),rgb,'FaceColor','texturemap','EdgeColor','none', ...
    'FaceAlpha','texturemap','AlphaData',double(visible),'AlphaDataMapping','none');
view(ax,0,90); xlim(ax,[.1 .7]); ylim(ax,[.2 .5]); box(ax,'on');
xlabel(ax,'f_B'); ylabel(ax,'\chi'); set(ax,'FontName','Times New Roman','FontSize',16);
drawnow;
end






function Hout=local2_energy_display(P,H,ids)
% Same display-energy treatment as Local 1, limited to phases 52 and 63.
% No input mutation, extrapolation, or forced phase-label replacement.
z=[.333 .365 .427 .460]; alpha=1.0; sigma=4.0; taper_width=.005;
Hout=H;
for phase_id=[52 63]
    j=find(ids==phase_id,1);
    if isempty(j), continue; end
    p=round(P{j}(:,1:2),8); h=H{j}; h=h(:);
    if isempty(p), continue; end
    ok=all(isfinite(p),2)&isfinite(h)&p(:,1)>=z(1)&p(:,1)<=z(2)&p(:,2)>=z(3)&p(:,2)<=z(4);
    rows=find(ok);
    if isempty(rows), continue; end
    [points,first]=unique(p(rows,:),'rows'); v=h(rows(first));
    chi=unique(points(:,1)); f=unique(points(:,2));
    if numel(chi)<3 || numel(f)<3
        warning('Local2:SparseData','Phase %d has insufficient Local 2 grid data; unchanged.',phase_id);
        continue;
    end
    [~,r]=ismember(points(:,1),chi); [~,c]=ismember(points(:,2),f);
    index=sub2ind([numel(chi),numel(f)],r,c);
    raw=nan(numel(chi),numel(f)); raw(index)=v;
    radius=ceil(3*sigma); [gx,gy]=meshgrid(-radius:radius,-radius:radius);
    kernel=exp(-(gx.^2+gy.^2)/(2*sigma^2)); kernel=kernel/sum(kernel(:));
    valid=isfinite(raw); filled=raw; filled(~valid)=0;
    filtered=conv2(filled,kernel,'same')./max(conv2(double(valid),kernel,'same'),eps);
    [F,C]=meshgrid(f,chi);
    distance=min(cat(3,F-z(3),z(4)-F,C-z(1),z(2)-C),[],3);
    blend=max(0,min(1,distance/taper_width)); blend=alpha*blend.^2.*(3-2*blend);
    values=raw; values(valid)=raw(valid)+blend(valid).*(filtered(valid)-raw(valid));
    % Preserve original coordinate alignment for all competing phases.
    [found,loc]=ismember(p(rows,:),points,'rows');
    smoothed=values(index);
    updated=h; updated(rows(found))=smoothed(loc(found));
    Hout{j}=reshape(updated,size(H{j}));
    fprintf('Local 2 phase %d: %d predictions, alpha %.2f, sigma %.2f, max |delta H| %.12g.\n', ...
        phase_id,numel(rows),alpha,sigma,max(abs(updated(rows)-h(rows))));
end
end


