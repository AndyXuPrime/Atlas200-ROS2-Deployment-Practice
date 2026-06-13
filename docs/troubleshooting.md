# 常见问题排查

## 1. 开发板无法被 Ping 通

可能原因：

- Windows 防火墙阻断
- 网络共享未正确开启
- 共享到了错误的网卡
- 网线或网口存在物理问题

建议检查：

- 在 PC 上运行 `scripts/check_windows_network.ps1`
- 确认相关网卡处于 `192.168.137.x` 网段
- 测试 `192.168.137.100` 是否可达

## 2. JupyterLab 启动失败

常见表现：

- 报路径不存在
- 启动后无法正常访问

已验证的恢复方式：

```bash
cd /home/HwHiAiUser/samples/notebooks
./start_notebook.sh
```

不要在 `/root` 下直接凭印象执行错误路径命令。

## 3. 找不到 `/trial_service`

可能原因：

- 没有加载 ROS2 环境
- `dofbot_server` 没有启动
- 工作空间路径已经变化

建议检查：

```bash
source /opt/ros/humble/setup.bash
source /home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm/ros2_ws/install/setup.bash
ros2 service list | grep trial
```

## 4. 摄像头接口返回 503 或超时

可能原因：

- PC 摄像头服务未启动
- 摄像头还在预热
- Windows 防火墙拦截了 `5000` 端口
- PC 端地址不正确

建议检查：

- 在 PC 上运行：
  - `python scripts/check_camera_api.py --base-url http://127.0.0.1:5000`
- 在 Atlas 上运行：
  - `curl "http://192.168.137.101:5000/camera_status?index=1&warmup=20"`

## 5. YOLOv5 节点能运行，但机械臂不动作

可能原因：

- 机械臂控制链路未恢复正常
- 40Pin 排线松动或接反
- ROS2 运动链路在其他位置出错
- 当前抓取参数不适合目标

建议检查：

- 先单独验证 FK 服务
- 检查排线方向与接触情况
- 查看日志中是否存在 I2C 或机械臂控制异常

## 6. 识别结果正确，但抓取位置偏差大

可能原因：

- 当前仍主要依赖经验偏移量
- 没有完整完成手眼标定
- 目标位置已经超出当前参数适配区域

当前已记录的经验参数：

- `x_offset = 0.01`
- `y_offset = 0.016`

建议做法：

- 先把这组参数作为复现基线
- 再补多点采样与标定数据，逐步提升精度

## 7. 机械臂能到位，但夹不稳目标

根据已有记录，这类问题通常与执行参数有关，常见原因包括：

- 夹爪闭合角度不够
- 夹紧后停留时间不足

已有经验表明，后续可能需要继续调整抓取逻辑中的夹爪角度参数与等待时间。

## 建议的排查顺序

当整条链路异常时，建议按下面顺序排查：

1. 供电与硬件连接
2. IP 连通性
3. SSH 与 Notebook
4. 摄像头接口
5. ROS2 环境
6. 运动学服务
7. YOLOv5 模型加载
8. 目标坐标输出
9. 机械臂动作执行
10. 抓取精度与稳定性

这样排查通常更省时间，因为后面的很多问题，往往都只是前置条件没有满足。
