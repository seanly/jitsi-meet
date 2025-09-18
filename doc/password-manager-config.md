# 密码管理系统配置指南

## 概述

密码管理系统使用SQLite数据库存储和管理会议密码，提供管理员界面进行密码的增删改查操作。

## 功能特性

### 🔐 安全特性
- **SQLite数据库存储**：密码安全存储在本地数据库
- **管理员身份验证**：需要管理员密码才能访问管理界面
- **操作日志记录**：记录所有管理员操作，包括IP地址和时间戳
- **密码状态管理**：支持激活/停用密码
- **安全传输**：所有API请求使用POST方法，密码不在URL中暴露

### 📊 管理功能
- **密码管理**：添加、编辑、删除、激活/停用密码
- **批量操作**：支持批量管理多个密码
- **操作日志**：查看管理员操作历史
- **实时更新**：密码更改立即生效

## 安装配置

### 1. 安装依赖

```bash
# 安装SQLite3和Lua SQLite3绑定
sudo apt-get update
sudo apt-get install sqlite3 lua-sqlite3

# 或者使用包管理器安装
sudo apt-get install lua-sqlite3-dev
```

### 2. 配置Prosody

在 `prosody.cfg.lua` 中添加以下配置：

```lua
-- 启用密码管理插件
modules_enabled = {
    -- ... 其他模块
    "password_manager";
}

-- 密码管理配置
password_db_path = "/var/lib/prosody/passwords.db";
admin_password = "your_secure_admin_password_here";

-- 确保数据库目录存在
-- sudo mkdir -p /var/lib/prosody
-- sudo chown prosody:prosody /var/lib/prosody
```

### 3. 数据库初始化

插件会自动创建数据库和表结构：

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
```

## API接口

### 管理员认证

#### 登录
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

### 密码管理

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

### 操作日志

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

## 前端集成

### 1. 添加管理员界面

在需要的地方添加管理员面板：

```typescript
import { PasswordAdminPanel } from '../features/password-admin';

// 在组件中使用
<PasswordAdminPanel />
```

### 2. 添加Redux状态

在 `reducers/index.ts` 中添加：

```typescript
import { passwordAdminReducer } from '../features/password-admin';

const reducers = {
    // ... 其他reducers
    'features/password-admin': passwordAdminReducer,
};
```

### 3. 添加样式

在 `css/main.scss` 中导入：

```scss
@import 'password-admin';
```

## 安全配置

### 1. 管理员密码

```lua
-- 在prosody.cfg.lua中设置强密码
admin_password = "your_very_secure_admin_password_123!@#";
```

### 2. 数据库权限

```bash
# 设置数据库文件权限
sudo chown prosody:prosody /var/lib/prosody/passwords.db
sudo chmod 600 /var/lib/prosody/passwords.db
```

### 3. HTTPS配置

```lua
-- 在生产环境中启用HTTPS
ssl = {
    key = "/etc/ssl/private/meet.example.com.key";
    certificate = "/etc/ssl/certs/meet.example.com.crt";
}
```

## 使用示例

### 1. 访问管理员界面

1. 打开浏览器访问Jitsi Meet
2. 在URL后添加 `#admin` 参数
3. 输入管理员密码登录

### 2. 管理密码

1. **添加密码**：
   - 点击"Add Password"按钮
   - 输入密码和描述
   - 点击"Add"保存

2. **编辑密码**：
   - 点击密码行的"Edit"按钮
   - 修改密码或描述
   - 点击"Update"保存

3. **激活/停用密码**：
   - 点击"Activate"或"Deactivate"按钮
   - 密码状态立即更新

4. **删除密码**：
   - 点击"Delete"按钮
   - 确认删除操作

### 3. 查看操作日志

1. 切换到"Logs"标签页
2. 查看所有管理员操作记录
3. 包括操作类型、详情、IP地址和时间戳

## 故障排除

### 1. 数据库连接问题

```bash
# 检查数据库文件权限
ls -la /var/lib/prosody/passwords.db

# 检查Prosody日志
sudo journalctl -u prosody -f
```

### 2. 插件加载失败

```bash
# 检查插件文件
ls -la /usr/lib/prosody/modules/mod_password_manager.lua

# 检查Prosody配置
prosodyctl check
```

### 3. 前端界面问题

```bash
# 检查浏览器控制台错误
# 检查网络请求是否正常
# 确认API端点可访问
```

## 维护建议

### 1. 定期备份

```bash
# 备份数据库
cp /var/lib/prosody/passwords.db /backup/passwords_$(date +%Y%m%d).db
```

### 2. 密码轮换

- 定期更换管理员密码
- 定期更新会议密码列表
- 停用不再使用的密码

### 3. 日志监控

- 定期检查管理员操作日志
- 监控异常登录尝试
- 分析密码使用模式

## 性能优化

### 1. 数据库优化

```sql
-- 创建索引提高查询性能
CREATE INDEX idx_passwords_active ON passwords(is_active);
CREATE INDEX idx_logs_created_at ON admin_logs(created_at);
```

### 2. 缓存策略

- 密码列表可以缓存在内存中
- 定期刷新缓存确保数据一致性

## 总结

密码管理系统提供了完整的密码管理解决方案，包括：

- ✅ SQLite数据库存储
- ✅ 管理员身份验证
- ✅ 完整的CRUD操作
- ✅ 操作日志记录
- ✅ 安全传输
- ✅ 用户友好的界面

通过这个系统，管理员可以安全、便捷地管理会议密码，确保会议的安全性和可控性。
