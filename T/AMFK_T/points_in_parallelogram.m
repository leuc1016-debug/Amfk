function inside_idx = points_in_parallelogram(pts, V)
% 输入:
%   pts - 2×n 的点集，每列是一个点 [x; y]
%   V   - 2×4 的平行四边形四个顶点 [x1 x2 x3 x4; y1 y2 y3 y4]
% 输出:
%   inside_idx - 落在平行四边形内的点的下标

% 使用 polyshape 创建多边形对象
pgon = polyshape(V(1,:), V(2,:));

% 转置 pts 成 n×2 的形式，以便使用 isinterior
pts_t = pts';

% 判断哪些点在 polygon 内
in = isinterior(pgon, pts_t(:,1), pts_t(:,2));

% 输出在 polygon 内的点的下标
inside_idx = find(in);
end