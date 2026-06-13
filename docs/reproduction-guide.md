# 复现指南

## 适用范围

本指南用于复现当前已经验证过的实验链路，而不是在完全没有历史环境和部署资产的前提下，从零重建整个项目。

由于原始源码、模型和部署文件尚未完整纳入仓库，当前复现仍依赖以下前置条件：

- 实验室现有的 Atlas 开发板环境
- PC 端摄像头桥接服务运行环境或原始脚本
- 开发板上仍然存在的 ROS2 工作空间
- 已部署好的 `.om` 模型文件

如果这些前置条件中缺失任意一项，建议先阅读 [repo-audit.md](repo-audit.md) 了解当前仓库的缺口，再决定优先恢复什么。

## 1. 开始前检查

请先确认下面四件事：

1. 你能访问 Atlas 开发板与机械臂硬件。
2. PC 与 Atlas 在同一链路上，彼此可通信。
3. 开发板上的 ROS2 工作空间仍保留在记录路径中。
4. PC 端摄像头服务代码或可运行环境仍然存在。

## 2. 硬件与网络检查

### PC 端

- 连接 Kinect 或替代摄像头
- 用网线连接 Atlas 开发板
- 如有需要，开启 Windows 网络共享
- 确认 PC 端服务所在地址可访问

### Atlas 端

- 开机
- 确认 IP 正常
- 确认能够通过 SSH 登录

### 机械臂端

- 检查 40Pin 排线方向
- 检查供电与连接是否稳定

## 3. 启动 Atlas 端基础环境

### 启动 Notebook

```bash
cd /home/HwHiAiUser/samples/notebooks
./start_notebook.sh
```

预期结果：

- 浏览器可访问 `http://192.168.137.100:8888/lab`

### 加载 ROS2 环境

```bash
source /opt/ros/humble/setup.bash
source /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm/ros2_ws/install/setup.bash
```

### 快速检查服务

```bash
ros2 service list | grep trial
```

预期结果：

- `/trial_service`

## 4. 启动 PC 端摄像头服务

历史记录中的命令流程如下：

```cmd
D:
cd study\Kinect
set BLOCK_SOURCE=kinect
python block_detector.py
```

然后从 Atlas 端或 PC 端验证接口：

```bash
curl "http://192.168.137.101:5000/camera_status?index=1&warmup=20"
curl "http://192.168.137.101:5000/detect?index=1&warmup=20"
```

预期结果：

- 状态接口返回摄像头可用信息
- 检测接口返回 `center_px` 和 `bbox_px`

如果 PC 上有 Python 环境，也可以直接运行：

```bash
python scripts/check_camera_api.py --base-url http://192.168.137.101:5000
```

## 5. 验证 ROS2 运动学服务

先启动服务端：

```bash
cd /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm
ros2 run dofbot_moveit dofbot_server
```

再开第二个终端执行：

```bash
source /opt/ros/humble/setup.bash
source /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm/ros2_ws/install/setup.bash
ros2 service call /trial_service dofbot_info/srv/Kinematics "{kin_name: fk, cur_joint1: 90.0, cur_joint2: 90.0, cur_joint3: 90.0, cur_joint4: 90.0, cur_joint5: 90.0, cur_joint6: 90.0}"
```

预期结果：

- 返回包含末端位姿的合法响应

## 6. 验证 YOLOv5 抓取流程

启动抓取节点：

```bash
cd /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm
. setenv.sh
source /opt/ros/humble/setup.bash
source /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm/ros2_ws/install/setup.bash
ros2 run dofbot_garbage_yolov5 block_cls
```

建议按下面顺序观察日志：

1. ACL 和设备初始化成功
2. OM 模型加载成功
3. 成功从 PC 摄像头读取图像
4. 输出检测到的类别与位置

历史成功记录中出现过的检测结果：

- 类别：`Syringe`
- 坐标：`(0.05575, 0.2412)`

## 7. 复现时要重点确认的参数

在确认“当前结果已经复现”之前，请核对当前实际运行参数是否仍与记录一致：

- `x_offset = 0.01`
- `y_offset = 0.016`
- 回退位姿：
  - `[88, 133, 0, 0, 90, 30]`

建议每次实验都复制一份：

- `config/robot_arm_params.example.yaml`

并把新的参数、目标和效果记录下来。

## 8. 当前阶段的复现成功标准

现阶段建议把以下条件同时满足视为复现成功：

- 开发板可访问
- Notebook 可打开
- `/trial_service` 存在
- FK 服务调用能返回位姿
- 摄像头状态与检测接口都有响应
- YOLOv5 节点能加载模型并输出目标坐标
- 机械臂至少能完成基本联动而不出现通信层故障

需要注意，当前文档更强调链路复现与交接，不意味着已经完成高精度抓取标定。
