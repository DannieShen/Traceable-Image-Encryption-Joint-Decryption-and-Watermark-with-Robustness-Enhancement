function [Img_watermarked,mask]=DecryptEmbed(Img,U,PQ,sk_a,DLUT,mask)
Img1 = double(Img);
img = Img1;
R = 3;

% zernike正变换，得到Anm
img_size = size(img);

N = img_size(1);
M = img_size(2);
x= -1+1/M:2/M:1-1/M;
y = 1-1/N:-2/N:-1+1/N;
[xx,yy]= meshgrid(x,y);
[~, r]=cart2pol(xx, yy);
img(r>1) = 0;
mask(r<=1) = 255;

% [R1] = zernike_R(img, PQ);
[V]=zernike_V(img,PQ);

Irw = zeros(img_size);

M = length(PQ);
pad_e =zeros(M,1);
for k = 1:M
    for j = 1:R
        pad_e(k) = pad_e(k) + DLUT(sk_a((k-1)*R+j));
    end
%     Ain = find(PQ(:,1)==PQ(k,1)&PQ(:,2)==(-PQ(k,2)));
    Irw = Irw + pad_e(k)*U(k)*V(:,:,k);
end
Iw = img + Irw;
Iw1 = uint8(mod(round(real(Iw)),256));
Iw1(r>1) = Img(r>1);
% figure;imshow(Iw1);

Img_watermarked = Iw1;
% Img_watermarked = filter_img(Iw1);
% figure;imshow(Img_watermarked);
end