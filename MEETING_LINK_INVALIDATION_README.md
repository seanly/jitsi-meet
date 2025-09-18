# 会议链接失效功能实现

## 功能概述

本实现为Jitsi Meet添加了会议链接失效功能，确保当会议发起者结束会议后，分享的会议链接将失效，其他人无法再次进入会议。

## 实现原理

1. **会议结束检测**: 监听会议结束事件，识别主持人发起的会议终止
2. **链接标记**: 将已结束的会议链接标记为无效
3. **访问阻止**: 阻止任何人使用已失效的链接重新创建会议
4. **自动清理**: 定期清理过期的失效记录（默认24小时后）

## 文件结构

```
resources/prosody-plugins/
├── mod_meeting_link_invalidation.lua    # 主要插件文件
└── mod_room_destroy.lua                 # 修改后的房间销毁插件

doc/
├── meeting-link-invalidation.md         # 详细文档
└── prosody-config-example.cfg.lua       # 配置示例

scripts/
└── install-meeting-link-invalidation.sh # 安装脚本

tests/
└── meeting-link-invalidation-test.lua   # 测试脚本
```

## 核心功能

### 1. 会议链接失效插件 (`mod_meeting_link_invalidation.lua`)

- **链接存储**: 维护已结束会议的记录
- **访问控制**: 阻止对已结束会议的访问
- **自动清理**: 定期清理过期记录
- **HTTP API**: 提供会议状态查询接口

### 2. 房间销毁插件修改 (`mod_room_destroy.lua`)

- **事件通知**: 在房间销毁前触发事件
- **协同工作**: 与链接失效插件协同工作

## 安装步骤

### 方法1: 使用安装脚本（推荐）

```bash
sudo ./scripts/install-meeting-link-invalidation.sh
```

### 方法2: 手动安装

1. 复制插件文件到Prosody插件目录：
   ```bash
   sudo cp resources/prosody-plugins/mod_meeting_link_invalidation.lua /etc/prosody/plugins/
   ```

2. 修改Prosody配置文件，添加插件：
   ```lua
   modules_enabled = {
       -- ... 其他模块 ...
       "meeting_link_invalidation";
   }
   ```

3. 重启Prosody服务：
   ```bash
   sudo systemctl restart prosody
   ```

## 配置选项

可以在Prosody配置文件中自定义以下选项：

```lua
-- 清理间隔（秒）
meeting_link_invalidation_cleanup_interval = 3600;

-- 记录保存时间（秒）
meeting_link_invalidation_max_age = 86400;

-- 会议结束原因
meeting_link_invalidation_end_reason = "Meeting ended by host - link invalidated";
```

## 工作流程

1. **会议进行中**: 正常使用，无任何限制
2. **主持人结束会议**: 
   - 前端调用 `endConference()` 
   - 后端检测到会议结束事件
   - 插件标记会议链接为失效
3. **尝试重新进入**:
   - 检测到房间创建请求
   - 验证链接是否已失效
   - 如果失效，立即销毁房间并阻止访问
4. **自动清理**: 24小时后自动删除失效记录

## API接口

### 检查会议状态

```
GET /meeting-status/{room_name}
```

**响应码**:
- `200 OK`: 会议进行中
- `410 Gone`: 会议已结束

**示例**:
```bash
curl http://your-jitsi-domain/meeting-status/test-meeting
```

## 日志监控

插件会记录重要事件，可以通过以下命令监控：

```bash
tail -f /var/log/prosody/prosody.log | grep "meeting_link_invalidation"
```

## 安全考虑

- 仅在内存中存储会议名称和时间戳
- 不存储敏感信息
- 自动清理过期记录
- 防止内存泄漏

## 兼容性

- 兼容Jitsi Meet 2.0+
- 需要Prosody 0.11+
- 与现有Jitsi Meet配置兼容
- 不影响现有功能

## 故障排除

### 插件未加载
- 检查插件文件位置
- 验证配置文件中的模块列表
- 查看Prosody日志中的错误信息

### 链接未失效
- 确认插件已加载并激活
- 检查房间销毁事件是否正常触发
- 验证会议结束检测逻辑

### 性能问题
- 调整清理间隔
- 监控内存使用情况
- 考虑减少记录保存时间

## 测试

运行测试脚本验证功能：

```bash
lua tests/meeting-link-invalidation-test.lua
```

## 总结

本实现提供了完整的会议链接失效功能，确保会议结束后链接无法被重复使用。通过插件化设计，可以轻松集成到现有的Jitsi Meet部署中，同时保持系统的稳定性和性能。
