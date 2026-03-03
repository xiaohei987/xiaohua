const Question = require('../models/Question');
const WechatService = require('../services/wechatService');

class QuestionController {
  static async getList(req, res) {
    try {
      const userId = req.user.userId;
      const { page = 1, limit = 50 } = req.query;
      const offset = (page - 1) * limit;

      const questions = await Question.findByUserId(userId, { limit: parseInt(limit), offset });
      const total = await Question.countByUserId(userId);

      res.json({
        success: true,
        data: {
          questions,
          pagination: {
            page: parseInt(page),
            limit: parseInt(limit),
            total,
            totalPages: Math.ceil(total / limit)
          }
        }
      });
    } catch (error) {
      console.error('获取问题列表错误:', error);
      res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }
  }

  static async getDetail(req, res) {
    try {
      const userId = req.user.userId;
      const { id } = req.params;

      const question = await Question.findById(id, userId);

      if (!question) {
        return res.status(404).json({
          success: false,
          message: '问题不存在'
        });
      }

      res.json({
        success: true,
        data: question
      });
    } catch (error) {
      console.error('获取问题详情错误:', error);
      res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }
  }

  static async create(req, res) {
    try {
      const userId = req.user.userId;
      const { title, subject, content, answer, note } = req.body;

      if (!title) {
        return res.status(400).json({
          success: false,
          message: '题目为必填项'
        });
      }

      const questionId = await Question.create({
        user_id: userId,
        title,
        subject,
        content,
        answer,
        note
      });

      // 发送企业微信通知 - 检查是否是今日第一次添加问题
      try {
        // 获取用户信息
        const User = require('../models/User');
        const user = await User.findById(userId);

        // 检查今天是否已经添加过问题
        const today = new Date().toISOString().split('T')[0];
        const todayQuestions = await Question.findByDate(userId, today);

        // 只有今天第一次添加问题时才发送通知
        if (todayQuestions.length === 1) {
          const message = `✅ ${user.username} 已完成今日问题任务！`;

          // 发送企业微信通知
          const wechatEnabled = process.env.WECHAT_CORP_ID &&
            process.env.WECHAT_CORP_ID !== '你的企业ID' &&
            process.env.WECHAT_AGENT_ID &&
            process.env.WECHAT_AGENT_ID !== '你的应用AgentId';

          if (wechatEnabled) {
            try {
              // 使用纯文本消息发送到全部成员
              await WechatService.sendTextToAll(message);
              console.log('[企业微信通知] 用户已完成今日任务:', user.username);
            } catch (wechatError) {
              console.error('[企业微信通知失败]', wechatError.message);
            }
          }
        }
      } catch (notifyError) {
        console.error('[通知发送失败]', notifyError.message);
      }

      res.status(201).json({
        success: true,
        message: '添加成功',
        data: { id: questionId }
      });
    } catch (error) {
      console.error('添加问题错误:', error);
      res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }
  }

  static async update(req, res) {
    try {
      const userId = req.user.userId;
      const { id } = req.params;
      const { title, subject, content, answer, note } = req.body;

      if (!title) {
        return res.status(400).json({
          success: false,
          message: '题目为必填项'
        });
      }

      const existing = await Question.findById(id, userId);
      if (!existing) {
        return res.status(404).json({
          success: false,
          message: '问题不存在'
        });
      }

      const updated = await Question.update(id, userId, { title, subject, content, answer, note });

      if (updated) {
        res.json({
          success: true,
          message: '修改成功'
        });
      } else {
        res.status(400).json({
          success: false,
          message: '修改失败'
        });
      }
    } catch (error) {
      console.error('修改问题错误:', error);
      res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }
  }

  static async delete(req, res) {
    try {
      const userId = req.user.userId;
      const { id } = req.params;

      const existing = await Question.findById(id, userId);
      if (!existing) {
        return res.status(404).json({
          success: false,
          message: '问题不存在'
        });
      }

      const deleted = await Question.delete(id, userId);

      if (deleted) {
        res.json({
          success: true,
          message: '删除成功'
        });
      } else {
        res.status(400).json({
          success: false,
          message: '删除失败'
        });
      }
    } catch (error) {
      console.error('删除问题错误:', error);
      res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }
  }

  static async getTodayStatus(req, res) {
    try {
      const userId = req.user.userId;
      const today = new Date().toISOString().split('T')[0];
      const todayQuestions = await Question.findByDate(userId, today);

      res.json({
        success: true,
        data: {
          added: todayQuestions.length > 0,
          count: todayQuestions.length,
          question: todayQuestions[0] || null
        }
      });
    } catch (error) {
      console.error('获取今日状态错误:', error);
      res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }
  }
}

module.exports = QuestionController;
