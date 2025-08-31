function [watermark_extracted]=RobustExtract(img,step,length_watermark,in,PQ)
img_w = double(img);

img_size = size(img_w);

N = img_size(1);
M = img_size(2);
x= -1+1/M:2/M:1-1/M;
y = 1-1/N:-2/N:-1+1/N;
[xx,yy]= meshgrid(x,y);
[~, r]=cart2pol(xx, yy);
img_w(r>1) = 0;

T_multiply=1000;

[V_w] = zernike_V(img_w, PQ);
[A_w] = zernike_A(img_w, V_w, PQ);

watermark_extracted = zeros(length_watermark,1);
%选择合适的zernike矩,zernike矩的索引
for k=1:length_watermark
    A_w_complex=A_w(in(k));
    A_w_abs = abs(T_multiply*A_w_complex/A_w(1));
    q = floor(A_w_abs/step)*step;
    delta = A_w_abs - q;
    if delta >= step/2
        watermark_extracted(k) = 1; 
    elseif delta < step/2
        watermark_extracted(k) = 0;
    end  
end

end