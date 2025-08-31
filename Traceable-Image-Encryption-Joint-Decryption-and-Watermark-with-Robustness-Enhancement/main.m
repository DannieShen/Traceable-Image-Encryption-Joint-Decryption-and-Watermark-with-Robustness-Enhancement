clc;
clear;
close all;
path = "teacupok.png";
Image = imread(path);
%figure;imshow(Image);

Messlength = 30;
rng(1)
message=round(rand(Messlength,1));
step = 30;
order = 25;
sigma_E = 10^5;
T = 3000;
R = 3;
L = Messlength;
T1 = floor(T/2);

[H,W]=size(Image);
Center=[H/2,W/2];

PQ = zernike_orderlist(order,1);
in = find(PQ(:,1)>0&PQ(:,2)>0&mod(PQ(:,2),4)~=0);

flag = zeros(1,length(PQ));   % flag: 1×len(PQ)
flag(in(1:L)) = 1;

SIFTPoints=detectSIFTFeatures(Image,"ContrastThreshold",0.04);

for i=1:size(SIFTPoints)
    P{i,1}=SIFTPoints(i).Scale; % 特征点在尺度空间中对应的尺度值，也可以理解为该特征点在图像的高斯金字塔层次上的位置。它通常表示特征点所处图像层的模糊程度。
    P{i,2}=SIFTPoints(i).Location; % 特征点位置
    P{i,3}=SIFTPoints(i).Metric; % 特征点的强度，用于衡量特征点的显著性或重要性
    P{i,4}=norm(P{i,2}-Center); % 特征点到图像中心Center之间的欧几里得距离
end

alpha=0.8;
for i=1:size(SIFTPoints)
    temp1(i,1)=P{i,3};
    temp2(i,1)=P{i,4};
    stdtemp1=temp1./max(temp1);% score of metric
    stdtemp2=1-temp2/Center(1);
    P{i,5}=1-stdtemp2(i);% score of distance
    P{i,6}=(1-alpha)*stdtemp1(i)+alpha*stdtemp2(i);% integrated score
end

for i=1:size(SIFTPoints)
    if P{i,5}<0.25
        P{i,7}=96;
    elseif (0.25<=P{i,5})&&(P{i,5}<0.5)
        P{i,7}=80;
    elseif (0.5<=P{i,5})&&(P{i,5}<0.75)
        P{i,7}=64;
    else
        P{i,7}=0;
    end
end

P_o=sortrows(P,6,'descend');

for i=1:size(P_o,1)
    sturctP(i).scale=P_o{i,1};
    sturctP(i).location=P_o{i,2};
    sturctP(i).metric=P_o{i,3};
    sturctP(i).dis2ori=P_o{i,4};
    sturctP(i).score4dis=P_o{i,5};
    sturctP(i).score=P_o{i,6};
    sturctP(i).radius=P_o{i,7};
end

sturctP_e=getNOP(sturctP);% select non overlapped area

for i=1:length(sturctP_e)
    temp4(i,1:2)=sturctP_e(i).location;
    temp5(i,1)=sturctP_e(i).radius;
end

[~,~,idx]=intersect(temp4,SIFTPoints.Location,'rows');
SIFTPoints_e=SIFTPoints(idx);

% figure; % figure1
% imshow(Image);
% hold on;
% plot(SIFTPoints_e,"ShowScale",true);
% hold off;

int_loc=round(temp4);
int_rad=round(temp5);

% 调用绘制圆形的函数
% draw_circles_on_image(path, int_loc, int_rad, 'output/cat_with_circles.png');

% 生成加密查找表
ELUT = ELUT_Gen(sigma_E,T);
G_zero = 1;
% G
while isempty(G_zero) == 0
    %G：T×L
    G = zeros(T,L);
    for i=T1+1:T
        j=randi([1,L]);
        G(i,j)=1;
    end
    sum_G =sum(G);
    G_zero = find(sum_G<R);
end

% 生成密钥
[sk_a,sk_w] = Sk_Gen(G,PQ,flag,T,R);

% ELUT = zeros(3000,1);

img_size = size(Image);

mask = zeros(img_size);

Image_e=Image;
for i=1:length(int_loc)

    temp6=Image_e(int_loc(i,2)-int_rad(i)+1:int_loc(i,2)+int_rad(i),...
        int_loc(i,1)-int_rad(i)+1:int_loc(i,1)+int_rad(i));% select the square of the circle area

    temp7 = mask(int_loc(i,2)-int_rad(i)+1:int_loc(i,2)+int_rad(i),...
        int_loc(i,1)-int_rad(i)+1:int_loc(i,1)+int_rad(i));

    [temp8,V,U,temp9]=QuanEmbed(temp6,step,flag,PQ,temp7);
    [temp10]=EncryptEmbed(temp8,V,U,PQ,sk_a,ELUT);
    UU{i} = U;

    Image_e(int_loc(i,2)-int_rad(i)+1:int_loc(i,2)+int_rad(i),...
        int_loc(i,1)-int_rad(i)+1:int_loc(i,1)+int_rad(i))=temp10;

    mask(int_loc(i,2)-int_rad(i)+1:int_loc(i,2)+int_rad(i),...
        int_loc(i,1)-int_rad(i)+1:int_loc(i,1)+int_rad(i))=temp9;

    clear temp6;
    clear temp7;
    clear temp8;
    clear V1;
end

%figure;imshow(Image_e);
% figure;imshow(uint8(mask));

img_e = double(Image_e);
% 圆外加密
key = 1;

rng(key);
outin = find(mask==0);
outlength = length(outin);
text = randi([0,255],outlength,1);
cipher = img_e;
for i = 1:outlength
    cipher(outin(i)) = bitxor(cipher(outin(i)),text(i));
end

cipher1 = uint8(mod(round(real(cipher)),256));
% figure;imshow(cipher1);
imwrite(cipher1, 'teacup_e.png'); 

%--------------------------------------------------------------------

m_k = 2*message-1;
% 生成水印查找表
WLUT = floor(step/(4*R)) * G * (m_k);
% 生成解密查找表
DLUT = -ELUT + WLUT;

Image_w=cipher1;
for i=1:length(int_loc)

    temp1=Image_w(int_loc(i,2)-int_rad(i)+1:int_loc(i,2)+int_rad(i),...
        int_loc(i,1)-int_rad(i)+1:int_loc(i,1)+int_rad(i));

    temp2 = mask(int_loc(i,2)-int_rad(i)+1:int_loc(i,2)+int_rad(i),...
        int_loc(i,1)-int_rad(i)+1:int_loc(i,1)+int_rad(i));

    [temp3,temp4]=DecryptEmbed(temp1,UU{i},PQ,sk_a,DLUT,temp2);
    Image_w(int_loc(i,2)-int_rad(i)+1:int_loc(i,2)+int_rad(i),...
    int_loc(i,1)-int_rad(i)+1:int_loc(i,1)+int_rad(i))=temp3;

%     figure;imshow(temp3);

    mask(int_loc(i,2)-int_rad(i)+1:int_loc(i,2)+int_rad(i),...
    int_loc(i,1)-int_rad(i)+1:int_loc(i,1)+int_rad(i))=temp4;

    clear temp1;
    clear temp2;

end

figure;imshow(Image_w);
figure;imshow(uint8(mask));

img_w = double(Image_w);
rng(key);
outin = find(mask==0);
outlength = length(outin);
text = randi([0,255],outlength,1);
decryption = img_w;
for i = 1:outlength
    decryption(outin(i)) = bitxor(decryption(outin(i)),text(i));
end

decryption1 = uint8(mod(round(real(decryption)),256));
% figure;imshow(decryption1);
decryption1 = filter_img(decryption1);
figure;imshow(decryption1);
imwrite(decryption1, 'teacup_w.png');

PSNR = psnr(decryption1, Image);

figure;imshow(uint8(50*abs(double(decryption1)-double(Image))));

%------------------------------------------------------------------

Image_w = decryption1;
SIFTPoints_w=detectSIFTFeatures(Image_w,"ContrastThreshold",0.04);
[feature_w,validpoint_w]=extractFeatures(Image_w,SIFTPoints_w);
I = imrotate(Image_w, 360);
figure;imshow(I);
imwrite(I, 'teacup_rotation.png'); 

I=imread("teacup_rotation.png");

SIFTPoints=detectSIFTFeatures(I,"ContrastThreshold",0.04);
[feature,validpoint]=extractFeatures(I,SIFTPoints);
[matchidx,matchscore]=matchFeatures(feature_w,feature,'MatchThreshold',1);
M_SIFTPoints_w=validpoint_w(matchidx(:,1));
M_SIFTPoints=validpoint(matchidx(:,2));

[T,inlieridx]=estimateGeometricTransform2D(M_SIFTPoints,M_SIFTPoints_w,"affine");
outputView=imref2d([512,512]);
I_f=imwarp(I,T,'bicubic','OutputView',outputView);
figure;imshow(I_f);

for i=1:length(int_loc)

    temp10=I_f(int_loc(i,2)-int_rad(i)+1:int_loc(i,2)+int_rad(i),...
        int_loc(i,1)-int_rad(i)+1:int_loc(i,1)+int_rad(i));

    [data_s]=RobustExtract(temp10,step,Messlength,in,PQ);
    fprintf("%d",data_s);
    fprintf("\n");
    structS(i).dat=data_s; % extracted message
    structS(i).warning=sum(abs(message-structS(i).dat));
    structS(i).BER=structS(i).warning/length(message);
end

fprintf('%s\n', sprintf('BER = %s', num2str(min([structS.BER]))));

% time = toc;