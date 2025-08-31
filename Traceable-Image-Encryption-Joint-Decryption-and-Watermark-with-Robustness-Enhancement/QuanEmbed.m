function [Img_Quan,V,U,mask]=QuanEmbed(Img,step,flag,PQ,mask)
Img = double(Img);
img = Img;
T_multiply = 1000;

img_size = size(img);

N = img_size(1);
M = img_size(2);
x= -1+1/M:2/M:1-1/M;
y = 1-1/N:-2/N:-1+1/N;
[xx,yy]= meshgrid(x,y);
[~, r]=cart2pol(xx, yy);
img(r>1) = 0;
mask(r<=1) = 255;

% % zernike正变换，得到Anm,Vnm
% [R] = zernike_R(img, PQ);
% [V] = zernike_V(img, R, PQ);
% % [V1] = zernike_V1(img, R, PQ);
% [A] = zernike_A(img, PQ, R, V);
%zernike正变换，得到Anm, Vnm
[V]=zernike_V(img,PQ);
[A]=zernike_A(img, V, PQ);

Irw = zeros(img_size);

M = length(PQ);
A_enc_abs = abs(T_multiply*A/A(1)); % A(1)是A00
U = A./A_enc_abs;

t = 1;
for k = 1:M
    if flag(k) == 1
        [A_enc_int,A_enc_demical] = Anm_depart(A_enc_abs(k));
        % 量化整数部分
        q = floor(A_enc_int/step)*step;
        Arw = q + step/2;
        Arw = Arw + A_enc_demical;
        Ain = find(PQ(:,1)==PQ(k,1)&PQ(:,2)==(-PQ(k,2)));
        Irw = Irw + (Arw/A_enc_abs(k)-1) * (A(k)*V(:,:,k)+conj(A(k))*V(:,:,Ain));
        t = t+1;
    end
    
end
Iw = img + Irw;
Iw(r>1) = Img(r>1);
Img_Quan = uint8(Iw);
% Img_embeded = uint8(mod(Iw1,256));
end