% T-system AMFK: initial phase diagram and one result after each full update.
close all
clear
clc
cd(fileparts(mfilename('fullpath')));
set(groot,'defaultFigureUnits','pixels');
set(groot,'defaultFigurePosition',[50,50,640,480]);

% Initial model, including phase 41.
main_for1_step0
main_add41_step2
T_TIMING = finish_timing_step(T_TIMING,1,t_iteration_clock);
show_iteration_result(SUM,m_list,0);

t_iteration_clock = tic;
main_for1_step1_41
T_TIMING = finish_timing_step(T_TIMING,2,t_iteration_clock);
show_iteration_result(SUM,m_list,1);

t_iteration_clock = tic;
main_for3_step30107_41
T_TIMING = finish_timing_step(T_TIMING,3,t_iteration_clock);
show_iteration_result(SUM,m_list,2);

t_iteration_clock = tic;
main_for2_step309034_6388
T_TIMING = finish_timing_step(T_TIMING,4,t_iteration_clock);
show_iteration_result(SUM,m_list,3);

t_iteration_clock = tic;
main_for4_441
T_TIMING = finish_timing_step(T_TIMING,5,t_iteration_clock);
show_iteration_result(SUM,m_list,4);

% Complete all timing before the SCFT correction.
T_TIMING = report_timing(T_TIMING);

% Final local SCFT correction and smoothed display (not timed).
main_scft;

function show_iteration_result(history,m_list,iteration)
SC_SUM_TRAIN = history{end,1};
SC_SUM_TRAINH_H = history{end,2};
SC_TEST_PARA = history{end,3};
SC_TEST_H = history{end,4};
ht_sc_T0806;
hold on;
ht_T_boundary_new;
hold off;
view(0,90);
ax=gca;
set(gcf,'Color','white','Name',sprintf('T phase diagram: k = %d',iteration), ...
    'NumberTitle','off','Tag','T_iteration_result','UserData',iteration);
set(ax,'Units','normalized','Position',[0.19,0.19,0.76,0.70], ...
    'Box','on','Layer','top','LineWidth',1.5,'TickLength',[0,0], ...
    'FontName','Times New Roman','FontSize',24, ...
    'XTick',[0.1,0.3,0.5,0.7],'YTick',[0.24,0.36,0.46]);
xlim(ax,[0.1,0.7]); ylim(ax,[0.2,0.46]);
xlabel(ax,'$f_B$','Interpreter','latex','FontSize',28);
ylabel(ax,'$\chi$','Interpreter','latex','FontSize',28,'Rotation',0);
if iteration==0
    title(ax,'Initial phase diagram','Interpreter','none','FontSize',24);
else
    title(ax,sprintf('Iteration %d',iteration),'Interpreter','none','FontSize',24);
end
drawnow;
end


function timing = finish_timing_step(timing,row,iteration_clock)
% Called before the corresponding figure and before SCFT correction.
timing.total_s(row) = toc(iteration_clock);
timing.online_s(row) = sum(timing.phase_online_s(row,:));
timing.offline_s(row) = timing.total_s(row) - timing.online_s(row);
fprintf('Iteration %d: total = %.6f s, online = %.6f s, offline = %.6f s\n', ...
    row-1,timing.total_s(row),timing.online_s(row),timing.offline_s(row));
end

function timing = report_timing(timing)
timing.by_iteration = table((0:4)',timing.total_s,timing.online_s,timing.offline_s, ...
    'VariableNames',{'Iteration','Total_s','Online_s','Offline_s'});
phase_total = sum(timing.phase_total_s,1)';
phase_online = sum(timing.phase_online_s,1)';
timing.by_phase = table(timing.phase_ids(:),phase_total,phase_online,phase_total-phase_online, ...
    'VariableNames',{'PhaseID','Total_s','Online_s','Offline_s'});
% Shared preparation/assembly belongs to offline time, not one specific phase.
timing.shared_offline_s = sum(timing.total_s) - sum(phase_total);
timing.updates = table(sum(timing.total_s(2:5)),sum(timing.online_s(2:5)), ...
    sum(timing.offline_s(2:5)),'VariableNames',{'Total_s','Online_s','Offline_s'});
timing.overall = table(sum(timing.total_s),sum(timing.online_s),sum(timing.offline_s), ...
    'VariableNames',{'Total_s','Online_s','Offline_s'});

fprintf('\n===== T 计算时间统计（秒，不含 SCFT 校准）=====\n');
fprintf('各步耗时：k=0 为初始建模，k=1:4 为四次迭代。\n');
disp(timing.by_iteration);
fprintf('第 1～4 次迭代合计：总计算 %.6f s，在线 %.6f s，离线 %.6f s。\n', ...
    timing.updates.Total_s,timing.updates.Online_s,timing.updates.Offline_s);
fprintf('包含初始建模的合计：总计算 %.6f s，在线 %.6f s，离线 %.6f s。\n', ...
    timing.overall.Total_s,timing.overall.Online_s,timing.overall.Offline_s);
fprintf('各相态累计（k=0:4，PhaseID 与 m_list 对应）：\n');
disp(timing.by_phase);
% fprintf('共享预处理及汇总：%.6f s（已计入离线总时间）。\n',timing.shared_offline_s);
% fprintf('在线为训练后 gPC/MFK 的测试点预测（含不确定性），离线 = 总计算 - 在线。\n');
% fprintf('不计工具箱初始化、绘图、历史 SCFT 求解及接下来的 SCFT 校准。\n');
% fprintf('统计保存在工作区 T_TIMING；T_TIMING.updates 为第 1～4 次迭代合计。\n');
end
