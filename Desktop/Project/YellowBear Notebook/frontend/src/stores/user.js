import { defineStore } from 'pinia';
import { authAPI } from '../api';

export const useUserStore = defineStore('user', {
  state: () => ({
    user: JSON.parse(localStorage.getItem('user') || 'null'),
    token: localStorage.getItem('token') || null
  }),

  getters: {
    isLoggedIn: (state) => !!state.token
  },

  actions: {
    async login(account, password, remember = false) {
      try {
        const res = await authAPI.login({ account, password, remember });
        if (res.success) {
          this.token = res.data.token;
          this.user = {
            userId: res.data.userId,
            username: res.data.username,
            account: res.data.account,
            phone: res.data.phone
          };
          localStorage.setItem('token', res.data.token);
          localStorage.setItem('user', JSON.stringify(this.user));
        }
        return res;
      } catch (error) {
        console.error('Login error:', error);
        return error;
      }
    },

    async register(data) {
      try {
        const res = await authAPI.register(data);
        if (res.success) {
          this.token = res.data.token;
          localStorage.setItem('token', res.data.token);
        }
        return res;
      } catch (error) {
        console.error('Register error:', error);
        return error;
      }
    },

    async fetchProfile() {
      try {
        const res = await authAPI.profile();
        if (res.success) {
          this.user = {
            userId: res.data.userId,
            username: res.data.username,
            account: res.data.account,
            phone: res.data.phone
          };
          localStorage.setItem('user', JSON.stringify(this.user));
        }
        return res;
      } catch (error) {
        this.logout();
        throw error;
      }
    },

    logout() {
      this.token = null;
      this.user = null;
      localStorage.removeItem('token');
      localStorage.removeItem('user');
    }
  }
});
