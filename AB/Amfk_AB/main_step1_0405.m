%% local
ab_step_clock = tic;
%试图少一些点
%总体背景点 BK
bk_dchi=0.001*10;bk_ds=0.001*10;
bk_chi=[0.1:bk_dchi:0.4];bk_f=0.1:bk_ds:0.5;bk_chi=round(bk_chi,4);bk_f=round(bk_f,4);
[Bk_f,Bk_chi]=meshgrid(bk_f,bk_chi);%x:bktest_f,y:bktest_chi
BK=[Bk_chi(:), Bk_f(:)];
%限制BK
alltrain_chi=[0.4;0.25;0.15;0.12;0.105];bL=[0.125;0.16875;0.275;0.375;0.475];bR=1-bL;
chi_vals = BK(:,1); f_vals = BK(:,2);
valid_idx = chi_vals >= min(alltrain_chi) & chi_vals <= max(alltrain_chi);
chi_valid = chi_vals(valid_idx); f_valid = f_vals(valid_idx);
L = interp1(alltrain_chi, bL, chi_valid, 'pchip');
R = interp1(alltrain_chi, bR, chi_valid, 'pchip');
in_bounds = f_valid >= L & f_valid <= R;
BK = BK(valid_idx, :); BK = BK(in_bounds, :);






E_diff=load('H_diff0124_0.mat');
%E_diff=load('H_diff_1.mat');
E_diff=E_diff.H_diff_processed;E_diff=E_diff(:);


% % %PART1

Chi_min=[0.2,0.13,0.10,0.18,0.25];
Chi_max=[0.4,0.25,0.18,0.25,0.4];
F_min=[0.12,0.24,0.32,0.32,0.25];
F_max=[0.24,0.32,0.45,0.40,0.36];

% % %PART2
%  Chi_min=[0.15,0.14];
%     Chi_max=[0.2,0.22];
%     F_min=[0.36,0.25];
%     F_max=[0.42,0.32];


%1,2,5
%注意第一个子域用local_select0523，其余都用local_select0622
for k=1:5%1:2
    Z=[Chi_min(k);Chi_max(k);F_min(k);F_max(k)];
    V=[Z(2)  Z(2) Z(1)  Z(1);
        Z(3) Z(4) Z(4) Z(3)];
    if k==1
        Mlabel =[3,5,2]; Nmax={4,4,7};
         %Mlabel =[3,5]; Nmax={4,4};
    elseif k==2
        Mlabel =[2,3,5]; Nmax={5,5,6};
    elseif k==3
        Mlabel =[1,2,5,3];Nmax={10,7,7,10};%{10,10,10,10};%{10,10,10,10};
    elseif k==4
        %Mlabel =[1,2,5,3]; Nmax={7,6,6,6};%Nmax={8,20,20,8};
        Mlabel =[1,2,5,3]; Nmax={4,6,6,6};
    elseif k==5
        Mlabel =[1,2,5,3]; Nmax={4,9,6,4};
    end
    

    % elseif k==4
    %     Mlabel =[1,2,5,3]; Nmax={7,6,6,6};
    % elseif k==5
    %     Mlabel =[1,2,5,3]; Nmax={4,9,6,35};
    %
    [SUM2, SUM_TRAIN2, ab_local_timing] = sym_local0603_3(Z, V, Mlabel, SUM_TRAIN, k, Nmax, SUM, BK, E_diff);
    AB_TIMING.phase_total_s(2, :) = AB_TIMING.phase_total_s(2, :) + ab_local_timing(:,1)';
    AB_TIMING.phase_online_s(2, :) = AB_TIMING.phase_online_s(2, :) + ab_local_timing(:,2)';
    % title([num2str(k)]) % Local diagnostic annotation disabled.
    % hold off



%% Save
SUM=SUM2;SUM_TRAIN=SUM_TRAIN2;

%ht
SC_SUM_TRAIN=SUM{end,1};SC_SUM_TRAIN_H=SUM{end,2}; %SC_SUM_TRAINH:hT_sc_AB3
SC_TEST_PARA=SUM{end,3};SC_TEST_H=SUM{end,4};
SUM;
end


% Computational time excludes plotting and the timing report itself.
AB_TIMING.total_s(2) = toc(ab_step_clock);
AB_TIMING.online_s(2) = sum(AB_TIMING.phase_online_s(2, :));
AB_TIMING.offline_s(2) = AB_TIMING.total_s(2) - AB_TIMING.online_s(2);
fprintf('Iteration 1: total = %.6f s, online = %.6f s, offline = %.6f s\n', ...
    AB_TIMING.total_s(2), AB_TIMING.online_s(2), AB_TIMING.offline_s(2));

ht_sc_AB0603
hold on
ht_boundary
set(gcf, 'Name', 'First iteration', 'NumberTitle', 'off');
title('First iteration', 'Interpreter', 'none');
hold off
% Local-region diagnostic overlay disabled.

%  hold on; 
% xlabel('F'); ylabel('\chi');

% for i = 1:length(Chi_min)
%     width  = F_max(i)  - F_min(i);
%     height = Chi_max(i) - Chi_min(i);

%     rectangle('Position',[F_min(i), Chi_min(i), width, height], ...
%               'EdgeColor','r','LineWidth',2);
% end

