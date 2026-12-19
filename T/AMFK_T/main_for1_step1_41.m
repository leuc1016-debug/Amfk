%% 灞閮ㄥ尯鍩熷鐞?
% 瀹氫箟灞閮ㄥ尯鍩?绗竴娆″尯鍩熷垎鍓茶凯浠?娆?
Chi_min = [0.24, 0.24, 0.24];
Chi_max = [0.46, 0.46, 0.46];
F_min = [0.18, 0.4, 0.555];
F_max = [0.36, 0.55, 0.7];%0.36

% 鍑嗗鑳屾櫙鐐归泦
bk_dchi = 0.01; bk_ds = 0.01;
bk_chi = round(0.24:bk_dchi:0.46, 4);
bk_f = round(0.1:bk_ds:0.7, 4);
[Bk_chi, Bk_f] = meshgrid(bk_chi,bk_f);%
%09.21 鍧愭爣闃佃姹?1脳23涓嶩_diff0鐭╅樀瀵瑰簲
BK = [Bk_chi(:), Bk_f(:)];

% 鍔犺浇鑳介噺宸紓鏁版嵁
%E_diff_data = load('H_diff0_41.mat');
%E_diff_data = load('H_diff000_41.mat');
E_diff_data = load('H_diff_iter0_0903.mat');
E_diff = E_diff_data.H_diff_processed(:);



%SUM_TRAIN{end+1}={};

% 澶勭悊姣忎釜灞閮ㄥ尯鍩?
for k = 1:3% 澶勭悊绗簩涓尯鍩?
    nk=k;
    Z = [Chi_min(k); Chi_max(k); F_min(k); F_max(k)];
    %Z=[]
    V = [Z(2)  Z(2) Z(1)  Z(1);
         Z(3) Z(4) Z(4) Z(3)];
    % 瑙乴ocal_select_add0914_optimized
    % weight_coeff = [1, 1, 2];杩欎釜娴嬭瘯鏉冮噸姝ｅソ
    %鐢辨祴璇曠粨鏋滄潈閲?
    %k=1
    if k==1
         Mlabel =[36,11,521,4,41]; %Nmax={25,5,15,15};%
         Nmax={8,6,26,28,28}; 
           %Nmax={8,6,22,30,30}; 
        

    elseif k==2
        %%k=2
        % Mlabel =[4,52,63]; %Nmax={34,28,51};%
        % Nmax={8,6,11};%鏈缁堢‘瀹?
        
        %为并入41做修改
         Mlabel =[4,52,63,41]; %Nmax={34,28,51};%
        %Nmax={8,6,11,8};%
        Nmax={12,10,11,8};%
    elseif k==3
        
         Mlabel =[63,88,4110,11];
         Nmax={15,4,4,12};%4,3,5
         
          
         % 灏濊瘯淇敼
          % Mlabel =[63,88,4110,11];
          % Nmax={8,4,4,3};
        %Nmax={30,30,30,30};
    end
    % 璋冪敤灞閮ㄤ紭鍖栧嚱鏁?
    %[SUM2,SC_TEST_PARA2, SC_TEST_H2,SC_TEST_uq2]=local0914_part1(Z,V,Mlabel,SC_TEST_PARA, SC_TEST_H,SUM_TRAIN,SC_TEST_uq,k,Nmax,SUM,BK,E_diff,m_list);
    [SUM2,SC_TEST_PARA2, SC_TEST_H2,SC_TEST_uq2,t_local_timing]=local0914_part1_41(Z,V,Mlabel,SC_TEST_PARA, SC_TEST_H,SUM_TRAIN,SC_TEST_uq,k,Nmax,SUM,BK,E_diff,m_list);
    T_TIMING.phase_total_s(2,:) = T_TIMING.phase_total_s(2,:) + t_local_timing(:,1)';
    T_TIMING.phase_online_s(2,:) = T_TIMING.phase_online_s(2,:) + t_local_timing(:,2)';
    %% 鏇存柊璁粌鏁版嵁骞跺彲瑙嗗寲
    SUM = SUM2;
    SC_TEST_PARA = SC_TEST_PARA2;
    SC_TEST_H = SC_TEST_H2;

    % 鑾峰彇鏈鏂扮殑璁粌鏁版嵁
    SC_SUM_TRAIN = SUM{end,1};
    SC_SUM_TRAINH_H = SUM{end,2};
    SC_TEST_PARA = SUM{end,3};
    SC_TEST_H = SUM{end,4};
    SC_TEST_uq = SUM{end,5};

    % 鍚堝苟璁粌鏁版嵁锛堜慨澶嶇淮搴︿笉鍖归厤闂锛?
    sc_TRAIN_C2 = cell(length(m_list), 1);
    for i = 1:length(m_list)
        if i <= size(SC_SUM_TRAIN, 1) && ~isempty(SC_SUM_TRAIN{i,1}) && ~isempty(SC_SUM_TRAINH_H{i,1})
            sc_TRAIN_C2{i} = [SC_SUM_TRAIN{i,1}, SC_SUM_TRAINH_H{i,1}];
        else
            sc_TRAIN_C2{i} = [];
        end
    end

    % 鏇存柊璁粌鏁版嵁
    for i = 1:min(length(SUM_TRAIN), length(sc_TRAIN_C2))
        if ~isempty(sc_TRAIN_C2{i})
            if isempty(SUM_TRAIN{i})
                SUM_TRAIN{i} = sc_TRAIN_C2{i};
            else
                SUM_TRAIN{i} = [SUM_TRAIN{i}; sc_TRAIN_C2{i}];
            end
        end
    end

    % % 鍙鍖栨渶缁堢粨鏋?
% Iteration-only output: ht_sc_T0806();
% Iteration-only output: title(num2str(nk));
% Iteration-only output: hold on;
% Iteration-only output: ht_T_boundary_new();
% Iteration-only output: hold off;

    % 娓呯鍜屾樉绀轰俊鎭?
    fprintf('澶勭悊瀹屾垚锛乗n');
    fprintf('鍖哄煙鏁伴噺: %d\n', nk);
    fprintf('澶勭悊鐨勬ā鍨? %s\n', mat2str(Mlabel));
    fprintf('鎬昏缁冩暟鎹偣鏁? %d\n', sum(cellfun(@(x) size(x, 1), SUM_TRAIN)));
end
%鎵鏈夊瓙鍖哄煙鏇存柊鍚庣殑鐢诲浘
% Iteration-only output: ht_sc_T0806();
% Iteration-only output: title(num2str(nk));
% Iteration-only output: hold on;
% Iteration-only output: ht_T_boundary_new();
% Iteration-only output: hold off;