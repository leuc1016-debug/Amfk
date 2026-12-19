function display_result = plot_scft_phase_smooth(result)
% 校准后相图的显示光滑化。
% 调用：SCFT_display = plot_scft_phase_smooth(SCFT_correction);
% 复用 Figure_S8/Step4_1229/smooth_sampling_background.m 中的局部边界
% 移动平均、高斯圆角和尖端衔接；输入改为 main_scft 的 corrected_labels。
% 仅处理显示副本，不重新比较旧代理能量，不修改 SUM、训练集或校准标签。
% 只显示一张图，不保存图片，不计入主程序的在线/离线时间。

bg = smooth_sampling_background(result);
fig = figure('Color','white','Position',[120 100 760 560], ...
    'Name','Local SCFT correction: smoothed display', ...
    'NumberTitle','off','Tag','T_SCFT_smoothed_result');
ax = axes(fig);
image(ax,'XData',[bg.x(1,1) bg.x(1,end)], ...
    'YData',[bg.y(1,1) bg.y(end,1)],'CData',bg.rgb,'AlphaData',bg.alpha);
set(ax,'YDir','normal');
hold(ax,'on');
ht_T_boundary_new; % 保留原有 SCFT 参考黑线，不把它作为此次计算的边界。
view(ax,0,90);
set(ax,'Units','normalized','Position',[.18 .18 .76 .72], ...
    'Box','on','Layer','top','LineWidth',1.5,'TickLength',[0 0], ...
    'FontName','Times New Roman','FontSize',24, ...
    'XTick',[.1 .3 .5 .7],'YTick',[.24 .36 .46]);
xlim(ax,[.1 .7]); ylim(ax,[.2 .46]);
xlabel(ax,'$f_B$','Interpreter','latex','FontSize',28);
ylabel(ax,'$\chi$','Interpreter','latex','FontSize',28,'Rotation',0);
title(ax,'Local SCFT correction (smoothed)','Interpreter','none','FontSize',20);
display_result = bg;
display_result.figure = fig;
display_result.axes = ax;
drawnow;
end

function bg = smooth_sampling_background(result)
% 局部显示参数与参考子文件一致；不对相态编号直接作数值平均。
assert(isstruct(result) && isfield(result,'coordinates') && ...
    isfield(result,'corrected_labels'),'需要 main_scft 输出的 SCFT_correction。');
points=result.coordinates(:,1:2);
winner=result.corrected_labels(:);
assert(size(points,1)==numel(winner) && all(isfinite(points(:))), ...
    '校准标签与坐标不匹配。');
assert(size(unique(points,'rows'),1)==size(points,1),'校准坐标不应重复。');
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

assert(all(ismember(winner,[0 color_ids])),'存在无法识别的相态标签。');
chi=unique(points(:,1)); f=unique(points(:,2));
assert(numel(chi)>2 && numel(f)>2,'需要二维相图网格。');
assert(numel(chi)*numel(f)<3e6,'显示网格过大。');
[~,r]=ismember(points(:,1),chi); [~,c]=ismember(points(:,2),f);
raw=zeros(numel(chi),numel(f)); raw(sub2ind(size(raw),r,c))=winner;

% 1. 在六个指定小区域内平滑边界，保留每段端点；最大横向移动 0.003。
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
end
% Nearest-cell enlargement keeps every non-target cell's phase assignment.
fq=linspace(min(f),max(f),min(2001,3*numel(f)-2));
cq=linspace(min(chi),max(chi),min(1201,3*numel(chi)-2));
[F,C]=meshgrid(fq,cq);
render=interp2(f,chi,display_labels,F,C,'nearest',0);
source_render=interp2(f,chi,raw,F,C,'nearest',0);
% Three user-marked tips/junctions: local 2-D rounding in physical coordinates.
% [f_center chi_center f_radius chi_radius]. Outside ellipses is unchanged.
corners=[.300 .266 .013 .013; .562 .292 .018 .019; .586 .290 .014 .014];
df=fq(2)-fq(1); dc=cq(2)-cq(1);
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
    soft=gaussian_membership(membership,.0018/df,.0020/dc);
    right_soft=gaussian_membership(membership,.0032/df,.0035/dc);
    soft(F>.5)=right_soft(F>.5);
    left_soft=gaussian_membership(membership,.0050/df,.0060/dc);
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
[visible,ci]=ismember(render,color_ids); ci(~visible)=1;
rgb=reshape(colors(ci(:),:),[size(F),3]);

% 保持原始有效域；chi < 0.25 的校准区域不在上述光滑范围内。
assert(isequal(render>0,source_render>0),'光滑不应改变数据有效域。');
assert(isequal(render(C<.25),source_render(C<.25)), ...
    '光滑不应改变 chi < 0.25 的校准显示。');
bg=struct('x',F,'y',C,'rgb',rgb,'alpha',double(visible), ...
    'labels',render,'source_labels',source_render,'boundary_report',report, ...
    'changed_pixels',nnz(render~=source_render),'tip_gap_changed',tip_gap_changed, ...
    'display_only',true,'source','SCFT_correction.corrected_labels');
end

function filtered = gaussian_membership(membership,sigma_f,sigma_chi)
% 可分离高斯核与参考文件的二维高斯核相同，减少大网格的显示耗时。
x=-ceil(3*sigma_f):ceil(3*sigma_f);
y=-ceil(3*sigma_chi):ceil(3*sigma_chi);
kx=exp(-.5*(x/sigma_f).^2); kx=kx/sum(kx);
ky=exp(-.5*(y/sigma_chi).^2); ky=ky/sum(ky);
filtered=conv2(ky(:),kx(:).',membership,'same');
end
