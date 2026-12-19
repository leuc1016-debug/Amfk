function results=local_ABERR_fourphase_random_test(base,outdir,num_groups,sample_sizes)
% Four phases [1 2 3 5]; three groups per sample size; metric L2/N.
if nargin<1||isempty(base),base=fileparts(mfilename('fullpath'));end
if nargin<2||isempty(outdir),outdir=fullfile(base,'Result_test_phases1235',datestr(now,'yyyymmdd_HHMMSSFFF'));end
if nargin<3,num_groups=3;end
if nargin<4||isempty(sample_sizes),sample_sizes=[10 15 20];end
seed=20260930;phase_ids=[1 2 3 5];
s=load(fullfile(base,'ABSUM0407_STEP2.mat'));G=s.SUM;rows=[1 6 size(G,1)];
pools=cell(1,5);predictions=pools;truths=pools;
Chi_min=[.20 .13];Chi_max=[.26 .16];F_min=[.32 .30];F_max=[.40 .352];
phase3_source=fullfile(base,'Data','phase3_validation_enriched.mat');
phase3_train=zeros(0,2);
for j=1:size(G,1)
 t=G{j,1}{3};
 if ~isempty(t),phase3_train=[phase3_train;t(:,1:2)];end
end
phase3_train=unique(round(phase3_train,4),'rows');
for K=phase_ids
 if K==3
 s=load(phase3_source);p=unique(round(s.Data(:,1:2),4),'rows','stable');
 p=p(~ismember(p,phase3_train,'rows'),:);
 else
 if K==5, candidate_file='phase5_validation_candidates.mat'; else, candidate_file=sprintf('localall_fixbd_errpoint%d.mat',K); end
 s=load(fullfile(base,candidate_file));
 p=unique(round(s.fix_point(:,1:2),4),'rows','stable');
 s=load(fullfile(base,'Data',sprintf('newSUM_DATA_%d.mat',K)));
 end
 in1=p(:,1)>=Chi_min(1)&p(:,1)<=Chi_max(1)&p(:,2)>=F_min(1)&p(:,2)<=F_max(1);
 in2=p(:,1)>=Chi_min(2)&p(:,1)<=Chi_max(2)&p(:,2)>=F_min(2)&p(:,2)<=F_max(2);
 if K==1||K==2,mask=in1;elseif K==3,mask=in2;else,mask=in1|in2;end
 p=p(mask,:);
 [xy,ix]=unique(round(s.Data(:,1:2),4),'rows','stable');h=s.Data(ix,3);
 [ok,ix]=ismember(p,xy,'rows');truth=nan(size(p,1),1);truth(ok)=h(ix(ok));pred=nan(size(p,1),3);
 for it=1:3
  xy=round(G{rows(it),3}{K}(:,1:2),4);h=G{rows(it),4}{K};
  [ok,ix]=ismember(p,xy,'rows');pred(ok,it)=h(ix(ok));
 end
 valid=isfinite(truth)&all(isfinite(pred),2);
 pools{K}=p(valid,:);predictions{K}=pred(valid,:);truths{K}=truth(valid);
 fprintf('Phase %d: %d candidates, %d common valid points.\n',K,size(p,1),sum(valid));
 assert(sum(valid)>=max(sample_sizes),'Phase %d only has %d valid points; need %d.',K,sum(valid),max(sample_sizes));
end
if ~isfolder(outdir),mkdir(outdir);end
stream=RandStream('mt19937ar','Seed',seed);
points=cell(num_groups,5,numel(sample_sizes));records=[];coords=[];
colors=[.12 .47 .71;1 .50 .05;.40 .55 .25];
for si=1:numel(sample_sizes)
 n=sample_sizes(si);
 for g=1:num_groups
  E=zeros(4,3);
  for K=phase_ids
   idx=randperm(stream,size(pools{K},1),n);points{g,K,si}=pools{K}(idx,:);
   delta=predictions{K}(idx,:)-truths{K}(idx);
   %E(phase_ids==K,:)=sqrt(sum(delta.^2,1))/n; % original metric (not RMSE)
   E(phase_ids==K,:) = sqrt(mean(delta.^2,1)); % not RMSE
   records=[records;n g K n E(phase_ids==K,:) E(phase_ids==K,:)*sqrt(n)]; %#ok<AGROW>
   coords=[coords;repmat([n g K],n,1) (1:n)' pools{K}(idx,:) truths{K}(idx) predictions{K}(idx,:)]; %#ok<AGROW>
  end
  fig=figure('Visible','off','Color','w','Position',[100 100 1100 650], ...
   'Name',sprintf('Phases 1,2,3,5 | N=%d | Group %02d',n,g),'NumberTitle','off');
  ax=axes(fig,'Position',[.23 .16 .74 .77]);hold(ax,'on');hb=gobjects(1,3);
  for it=1:3
   hb(it)=bar(ax,(1:4)+(it-2)*.25,E(:,it),.25,'FaceColor',colors(it,:), ...
    'FaceAlpha',.3+it*.2,'EdgeColor',colors(it,:),'LineWidth',1.1);
  end
  set(ax,'YScale','log','FontName','Times New Roman','FontSize',30,'XTick',1:4, ...
   'XTickLabel',{'L','DG','BCC','C'},'LineWidth',2,'Box','on','Layer','top');xlim(ax,[.55 4.45]);
  v=E(E>0&isfinite(E));
  if ~isempty(v),ylim(ax,[min(1e-4,10^floor(log10(min(v)))) max(.3,10^ceil(log10(max(v))))]);end
  ylabel(ax,'$\mathcal{E}^{\mathrm{FE}}$','Interpreter','latex','FontSize',30,'Rotation',0,'HorizontalAlignment','right');
  legend(ax,hb,{'$k=0$','$k=1$','$k=2$'},'Interpreter','latex','Location','northwest','FontSize',25,'Box','on');
  stem=sprintf('phase1235_N%d_group%02d',n,g);
  exportgraphics(fig,fullfile(outdir,[stem '.png']),'Resolution',200);
  savefig(fig,fullfile(outdir,[stem '.fig']));drawnow;close(fig);
 end
end
results=struct('sample_sizes',sample_sizes,'num_groups',num_groups,'seed',seed,'iter_rows',rows,'phase_ids',phase_ids,'candidate_files',{{'localall_fixbd_errpoint1.mat','localall_fixbd_errpoint2.mat',phase3_source,'phase5_validation_candidates.mat'}},'pools',{pools},'points',{points},'records',records);
phase3_reference=load(phase3_source); results.phase3_reference_data=phase3_reference.Data; results.phase3_is_interpolated=phase3_reference.IsInterpolated; results.phase3_excluded_training=phase3_train; results.bounds=[Chi_min' Chi_max' F_min' F_max'];
save(fullfile(outdir,'multigroup_results.mat'),'results');
writetable(array2table(records,'VariableNames',{'N','Group','Phase','ActualN','Error_k0','Error_k1','Error_k2','RMSE_k0','RMSE_k1','RMSE_k2'}),fullfile(outdir,'errors_all_groups.csv'));
writetable(array2table(coords,'VariableNames',{'N','Group','Phase','Point','chi','f','H_true','H_k0','H_k1','H_k2'}),fullfile(outdir,'test_points_all_groups.csv'));
fprintf('Saved %d figures and all data to %s\n',num_groups*numel(sample_sizes),outdir);
end
