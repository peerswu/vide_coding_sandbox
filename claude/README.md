# 项目结构

```
.
├── README.md
├── dev.sh           # 服务管理脚本
└── docker/          # Docker相关配置
    ├── build_image.sh    # Docker镜像构建脚本
    ├── claude.json       # Claude配置文件
    ├── docker-compose.yaml
    ├── Dockerfile
    └── nginx/
        └── nginx.conf
```

# 使用服务管理脚本

进入生成的项目目录并使用dev.sh脚本来管理服务：

```bash
./dev.sh up # 启动服务
./dev.sh down # 停止服务
./dev.sh bash # 进入容器bash
./dev.sh logs # 查看服务日志
./dev.sh status # 检查服务状态
./dev.sh run # 运行服务（默认）
```