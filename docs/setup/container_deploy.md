# 在容器环境中部署 kubernetes

本文档介绍如何在容器环境中部署 kubernetes 集群。kubeasz 从3.6.8版本开始支持在容器中进行部署，这为在各种容器化环境（如Docker、Podman等）中快速部署测试集群提供了便利。

## 环境要求

- 容器运行时（如Docker、Podman）
- 容器需要以特权模式运行
- 建议内存4G以上
- 建议磁盘空间30G以上

## 部署步骤

### 1.准备容器环境

确保你的容器具有以下特性：
- 运行在特权模式
- 挂载必要的系统目录(/sys, /proc等)
- 有足够的系统资源

示例：
```bash
# 创建支持systemd的容器
docker run -d \
  --name k8s-test \
  --privileged \
  -v /sys:/sys \
  -v /var:/var \
  -v /dev:/dev \
  -v /run:/run \
  --network host \
  ubuntu:20.04
```

### 2.下载并安装 kubeasz

在容器内执行：

```bash
export release=3.6.8
# 下载工具脚本
wget https://github.com/easzlab/kubeasz/releases/download/${release}/ezdown
chmod +x ./ezdown

# 国内环境
./ezdown -D
# 海外环境
#./ezdown -D -m standard
```

### 3.创建集群

kubeasz 会自动识别容器环境并进行适配：

```bash
# 启动 kubeasz 容器
./ezdown -S

# 开始部署集群
docker exec -it kubeasz ezctl start-aio
```

## 特殊说明

在容器环境中运行时，kubeasz 会：
1. 自动识别容器环境
2. 跳过不必要的系统配置（如swap设置）
3. 使用适合容器环境的配置参数
4. 默认使用 containerd 作为容器运行时

## 限制条件

1. 容器必须以特权模式运行
2. 部分系统级别的配置可能无法在容器内完成
3. 建议仅用于测试环境

## 故障排除

1. 如果遇到systemd相关错误，检查容器是否支持systemd
2. 如果遇到网络问题，检查容器网络模式是否正确
3. 如果遇到存储问题，检查相关目录是否正确挂载

## 最佳实践

1. 在测试环境使用此方式快速部署
2. 生产环境建议使用物理机或虚拟机部署
3. 定期备份重要数据
4. 使用 `ezctl destroy` 命令清理集群