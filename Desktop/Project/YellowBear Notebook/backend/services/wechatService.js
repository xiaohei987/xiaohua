/**
 * 企业微信服务模块
 * 用于发送消息到企业微信应用
 */

const WECHAT_API_BASE = 'https://qyapi.weixin.qq.com/cgi-bin';

class WechatService {
  static accessToken = null;
  static tokenExpireTime = 0;

  /**
   * 获取 access_token
   * 带缓存机制，token过期前自动刷新
   */
  static async getAccessToken() {
    const now = Date.now();

    // 如果token还未过期，直接返回缓存的token
    if (this.accessToken && now < this.tokenExpireTime) {
      return this.accessToken;
    }

    const corpId = process.env.WECHAT_CORP_ID;
    const corpSecret = process.env.WECHAT_CORP_SECRET;

    if (!corpId || !corpSecret || corpId === '你的企业ID') {
      throw new Error('企业微信配置未正确设置，请检查 .env 文件中的 WECHAT_CORP_ID 和 WECHAT_CORP_SECRET');
    }

    try {
      const response = await fetch(
        `${WECHAT_API_BASE}/gettoken?corpid=${corpId}&corpsecret=${corpSecret}`,
        { method: 'GET' }
      );

      const data = await response.json();

      if (data.errcode !== 0) {
        throw new Error(`获取企业微信token失败: ${data.errmsg} (code: ${data.errcode})`);
      }

      // 缓存token，设置在过期时间前5分钟刷新
      this.accessToken = data.access_token;
      this.tokenExpireTime = now + (data.expires_in - 300) * 1000;

      return this.accessToken;
    } catch (error) {
      console.error('获取企业微信token错误:', error);
      throw error;
    }
  }

  /**
   * 发送应用消息
   * @param {string} userId 用户ID (用 | 分隔多个用户，@all 表示全部成员)
   * @param {string} msgType 消息类型 (text, markdown, textcard, news 等)
   * @param {object} content 消息内容
   * @param {string} partyId 部门ID (可选)
   */
  static async sendMessage(userId, msgType, content, partyId = null) {
    const token = await this.getAccessToken();
    const agentId = process.env.WECHAT_AGENT_ID;

    if (!agentId || agentId === '你的应用AgentId') {
      throw new Error('企业微信应用AgentId未正确设置');
    }

    try {
      const messageData = {
        msgtype: msgType,
        agentid: parseInt(agentId),
        [msgType]: content
      };

      // 添加接收者
      if (userId && userId !== '@all') {
        messageData.touser = userId;
      } else if (userId === '@all') {
        messageData.touser = '@all';
      }

      // 添加部门接收者
      if (partyId) {
        messageData.toparty = partyId;
      }

      const response = await fetch(
        `${WECHAT_API_BASE}/message/send?access_token=${token}`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json'
          },
          body: JSON.stringify(messageData)
        }
      );

      const data = await response.json();

      // 返回完整响应以便调试
      console.log('[企业微信API响应]', JSON.stringify(data));

      if (data.errcode !== 0) {
        throw new Error(`发送企业微信消息失败: ${data.errmsg} (code: ${data.errcode}), invaliduser: ${data.invaliduser}, invalidparty: ${data.invalidparty}`);
      }

      return data;
    } catch (error) {
      console.error('发送企业微信消息错误:', error);
      throw error;
    }
  }

  /**
   * 发送文本消息
   * @param {string} userId 用户ID
   * @param {string} text 文本内容
   * @param {string} partyId 部门ID (可选)
   */
  static async sendTextMessage(userId, text, partyId = null) {
    return this.sendMessage(userId, 'text', { content: text }, partyId);
  }

  /**
   * 发送 Markdown 消息
   * @param {string} userId 用户ID
   * @param {string} content Markdown 内容
   * @param {string} partyId 部门ID (可选)
   */
  static async sendMarkdownMessage(userId, content, partyId = null) {
    return this.sendMessage(userId, 'markdown', { content }, partyId);
  }

  /**
   * 发送文本卡片消息
   * @param {string} userId 用户ID
   * @param {string} title 标题
   * @param {string} description 描述
   * @param {string} url 点击跳转链接
   * @param {string} btnTxt 按钮文字
   */
  static async sendTextCardMessage(userId, title, description, url, btnTxt = '详情') {
    return this.sendMessage(userId, 'textcard', {
      title,
      description,
      url,
      btntxt: btnTxt
    });
  }

  /**
   * 发送图文消息
   * @param {string} userId 用户ID
   * @param {Array} articles 图文列表
   */
  static async sendNewsMessage(userId, articles) {
    return this.sendMessage(userId, 'news', { articles });
  }

  /**
   * 发送消息到应用的全部成员
   * @param {string} msgType 消息类型
   * @param {object} content 消息内容
   */
  static async sendToAll(msgType, content) {
    return this.sendMessage('@all', msgType, content);
  }

  /**
   * 发送文本消息到全部成员
   * @param {string} text 文本内容
   */
  static async sendTextToAll(text) {
    return this.sendToAll('text', { content: text });
  }

  /**
   * 发送文本消息到部门
   * @param {string} text 文本内容
   * @param {string} partyId 部门ID
   */
  static async sendTextToParty(text, partyId) {
    return this.sendMessage(null, 'text', { content: text }, partyId);
  }

  /**
   * 发送 Markdown 消息到全部成员
   * @param {string} content Markdown 内容
   */
  static async sendMarkdownToAll(content) {
    return this.sendToAll('markdown', { content });
  }

  /**
   * 检查企业微信配置是否正确
   */
  static async checkConfig() {
    try {
      await this.getAccessToken();
      return { success: true, message: '企业微信配置正常' };
    } catch (error) {
      return { success: false, message: error.message };
    }
  }
}

module.exports = WechatService;
