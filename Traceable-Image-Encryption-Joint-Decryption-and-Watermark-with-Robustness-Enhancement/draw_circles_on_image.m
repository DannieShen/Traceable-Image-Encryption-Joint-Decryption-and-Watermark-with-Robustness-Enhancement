function draw_circles_on_image(image_path, int_loc, int_rad, save_path)
% 在图片上绘制圆形
% 参数:
%   image_path - 图片路径
%   int_loc - 圆心坐标矩阵，每行包含[x, y]
%   int_rad - 圆半径数组
%   save_path - 可选，保存结果的路径

% 读取图片
img = imread(image_path);
figure;
imshow(img);
hold on;

% 检查输入参数
if size(int_loc, 2) ~= 2
    error('int_loc必须是一个N×2的矩阵，每行包含[x, y]');
end

if length(int_rad) ~= size(int_loc, 1)
    error('int_rad的长度必须与int_loc的行数相同');
end

% 设置默认颜色循环
colors = lines(size(int_loc, 1));

% 绘制圆形
for i = 1:size(int_loc, 1)
    center = int_loc(i, :);
    radius = int_rad(i);
    
    % 创建圆形轮廓
    theta = linspace(0, 2*pi, 100);
    x = center(1) + radius * cos(theta);
    y = center(2) + radius * sin(theta);
    
    % 绘制圆形
    plot(x, y, 'Color', colors(i, :), 'LineWidth', 2);
    
    % 标记圆心
    plot(center(1), center(2), 'x', 'Color', colors(i, :), 'MarkerSize', 8, 'LineWidth', 2);
    
    % 添加圆编号
    text(center(1)+radius, center(2), num2str(i), 'Color', colors(i, :), 'FontWeight', 'bold');
end

% 添加标题和标签
title('在图片上绘制圆形');
xlabel('X坐标');
ylabel('Y坐标');

% 如果提供了保存路径，则保存图像
if nargin > 3 && ~isempty(save_path)
    saveas(gcf, save_path);
    fprintf('图像已保存至: %s\n', save_path);
end

hold off;
end 