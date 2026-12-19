iso_lx = [0.50,  0.430,  0.407, 0.390, 0.376, 0.360];
     %鍙宠竟鐣?
       iso_rx = [ 0.50, 0.570,  0.593, 0.610, 0.624, 0.640];
               %0.106 %0.107 %0.108 %0.109  %0.111  %0.114  %0.117  %0.12
        L_lx = [0.50,  0.4644, 0.4545, 0.444, 0.4363, 0.4326 ];
        L_rx = [0.50,  0.5356, 0.5454, 0.556, 0.5637, 0.5674];

                 %0.109 %0.111   %0.114 %0.117  %0.12
          s_lx = [0.465, 0.432, 0.41, 0.391, 0.378];
                 %0.109 %0.111   %0.114 %0.117  %0.12
          s_rx = [0.535, 0.568, 0.59, 0.609, 0.622];

          %0.117
          DG_lx=[0.4355, 0.4237];
          DG_rx=[0.5645, 0.5763];
        chiS = [0.105, 0.108, 0.111, 0.114, 0.117, 0.12]; 
        chiL = [0.105,   0.109, 0.111, 0.114, 0.117, 0.12];  
        chi2 = [0.109, 0.111, 0.114, 0.117, 0.12 ];
        chi3 = [0.117, 0.12 ];
   ChiS=0.105:0.0005:0.12;
   ChiL=0.105:0.0005:0.12;
   Chi2=0.109:0.0005:0.12;
   Chi3=0.117:0.0005:0.12;
set(0, 'DefaultFigureVisible', 'on');
   ISO_L=interp1(chiS,iso_lx,ChiS,'spline');
  plot(ISO_L,ChiS,'k-','LineWidth',3.5);
hold on;
  ISO_R=interp1(chiS,iso_rx,ChiS,'spline');
  plot(ISO_R,ChiS,'k-','LineWidth',3.5);
hold on;
%L
L_L=interp1(chiL,L_lx,ChiL,'spline');
  plot(L_L,ChiL,'k-','LineWidth',3.5)
hold on;
L_R=interp1(chiL,L_rx,ChiL,'spline');
  plot(L_R,ChiL,'k-','LineWidth',3.5)
hold on;
%S
     S_L=interp1(chi2,s_lx,Chi2,'spline');
  plot(S_L,Chi2,'k-','LineWidth',3.5);
hold on;
     S_R=interp1(chi2,s_rx,Chi2,'spline');
  plot(S_R,Chi2,'k-','LineWidth',3.5);
hold on;
%DG
  DG_L=interp1(chi3,DG_lx,Chi3,'spline');
  plot(DG_L,Chi3,'k-','LineWidth',3.5);
hold on;
  DG_R=interp1(chi3,DG_rx,Chi3,'spline');
  plot(DG_R,Chi3,'k-','LineWidth',3.5);
hold on;







%12
%S杈圭晫   
                %0.12  0.13   0.15  0.2    0.25    0.3    0.35   0.4
       iso_lx = [0.36, 0.33, 0.28, 0.21,  0.17, 0.145, 0.13, 0.12];
         S_rx = [0.64, 0.67, 0.72, 0.790, 0.830, 0.855, 0.870, 0.88]; 
% iso_lx = [0.33,   0.28, 0.21,  0.17,   0.15, 0.13, 0.12];
%        iso_rx = [0.770,];
       %H 杈圭晫
         S_lx = [0.378, 0.345, 0.305, 0.2443, 0.2125, 0.192,  0.177,  0.167];  
        %DG杈圭晫
         H_lx = [0.4237,0.399, 0.375, 0.3380,0.3260, 0.320,  0.317,  0.315];       
         %L宸﹁竟鐣?
         DG_lx = [0.4326, 0.425, 0.408, 0.3750, 0.3585, 0.3485, 0.3425, 0.336];
         %L鍙宠竟鐣?
         L_rx = [0.5674, 0.575, 0.592, 0.6250, 0.6415, 0.6515, 0.6575, 0.664];
  %DG杈圭晫
        DG_rx = [0.5763, 0.601,  0.625, 0.6620, 0.6740, 0.680, 0.683, 0.685];
          %S杈圭晫
        H_rx = [0.622, 0.655, 0.695, 0.7557, 0.7875, 0.808, 0.823, 0.833];
     
      
          
        chi = [0.20,  0.22,  0.24,   0.26, 0.28,   0.3,  0.32,  0.34,  0.36,  0.38, 0.4];
        chiI = [0.12, 0.13, 0.15, 0.20,  0.25,   0.3,  0.34,  0.4];

   Chi=0.12:0.001:0.4;
   ISO_L=interp1(chiI,iso_lx,Chi,'spline');
  plot(ISO_L,Chi,'k-','LineWidth',3.5);

     S_L=interp1(chiI,S_lx,Chi,'spline');
  plot(S_L,Chi,'k-','LineWidth',3.5);

  H_L=interp1(chiI,H_lx,Chi,'spline');
  plot(H_L,Chi,'k-','LineWidth',3.5);

  DG_L=interp1(chiI,DG_lx,Chi,'spline');
  plot(DG_L,Chi,'k-','LineWidth',3.5);

L_L=interp1(chiI,L_rx,Chi,'spline');
  plot(L_L,Chi,'k-','LineWidth',3.5)


    DG_R=interp1(chiI,DG_rx,Chi,'spline');
  plot(DG_R,Chi,'k-','LineWidth',3.5);

    H_R=interp1(chiI,H_rx,Chi,'spline');
  plot(H_R,Chi,'k-','LineWidth',3.5);


      S_R=interp1(chiI,S_rx,Chi,'spline');
  plot(S_R,Chi,'k-','LineWidth',3.5);


% text(0.5,0.33,'L', 'FontSize', 15);
% 
% text(0.38,0.22,'DG', 'FontSize', 15);
% text(0.53,0.22,'DG', 'FontSize', 15);







  %set(gca, 'XTick',[0.1 0.2 0.4 0.6 0.8 1.0], 'XTickLabel', {'0.1','0.2','0.4','0.6','0.8','1.0'});
   %set(gca, 'YTick',[0.15  0.3 0.4 ], 'YTickLabel', {'0.15','0.3','0.4'});
 %xlabel('$f_B$','Interpreter', 'Latex', 'FontName', 'Times New Roman', 'FontSize', 30);
 %ylabel('$\chi$','Interpreter', 'Latex', 'FontName', 'Times New Roman',...
  %   'FontSize', 35);
%title('DG')

%   xlim([0.1,0.9]);
%   ylim([0.105,0.4]);

 xlim([0.1,0.9]);
  ylim([0.10,0.4]);




xlabel('$f$', 'Interpreter', 'Latex', 'FontName', 'Times New Roman', 'FontSize', 16);
yh=ylabel('$~{\chi}$', 'Interpreter', 'Latex', 'FontName', 'Times New Roman', 'FontSize', 16, 'Rotation', pi/2);
set(gca,'FontSize',25,'FontName', 'Times New Roman');

% ylim([0.2 0.4]);