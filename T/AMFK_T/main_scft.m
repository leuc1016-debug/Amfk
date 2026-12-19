%% 用离散背景点上的两相能量比较，局部修正最后一次迭代的 41 相
% 主程序 SUM_mainT0415 在完成 k=4 后调用本文件，也可在已有 SUM 时单独运行。
% “34 条待补记录”是 16 条相态 4 + 18 条相态 41 的能量记录，不是 34 个位置。
% 本文件读取已有 Data4_5.mat / Data41_5.mat，不运行新的 SCFT 求解器。
% 输出 SCFT_correction：记录清单、能量比较表、局部区域和修正后的标签。
% SUM、SUM_TRAIN 和原始 MAT 文件均保持不变；这里只修正相图标签。

%% 1. 画最后一次迭代的背景点，提取其中的 41 相位置
plot_final_background_points;
scft_here = fileparts(mfilename('fullpath'));
scft_data_dir = fullfile(fileparts(scft_here),'Data');

%% 2. 识别待补记录，比较相态 4 和 41 的已有能量，再进行局部替换
SCFT_correction = compare_and_replace(SUM, m_list, T_background, scft_data_dir);

% 背景点图出现后，在命令窗口突出显示两相待补的样本记录数。
% 按“相态 + 坐标”计数；已有数据库能量也可能尚未用于训练。
scft_pending4 = nnz(SCFT_correction.additional_records.Phase == 4);
scft_pending41 = nnz(SCFT_correction.additional_records.Phase == 41);
fprintf('\n========== SCFT 校准待补样本统计 ==========\n');
fprintf('背景参数位置：%d 个（每个位置比较相态 4 和 41）。\n', ...
    height(SCFT_correction.comparison));
fprintf('phase 4 ：%d 条\n', scft_pending4);
fprintf('phase 41：%d 条\n', scft_pending41);


%% 3. 直接显示校准并光滑后的相图
% fprintf('\n待补记录：相态 4 为 %d 条，相态 41 为 %d 条，共 %d 条。\n', ...
%     nnz(SCFT_correction.additional_records.Phase==4), ...
%     nnz(SCFT_correction.additional_records.Phase==41), ...
%     height(SCFT_correction.additional_records));
% fprintf('已有数据库可提供 %d 条，尚缺 %d 条；本次新运行 SCFT 次数为 0。\n', ...
%     nnz(SCFT_correction.additional_records.Available), ...
%     nnz(~SCFT_correction.additional_records.Available));
% disp(SCFT_correction.additional_records);
% disp(SCFT_correction.comparison);
% disp(SCFT_correction.regions);
% fprintf('\n与 chi=0.25 上下判据冲突的局部能量记录（保留原值）：\n');
% disp(SCFT_correction.local_energy_conflicts);
% fprintf('只匹配坐标时可以 round；自由能不应随坐标一起 round 到 4 位小数。\n');
SCFT_display = plot_scft_phase_smooth(SCFT_correction);
SCFT_correction.corrected_figure = SCFT_display.figure;
SCFT_correction.background_figure = T_background.figure;
% 如需另外保存记录清单，可取消下一行注释：
% writetable(SCFT_correction.additional_records,fullfile(scft_here,'SCFT_additional_records.csv'));

function result = compare_and_replace(history, phase_ids, background, data_dir)
points = background.coordinates;
original_labels = background.labels;
corrected_labels = original_labels;
query_indices = background.phase41_indices;
query_points = points(query_indices,:);
step = background.background_step;

% A. 按细网格的八邻域连通性识别局部 41 相区域，避免用一个大矩形覆盖其他相。
component = phase41_components(points, original_labels);

% B. 读取已存储的两相能量。第四列的相态编号必须匹配，NaN 表示缺少记录。
file4 = fullfile(data_dir,'Data4_5.mat');
file41 = fullfile(data_dir,'Data41_5.mat');
data4 = load(file4,'data4');
data41 = load(file41,'data41');
[H4, rows4] = stored_energy(data4.data4,4,query_points);
[H41, rows41] = stored_energy(data41.data41,41,query_points);
gap = H41-H4;                         % 正值：相态 4 的自由能更低
valid = isfinite(H4) & isfinite(H41);
roundoff = 16*eps(max([ones(size(H4)),abs(H4),abs(H41)],[],2));
decision = zeros(size(H4));           % 0 表示没有足够信息决定替换
decision(valid & gap>roundoff) = 4;
decision(valid & gap<-roundoff) = 41;
status = repmat("missing_energy",size(H4));
status(valid) = "tie";
status(decision==4) = "phase4_lower";
status(decision==41) = "phase41_lower";

% C. 用所有历史训练位置判断哪些记录已训练过，按“相态 + 坐标”统计新增记录。
was_trained = false(size(query_points,1),2);
all_training_points = cell(1,2);
pair_ids = [4,41];
for p = 1:2
    phase_index = find(phase_ids==pair_ids(p));
    training_points = zeros(0,2);
    for r = 1:size(history,1)
        row_training = history{r,1};
        if numel(row_training)>=phase_index && ~isempty(row_training{phase_index})
            training_points = [training_points;row_training{phase_index}(:,1:2)]; %#ok<AGROW>
        end
    end
    was_trained(:,p) = ismember(query_points,round(training_points,4),'rows');
    all_training_points{p} = unique(round(training_points,4),'rows');
end
comparison = table(query_points(:,1),query_points(:,2),component(query_indices), ...
    H4,H41,gap,decision,status,was_trained(:,1),was_trained(:,2),rows4,rows41, ...
    'VariableNames',{'chi','f_B','Region','H4','H41','H41_minus_H4','PreferredPhase', ...
    'Status','PreviouslyTrained4','PreviouslyTrained41','DatabaseRows4','DatabaseRows41'});
additional_records = table;
energies = [H4,H41];
for p = 1:2
    take = ~was_trained(:,p);
    records = table(repmat(pair_ids(p),nnz(take),1),query_points(take,1), ...
        query_points(take,2),energies(take,p),isfinite(energies(take,p)), ...
        'VariableNames',{'Phase','chi','f_B','StoredEnergy','Available'});
    additional_records = [additional_records;records]; %#ok<AGROW>
end

% D. 在 chi=0.25 两侧分别处理连通子域，但不按 chi 强制指定相态。
% 补用子域边界外一个背景网格宽度内、两相均已训练位置的原始精度记录。
% 其余新增记录仍限于原来的 23 个背景位置，不另增加待补计算位置。
% 完整能量比较一致时整块替换；缺能量位置可由这一局部一致性推断，
% comparison 中仍保留 NaN。比较冲突时只按最近完整记录作局部判断。
% 这一步修复旧版“每点只覆盖半格”及“无背景点的窄岛完全漏掉”的问题。
[corrected_labels,regions,support,used_support] = replace_local_regions( ...
    points,original_labels,component,data4.data4,data41.data41,step,query_points,all_training_points);
expected = zeros(height(support),1);
expected(support.chi<0.25)=41;
expected(support.chi>0.25)=4;
conflict = expected~=0 & support.PreferredPhase~=0 & support.PreferredPhase~=expected;
support.ExpectedPhase = expected;
support.ConflictsWithChiRule = conflict;
local_conflicts = support(used_support & conflict,:);
result = struct('coordinates',points,'original_labels',original_labels, ...
    'corrected_labels',corrected_labels,'component',component, ...
    'comparison',comparison,'additional_records',additional_records,'regions',regions, ...
    'data_files',{{file4,file41}},'new_scft_solves',0);
result.paired_database = support;
result.local_energy_conflicts = local_conflicts;
result.partition_chi = 0.25;  % 仅划分子域；最终相态仍由能量比较决定
result.training_energy_audit = audit_training_energies(history,phase_ids,data4.data4,data41.data41);
result.counts = struct('phase41_background_locations',numel(query_indices), ...
    'paired_energy_locations',nnz(valid),'missing_energy_locations',nnz(~valid), ...
    'existing_training_records',nnz(was_trained), ...
    'not_previously_trained_records',nnz(~was_trained), ...
    'available_not_previously_trained_records',nnz(isfinite(energies) & ~was_trained), ...
    'changed_dense_points',nnz(corrected_labels~=original_labels));
end

function [corrected,summary,support,used] = replace_local_regions(points,labels,component,data4,data41,step,query_points,training_points)
% 建立已有配对能量表。不把插值文件或代理预测作为 SCFT 观测。
keys4=round(data4(data4(:,4)==4 & all(isfinite(data4(:,1:3)),2),1:2),4);
keys41=round(data41(data41(:,4)==41 & all(isfinite(data41(:,1:3)),2),1:2),4);
paired=intersect(keys4,keys41,'rows');
background_point=ismember(paired,query_points,'rows');
trained4=ismember(paired,training_points{1},'rows');
trained41=ismember(paired,training_points{2},'rows');
eligible=background_point | (trained4 & trained41);
paired=paired(eligible,:);
H4=stored_energy(data4,4,paired); H41=stored_energy(data41,41,paired);
gap=H41-H4; tolerance=16*eps(max([ones(size(H4)),abs(H4),abs(H41)],[],2));
winner=zeros(size(gap));winner(gap>tolerance)=4;winner(gap<-tolerance)=41;
support=table(paired(:,1),paired(:,2),H4,H41,gap,winner, ...
    'VariableNames',{'chi','f_B','H4','H41','H41_minus_H4','PreferredPhase'});
support.OriginalBackgroundPoint=background_point(eligible);
support.PreviouslyTrained4=trained4(eligible);
support.PreviouslyTrained41=trained41(eligible);
used=false(height(support),1);corrected=labels;
rows=cell(0,10);
for region=1:max(component)
    for side=1:2
        if side==1
            side_mask=points(:,1)<.25;paired_side=paired(:,1)<.25;side_name="below_0.25";
        else
            side_mask=points(:,1)>=.25;paired_side=paired(:,1)>=.25;side_name="at_or_above_0.25";
        end
        members=find(component==region & side_mask);
        if isempty(members),continue;end
        bounds=[min(points(members,1)),max(points(members,1)), ...
            min(points(members,2)),max(points(members,2))];
        % 邻近记录必须位于同一侧，防止下方的相态 41 判断传播到上方。
        near=paired_side & paired(:,1)>=bounds(1)-step(1)-1e-10 ...
            & paired(:,1)<=bounds(2)+step(1)+1e-10 ...
            & paired(:,2)>=bounds(3)-step(2)-1e-10 ...
            & paired(:,2)<=bounds(4)+step(2)+1e-10;
        samples=find(near);used(samples)=true;
        if isempty(samples)
            rule="no_paired_support";
        elseif all(winner(samples)==4)
            corrected(members)=4;rule="whole_local_region_to_4";
        elseif all(winner(samples)==41)
            rule="retain_local_41";
        else
            % 结果混合时用最近配对记录划分局部，不扩展到其他相态区域。
            distance_chi=(points(members,1)-paired(samples,1)')/step(1);
            distance_f=(points(members,2)-paired(samples,2)')/step(2);
            [distance,nearest]=min(distance_chi.^2+distance_f.^2,[],2);
            change=distance<=2+1e-10 & winner(samples(nearest))==4;
            corrected(members(change))=4;rule="mixed_energy_local_cells";
        end
        rows(end+1,:)={region,side_name,bounds(1),bounds(2),bounds(3),bounds(4), ...
            numel(members),numel(samples),nnz(corrected(members)~=labels(members)),rule}; %#ok<AGROW>
    end
end
summary=cell2table(rows,'VariableNames',{'Region','ChiSide','ChiMin','ChiMax','FMin','FMax', ...
    'DensePoints','PairedSupportPoints','ChangedPoints','Rule'});
end

function result = audit_training_energies(history,phase_ids,data4,data41)
% 核对实际送入训练的能量与当前数据库，分别标记四舍五入和数据版本差异。
records=zeros(0,7);ids=[4,41];databases={data4,data41};
for p=1:2
    j=find(phase_ids==ids(p));training=zeros(0,3);
    for r=1:size(history,1)
        xy=history{r,1}{j};h=history{r,2}{j};
        if ~isempty(xy),training=[training;round(xy(:,1:2),4),h(:)];end %#ok<AGROW>
    end
    training=unique(training,'rows');
    h=stored_energy(databases{p},ids(p),training(:,1:2));
    difference=training(:,3)-h;
    is_rounded=isfinite(h) & abs(difference)>1e-12 & abs(training(:,3)-round(h,4))<1e-12;
    records=[records;repmat(ids(p),size(training,1),1),training,h,difference,is_rounded]; %#ok<AGROW>
end
result=array2table(records,'VariableNames',{'Phase','chi','f_B','TrainingEnergy', ...
    'DatabaseEnergy','TrainingMinusDatabase','RoundedTo4Decimals'});
end

function component = phase41_components(points, labels)
% graph/conncomp 不需要 Image Processing Toolbox；只连接相邻的 41 相细网格点。
component = zeros(size(labels));
selected = find(labels==41);
if isempty(selected), return; end
keys = round(points(selected,:)*1e4);
steps = zeros(1,2);
for axis_index = 1:2
    spacing = diff(unique(round(points(:,axis_index)*1e4)));
    if isempty(spacing), steps(axis_index)=10; else, steps(axis_index)=min(spacing); end
end
offsets = [steps(1) 0;0 steps(2);steps;steps(1) -steps(2)];
from = []; to = [];
for k = 1:4
    [found,neighbour] = ismember(keys+offsets(k,:),keys,'rows');
    from = [from;find(found)]; to = [to;neighbour(found)]; %#ok<AGROW>
end
component(selected) = conncomp(graph(from,to,[],numel(selected)))';
end

function [energy,counts] = stored_energy(data, phase, points)
% 只用有效且相态编号匹配的存储记录；若同一点有多条记录，取最低能量。
valid = all(isfinite(data(:,1:3)),2) & data(:,4)==phase;
data = data(valid,:);
energy = nan(size(points,1),1); counts = zeros(size(energy));
keys = round(data(:,1:2),4);
for i = 1:size(points,1)
    selected = all(keys==points(i,:),2);
    counts(i) = nnz(selected);
    if any(selected), energy(i)=min(data(selected,3)); end
end
end
