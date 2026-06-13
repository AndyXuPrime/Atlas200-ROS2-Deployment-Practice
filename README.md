# Atlas200-ROS2-Deployment-Practice

基于 Atlas 200I DK A2、ROS2、YOLOv5 与 DOFBOT 机械臂的视觉抓取实践项目，面向电力相关场景的“感知到执行”实验链路整理与复现。

当前仓库的定位是交接与复现仓库。由于原始项目代码和部署资产尚未完整回收到 Git 历史中，本仓库的主要目标是帮助后续成员：

1. 快速理解已经验证过的系统结构。
2. 按步骤复现当前可运行的实验链路。
3. 找到后续需要补齐的代码、模型与配置缺口。
4. 在现有结果基础上继续调参与扩展。

## 当前已确认的信息

根据历史实验记录、截图和已有说明，当前已经确认的关键信息包括：

- 开发板地址：`192.168.137.100`
- PC 端摄像头服务地址：`192.168.137.101:5000`
- 用于运动学验证的 ROS2 服务：`/trial_service`
- 实验中使用过的主要节点：
  - `dofbot_moveit dofbot_server`
  - `dofbot_garbage_yolov5 block_cls`
- 日志中出现过的模型文件：`yolov5s_bs1.om`
- 已记录的调优参数：
  - `x_offset = 0.01`
  - `y_offset = 0.016`
- 已记录的回退/安全位姿：
  - `[88, 133, 0, 0, 90, 30]`

## 当前仓库尚未补齐的内容

目前仓库中还没有完整保存以下关键资产：

- Atlas 端 ROS2 工作空间源码
- PC 端摄像头桥接服务源码
- 实际部署使用的 `.om` 模型文件
- 标定文件、数据集、实验视频等补充材料

这些缺口已在 [docs/repo-audit.md](docs/repo-audit.md) 中单独说明，方便后续继续回收和完善。

## 仓库结构

- [docs/project-overview.md](docs/project-overview.md)：项目整体结构与数据流说明
- [docs/reproduction-guide.md](docs/reproduction-guide.md)：复现步骤说明
- [docs/troubleshooting.md](docs/troubleshooting.md)：常见问题与排查建议
- [docs/repo-audit.md](docs/repo-audit.md)：当前仓库内容审查与缺口说明
- [docs/extension-roadmap.md](docs/extension-roadmap.md)：后续扩展建议
- [config/robot_arm_params.example.yaml](config/robot_arm_params.example.yaml)：参数记录模板
- [scripts/check_camera_api.py](scripts/check_camera_api.py)：PC 摄像头接口检查脚本
- [scripts/check_atlas_env.sh](scripts/check_atlas_env.sh)：Atlas 端环境检查脚本
- [scripts/check_windows_network.ps1](scripts/check_windows_network.ps1)：Windows 网络快速检查脚本

## 建议的上手顺序

新的项目成员建议按下面的顺序接手：

1. 先阅读 [docs/project-overview.md](docs/project-overview.md)。
2. 再按照 [docs/reproduction-guide.md](docs/reproduction-guide.md) 逐步复现。
3. 使用 `scripts/` 目录下的辅助脚本做基础联调检查。
4. 如果出现异常，再对照 [docs/troubleshooting.md](docs/troubleshooting.md) 排查。
5. 每次调参都基于 `config/robot_arm_params.example.yaml` 单独记录。

## 安全说明

本仓库有意不保存以下内容：

- 开发板密码
- 私钥
- token
- 其他敏感凭据
- 体积较大或不适合直接公开托管的模型二进制文件

建议将敏感信息保存在仓库外部，并只记录配置方法，不记录具体密钥或密码。

## 当前阶段最值得优先恢复的内容

如果后续团队希望把仓库从“交接文档仓库”恢复成“完整项目仓库”，建议按以下优先级补齐：

1. PC 端摄像头服务源码
2. Atlas 端 ROS2 工作空间源码
3. `.om` 模型文件与标签文件信息
4. 标定记录与参数调优日志
5. 演示视频与关键实验截图

## 整理依据

本仓库的整理基于历史实验记录、运行截图、已有项目说明以及现有仓库内容本身。文档中尽量只保留对开源协作有价值的信息，不包含本地路径、私人文件名或敏感配置。
