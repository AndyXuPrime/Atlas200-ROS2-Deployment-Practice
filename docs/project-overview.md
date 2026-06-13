# 项目概览

## 项目目标

本项目围绕 Atlas 200I DK A2 开发板、ROS2、YOLOv5 和 DOFBOT 机械臂，验证一条基础的“视觉感知 -> 目标定位 -> 运动学解算 -> 机械臂执行”链路。

它当前更接近一个已经跑通的课程实验与工程验证原型，而不是一个已经完全产品化、标定完善、代码资产齐全的成品系统。

## 系统结构

### 1. PC 端

主要职责：

- 连接 Kinect 或其他摄像头
- 运行图像桥接服务
- 通过 HTTP 接口向局域网暴露图像状态与检测结果
- 在需要时为开发板提供网络共享

实验中记录过的服务地址：

- `http://192.168.137.101:5000`

已知接口行为：

- `/camera_status?index=1&warmup=20`
  - 返回摄像头可用状态与亮度信息
- `/detect?index=1&warmup=20`
  - 返回目标中心点与检测框信息

### 2. Atlas 开发板端

主要职责：

- 与 PC 端通过网线通信
- 访问摄像头桥接服务
- 运行 YOLOv5 OM 模型推理
- 运行 ROS2 节点与运动学服务
- 控制机械臂动作执行

实验中记录过的开发板地址：

- `192.168.137.100`

已知关键路径：

- Notebook 目录：
  - `/home/HwHiAiUser/samples/notebooks`
- ROS2 项目根目录：
  - `/home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm`
- 工作空间环境脚本：
  - `/home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm/ros2_ws/install/setup.bash`

### 3. 机械臂端

主要职责：

- 接收关节控制指令
- 执行到位、夹取与回退动作
- 依赖正确的供电、排线方向与通信链路

已有记录表明，机械臂通过 40Pin 排线与开发板连接，硬件连接方向和牢固程度会直接影响是否能正常动作。

## 已验证过的关键命令

### 在 Atlas 上启动 JupyterLab

```bash
cd /home/HwHiAiUser/samples/notebooks
./start_notebook.sh
```

### 加载 ROS2 环境

```bash
source /opt/ros/humble/setup.bash
source /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm/ros2_ws/install/setup.bash
```

### 检查运动学服务

```bash
ros2 service list | grep trial
```

预期服务：

- `/trial_service`

### 启动运动学服务端

```bash
cd /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm
ros2 run dofbot_moveit dofbot_server
```

预期日志：

- `ROS Server Starts..`

### 验证正运动学服务

```bash
ros2 service call /trial_service dofbot_info/srv/Kinematics "{kin_name: fk, cur_joint1: 90.0, cur_joint2: 90.0, cur_joint3: 90.0, cur_joint4: 90.0, cur_joint5: 90.0, cur_joint6: 90.0}"
```

历史记录中过一次成功返回的末端坐标大致为：

- `x=8.799e-07`
- `y=-0.00215`
- `z=0.34705`

### 启动 YOLOv5 抓取节点

```bash
cd /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm
. setenv.sh
source /opt/ros/humble/setup.bash
source /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm/ros2_ws/install/setup.bash
ros2 run dofbot_garbage_yolov5 block_cls
```

历史运行日志中出现过以下关键信息：

- `yolov5s_bs1.om` 加载成功
- 读取 PC 摄像头时偶发 `HTTP Error 503`
- 重试后可继续成功读取图像
- 检测输出类似：
  - `{'Syringe': (0.05575, 0.2412)}`

## 已记录的调优参数

当前恢复出的关键参数如下：

- `x_offset = 0.01`
- `y_offset = 0.016`
- 回退位姿：
  - `[88, 133, 0, 0, 90, 30]`

需要特别说明的是：

- 这些值属于一次已跑通实验中的经验调优结果
- 它们适合当前复现与交接，不应直接视为通用标定结果
- 如果后续要提升抓取精度，应继续补齐相机标定与手眼标定流程

## 当前仓库的作用

当前仓库主要承担四个作用：

- 作为项目交接文档入口
- 保存当前已知可复现链路
- 为后续补回源码与模型提供结构化位置
- 为继续调参、测试和扩展提供统一记录基础
