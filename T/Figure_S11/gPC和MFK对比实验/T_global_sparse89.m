function sparse_para_global = T_global_sparse89(xa,xb,ya,yb,w)
% Shared sparse design in the global parameter rectangle: columns chi,f.
knots1 = @(n) knots_uniform(n,xa,xb,'nonprob');
knots2 = @(n) knots_uniform(n,ya,yb,'nonprob');
S = create_sparse_grid(2,w,{knots1,knots2},{@lev2knots_lin,@lev2knots_lin});
S = reduce_sparse_grid(S);
sparse_para_global = S.knots';
if w==5, assert(size(sparse_para_global,1)==89,'Expected 89 global candidates.'); end
end
