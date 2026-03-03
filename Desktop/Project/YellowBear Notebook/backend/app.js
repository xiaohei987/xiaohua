require('dotenv').config();
const express = require('express');
const cors = require('cors');
const authRoutes = require('./routes/auth');
const questionRoutes = require('./routes/questions');
const NotificationService = require('./services/notificationService');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

app.use('/api/auth', authRoutes);
app.use('/api/questions', questionRoutes);

app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'YellowBear Notebook API is running' });
});

// 测试企业微信机器人发送消息
app.get('/api/test/wechat', async (req, res) => {
  try {
    const WechatService = require('./services/wechatService');
    const content = '这是一条来自小黄熊问题本的企业微信测试消息 - 纯文本';
    const result = await WechatService.sendTextToAll(content);
    console.log('[企业微信返回结果]', JSON.stringify(result));
    res.json({ success: true, message: '企业微信消息已发送到全部成员，请检查企业微信', result });
  } catch (error) {
    console.error('测试企业微信消息失败:', error);
    res.status(500).json({ success: false, message: error.message, error: error.message });
  }
});

// 测试企业微信 Markdown 消息
app.get('/api/test/wechat/markdown', async (req, res) => {
  try {
    const WechatService = require('./services/wechatService');
    const markdownContent = `## 📋 每日任务汇总

### ✅ 已完成 (2人)
> - 张三 - 09:30
> - 李四 - 10:15

### ❌ 未完成 (1人)
> 请尽快完成今日任务！`;

    const result = await WechatService.sendMarkdownToAll(markdownContent);
    console.log('[企业微信Markdown返回结果]', JSON.stringify(result));
    res.json({ success: true, message: '企业微信Markdown消息已发送到全部成员', result });
  } catch (error) {
    console.error('测试企业微信Markdown消息失败:', error);
    res.status(500).json({ success: false, message: error.message, error: error.message });
  }
});

// 调试：查看 sendTextToAll 发送的数据
app.get('/api/test/wechat/debug', async (req, res) => {
  try {
    const WechatService = require('./services/wechatService');
    const token = await WechatService.getAccessToken();
    const agentId = process.env.WECHAT_AGENT_ID;

    const content = '测试纯文本消息';
    const messageData = {
      msgtype: 'text',
      agentid: parseInt(agentId),
      text: { content },
      touser: '@all'
    };

    console.log('[发送数据]', JSON.stringify(messageData));

    const response = await fetch(
      `https://qyapi.weixin.qq.com/cgi-bin/message/send?access_token=${token}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(messageData)
      }
    );

    const data = await response.json();
    console.log('[企业微信返回结果]', JSON.stringify(data));
    res.json({ success: data.errcode === 0, result: data, sendData: messageData });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

NotificationService.startDailyReminder();

app.listen(PORT, () => {
  console.log(`YellowBear Notebook 运行在 http://localhost:${PORT}`);
});

module.exports = app;
