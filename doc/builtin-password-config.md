# 内置密码系统配置指南

## 概述

内置密码系统为Jitsi Meet提供了10个预定义密码，用于会议访问控制。当用户尝试加入会议时，系统会要求输入密码。

## 内置密码列表

系统内置了以下10个密码：

1. `meet123`
2. `jitsi456`
3. `video789`
4. `room2024`
5. `secure001`
6. `access002`
7. `join003`
8. `enter004`
9. `start005`
10. `open006`

## 后端配置

### 1. 启用Prosody插件

在Prosody配置文件中添加插件：

```lua
-- /etc/prosody/conf.d/meet.example.com.cfg.lua
modules_enabled = {
    -- ... 其他模块 ...
    "builtin_passwords";
}
```

### 2. 重启Prosody服务

```bash
sudo systemctl restart prosody
```

## 前端配置

### 1. 集成到主应用

需要在主应用中集成内置密码功能。在 `react/features/app/components/App.web.tsx` 中添加：

```tsx
import { BuiltinPasswordPromptContainer } from '../builtin-password';

// 在render方法中添加
<BuiltinPasswordPromptContainer />
```

### 2. 添加中间件

在 `react/features/app/middlewares.web.ts` 中添加：

```tsx
import { builtinPasswordMiddleware } from '../builtin-password';

// 在middlewares数组中添加
builtinPasswordMiddleware
```

### 3. 添加reducer

在 `react/features/app/reducers.web.ts` 中添加：

```tsx
import { builtinPasswordReducer } from '../builtin-password';

// 在reducers对象中添加
'features/builtin-password': builtinPasswordReducer
```

## 工作流程

1. **会议创建**：当创建新会议时，系统自动分配一个随机内置密码
2. **加入会议**：用户尝试加入会议时，系统要求输入密码
3. **密码验证**：系统验证输入的密码是否在内置密码列表中
4. **访问控制**：只有输入正确密码的用户才能加入会议

## API接口

### 检查房间密码信息

```
GET /room-password-info/{room_name}
```

**响应**：
```json
{
    "requiresPassword": true,
    "message": "This meeting requires a password to join",
    "passwordCount": 10
}
```

### 验证密码

```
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

**安全说明**：密码通过POST请求体发送，不会出现在URL中，确保安全性。

## 安全考虑

- **密码传输安全**：密码通过POST请求体发送，不会出现在URL中
- **后端验证**：所有密码验证在后端进行，确保安全性
- **密码列表**：密码列表是硬编码的，可以根据需要修改
- **错误处理**：支持密码错误提示和重试机制
- **会话管理**：会议结束后密码自动失效
- **HTTPS支持**：建议在生产环境中使用HTTPS加密传输

## 自定义配置

### 修改密码列表

编辑 `resources/prosody-plugins/mod_builtin_passwords.lua` 文件中的 `BUILTIN_PASSWORDS` 数组：

```lua
local BUILTIN_PASSWORDS = {
    "your_password_1",
    "your_password_2",
    -- ... 更多密码
};
```

### 修改密码要求消息

编辑 `PASSWORD_REQUIRED_MESSAGE` 变量：

```lua
local PASSWORD_REQUIRED_MESSAGE = 'Your custom message';
```

## 故障排除

### 插件未加载
- 检查Prosody配置文件中的模块列表
- 查看Prosody日志：`tail -f /var/log/prosody/prosody.log`

### 密码验证失败
- 确认输入的密码在内置密码列表中
- 检查密码大小写是否正确
- 查看Prosody日志中的错误信息

### 前端组件未显示
- 确认中间件和reducer已正确集成
- 检查浏览器控制台是否有JavaScript错误
- 确认国际化文本已正确添加

## 测试

### 手动测试

1. 创建新会议
2. 尝试加入会议（应该提示输入密码）
3. 输入错误密码（应该显示错误）
4. 输入正确密码（应该成功加入）

### 自动化测试

可以编写测试脚本来验证密码功能：

```bash
# 测试密码验证API
curl "http://your-domain/validate-password/test-room?password=meet123"
```

## 总结

内置密码系统提供了简单而有效的会议访问控制机制。通过10个预定义密码，管理员可以轻松管理会议访问权限，同时为用户提供清晰的密码输入界面。
