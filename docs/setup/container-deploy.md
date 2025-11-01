## 容器化环境下的单机部署说明

本文件说明在容器化（CI / devcontainer / Docker）环境中使用 kubeasz 进行单机（All-in-One）部署时的注意事项和推荐操作流程。

### 背景

kubeasz 支持两种部署模式：`standard`（标准宿主机环境）和 `container`（容器内运行工具/测试环境）。为了在容器内运行时更可靠，仓库已做了以下改动：

- 增加 `roles/prepare/tasks/detect_container.yml`：提前检测是否运行在容器中，若检测到并且 `DEPLOY_MODE` 未显式设置，则自动将 `DEPLOY_MODE: "container"`。
- 在容器检测时，若未显式指定 `ansible_connection`，会自动将 `ansible_connection: "local"`，以便 Ansible 在容器内以本地连接运行 playbook（避免 SSH 连接到 localhost 失败）。
- 对若干依赖 systemd 的任务（如 containerd/kube-master/harbor/kube-lb）添加了 `when: not (is_running_in_container | default(false))` 保护，避免在无 systemd 的容器内执行 `systemctl`。同时对 journald restart 使用了额外的检测保护。

这些改动使得在容器内使用 `ezctl` / `ansible-playbook` 进行 prepare/setup 时更加稳健。

### 使用流程（推荐）

在容器内做一次最小准备并运行 All-in-One 的建议步骤：

1. 拉取或准备仓库内容到 `/etc/kubeasz`（或挂载工作区到容器内，并确保 `/etc/kubeasz` 可读写）。
2. 下载必要的二进制包（在网络受限或不需要镜像时，可使用 `ezdown` 的跳过选项）：

```bash
# 只下载 k8s & ext 二进制，跳过 docker 二进制与镜像（适合容器环境或 CI）
sudo ./ezdown -D -N -I
```

3. 运行准备（prepare）阶段验证容器保护生效：

```bash
# 仅执行 01.prepare 阶段（带详细输出）
sudo ANSIBLE_FORCE_COLOR=1 ./ezctl setup default 01 -v
```

如果一切顺利，再执行完整安装：

```bash
sudo ANSIBLE_FORCE_COLOR=1 ./ezctl setup default all -v
```

注意：在容器环境下，`clusters/<name>/hosts`（运行时生成的 inventory）通常会包含：

- `ansible_connection=local`
- `ansible_ssh_port=22`（或空）
- `DEPLOY_MODE="container"`

这表示 playbook 会选择容器友好的任务路径并避免 systemd 操作。

### 覆盖与回退

- 如果你希望强制使用标准宿主机流程（并确保宿主机有 systemd），在 `clusters/<name>/config.yml` 或 inventory `[all:vars]` 中明确设置：

```yaml
DEPLOY_MODE: "standard"
ansible_connection: "ssh"
ansible_ssh_port: 22
```

- 若需指定自定义 SSH 端口，请在 inventory 中设置 `ansible_ssh_port` 或在运行 `ezctl` 时通过额外变量传入（但在容器内默认会以 local 为主）。

### 何时需要人工干预

- 容器中没有 systemd：因此任何期望通过 `systemctl` 管理服务的操作都将被跳过或需要在宿主机上执行。
- 如果真实目标是远程宿主机而非容器内执行，请确保 inventory 指向正确的远程地址并使用 `ansible_connection: ssh`。

### 我们在文档/代码中做了哪些小改动（便于审阅）

- `roles/prepare/tasks/main.yml`：将 `detect_container.yml` 提前导入，确保在后续任务中可用 `DEPLOY_MODE` 与 `is_running_in_container`。
- `roles/prepare/tasks/detect_container.yml`：新增 `is_running_in_container` 布尔事实与自动设置 `ansible_connection: local` 的逻辑。
- 多个 role 中对 systemd 相关任务增加 `when: not (is_running_in_container | default(false))` 条件；并对 journald restart 使用了 guarded shell。

如果需要，我可以把这份文档合并到现有的 `config_guide.md` 或其他位置——或者保留为单独的参考页。若需我现在把改动提交并创建 Pull Request，我也可以继续下一步。 

---
文档作者：自动化助理（已在仓库分支中提交变更并推送，见分支名称）
