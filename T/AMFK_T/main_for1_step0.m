uqlab_path = fullfile(fileparts(fileparts(mfilename('fullpath'))),'UQLab_Rel2.1.0');
addpath(genpath(uqlab_path));  % 浣跨敤genpath娣诲姞鎵鏈夊瓙鏂囦欢澶?

% 淇濆瓨褰撳墠璺緞
current_path = path;

% 灏濊瘯鍒濆鍖朥QLab
try
    uqlab;  % 杩欎細鍚姩UQLab鍥惧舰鐣岄潰鎴栧懡浠よ鐣岄潰
    disp('UQLab鍒濆鍖栨垚鍔燂紒');

    % 楠岃瘉UQLab鏄惁鐪熺殑鍦ㄥ伐浣?
    if exist('uq_createInput', 'file')
        disp('鉁?uq_createInput 鐜板湪鍙互璇嗗埆浜嗭紒');
    else
        disp('鉁?UQLab鍙兘浠嶆湭姝ｇ‘鍔犺浇');
    end

catch ME
    disp('UQLab鍒濆鍖栧け璐?');
    disp(ME.message);
end

clear
clc

addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))),'dace','dace'));

% 鍔犺浇杈圭晫鏁版嵁
% Wall-clock accounting for k=0 and iterations k=1:4, in seconds.
% Start after toolbox initialization. The root entry stops before plotting.
T_TIMING.phase_ids = [4,11,36,52,63,88,521,4110,41];
T_TIMING.total_s = zeros(5,1);
T_TIMING.online_s = zeros(5,1);
T_TIMING.offline_s = zeros(5,1);
T_TIMING.phase_total_s = zeros(5,9);
T_TIMING.phase_online_s = zeros(5,9);
t_iteration_clock = tic;

AR = load(fullfile(fileparts(fileparts(mfilename('fullpath'))),'Data','Boundary_R.mat')).R;
AL = load(fullfile(fileparts(fileparts(mfilename('fullpath'))),'Data','Boundary_L.mat')).L;

% 鍙傛暟璁剧疆
dchi = 0.001; ds = 0.001;
xa = 0.24; xb = 0.46; ya = 0.1; yb = 0.7;
region_bounds = [xa, xb, ya, yb];

alltest_chi = xa:dchi:xb;
alltest_f = ya:ds:yb;

% 鐢熸垚缃戞牸鍙傛暟鐐?
[techi, tef] = meshgrid(alltest_chi, alltest_f);
alltest_para = [techi(:), tef(:)];

% 杈圭晫瀹氫箟鍜屾彃鍊?
alltrain_chi = [0.24; 0.26; 0.28; 0.46];
bL = [0.125; 0.1; 0.1; 0.1];
bR = [0.55; 0.675; 0.7; 0.7];

% 閫夋嫨鍦ㄨ竟鐣屽唴鐨勬祴璇曞弬鏁?
test_chi = alltest_chi(alltest_chi >= min(alltrain_chi) & alltest_chi <= max(alltrain_chi));
L = round(interp1(alltrain_chi, bL, test_chi, 'pchip'), 4);
R = round(interp1(alltrain_chi, bR, test_chi, 'pchip'), 4);

% 鏋勫缓娴嬭瘯鍙傛暟鐭╅樀
Alltest_para = [];
for i = 1:length(test_chi)
    valid_f = alltest_f(alltest_f >= L(i) & alltest_f <= R(i));
    Alltest_para = [Alltest_para; test_chi(i) * ones(length(valid_f), 1), valid_f(:)];
end

% 妯″瀷鍒楄〃
m_list = [4, 11, 36, 52, 63, 88, 521, 4110];

%% 鍏ㄥ眬澶勭悊锛氱█鐤忕綉鏍煎拰gPC鍒嗘瀽
SC_SUM_TRAIN = cell(length(m_list), 1);
SC_SUM_TRAINH_H = cell(length(m_list), 1);
SC_TEST_PARA = cell(length(m_list), 1);
SC_TEST_H = cell(length(m_list), 1);
SC_TEST_uq = cell(length(m_list), 1);
SUM_TRAIN = cell(length(m_list), 1);
for i = 1:length(m_list)
    t_phase_clock = tic;
    m = m_list(i);

    % 鍔犺浇璁粌鏁版嵁
    if m == 11
    % 11鍔犱簡涓浜涜竟鐣岀偣
        filename = fullfile(fileparts(fileparts(mfilename('fullpath'))),'Data','sparse_grid',['inital_sparse_grid0701_' num2str(m) '.mat']);
    elseif m==41
         filename = fullfile(fileparts(fileparts(mfilename('fullpath'))),'Data','sparse_grid',['sparse_grid' num2str(m) '_3.mat']);
    else
        filename = fullfile(fileparts(fileparts(mfilename('fullpath'))),'Data','sparse_grid',['sparse_grid' num2str(m) '_2.mat']);
    end

    data = load(filename, 'Aim_data');
    A_trainall = data.Aim_data;

    % 鍘婚櫎閲嶅琛?
    [~, ia] = unique(A_trainall(:, 1:2), 'rows', 'stable');
    A_trainall = A_trainall(ia, :);

    % 璁粌鏁版嵁
    train = A_trainall;

    % 娴嬭瘯鏁版嵁澶勭悊
    test_para = Alltest_para(Alltest_para(:,2) >= AL(m) & Alltest_para(:,2) <= AR(m), :);

    % gPC鍒嗘瀽
    train_para = train(:, 1:2);
    train_H = train(:, 3);
    model_region_bounds = [xa, xb, AL(m), AR(m)];

    [test_H, Y_std, ~, t_prediction_s] = ...
        gPC_le_uq(train_para, train_H, model_region_bounds, test_para);

    % 瀛樺偍缁撴灉
    SC_SUM_TRAIN{i,1} = train_para;
    SC_SUM_TRAINH_H{i,1} = train_H;
    SC_TEST_PARA{i,1} = test_para;
    SC_TEST_H{i,1} = test_H;
    SC_TEST_uq{i,1} = Y_std * ones(length(test_H), 1);
    SUM_TRAIN{i,1} = train(:, 1:3);
    T_TIMING.phase_total_s(1,i) = toc(t_phase_clock);
    T_TIMING.phase_online_s(1,i) = t_prediction_s;
end

Noexist=cell(8,1);
SUM = {SC_SUM_TRAIN, SC_SUM_TRAINH_H, SC_TEST_PARA, SC_TEST_H, SC_TEST_uq,Noexist};

