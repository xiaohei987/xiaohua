const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Question = require('../models/Question');

const JWT_SECRET = process.env.JWT_SECRET || 'yellowbear-secret-key-2024';

class AuthController {
  static async register(req, res) {
    try {
      const { username, account, password, phone } = req.body;

      if (!username || !account || !password) {
        return res.status(400).json({
          success: false,
          message: '用户名、账号和密码为必填项'
        });
      }

      const existingUser = await User.findByAccount(account);
      if (existingUser) {
        return res.status(400).json({
          success: false,
          message: '账号已被注册'
        });
      }

      const userId = await User.create({ username, account, password, phone });

      const token = jwt.sign({ userId, account }, JWT_SECRET, { expiresIn: '7d' });

      res.status(201).json({
        success: true,
        message: '注册成功',
        data: {
          userId,
          token
        }
      });
    } catch (error) {
      console.error('注册错误:', error);
      res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }
  }

  static async login(req, res) {
    try {
      const { account, password, remember } = req.body;

      if (!account || !password) {
        return res.status(400).json({
          success: false,
          message: '账号和密码为必填项'
        });
      }

      const user = await User.findByAccount(account);
      if (!user) {
        return res.status(401).json({
          success: false,
          message: '账号或密码错误'
        });
      }

      const isValid = await User.verifyPassword(password, user.password);
      if (!isValid) {
        return res.status(401).json({
          success: false,
          message: '账号或密码错误'
        });
      }

      // 如果选择15天免登录，过期时间设为15天，否则7天
      const expiresIn = remember ? '15d' : '7d';
      const token = jwt.sign({ userId: user.id, account: user.account }, JWT_SECRET, { expiresIn });

      res.json({
        success: true,
        message: '登录成功',
        data: {
          userId: user.id,
          username: user.username,
          account: user.account,
          phone: user.phone,
          token,
          expiresIn
        }
      });
    } catch (error) {
      console.error('登录错误:', error);
      res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }
  }

  static async profile(req, res) {
    try {
      const userId = req.user.userId;
      const user = await User.findById(userId);

      if (!user) {
        return res.status(404).json({
          success: false,
          message: '用户不存在'
        });
      }

      const questionCount = await Question.countByUserId(userId);

      res.json({
        success: true,
        data: {
          userId: user.id,
          username: user.username,
          account: user.account,
          phone: user.phone,
          createdAt: user.created_at,
          questionCount
        }
      });
    } catch (error) {
      console.error('获取用户信息错误:', error);
      res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }
  }
}

module.exports = AuthController;
