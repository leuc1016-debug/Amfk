function result = terr_iteration_rmse(base_dir, mode, K_to_plot, n_points, seed, output_dir, point_dir)
% Keep a common finite coordinate set across all iteration snapshots.
if nargin < 6, output_dir = fullfile(base_dir, 'Result_RMSE'); end
if nargin < 7, point_dir = base_dir; end
validateattributes(K_to_plot, {'numeric'}, {'integer','>=',1,'<=',9,'vector'});
m_list = [4,11,36,52,63,88,521,4110,41];
phase_labels = {'Squ','Sme','Tri','Pen','Hex','Hex_{8}','D-Pen','Hex_{10}','Dia'};
iterations = 0:4;
ni = numel(iterations);
nk = numel(K_to_plot);
data_dir = fullfile(fileparts(base_dir), 'Data');
sample_para = cell(1,nk);
truth = cell(1,nk);
requested_counts = zeros(1,nk);
prediction = cell(ni,nk);
reference_conflicts = cell(1,nk);
unavailable_points = cell(1,nk);
iter_end_indices = zeros(1,ni);
source_files = cell(ni,1);
for j = 1:nk
    K = K_to_plot(j);
    if strcmp(mode,'single')
        filename = sprintf('selectedPoints_%d.mat', K);
        field = 'sample_para';
    elseif strcmp(mode,'all')
        filename = sprintf('fixpoint%d.mat', K);
        field = 'sample_para';
    else
        error('Unknown mode: %s',mode);
    end
    P = load(fullfile(point_dir, filename), field);
    coords = unique(round(P.(field)(:,1:2), 4), 'rows', 'stable');
    if strcmp(mode,'single') && m_list(K) == 41, coords = coords(coords(:,2)<0.41,:); end
    requested_counts(j) = size(coords,1);
    S = load(fullfile(data_dir,sprintf('Data%d_5.mat',m_list(K))));
    D = S.(sprintf('data%d',m_list(K)));
    D = D(all(isfinite(D(:,1:3)),2),:);
    if size(D,2)>=4, D = D(D(:,4)==m_list(K),:); end
    % Match the reference scripts' first-row rule and report conflicts.
    [keys,first_truth,group] = unique(round(D(:,1:2),4),'rows');
    spread = accumarray(group,D(:,3),[],@max)-accumarray(group,D(:,3),[],@min);
    [found,loc] = ismember(coords,keys,'rows');
    conflict_keys = keys(loc(found),:);
    conflict_keys = conflict_keys(spread(loc(found))>1e-10,:);
    reference_conflicts{j} = D(ismember(round(D(:,1:2),4),conflict_keys,'rows'),:);
    unavailable_points{j} = coords(~found,:);
    if any(spread(loc(found))>1e-10)
        warning('Phase %d has conflicting duplicate reference energies; using the first file row, as in the reference scripts.',m_list(K));
    end
    energy = D(first_truth,3);
    sample_para{j} = coords(found,:);
    truth{j} = energy(loc(found));
    if strcmp(mode,'all')
        sample_para{j} = coords;
        truth{j} = nan(size(coords,1),1);
        truth{j}(found) = energy(loc(found));
    end
end
for i = 1:ni
    source_files{i} = fullfile(base_dir,sprintf('TSUM0912_%d.mat',iterations(i)));
    S = load(source_files{i},'SUM');
    assert(iscell(S.SUM) && size(S.SUM,2)>=4,'Invalid SUM in %s.',source_files{i});
    iter_end_indices(i) = size(S.SUM,1);
    row = S.SUM(end,:);
    for j = 1:nk
        K = K_to_plot(j);
        xy = round(row{3}{K},4);
        h = row{4}{K}(:);
        assert(size(xy,1)==numel(h),'Coordinate/energy size mismatch.');
        [keys,first] = unique(xy,'rows','stable');
        assert(numel(first)==size(xy,1),'Duplicate prediction coordinates in phase %d.',m_list(K));
        [found,loc] = ismember(sample_para{j},keys,'rows');
        pred = nan(size(sample_para{j},1),1);
        pred(found) = h(first(loc(found)));
        prediction{i,j} = pred;
    end
    fprintf('Iteration %d: final SUM row %d\n',iterations(i),iter_end_indices(i));
    clear S row
end
error_matrix = nan(ni,nk);
counts = zeros(1,nk);
available_counts = zeros(1,nk);
stream = RandStream('mt19937ar','Seed',seed);
for j = 1:nk
    values = cat(2,prediction{:,j});
    keep = find(all(isfinite(values),2) & isfinite(truth{j}));
    unavailable_points{j} = [unavailable_points{j}; sample_para{j}(~all(isfinite(values),2),:)];
    available_counts(j) = numel(keep);
    if strcmp(mode,'single')
        assert(numel(keep)>=n_points, ...
            'Phase %d has only %d common valid points; cannot sample %d unique points.', ...
            m_list(K_to_plot(j)),numel(keep),n_points);
        keep = keep(randperm(stream,numel(keep),n_points));
    end
    if strcmp(mode,'all')
        % Preserve the saved test set; missing predictions are not zero errors.
        keep = (1:size(values,1))';
    end
    sample_para{j} = sample_para{j}(keep,:);
    truth{j} = truth{j}(keep);
    counts(j) = numel(keep);
    for i = 1:ni
        prediction{i,j} = values(keep,i);
        if ~isempty(keep) && all(isfinite(values(keep,i))) && all(isfinite(truth{j}))
            % Root mean squared error over the same fixed test points.
            error_matrix(i,j) = norm(values(keep,i)-truth{j},2)/sqrt(numel(keep));
        elseif strcmp(mode,'all')
            warning('Phase %d, iteration %d: incomplete fixed-point values; err=NaN.',...
                m_list(K_to_plot(j)),iterations(i));
        end
    end
    fprintf('Phase %d: requested %d, common %d, evaluated %d\n',m_list(K_to_plot(j)),requested_counts(j),available_counts(j),counts(j));
    if counts(j)==0, warning('No common valid points for phase %d.',m_list(K_to_plot(j))); end
end
iter_legend = arrayfun(@(i) sprintf('$k=%d$',i),iterations,'UniformOutput',false);
result = struct('error_matrix',error_matrix,'sample_para',{sample_para},...
    'truth',{truth},'prediction',{prediction},'counts',counts,...
    'requested_counts',requested_counts,'available_counts',available_counts,...
    'iterations',iterations,'iter_end_indices',iter_end_indices,...
    'iter_legend',{iter_legend},'phase_ids',m_list(K_to_plot),...
    'source_files',{source_files},'metric','RMSE = norm(H_pred-H_true,2)/sqrt(N)');
result.reference_conflicts = reference_conflicts;
result.unavailable_points = unavailable_points;
if ~isfolder(output_dir), mkdir(output_dir); end
if strcmp(mode,'single'), stem = sprintf('K%d_fixed_rmse',K_to_plot); else, stem = 'all_phases_fixed_rmse'; end
save(fullfile(output_dir,[stem '.mat']),'-struct','result');
[ii,jj] = ndgrid(1:ni,1:nk);
iteration_col = reshape(iterations(ii(:)),[],1);
phase_col = reshape(m_list(K_to_plot(jj(:))),[],1);
count_col = reshape(counts(jj(:)),[],1);
T = table(iteration_col,phase_col,count_col,error_matrix(:),...
    'VariableNames',{'Iteration','PhaseLabel','PointCount','Error'});
writetable(T,fullfile(output_dir,[stem '.csv']));
fig = figure('Color','w','Position',[100,100,1800,580]);
ax = axes(fig); hold(ax,'on');
colors = [0.12,0.47,0.71;1,0.5,0.05;0.4,0.55,0.25;0.8,0.4,0;0.45,0.2,0.6;0.1,0.6,0.55];
plot_values = error_matrix;
plot_values(plot_values<=0) = NaN;
if any(error_matrix(:)==0), warning('Exact zero errors retained in MAT/CSV; not visible on log axis.'); end
if strcmp(mode,'single')
    phase_colors = [57,117,54;255,210,105;106,27,154;255,50,155;0,51,153;129,115,155;249,128,101;0,255,120;0,201,232]/255;
    for i=1:ni
        bar(ax,i,plot_values(i),0.6,'FaceColor',phase_colors(K_to_plot,:),...
            'FaceAlpha',0.2+0.7*i/ni,'LineWidth',1);
    end
    set(ax,'XTick',1:ni,'XTickLabel',iter_legend,'TickLabelInterpreter','latex');
    xlim(ax,[0.4 ni+0.6]);
else
    width = 0.8/ni;
    handles = gobjects(1,ni);
    % Suppress only consecutive equal errors, preserving the earliest color.
    for i=2:ni
        previous = error_matrix(i-1,:);
        current = error_matrix(i,:);
        scale = max(abs(previous),abs(current));
        repeated = isfinite(previous) & isfinite(current) & ...
            abs(current-previous)<=1e-12.*scale;
        plot_values(i,repeated) = NaN;
    end
    for i=1:ni
        handles(i) = bar(ax,NaN,NaN,width,...
            'FaceColor',colors(i,:),'FaceAlpha',0.05+0.9*i/ni,...
            'EdgeColor',colors(i,:)*0.8,'LineWidth',1);
    end
    for j=1:nk
        visible_iters = find(isfinite(plot_values(:,j)));
        for p=1:numel(visible_iters)
            i = visible_iters(p);
            x = j+(p-(numel(visible_iters)+1)/2)*width;
            bar(ax,x,plot_values(i,j),width,'FaceColor',colors(i,:),...
                'FaceAlpha',0.05+0.9*i/ni,'EdgeColor',colors(i,:)*0.8,...
                'LineWidth',1,'HandleVisibility','off');
        end
    end
    set(ax,'XTick',1:nk,'XTickLabel',phase_labels(K_to_plot),'TickLabelInterpreter','tex');
    legend(ax,handles,iter_legend,'Interpreter','latex','Location','northeast',...
        'Orientation','vertical','FontSize',18,'Box','on','Color','white');
    xlim(ax,[0.44 nk+0.56]);
end
set(ax,'YScale','log','LineWidth',2.2,'Layer','top','Box','on',...
    'TickLength',[0.01 0.025],'TickDir','in','FontName','Times New Roman','FontSize',24);
%ylabel(ax,'$\varepsilon^{\mathrm{FE}}$','Interpreter','latex','Rotation',0);
ylabel(ax,'$\mathcal{E}^{\mathrm{FE}}$', ...
    'Interpreter','latex','FontSize',33,'Rotation',0, ...
    'HorizontalAlignment','right','VerticalAlignment','middle');
positive = error_matrix(isfinite(error_matrix)&error_matrix>0);
if ~isempty(positive)
    headroom = 2;
    if strcmp(mode,'all'), headroom = 8; end
    ylim(ax,[min(positive)*0.5,max(positive)*headroom]);
end
%grid(ax,'off');
exportgraphics(fig,fullfile(output_dir,[stem '.png']),'Resolution',300);
exportgraphics(fig,fullfile(output_dir,[stem '.pdf']),'ContentType','vector');
savefig(fig,fullfile(output_dir,[stem '.fig']));
fprintf('Saved results: %s\n',fullfile(output_dir,stem));
end
