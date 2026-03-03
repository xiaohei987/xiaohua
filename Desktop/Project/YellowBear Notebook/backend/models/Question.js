const pool = require('../config/database');

class Question {
  static async findById(id, userId) {
    const [rows] = await pool.execute(
      'SELECT * FROM questions WHERE id = ? AND user_id = ?',
      [id, userId]
    );
    return rows[0];
  }

  static async findByUserId(userId, options = {}) {
    const { limit = 50, offset = 0 } = options;
    // LIMIT 和 OFFSET 不支持参数化查询，需要转换为整数后直接拼接
    const safeLimit = parseInt(limit) || 50;
    const safeOffset = parseInt(offset) || 0;
    const [rows] = await pool.query(
      'SELECT * FROM questions WHERE user_id = ? ORDER BY created_at DESC LIMIT ? OFFSET ?',
      [userId, safeLimit, safeOffset]
    );
    return rows;
  }

  static async findByDate(userId, date) {
    const [rows] = await pool.execute(
      'SELECT * FROM questions WHERE user_id = ? AND DATE(created_at) = ?',
      [userId, date]
    );
    return rows;
  }

  static async create(questionData) {
    const { user_id, title, subject, content, answer, note } = questionData;

    const [result] = await pool.execute(
      'INSERT INTO questions (user_id, title, subject, content, answer, note, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, NOW(), NOW())',
      [user_id, title, subject || '', content || '', answer || '', note || '']
    );
    return result.insertId;
  }

  static async update(id, userId, questionData) {
    const { title, subject, content, answer, note } = questionData;

    const [result] = await pool.execute(
      'UPDATE questions SET title = ?, subject = ?, content = ?, answer = ?, note = ?, updated_at = NOW() WHERE id = ? AND user_id = ?',
      [title, subject || '', content || '', answer || '', note || '', id, userId]
    );
    return result.affectedRows > 0;
  }

  static async delete(id, userId) {
    const [result] = await pool.execute(
      'DELETE FROM questions WHERE id = ? AND user_id = ?',
      [id, userId]
    );
    return result.affectedRows > 0;
  }

  static async countByUserId(userId) {
    const [rows] = await pool.execute(
      'SELECT COUNT(*) as count FROM questions WHERE user_id = ?',
      [userId]
    );
    return rows[0].count;
  }
}

module.exports = Question;
