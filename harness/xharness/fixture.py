"""联调测试账号夹具。

整个进程只注册一个测试账号（惰性单例），并缓存登录 token：
后端限流按 IP+路径计，/api/auth/register 限 5 次/分、/api/auth/login 限 10 次/分，
所有测试共享一个账号可以把注册数控制在 1 次/轮。

用户名/手机号由毫秒时间戳生成，纯数字、全局唯一概率极高；密码满足注册规则
（8~64 位且同时含字母和数字）。测试会在数据库残留这类账号（见 harness/README.md）。
"""

import os
import secrets
import threading
import time

from .client import ApiClient

DEFAULT_BASE_URL = "http://127.0.0.1:8080"

_lock = threading.Lock()
_state = {}


def base_url():
    return os.environ.get("HARNESS_BASE_URL", DEFAULT_BASE_URL).rstrip("/")


def client():
    return ApiClient(base_url())


def generate_password():
    """生成满足注册规则（8~64 位且同时含字母和数字）的一次性联调密码。"""
    return "Hn" + f"{secrets.randbelow(10 ** 6):06d}" + "k9"


def generate_digit_password():
    """生成纯数字密码（8 位）：专供「弱密码被拒」的负向用例。"""
    return f"{secrets.randbelow(10 ** 8):08d}"


def ensure_account():
    """注册并登录本轮唯一的联调账号，返回账号信息 dict（含 token）。"""
    with _lock:
        if _state:
            return _state
        c = client()
        account = None
        for _ in range(3):
            ms = str(int(time.time() * 1000))
            tail = f"{secrets.randbelow(10 ** 6):06d}"
            candidate = {
                "username": "9" + ms + tail[:3],        # 纯数字，3~50 位
                "phone": "17" + ms[-8:] + tail[0],      # ^1\d{10}$，共 11 位
                "realName": "联调测试",
                "password": generate_password(),
            }
            resp = c.post("/api/auth/register", json_body=candidate)
            if resp.code == 200:
                account = candidate
                account["userId"] = (resp.data or {}).get("userId")
                break
            # 用户名/手机号撞车概率极低；撞了换一个重试，其余错误直接抛
            if resp.code == 400 and ("已存在" in (resp.msg or "") or "已注册" in (resp.msg or "")):
                continue
            raise AssertionError(f"注册联调账号失败: {resp!r}")
        if account is None:
            raise AssertionError("注册联调账号失败：连续撞号，请稍后重跑")
        account["token"] = _login(c, account["username"], account["password"])["token"]
        _state.update(account)
        return _state


def _login(c, username, password):
    resp = c.post("/api/auth/login", json_body={"username": username, "password": password})
    assert resp.status == 200 and resp.code == 200, f"登录失败: {resp!r}"
    return resp.data


def fresh_login(username, password):
    """用指定密码重新登录并更新单例 token（供改密流程后恢复使用）。"""
    with _lock:
        data = _login(client(), username, password)
        _state["token"] = data["token"]
        return data
