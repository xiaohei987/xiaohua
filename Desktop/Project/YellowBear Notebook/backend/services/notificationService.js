const cron = require('node-cron');
const pool = require('../config/database');
const WechatService = require('./wechatService');

class NotificationService {
  static startDailyReminder() {
    // 每天凌晨12点（北京时间）执行
    cron.schedule('0 0 * * *', async () => {
      console.log('执行每日问题提醒任务...');
      await this.sendDailyReminder();
    }, {
      timezone: 'Asia/Shanghai'
    });
    console.log('每日提醒服务已启动 (每天00:00 北京时间)');
  }

  static async sendDailyReminder() {
    try {
      const [users] = await pool.execute(
        'SELECT id, username FROM users'
      );

      if (users.length === 0) {
        console.log('没有用户需要提醒');
        return;
      }

      // 使用北京时间获取今天的日期
      const now = new Date();
      const beijingTime = new Date(now.getTime() + 8 * 60 * 60 * 1000);
      const today = beijingTime.toISOString().split('T')[0];
      const todayFormatted = beijingTime.toLocaleDateString('zh-CN', {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
      });

      const completedUsers = [];
      const incompleteUsers = [];

      for (const user of users) {
        const [questions] = await pool.execute(
          'SELECT created_at FROM questions WHERE user_id = ? AND DATE(created_at) = ?',
          [user.id, today]
        );

        if (questions.length > 0) {
          // 获取最早的问题创建时间
          const firstQuestionTime = new Date(questions[0].created_at);
          const timeStr = firstQuestionTime.toLocaleTimeString('zh-CN', {
            hour: '2-digit',
            minute: '2-digit',
            hour12: false
          });
          completedUsers.push({
            username: user.username,
            time: timeStr
          });
        } else {
          incompleteUsers.push(user.username);
        }
      }

      // 构建消息内容
      let messageContent = `📋 每日任务汇总 (${todayFormatted})\n\n`;

      if (completedUsers.length > 0) {
        messageContent += `✅ 已完成 (${completedUsers.length}人):\n`;
        for (const user of completedUsers) {
          messageContent += `- ${user.username} - ${user.time}\n`;
        }
        messageContent += '\n';
      } else {
        messageContent += `✅ 已完成 (0人)\n\n`;
      }

      if (incompleteUsers.length > 0) {
        messageContent += `❌ 未完成 (${incompleteUsers.length}人)\n`;
        messageContent += `请尽快完成今日任务！\n`;
      } else {
        messageContent += `❌ 未完成 (0人)\n`;
        messageContent += `太棒了！所有人都完成了今日任务！🎉\n`;
      }

      // 发送企业微信消息
      const wechatEnabled = process.env.WECHAT_CORP_ID &&
        process.env.WECHAT_CORP_ID !== '你的企业ID' &&
        process.env.WECHAT_AGENT_ID &&
        process.env.WECHAT_AGENT_ID !== '你的应用AgentId';

      if (wechatEnabled) {
        try {
          // 使用纯文本消息发送到全部成员
          await WechatService.sendTextToAll(messageContent);
          console.log(`[企业微信消息已发送] 每日任务汇总(纯文本)已发送到全部成员`);
        } catch (wechatError) {
          console.error('[企业微信发送失败]', wechatError.message);
        }
      } else {
        console.log('[企业微信配置错误] WECHAT_CORP_ID 或 WECHAT_AGENT_ID 未正确设置');
      }

      // 打印消息内容供调试
      console.log('消息内容:', messageContent);

    } catch (error) {
      console.error('发送每日提醒错误:', error);
    }
  }

  /**
   * 构建企业微信 Markdown 消息内容
   */
  static buildMarkdownMessage(completedUsers, incompleteUsers, todayFormatted) {
    let content = `## 📋 每日任务汇总 (${todayFormatted})\n\n`;

    if (completedUsers.length > 0) {
      content += `### ✅ 已完成 (${completedUsers.length}人)\n`;
      for (const user of completedUsers) {
        content += `> - ${user.username} - ${user.time}\n`;
      }
      content += '\n';
    } else {
      content += `### ✅ 已完成 (0人)\n\n`;
    }

    if (incompleteUsers.length > 0) {
      content += `### ❌ 未完成 (${incompleteUsers.length}人)\n`;
      content += `> 请尽快完成今日任务！\n`;
    } else {
      content += `### ❌ 未完成 (0人)\n`;
      content += `> 太棒了！所有人都完成了今日任务！🎉\n`;
    }

    return content;
  }

  static async sendNotification(userId, title, message) {
    console.log(`推送通知给用户 ${userId}: ${title} - ${message}`);
  }

  /**
   * 手动触发每日提醒（用于测试）
   */
  static async triggerDailyReminder() {
    console.log('手动触发每日提醒任务...');
    await this.sendDailyReminder();
  }
}

module.exports = NotificationService;
