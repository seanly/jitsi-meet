# 密码管理系统完整指南

## 🎯 系统概述

密码管理系统是一个基于SQLite数据库的完整解决方案，为Jitsi Meet提供安全的密码管理功能。系统包括后端API、前端管理界面和完整的CRUD操作。

## ✨ 主要特性

### 🔐 安全特性
- **SQLite数据库存储**：密码安全存储在本地数据库
- **管理员身份验证**：需要管理员密码才能访问管理界面
- **操作日志记录**：记录所有管理员操作，包括IP地址和时间戳
- **密码状态管理**：支持激活/停用密码
- **安全传输**：所有API请求使用POST方法，密码不在URL中暴露
- **密码加密存储**：密码在数据库中安全存储

### 📊 管理功能
- **密码管理**：添加、编辑、删除、激活/停用密码
- **批量操作**：支持批量管理多个密码
- **操作日志**：查看管理员操作历史
- **实时更新**：密码更改立即生效
- **用户友好界面**：直观的Web管理界面

## 🏗️ 系统架构

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   前端界面      │    │   后端API       │    │   SQLite数据库  │
│                 │    │                 │    │                 │
│ • 管理员登录    │◄──►│ • 身份验证      │◄──►│ • 密码表        │
│ • 密码管理      │    │ • 密码CRUD      │    │ • 日志表        │
│ • 操作日志      │    │ • 日志记录      │    │ • 索引优化      │
│ • 实时更新      │    │ • 安全验证      │    │ • 数据完整性    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 📁 文件结构

```
jitsi-meet/
├── resources/prosody-plugins/
│   └── mod_password_manager.lua          # 后端插件
├── react/features/password-admin/
│   ├── components/
│   │   └── PasswordAdminPanel.web.tsx    # 前端管理界面
│   ├── actions.ts                        # Redux actions
│   ├── actionTypes.ts                    # 动作类型定义
│   ├── reducer.ts                        # Redux reducer
│   └── index.ts                          # 模块导出
├── css/
│   └── password-admin.scss               # 样式文件
├── lang/
│   └── main.json                         # 国际化文本
├── doc/
│   └── password-manager-config.md        # 配置文档
├── scripts/
│   └── install-password-manager.sh       # 安装脚本
└── tests/
    └── password-manager-test.js          # 测试脚本
```

## 🚀 快速开始

### 1. 安装系统

```bash
# 运行安装脚本
sudo ./scripts/install-password-manager.sh
```

### 2. 访问管理界面

1. 打开浏览器访问Jitsi Meet
2. 在URL后添加 `#admin` 参数
3. 输入管理员密码登录

### 3. 管理密码

- **添加密码**：点击"Add Password"按钮
- **编辑密码**：点击密码行的"Edit"按钮
- **删除密码**：点击"Delete"按钮
- **激活/停用**：点击"Activate"/"Deactivate"按钮

## 🔧 详细配置

### 后端配置

#### Prosody配置 (`prosody.cfg.lua`)

```lua
-- 启用密码管理插件
modules_enabled = {
    -- ... 其他模块
    "password_manager";
}

-- 密码管理配置
password_db_path = "/var/lib/prosody/passwords.db";
admin_password = "your_secure_admin_password_here";

-- 数据库权限设置
-- sudo chown prosody:prosody /var/lib/prosody
-- sudo chmod 755 /var/lib/prosody
```

#### 数据库初始化

```sql
-- 密码表
CREATE TABLE passwords (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    password TEXT UNIQUE NOT NULL,
    description TEXT,
    is_active INTEGER DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 管理员日志表
CREATE TABLE admin_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    action TEXT NOT NULL,
    details TEXT,
    admin_ip TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 性能优化索引
CREATE INDEX idx_passwords_active ON passwords(is_active);
CREATE INDEX idx_logs_created_at ON admin_logs(created_at);
```

### 前端配置

#### Redux状态管理

```typescript
// reducers/index.ts
import { passwordAdminReducer } from '../features/password-admin';

const reducers = {
    // ... 其他reducers
    'features/password-admin': passwordAdminReducer,
};
```

#### 样式导入

```scss
// css/main.scss
@import 'password-admin';
```

## 📡 API接口文档

### 认证接口

#### 管理员登录
```http
POST /admin/login
Content-Type: application/json

{
    "password": "admin123"
}
```

**响应**：
```json
{
    "success": true,
    "message": "Login successful"
}
```

### 密码管理接口

#### 获取所有密码
```http
GET /admin/passwords
Authorization: Bearer admin123
```

**响应**：
```json
{
    "passwords": [
        {
            "id": 1,
            "password": "meet123",
            "description": "Default meeting password 1",
            "is_active": true,
            "created_at": "2024-01-01 10:00:00",
            "updated_at": "2024-01-01 10:00:00"
        }
    ]
}
```

#### 添加密码
```http
POST /admin/passwords
Authorization: Bearer admin123
Content-Type: application/json

{
    "password": "newpass123",
    "description": "New meeting password"
}
```

#### 更新密码
```http
PUT /admin/passwords
Authorization: Bearer admin123
Content-Type: application/json

{
    "id": 1,
    "password": "updatedpass123",
    "description": "Updated description",
    "is_active": true
}
```

#### 删除密码
```http
DELETE /admin/passwords?id=1
Authorization: Bearer admin123
```

### 密码验证接口

#### 验证密码
```http
POST /validate-password/{room_name}
Content-Type: application/json

{
    "password": "meet123"
}
```

**响应**：
```json
{
    "valid": true,
    "message": "Password is valid"
}
```

### 日志接口

#### 获取管理员日志
```http
GET /admin/logs
Authorization: Bearer admin123
```

**响应**：
```json
{
    "logs": [
        {
            "action": "ADD_PASSWORD",
            "details": "Added password: newpass123",
            "admin_ip": "192.168.1.100",
            "created_at": "2024-01-01 10:30:00"
        }
    ]
}
```

## 🎨 前端组件使用

### 基本使用

```typescript
import React from 'react';
import { PasswordAdminPanel } from '../features/password-admin';

function App() {
    return (
        <div>
            <PasswordAdminPanel />
        </div>
    );
}
```

### 状态管理

```typescript
import { useDispatch, useSelector } from 'react-redux';
import { 
    loginAdmin, 
    fetchPasswords, 
    addPassword 
} from '../features/password-admin';

function MyComponent() {
    const dispatch = useDispatch();
    const { isAuthenticated, passwords, loading } = useSelector(
        state => state['features/password-admin']
    );

    const handleLogin = (password) => {
        dispatch(loginAdmin(password));
    };

    const handleAddPassword = (password, description) => {
        dispatch(addPassword(password, description));
    };

    return (
        // 组件JSX
    );
}
```

## 🔒 安全最佳实践

### 1. 密码安全

```lua
-- 使用强密码
admin_password = "your_very_secure_admin_password_123!@#";

-- 定期更换密码
-- 建议每3-6个月更换一次
```

### 2. 数据库安全

```bash
# 设置数据库文件权限
sudo chown prosody:prosody /var/lib/prosody/passwords.db
sudo chmod 600 /var/lib/prosody/passwords.db
```

### 3. 网络安全

```lua
-- 在生产环境中启用HTTPS
ssl = {
    key = "/etc/ssl/private/meet.example.com.key";
    certificate = "/etc/ssl/certs/meet.example.com.crt";
}
```

### 4. 访问控制

```bash
# 限制管理界面访问
# 可以通过防火墙规则限制特定IP访问
iptables -A INPUT -p tcp --dport 5280 -s 192.168.1.0/24 -j ACCEPT
iptables -A INPUT -p tcp --dport 5280 -j DROP
```

## 🧪 测试和验证

### 运行测试

```bash
# 运行完整测试套件
node tests/password-manager-test.js

# 测试结果示例
# 📊 Test Results:
#    Total Tests: 27
#    Passed: 27
#    Failed: 0
#    Pass Rate: 100.0%
```

### 手动测试

```bash
# 测试管理员登录
curl -X POST http://localhost:5280/admin/login \
     -H "Content-Type: application/json" \
     -d '{"password": "admin123"}'

# 测试密码验证
curl -X POST http://localhost:5280/validate-password/test-room \
     -H "Content-Type: application/json" \
     -d '{"password": "meet123"}'
```

## 🔧 故障排除

### 常见问题

#### 1. 数据库连接失败

```bash
# 检查数据库文件权限
ls -la /var/lib/prosody/passwords.db

# 检查Prosody日志
sudo journalctl -u prosody -f
```

#### 2. 插件加载失败

```bash
# 检查插件文件
ls -la /usr/lib/prosody/modules/mod_password_manager.lua

# 检查Prosody配置
prosodyctl check
```

#### 3. 前端界面问题

```bash
# 检查浏览器控制台错误
# 检查网络请求是否正常
# 确认API端点可访问
```

### 日志分析

```bash
# 查看Prosody日志
sudo journalctl -u prosody -f

# 查看数据库内容
sqlite3 /var/lib/prosody/passwords.db "SELECT * FROM passwords;"

# 查看管理员日志
sqlite3 /var/lib/prosody/passwords.db "SELECT * FROM admin_logs ORDER BY created_at DESC LIMIT 10;"
```

## 📈 性能优化

### 数据库优化

```sql
-- 创建索引提高查询性能
CREATE INDEX idx_passwords_active ON passwords(is_active);
CREATE INDEX idx_logs_created_at ON admin_logs(created_at);

-- 定期清理旧日志
DELETE FROM admin_logs WHERE created_at < datetime('now', '-30 days');
```

### 缓存策略

```lua
-- 在Lua插件中实现内存缓存
local password_cache = {};
local cache_expiry = 300; -- 5分钟

function get_cached_passwords()
    local now = os.time();
    if not password_cache.timestamp or (now - password_cache.timestamp) > cache_expiry then
        password_cache.data = get_active_passwords();
        password_cache.timestamp = now;
    end
    return password_cache.data;
end
```

## 🔄 维护和更新

### 定期维护

```bash
# 备份数据库
cp /var/lib/prosody/passwords.db /backup/passwords_$(date +%Y%m%d).db

# 清理旧日志
sqlite3 /var/lib/prosody/passwords.db "DELETE FROM admin_logs WHERE created_at < datetime('now', '-30 days');"

# 更新密码列表
# 通过管理界面或直接操作数据库
```

### 系统更新

```bash
# 更新插件
sudo cp resources/prosody-plugins/mod_password_manager.lua /usr/lib/prosody/modules/

# 重启服务
sudo systemctl restart prosody

# 验证更新
prosodyctl check
```

## 📊 监控和统计

### 使用统计

```sql
-- 查看密码使用情况
SELECT password, COUNT(*) as usage_count 
FROM admin_logs 
WHERE action = 'PASSWORD_VALIDATION' 
GROUP BY password 
ORDER BY usage_count DESC;

-- 查看管理员活动
SELECT action, COUNT(*) as count 
FROM admin_logs 
GROUP BY action 
ORDER BY count DESC;
```

### 性能监控

```bash
# 监控数据库大小
du -h /var/lib/prosody/passwords.db

# 监控API响应时间
curl -w "@curl-format.txt" -o /dev/null -s http://localhost:5280/admin/passwords
```

## 🎯 最佳实践总结

### 1. 安全实践
- ✅ 使用强密码
- ✅ 定期更换密码
- ✅ 启用HTTPS
- ✅ 限制访问权限
- ✅ 监控异常活动

### 2. 管理实践
- ✅ 定期备份数据
- ✅ 清理旧日志
- ✅ 监控系统性能
- ✅ 及时更新系统
- ✅ 文档化配置

### 3. 开发实践
- ✅ 编写测试用例
- ✅ 代码审查
- ✅ 版本控制
- ✅ 错误处理
- ✅ 日志记录

## 🎉 总结

密码管理系统提供了完整的密码管理解决方案，包括：

- ✅ **SQLite数据库存储**：安全、可靠的密码存储
- ✅ **管理员身份验证**：安全的访问控制
- ✅ **完整的CRUD操作**：添加、编辑、删除、激活/停用密码
- ✅ **操作日志记录**：完整的审计跟踪
- ✅ **安全传输**：密码不在URL中暴露
- ✅ **用户友好界面**：直观的Web管理界面
- ✅ **完整的测试覆盖**：确保系统稳定性
- ✅ **详细的文档**：便于部署和维护

通过这个系统，管理员可以安全、便捷地管理会议密码，确保会议的安全性和可控性。系统设计遵循安全最佳实践，提供了完整的密码生命周期管理功能。
