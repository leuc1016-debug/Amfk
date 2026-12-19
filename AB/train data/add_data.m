% 新增有效点数据后，进行训练集的更新
%% L
Data=load('newSUM_DATA_1.mat').Data;
%new_data=[0.2800	 0.3800	 4.60323951e+00	  1
%   ];
Data=[Data;new_data];
DataIDX=unique(Data(:,1:2),'rows');
save('newSUM_DATA_1.mat','Data')
a=1
%% DG
Data=load('newSUM_DATA_2.mat').Data;
new_data=[0.2300	 0.3900	 4.25211561e+00	  2
0.2300	 0.3700	 4.22894431e+00	  2
    ];
Data=[Data;new_data];
[DataIDX,b]=unique(Data(:,1:2),'rows');

% ic 包含了原数组中每一行对应到唯一数组 DataIDX 的索引
[DataIDX, b, ic] = unique(Data(:, 1:2), 'rows');
counts = histcounts(ic, 1:max(ic)+1);
duplicateGroupIdx = find(counts > 1);
for i = duplicateGroupIdx
    fprintf('重复数值 [%s] 出现在行号: %s\n', ...
        num2str(DataIDX(i, :)), ...
        mat2str(find(ic == i)));
end

save('newSUM_DATA_2.mat','Data')
a=1
%% S
Data=load('newSUM_DATA_3.mat').Data;
new_data=[0.3800	 0.1800	 4.74548186e+00	  3

0.2900	 0.2000	 4.23536247e+00	  3

0.2300	 0.2100	 3.71283986e+00	  3

0.3600	 0.2400	 4.91923118e+00	  3

0.2300	 0.3200	 4.21636062e+00	  3
    ];
Data=[Data;new_data];
[DataIDX,b]=unique(Data(:,1:2),'rows');

% ic 包含了原数组中每一行对应到唯一数组 DataIDX 的索引
[DataIDX, b, ic] = unique(Data(:, 1:2), 'rows');
counts = histcounts(ic, 1:max(ic)+1);
duplicateGroupIdx = find(counts > 1);
for i = duplicateGroupIdx
    fprintf('重复数值 [%s] 出现在行号: %s\n', ...
        num2str(DataIDX(i, :)), ...
        mat2str(find(ic == i)));
end

save('newSUM_DATA_3.mat','Data')
a=1
%% C
Data=load('newSUM_DATA_5.mat').Data;
new_data=[0.2000	 0.3900	 3.99162476e+00	  5
    0.2200	 0.3700	 4.15394407e+00	  5

0.2500	 0.3800	 4.42685899e+00	  5

0.3500	 0.3800	 5.14282597e+00	  5
0.3600	 0.2400	 4.86123701e+00	  5

0.3000	 0.1500	 3.82500000e+00	  5

0.3800	 0.1800	 4.73562439e+00	  5

0.2900	 0.2000	 4.23115915e+00	  5

0.2300	 0.2100	 3.72277401e+00	  5


    ];
Data=[Data;new_data];
[DataIDX,b]=unique(Data(:,1:2),'rows');

% ic 包含了原数组中每一行对应到唯一数组 DataIDX 的索引
[DataIDX, b, ic] = unique(Data(:, 1:2), 'rows');
counts = histcounts(ic, 1:max(ic)+1);
duplicateGroupIdx = find(counts > 1);
for i = duplicateGroupIdx
    fprintf('重复数值 [%s] 出现在行号: %s\n', ...
        num2str(DataIDX(i, :)), ...
        mat2str(find(ic == i)));
end
save('newSUM_DATA_5.mat','Data')
a=1