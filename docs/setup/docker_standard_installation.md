# 标准环境下的 Docker 安装（参考 ezdown 脚本）

本文件说明在标准（非容器）环境中如何安装并配置 Docker，以便与 kubeasz 的默认安装流程配合使用。

主要步骤（示例基于 systemd 的 Linux，如 Ubuntu/CentOS/AlmaLinux）：

1. 下载并解压 docker 静态二进制（或通过系统包管理器安装 docker-ce）

   - 如果使用静态二进制：将 `docker-daemon`、`dockerd` 等放到 `/opt/kube/bin` 或 `/usr/bin`。
   - 如果使用包管理器，参考官方安装文档：
     https://docs.docker.com/engine/install/

2. 创建 systemd Unit（示例与 `ezdown` 中 `install_docker` 函数相同）

3. 配置 `/etc/docker/daemon.json`：

   - 设置 cgroup 驱动：`native.cgroupdriver=systemd`（Docker 20+ 推荐）或 `cgroupfs`。
   - 设置镜像加速器（国内镜像）或 `insecure-registries`（私有仓库）。
   - 设置 `data-root`（docker 数据目录）如 `/var/lib/docker` 或自定义目录。

4. 处理 SELinux：如存在，建议临时关闭或配置为 Permissive（`setenforce 0`），并修改 `/etc/selinux/config`。

5. 启用并启动 docker：

   ```bash
   systemctl daemon-reload
   systemctl enable docker
   systemctl restart docker
   ```

6. 验证：

   ```bash
   docker version
   docker info
   ```

备注：`ezdown` 中的 `install_docker` 会自动生成 `daemon.json` 与 systemd unit。如果你想手动安装，请参考该函数的实现来选择合适的参数和镜像源。
