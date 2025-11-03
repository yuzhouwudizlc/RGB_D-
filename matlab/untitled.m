% 三维点拟合圆可视化脚本
clear; clc; close all;

% 定义数据点
points = [
    0.038431, 0.044575, 0.718175;  % 第1组
    0.013146, 0.066673, 0.733238;  % 第2组
    0.012007, 0.097169, 0.756034;  % 第3组
    0.029508, 0.115812, 0.773678;  % 第4组
    0.100098, 0.110446, 0.775609;  % 第5组
    0.111793, 0.081701, 0.756385;  % 第6组
    0.104799, 0.055584, 0.733571;  % 第7组
    0.074807, 0.041750, 0.716407   % 第8组
];

% 提取坐标
x = points(:,1);
y = points(:,2);
z = points(:,3);

% 步骤1: 拟合平面
% 使用主成分分析(PCA)找到最佳拟合平面
centroid = mean(points, 1);
[coeff, ~, ~] = pca(points);
normal = coeff(:,3); % 最小特征值对应的特征向量是法向量

% 步骤2: 将点投影到拟合平面
% 构建投影矩阵
projection_matrix = eye(3) - normal * normal';
projected_points = (projection_matrix * (points - centroid)')' + centroid;

% 步骤3: 在投影点上拟合圆
% 将投影点转换到平面坐标系
u = coeff(:,1);
v = coeff(:,2);
plane_coords = [(projected_points - centroid) * u, (projected_points - centroid) * v];

% 使用最小二乘法拟合圆
A = [plane_coords, ones(size(plane_coords,1),1)];
b = sum(plane_coords.^2, 2);
x_circle = A \ b;

% 提取圆心和半径
center_2d = x_circle(1:2)' / 2;
radius = sqrt(x_circle(3) + sum(center_2d.^2));

% 将圆心转换回3D坐标
center_3d = centroid + center_2d(1) * u' + center_2d(2) * v';

% 步骤4: 生成圆上的点（在3D空间中）
theta = linspace(0, 2*pi, 100);
circle_2d = [radius * cos(theta') + center_2d(1), radius * sin(theta') + center_2d(2)];
circle_3d = centroid + circle_2d(:,1) * u' + circle_2d(:,2) * v';

% 步骤5: 可视化
figure('Position', [100, 100, 1200, 900]);
hold on; grid on; axis equal;

% 绘制原始数据点（红色）
scatter3(x, y, z, 100, 'r', 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 2);

% 绘制投影点（绿色）
scatter3(projected_points(:,1), projected_points(:,2), projected_points(:,3), ...
         80, 'g', 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 1);

% 绘制拟合的圆（蓝色实线）
plot3(circle_3d(:,1), circle_3d(:,2), circle_3d(:,3), 'b-', 'LineWidth', 3);

% 绘制圆心（蓝色星号）
plot3(center_3d(1), center_3d(2), center_3d(3), 'b*', 'MarkerSize', 15, 'LineWidth', 3);

% 绘制数据点到投影平面的虚线
for i = 1:size(points,1)
    plot3([points(i,1), projected_points(i,1)], ...
          [points(i,2), projected_points(i,2)], ...
          [points(i,3), projected_points(i,3)], ...
          'k--', 'LineWidth', 1.5, 'Color', [0.5 0.5 0.5]);
end

% 绘制拟合平面（浅黄色半透明）
% 创建平面网格
[x_plane, y_plane] = meshgrid(linspace(min(x)-0.05, max(x)+0.05, 20), ...
                              linspace(min(y)-0.05, max(y)+0.05, 20));
% 计算平面方程: n·(r - r0) = 0
z_plane = (-normal(1)*(x_plane - centroid(1)) - normal(2)*(y_plane - centroid(2))) / normal(3) + centroid(3);

surf(x_plane, y_plane, z_plane, 'FaceColor', [1 1 0.6], 'FaceAlpha', 0.3, ...
     'EdgeColor', [0.8 0.8 0.5], 'EdgeAlpha', 0.4);

% 新添加：绘制垂直于平面的旋转轴（从圆心出发）
% 计算轴的长度（约为圆半径的1.5倍）
axis_length = 1.5 * radius;

% 计算轴的两个端点（从圆心出发，沿着法线方向的正负两个方向）
axis_point1 = center_3d + axis_length * normal';
axis_point2 = center_3d - axis_length * normal';

% 绘制旋转轴（紫色粗线）
plot3([axis_point1(1), axis_point2(1)], ...
      [axis_point1(2), axis_point2(2)], ...
      [axis_point1(3), axis_point2(3)], ...
      'm-', 'LineWidth', 4);

% 在轴的两端添加标记
scatter3(axis_point1(1), axis_point1(2), axis_point1(3), 80, 'm', '^', 'filled');
scatter3(axis_point2(1), axis_point2(2), axis_point2(3), 80, 'm', 'v', 'filled');

% 设置图形属性
xlabel('X轴', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Y轴', 'FontSize', 12, 'FontWeight', 'bold');
zlabel('Z轴', 'FontSize', 12, 'FontWeight', 'bold');

% 设置坐标轴属性
ax = gca;
% 加粗坐标轴
ax.LineWidth = 2;
% 封闭所有六个面的坐标轴框
box on;
% 设置刻度线向内
ax.TickDir = 'in';
% 设置刻度线长度
ax.TickLength = [0.01 0.01];

% 添加图例（更新包含旋转轴）
% legend('原始数据点', '投影点', '拟合圆', '圆心', '投影线', '拟合平面', '旋转轴', ...
%        'Location', 'best', 'FontSize', 10);
legend('原始数据点', '投影点', '拟合圆', '圆心',  ...
       'Location', 'best', 'FontSize', 10);
% 设置视角
view(45, 30);

% 添加网格和光照效果
light('Position', [1 1 1], 'Style', 'infinite');
lighting gouraud;
material dull;

% 显示拟合结果信息
fprintf('拟合圆信息:\n');
fprintf('圆心坐标: (%.6f, %.6f, %.6f)\n', center_3d);
fprintf('圆半径: %.6f\n', radius);
fprintf('平面法向量: (%.6f, %.6f, %.6f)\n', normal);
fprintf('旋转轴方向向量: (%.6f, %.6f, %.6f)\n', normal);

xlabel('X(mm)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Y(mm)', 'FontSize', 12, 'FontWeight', 'bold');
zlabel('Z(mm)', 'FontSize', 12, 'FontWeight', 'bold');
hold off;