%figure
Nnk=5; 
box on;
        axis on;

        %%T-pahsebodary
        if Nnk==5

        %28
        p4gm_Lx=[0.294,0.292,0.292, 0.293,0.295,0.295,0.295];
        p4gm_rx=[0.295,0.298, 0.302, 0.307, 0.315,0.32,0.321];

        %0.28
        four_rx=[0.4 0.402, 0.403, 0.405, 0.41, 0.415, 0.418,0.42];

        tensix_lx=[0.602, 0.61, 0.623];
        tensix_rx=[0.602, 0.618, 0.623];
        %Lbodary
        CL=[0.1225,  0.09, 0.07, 0.05];
        CL1=[0.2432,0.25,0.256, 0.264];
        % plot(CL,CL1,'Color', [0.6 0.6 0.6],'LineWidth',2.5);
        % hold on;
        CL11=0.2432:0.0001: 0.264;
        CL2=interp1(CL1,CL,CL11,'spline');

        plot3(CL2,CL11,6*ones(length(CL11),1),'Color', [0 0 0],'LineWidth',2.5);

        hold on;
        %four and five bodary
        BB=[0.124, 0.19, 0.29,0.37,0.40,0.44,0.52];
        %BB1=[0.243,0.238, 0.235,0.235,0.235,0.235,0.24];
        BB1=[0.243,0.24, 0.24,0.24,0.24,0.24,0.24];
        BB11=0.122:0.0001: 0.52;
        BB22=interp1(BB,BB1,BB11,'spline');
        plot3(BB11,BB22,6*ones(length(BB11),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;

        fB=0.3182:0.001: 0.402;
        four_bodary = [0.3182, 0.34, 0.36, 0.38, 0.402];
        Four_B =[ 0.2521, 0.2502, 0.25, 0.2502,0.250];
        %  FB=0.249:0.0001:0.2502;
        FB=interp1(four_bodary,Four_B,fB,'spline');
        plot3(fB,FB,6*ones(length(fB),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;

        %最开始
        %0.24             32
        sA1_L=[0.124, 0.104, 0.095, 0.086, 0.077,0.072, 0.07, 0.065];
        Y11 = [ 0.241,  0.28, 0.30 ,0.32, 0.36, 0.40, 0.44,0.46];
        y11=0.241:0.0001:0.46;
        
        %0.30
        SmAABR_L=[0.16,  0.15, 0.14,  0.135, 0.132,  0.13];
        Y11 = [ 0.24,  0.28, 0.32,  0.36,  0.40,  0.46];
        y11=0.24:0.0001:0.46;

        %SmA-ABR左边界
        sAABR_lx=interp1(Y11,SmAABR_L,y11,'spline');
        %  plot(sAABR_lx,y11,'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        %SmA-AB
        SmAAB_L=[0.205, 0.20, 0.215,0.276];
        YAB=[ 0.23755, 0.26, 0.28, 0.30];
        yAB=0.24:0.001:0.30;
        sAAB_lx=interp1(YAB,SmAAB_L,yAB,'spline');
        %  plot(sAAB_lx,yAB,'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        %0.24             32
        sA1_L=[0.123, 0.104, 0.094, 0.086, 0.077,0.072, 0.07, 0.068];
        Y11 = [ 0.243,  0.28, 0.30 ,0.32, 0.36, 0.40, 0.44,0.46];
        y11=0.243:0.0001:0.46;
        %Sma左边界
        sA1_lx=interp1(Y11,sA1_L,y11,'spline');
        %  plot(sA1_lx,y11,'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        % 0.236  0.24  0.26   0.28    30    32    36     40     44     46
        Ls1=[ 0.285, 0.282, 0.278, 0.27, 0.26, 0.24, 0.225, 0.213, 0.208 ];
        %0.28                             36


        L22 = [ 0.235,0.26, 0.28, 0.30 ,0.32, 0.36, 0.40, 0.44,0.46];
        l22=0.24:0.001:0.46;
        sa1_lx=interp1(L22,Ls1,l22,'spline');
        %   plot(sa1_lx,l22,'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        Ls2=[ 0.333, 0.33, 0.31, 0.295 ];
        L222=[0.235, 0.24, 0.26,0.281];
        l222=0.24:0.001:0.281;
        sa2_lx=interp1(L222,Ls2,l222,'spline');
        plot3(sa2_lx,l222,6*ones(length(l222),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        Y36s=[0.28,0.30,0.32,0.36,0.40,0.44,0.46];
        y36s=0.28:0.001:0.46;
        three_lx=[0.296, 0.274, 0.263, 0.244, 0.23,0.218  ,0.212];
        three_Lx=interp1(Y36s,three_lx,y36s,'spline');
        %plot3(three_Lx,y36s,6*ones(length(y36s),1),'Color', [0.6 0.6 0.6],'LineWidth',2.5);
        plot3(three_Lx, y36s, 6*ones(length(y36s),1), 'Color', [0 0 0], 'LineWidth', 2.5);

        hold on;


        Y36=[0.2809,0.30,0.32,0.36,0.40, 0.44,0.46];
        y36=0.2809:0.001:0.46;
        hold on;
        %三和p4gm交接
        p4gm_Lx=interp1(Y36,p4gm_Lx,y36,'spline');
        plot3(p4gm_Lx,y36,6*ones(length(y36),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        %p4gm右边界
        p4gm_rx=interp1(Y36,p4gm_rx,y36,'spline');
        plot3(p4gm_rx,y36,6*ones(length(y36),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;

        Y4 = [ 0.235, 0.28, 0.30 ,0.32,0.36, 0.40, 0.44, 0.46];
        y4=0.24:0.001:0.46;
        %四右
        four1_rx=interp1(Y4,four_rx,y4,'spline');
        plot3(four1_rx,y4,6*ones(length(y4),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;

        %five_rx=[0.46,  0.44, 0.44, 0.44, 0.45, 0.458, 0.462, 0.464];最新版本
       five_rx=[0.46,  0.44, 0.44, 0.44,0.442,0.445,0.445, 0.446];
        Y52 = [ 0.235, 0.28, 0.30 ,0.32,  0.36, 0.40, 0.44, 0.46];
%          Y52 = [ 0.235, 0.28, 0.30 ,0.32, 0.34, 0.36, 0.40, 0.44, 0.46];
        

        y52=0.24:0.001:0.46;
        %52右
        five1_rx=interp1(Y52,five_rx,y52,'spline');
        plot3(five1_rx,y52,6*ones(length(y52),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;


        %sp左面边界
        ysp=0.241:0.001:0.46;
        Ysp=[0.241, 0.26, 0.28,  0.30, 0.32, 0.36, 0.40,   0.44, 0.46];
        %   sp_lx=[0.52, 0.575 0.584, 0.591, 0.60, 0.615, 0.64, 0.655, 0.666];
        sp_lx=[0.53,  0.57, 0.584, 0.589, 0.598, 0.615, 0.64, 0.655, 0.666];

        sp1_lx=interp1(Ysp,sp_lx,ysp,'spline');
        plot3(sp1_lx,ysp,6*ones(length(sp1_lx),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        %SmP-right
        YSP_rx=[0.52, 0.6, 0.64, 0.68, 0.7];
        Ysprx=[0.24 0.25, 0.26, 0.275, 0.29];
        ysprx=0.24:0.001:0.29;
        sp1_rx=interp1(Ysprx,YSP_rx,ysprx,'spline');
        plot3(sp1_rx,ysprx,6*ones(length(ysprx),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        %SmP-ABR-right


        YSP2_rx=[0.58,0.60, 0.612, 0.62, 0.626, 0.635, 0.645, 0.655 ];
        Ysprx2=[0.2465 0.26, 0.28,  0.30, 0.32,  0.36, 0.40, 0.44];
        ysprx2=0.2465:0.001:0.44;
        sp2_rx=interp1(Ysprx2,YSP2_rx,ysprx2,'spline');
        %     plot(sp2_rx,ysprx2,'Color', [0.6 0.6 0.6],'LineWidth',2.5);
        hold on;
        %补sp
        bu=[0.565, 0.605, 0.647];
        bux=[0.263, 0.26, 0.255];
        bux2=0.255:0.00001:0.263;
        bu2=interp1(bux, bu, bux2,'spline');
        %     plot(bu2,bux2,'Color', [0.6 0.6 0.6],'LineWidth',2.5);
        hold on;



        %88
        eight_lx=[0.589,  0.558, 0.552, 0.554, 0.554, 0.557, 0.56,0.56];
       
        Y88 =[ 0.29,  0.30, 0.32, 0.34, 0.36,  0.40,  0.44, 0.46];
        y88=0.29:0.001:0.46;
        
        eight1_lx=interp1(Y88,eight_lx,y88,'spline');
        plot3(eight1_lx,y88,6*ones(length(y88),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        %ten_dia
        tendia_lx=[0.617, 0.622, 0.625, 0.631];
        tendia_rx=[0.616, 0.641, 0.655, 0.664];
        Y4110 =[ 0.364, 0.40,  0.44,  0.46];
        y4110=0.364:0.001:0.46;
        
        ten_lx=interp1(Y4110,tendia_lx,y4110,'spline');
        plot3(ten_lx,y4110,6*ones(length(y4110),1),'Color', [0 0 0],'LineWidth',2.5);
        hold on;
        end








    



    % set(gca, 'XTick',[0.1 0.3 0.5 0.7], 'XTickLabel', {'0.1','0.3','0.5','0.7'});
    % set(gca, 'YTick',[0.24  0.36 0.46 ], 'YTickLabel', {'0.24','0.36','0.46'});
    % xlabel('$f_B$','Interpreter', 'Latex', 'FontName', 'Times New Roman', 'FontSize', 35);
    % ylabel('$\chi$','Interpreter', 'Latex', 'FontName', 'Times New Roman',...
    %     'FontSize', 35,'Rotation', pi/2);


    xlim([0.1 0.7]);
    ylim([0.2 0.46]);
