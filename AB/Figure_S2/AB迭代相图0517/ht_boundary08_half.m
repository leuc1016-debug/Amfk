%25-0404: 边框颜色边序 2.5 改3
%figure

iso_lx = [0.50, 0.430, 0.407, 0.390, 0.376, 0.360];
iso_rx = [0.50, 0.570, 0.593, 0.610, 0.624, 0.640];

L_lx   = [0.50, 0.4644, 0.4545, 0.444, 0.4363, 0.4326];
L_rx   = [0.50, 0.5356, 0.5454, 0.556, 0.5637, 0.5674];

s_lx   = [0.465, 0.432, 0.41, 0.391, 0.378];
s_rx   = [0.535, 0.568, 0.59, 0.609, 0.622];

DG_lx  = [0.4355, 0.4237];
DG_rx  = [0.5645, 0.5763];

chiS = [0.105, 0.108, 0.111, 0.114, 0.117, 0.12];
chiL = [0.105, 0.109, 0.111, 0.114, 0.117, 0.12];
chi2 = [0.109, 0.111, 0.114, 0.117, 0.12];
chi3 = [0.117, 0.12];

ChiS = 0.105:0.0005:0.12;
ChiL = 0.105:0.0005:0.12;
Chi2 = 0.109:0.0005:0.12;
Chi3 = 0.117:0.0005:0.12;

set(0, 'DefaultFigureVisible', 'on');

% ---------- x<=0.5 ----------
xmax = 0.5;

ISO_L = interp1(chiS, iso_lx, ChiS, 'spline');
idx = ISO_L <= xmax;
plot(ISO_L(idx), ChiS(idx), 'k-', 'LineWidth', 2.5*0.8);
hold on;

ISO_R = interp1(chiS, iso_rx, ChiS, 'spline');
idx = ISO_R <= xmax;
plot(ISO_R(idx), ChiS(idx), 'k-', 'LineWidth', 2.5*0.8);

L_L = interp1(chiL, L_lx, ChiL, 'spline');
idx = L_L <= xmax;
plot(L_L(idx), ChiL(idx), 'k-', 'LineWidth', 2.5*0.8);

L_R = interp1(chiL, L_rx, ChiL, 'spline');
idx = L_R <= xmax;
plot(L_R(idx), ChiL(idx), 'k-', 'LineWidth', 2.5*0.8);

S_L = interp1(chi2, s_lx, Chi2, 'spline');
idx = S_L <= xmax;
plot(S_L(idx), Chi2(idx), 'k-', 'LineWidth', 2.5*0.8);

S_R = interp1(chi2, s_rx, Chi2, 'spline');
idx = S_R <= xmax;
plot(S_R(idx), Chi2(idx), 'k-', 'LineWidth', 2.5*0.8);

DG_L = interp1(chi3, DG_lx, Chi3, 'spline');
idx = DG_L <= xmax;
plot(DG_L(idx), Chi3(idx), 'k-', 'LineWidth', 2.5*0.8);

DG_R = interp1(chi3, DG_rx, Chi3, 'spline');
idx = DG_R <= xmax;
plot(DG_R(idx), Chi3(idx), 'k-', 'LineWidth', 2.5*0.8);

% ==========================================================
% 0.12 ~ 0.4
% ==========================================================
iso_lx = [0.36, 0.33, 0.28, 0.21, 0.17, 0.145, 0.13, 0.12];
S_rx   = [0.64, 0.67, 0.72, 0.790, 0.830, 0.855, 0.870, 0.88];

S_lx   = [0.378, 0.345, 0.305, 0.2443, 0.2125, 0.192, 0.177, 0.167];
H_lx   = [0.4237, 0.399, 0.375, 0.3380, 0.3260, 0.320, 0.317, 0.315];
DG_lx  = [0.4326, 0.425, 0.408, 0.3750, 0.3585, 0.3485, 0.3425, 0.336];
L_rx   = [0.5674, 0.575, 0.592, 0.6250, 0.6415, 0.6515, 0.6575, 0.664];
DG_rx  = [0.5763, 0.601, 0.625, 0.6620, 0.6740, 0.680, 0.683, 0.685];
H_rx   = [0.622, 0.655, 0.695, 0.7557, 0.7875, 0.808, 0.823, 0.833];

chi  = [0.20, 0.22, 0.24, 0.26, 0.28, 0.3, 0.32, 0.34, 0.36, 0.38, 0.4];
chiI = [0.12, 0.13, 0.15, 0.20, 0.25, 0.3, 0.34, 0.4];

Chi = 0.12:0.001:0.4;

ISO_L = interp1(chiI, iso_lx, Chi, 'spline');
idx = ISO_L <= xmax;
plot(ISO_L(idx), Chi(idx), 'k-', 'LineWidth', 2.5*0.8);

S_L = interp1(chiI, S_lx, Chi, 'spline');
idx = S_L <= xmax;
plot(S_L(idx), Chi(idx), 'k-', 'LineWidth', 2.5*0.8);

H_L = interp1(chiI, H_lx, Chi, 'spline');
idx = H_L <= xmax;
plot(H_L(idx), Chi(idx), 'k-', 'LineWidth', 2.5*0.8);

DG_L = interp1(chiI, DG_lx, Chi, 'spline');
idx = DG_L <= xmax;
plot(DG_L(idx), Chi(idx), 'k-', 'LineWidth', 2.5*0.8);

L_L = interp1(chiI, L_rx, Chi, 'spline');
idx = L_L <= xmax;
plot(L_L(idx), Chi(idx), 'k-', 'LineWidth', 2.5*0.8);

DG_R = interp1(chiI, DG_rx, Chi, 'spline');
idx = DG_R <= xmax;
plot(DG_R(idx), Chi(idx), 'k-', 'LineWidth', 2.5*0.8);

H_R = interp1(chiI, H_rx, Chi, 'spline');
idx = H_R <= xmax;
plot(H_R(idx), Chi(idx), 'k-', 'LineWidth', 2.5*0.8);

S_R = interp1(chiI, S_rx, Chi, 'spline');
idx = S_R <= xmax;
plot(S_R(idx), Chi(idx), 'k-', 'LineWidth', 2.5*0.8);

xlim([0.1, 0.5]);
ylim([0.10, 0.4]);

xlabel('$f$', 'Interpreter', 'Latex', 'FontName', 'Times New Roman', 'FontSize', 16);
ylabel('$~{\chi}$', 'Interpreter', 'Latex', 'FontName', 'Times New Roman', ...
       'FontSize', 16, 'Rotation', pi/2);
set(gca, 'FontSize', 25, 'FontName', 'Times New Roman');