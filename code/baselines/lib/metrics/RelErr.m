function y = RelErr(X1, X2)
X3 = X1-X2;
y = norm(X3(:))/max(norm(X1(:)),1);