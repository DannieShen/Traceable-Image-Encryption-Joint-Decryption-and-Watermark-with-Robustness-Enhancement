function [A]=zernike_A(img, V, PQ)
img = double(img);
img_size = size(img);       %图像大小	

N = img_size(1);
M = img_size(2);
x= -1+1/M:2/M:1-1/M;
y = 1-1/N:-2/N:-1+1/N;
[xx,yy]= meshgrid(x,y);
[~, r]=cart2pol(xx, yy);
img(r>1) = 0;

xstep = 2/(img_size(1)-1);  %x方向上步长
ystep = 2/(img_size(2)-1);  %y方向上步长
%按照公式推导，先求R，再求V，最后求A
A=zeros(length(PQ),1);
for k=1:length(PQ)
 n=PQ(k,1);
 A(k)=((n+1)/pi*sum(sum(xstep*ystep*img.*conj(V(:,:,k)))));  %conj计算复数共扼值
end

   


