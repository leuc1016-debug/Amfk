function [y_test,dy_mf,predict_mf,prediction_seconds]=MF_Kriging_uq2(x_train,y_train,x_test,uq_test,Z)
%More选择两倍的训练点
% 高保真数据
X_high = x_train;
Y_high = y_train;

% 使用 gPC 模型生成低保真数据
%X_low = x_test; % 低保真样本点 (可以较多)
%X_low = x_train; % 低保真样本点 (可以较多)
num_extra=size(x_train,1); method='maximin';%method='uq';
X_low= select_lf_points0601(x_train, x_test, uq_test, num_extra, method);
Y_low = gPC_le(X_high, Y_high,Z, X_low);%矩形子域
%Y_low = gPC_le_uq_affine_vtx(X_high, Y_high, X_low, Z);%平行四边形区域
%平行四边形子域


% 构建 gPC 模型
%Y_gPC = gPC_le(X_high, Y_high,Z, X_high);

% 使用 DACE 工具箱拟合低保真 Kriging 模型
low_fidelity_model = dacefit(X_low, Y_low, @regpoly0, @corrgauss, 1e-1, 1e-5, 1e2);
% 定义低保真模型预测函数
%predict_low = @(x) predictor(x, low_fidelity_model);
predict_low = @(X) predictor(X, low_fidelity_model);
% 目标是建模 高保真响应值 = rho * 低保真响应值 + delta

% (1) 预测低保真模型值
Y_low_interp = predict_low(X_high);

% (2) 计算高保真与低保真之间的残差 delta
Delta = Y_high - Y_low_interp;
% (3) 对残差 delta 构建 Kriging 模型
residual_model = dacefit(X_high, Delta, @regpoly0, @corrgauss, 1e-1, 1e-5, 1e2);
% 4. 多保真模型预测函数
% ===========================
% 定义多保真预测函数
% 定义多保真预测函数，支持批量输入
predict_mf = @(X) predictor(X, low_fidelity_model) + predictor(X, residual_model);

%predict_mf = @(x) predict_low(x) + predictor(x, residual_model);

% ===========================
% 5. 验证与可视化
% ===========================
% 测试点
% Low-fidelity construction and residual fitting above are offline.
% Time only the final test-point mean and uncertainty predictions.
X_test = x_test;
prediction_clock = tic;
y_test = predict_mf(X_test);
%y_test = arrayfun(predict_mf, X_test); % 多保真预测值

% 获取标准差
[~,dy_low] = predictor(X_test, low_fidelity_model);  % 低保真模型的标准差
[~,dy_residual] = predictor(X_test, residual_model);  % 残差模型的标准差

% 计算多保真模型的标准差（假设独立性）
dy_mf = sqrt(dy_low.^2 + dy_residual.^2);  % 假设低保真模型和残差模型的标准差是独立的
prediction_seconds = toc(prediction_clock);
