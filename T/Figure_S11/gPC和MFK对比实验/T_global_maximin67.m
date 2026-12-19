function [train_para_global, candidates] = T_global_maximin67(xa,xb,ya,yb,dchi,df,n)
% One shared rectangular design, before phase filtering. Coordinates: chi,f.
[CHI,F] = ndgrid(xa:dchi:xb,ya:df:yb);
candidates = unique([CHI(:),F(:)],'rows','stable');
n = min(n,size(candidates,1));
if n==0, train_para_global=zeros(0,2); return; end
if n==1, train_para_global=candidates(1,:); return; end
% On this full rectangle, opposite corners are the farthest pair.
% [last,first] is the first maximum in column-major D(:), as in AB.
selected=zeros(n,1); selected(1:2)=[size(candidates,1);1];
min_dist=inf(size(candidates,1),1);
for k=1:2
    min_dist=min(min_dist,sqrt(sum((candidates-candidates(selected(k),:)).^2,2)));
end
min_dist(selected(1:2))=-inf;
for k=3:n
    [~,selected(k)]=max(min_dist);
    min_dist=min(min_dist,sqrt(sum((candidates-candidates(selected(k),:)).^2,2)));
    min_dist(selected(1:k))=-inf;
end
train_para_global=candidates(selected,:);
end
