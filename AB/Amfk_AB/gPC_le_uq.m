
function [Y_pred,Y_std,myPCE,prediction_seconds]=gPC_le_uq(X_data,Y_data,Z,test_para)
%Z=[min(x1),max(x1)]
%X_data = train_para;%[1.0, 0.5; 1.2, 0.6; 0.9, 0.4; 1.1, 0.7; 1.3, 0.8;
          %0.8, 0.3; 1.0, 0.6; 1.4, 0.9; 1.2, 0.5; 0.7, 0.4]; % (x1, x2)
%Y_data = train_H;%[2.1; 2.4; 2.0; 2.3; 2.7;
          %1.9; 2.2; 2.8; 2.5; 1.8]; % y 值
IOpts.Marginals(1).Type = 'Uniform'; % x1 的分布
IOpts.Marginals(1).Parameters = [Z(1), Z(2)];

IOpts.Marginals(2).Type = 'Uniform'; % x2 的分布
IOpts.Marginals(2).Parameters = [Z(3), Z(4)];

myInput = uq_createInput(IOpts); % 创建输入对象
%%
MetaOpts.Type = 'Metamodel';        % 元模型类型
MetaOpts.MetaType = 'PCE';          % 使用 PCE 方法
MetaOpts.Input = myInput;           % 指定输入变量
MetaOpts.Degree = 2;                % 最大多项式阶数为 2
%MetaOpts.Method = 'LARS';            % 最小二乘法
MetaOpts.Method = 'OLS';
if size(X_data,1)<6
    MetaOpts.Method = 'LARS';       
end

MetaOpts.ExpDesign.X = X_data;      % 输入实验设计点
MetaOpts.ExpDesign.Y = Y_data;      % 响应值

myPCE = uq_createModel(MetaOpts);

X_new = test_para;%[1.0, 0.5; 1.2, 0.6]; % 任意新输入点
% Only evaluation of the fitted model is online.
prediction_clock = tic;
Y_pred = uq_evalModel(myPCE, X_new);        % PCE 模型预测结果

% 获取 PCE 模型的系数
coeffs = myPCE.PCE.Coefficients;

% 计算方差（忽略常数项）
variance = sum(coeffs(2:end).^2);

% 标准差
Y_std = sqrt(variance);
prediction_seconds = toc(prediction_clock);

uq_print(myPCE)      % 打印模型信息，包括 LOO 误差
%uq_display(myPCE)    % 显示模型相关图表和性能

%disp(Y_pred);