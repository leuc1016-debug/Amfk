% Run the matching local scripts from their own directory.
cd(fileparts(mfilename('fullpath')));
% Show only initial, first-iteration and second-iteration phase diagrams.
main_step0_0122
main_step1_0405
main_step2_04052
%修改对应只保留4,5的局部区域
%main_step2_0122

%% Timing summary (seconds): online = final surrogate predictions.
AB_TIMING.by_iteration = table((0:2)', AB_TIMING.total_s, ...
    AB_TIMING.online_s, AB_TIMING.offline_s, ...
    'VariableNames', {'Iteration','Total_s','Online_s','Offline_s'});
ab_phase_ids = [1;2;3;5];
ab_phase_names = {'L';'DG';'BCC';'C'};
ab_phase_total = sum(AB_TIMING.phase_total_s(:,ab_phase_ids), 1)';
ab_phase_online = sum(AB_TIMING.phase_online_s(:,ab_phase_ids), 1)';
AB_TIMING.by_phase = table(ab_phase_ids, ab_phase_names, ...
    ab_phase_total, ab_phase_online, ab_phase_total - ab_phase_online, ...
    'VariableNames', {'PhaseID','Phase','Total_s','Online_s','Offline_s'});
% Grid preparation and other shared work are not assigned to a single phase.
AB_TIMING.shared_offline_s = sum(AB_TIMING.total_s) - sum(ab_phase_total);
AB_TIMING.overall = table(sum(AB_TIMING.total_s), sum(AB_TIMING.online_s), ...
    sum(AB_TIMING.offline_s), 'VariableNames', {'Total_s','Online_s','Offline_s'});

fprintf('\n===== AB 计算时间统计（秒）=====\n');
fprintf('各迭代（本步耗时）：\n');
disp(AB_TIMING.by_iteration);
fprintf('各相态（初始至第二次迭代累计）：\n');
disp(AB_TIMING.by_phase);
fprintf('共享预处理及汇总：%.6f s（已计入离线总时间）\n', AB_TIMING.shared_offline_s);
fprintf('合计：总计算 %.6f s，在线 %.6f s，离线 %.6f s。\n', ...
    AB_TIMING.overall.Total_s, AB_TIMING.overall.Online_s, AB_TIMING.overall.Offline_s);
fprintf('在线：训练完成后的 gPC/MFK 测试点预测（含预测不确定性）。\n');
fprintf('离线 = 总计算时间 - 在线时间；不含工具箱初始化、绘图及历史 SCFT 求解耗时。\n');
fprintf('正文表 1 的离线时间还包含 SCFT 求解；本次未运行 SCFT，二者不可直接等同。\n');
fprintf('统计结果保留在工作区 AB_TIMING。\n');
