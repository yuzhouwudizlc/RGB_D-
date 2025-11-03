import open3d as o3d
import numpy as np
import os

# 你的数据路径
data_dir = "C:/Users/Administrator/Desktop/reproduction/data"

# 循环处理每一帧点云
for i in range(1, 38): # 从001到037
    # 生成文件名，例如 PointCloud_001.ply
    filename = f"PointCloud_{i:03d}.ply"
    filepath = os.path.join(data_dir, filename)
    
    # 读取点云
    pcd = o3d.io.read_point_cloud(filepath)
    
    # 1. 首先，你可以可视化一下，看看点云的大致范围，确定切割的阈值
    # o3d.visualization.draw_geometries([pcd])
    
    # 2. 使用轴向裁剪 (PassThrough filter)
    # 假设你的转台是沿Z轴放置的，物体在转台之上。
    # 你需要找到一个合适的 z_min 阈值，保留 z > z_min 的点，即转台上方的物体部分。
    
    # 获取点的坐标
    points = np.asarray(pcd.points)
    colors = np.asarray(pcd.colors) # 如果有点云颜色的话
    
    # 设置Z轴的最小阈值。这个值需要你根据实际拍摄情况调整。
    # 例如，你可以计算点云Z坐标的统计值，然后选择一个分位数作为阈值。
    z_min = np.percentile(points[:, 2], 10)  # 例如，去掉Z坐标最低的10%的点，这通常能去掉转台
    # 或者直接手动指定一个值： z_min = 0.05 （单位：米）
    
    # 创建掩膜 (mask)，选择Z坐标大于阈值的点
    mask = points[:, 2] > z_min
    filtered_points = points[mask]
    filtered_colors = colors[mask] # 同时过滤颜色
    
    # 创建一个新的点云对象
    filtered_pcd = o3d.geometry.PointCloud()
    filtered_pcd.points = o3d.utility.Vector3dVector(filtered_points)
    filtered_pcd.colors = o3d.utility.Vector3dVector(filtered_colors)
    
    # 3. （可选）进一步使用统计离群值滤波去除孤立的噪声点
    cl, ind = filtered_pcd.remove_statistical_outlier(nb_neighbors=20, std_ratio=2.0)
    filtered_pcd = filtered_pcd.select_by_index(ind)
    
    # 4. 保存处理后的点云
    output_filename = f"filtered_PointCloud_{i:03d}.ply"
    output_path = os.path.join(data_dir, "filtered", output_filename) # 建议存到新文件夹
    o3d.io.write_point_cloud(output_path, filtered_pcd)
    
    print(f"已处理并保存: {output_filename}")

print("所有点云预处理完成！")
