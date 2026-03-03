const pool = require('../config/database');
const bcrypt = require('bcryptjs');

class User {
  static async findById(id) {
    const [rows] = await pool.execute(
      'SELECT id, username, account, phone, created_at, updated_at FROM users WHERE id = ?',
      [id]
    );
    return rows[0];
  }

  static async findByAccount(account) {
    const [rows] = await pool.execute(
      'SELECT * FROM users WHERE account = ?',
      [account]
    );
    return rows[0];
  }

  static async create(userData) {
    const { username, account, password, phone } = userData;
    const hashedPassword = await bcrypt.hash(password, 10);

    const [result] = await pool.execute(
      'INSERT INTO users (username, account, password, phone, created_at, updated_at) VALUES (?, ?, ?, ?, NOW(), NOW())',
      [username, account, hashedPassword, phone || null]
    );
    return result.insertId;
  }

  static async verifyPassword(plainPassword, hashedPassword) {
    return bcrypt.compare(plainPassword, hashedPassword);
  }
}

module.exports = User;
