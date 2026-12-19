clc
clear

toolbox_path = fullfile(fileparts(mfilename('fullpath')),'sparse-grids-matlab-kit-main');
addpath(genpath(toolbox_path));

y01=0.1;yend1=0.4; x01=0.24;xend1=0.46;
N=2;

%代表legendre多项式选择的节点
knots1=@(n) knots_uniform(n,x01,xend1,'nonprob');
knots2=@(n) knots_uniform(n,y01,yend1,'nonprob');
w = 2;%对应2阶Legendre 多项式
S = create_sparse_grid(N,w,{knots1,knots2},{@lev2knots_lin,@lev2knots_lin});
S=reduce_sparse_grid(S);

uu=[S.knots];u=round(uu',2); 

figure
plot_sparse_grid(S);
view(90, 90);
hold off
