"""极简 HTTP 客户端，面向后端统一响应契约。

后端所有业务接口返回 ApiResponse {code, msg, data}：
- 成功：HTTP 200 + code=200；
- 业务错误（BusinessException / @Valid 校验失败）：HTTP 状态码与 code 一致（400/401/404/...）；
- Spring Security 拒绝（无 token / 伪造 token）：HTTP 403，body 不是 JSON；
- 限流超限：HTTP 429 + {code:429, msg:"请求过于频繁..."}。

个别端点不走该契约（如 /api/withdraw/notify 返回纯文本 "success"/"fail"），
对应测试直接断言 status 与 raw 文本。

安全边界：本客户端只用于联调测试，base_url 仅允许 http/https 协议、
不允许携带 userinfo（user:pass@host），且不自动跟随重定向
（重定向会以 3xx 状态码原样返回，避免测试流量被引向未知目标）。
"""

import json
import urllib.error
import urllib.parse
import urllib.request
import uuid

TIMEOUT_SECONDS = 15


class HttpResult:
    """一次请求的结果：状态码 + 尽力解析的 JSON body（解析失败保留原始文本）。"""

    def __init__(self, status, body, raw):
        self.status = status
        self.body = body  # dict / list，非 JSON 响应为 None
        self.raw = raw

    @property
    def code(self):
        """ApiResponse.code；非 JSON 响应（如 Security 403 页面）返回 None。"""
        if isinstance(self.body, dict) and "code" in self.body:
            return self.body["code"]
        return None

    @property
    def msg(self):
        if isinstance(self.body, dict):
            return self.body.get("msg")
        return None

    @property
    def data(self):
        if isinstance(self.body, dict):
            return self.body.get("data")
        return None

    def __repr__(self):
        return "HttpResult(status=%s, body=%r)" % (self.status, self.raw[:300])


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None  # 不跟随重定向：3xx 直接作为结果返回


def _validate_base_url(base_url):
    parsed = urllib.parse.urlsplit(base_url)
    if parsed.scheme not in ("http", "https"):
        raise ValueError(f"base_url 只允许 http/https 协议: {base_url!r}")
    if not parsed.hostname:
        raise ValueError(f"base_url 缺少主机名: {base_url!r}")
    if parsed.username or parsed.password:
        raise ValueError(f"base_url 不允许携带 userinfo: {base_url!r}")
    if parsed.fragment:
        raise ValueError(f"base_url 不允许携带 fragment: {base_url!r}")
    return base_url.rstrip("/")


class ApiClient:
    def __init__(self, base_url):
        self.base_url = _validate_base_url(base_url)
        self._opener = urllib.request.build_opener(_NoRedirect)

    def request(self, method, path, json_body=None, token=None, data=None, headers=None):
        url = self.base_url + path
        header = {"Accept": "application/json"}
        if json_body is not None:
            header["Content-Type"] = "application/json"
            data = json.dumps(json_body).encode("utf-8")
        if token:
            header["Authorization"] = "Bearer " + token
        if headers:
            header.update(headers)
        req = urllib.request.Request(url, data=data, method=method, headers=header)
        try:
            with self._opener.open(req, timeout=TIMEOUT_SECONDS) as resp:
                return self._parse(resp.status, resp.read())
        except urllib.error.HTTPError as e:
            # 4xx/5xx 也要读出 body：业务错误信息（code/msg）都在错误响应体里
            return self._parse(e.code, e.read())

    @staticmethod
    def _parse(status, payload):
        raw = payload.decode("utf-8", errors="replace")
        try:
            return HttpResult(status, json.loads(raw), raw)
        except ValueError:
            return HttpResult(status, None, raw)

    def get(self, path, token=None):
        return self.request("GET", path, token=token)

    def post(self, path, json_body=None, token=None):
        return self.request("POST", path, json_body=json_body, token=token)

    def put(self, path, json_body=None, token=None):
        return self.request("PUT", path, json_body=json_body, token=token)

    def delete(self, path, token=None):
        return self.request("DELETE", path, token=token)

    def post_multipart(self, path, fields=None, files=None, token=None):
        """multipart/form-data 上传。

        fields: {字段名: str}；files: {字段名: (文件名, bytes, content_type)}。
        """
        boundary = "----xharness-" + uuid.uuid4().hex
        parts = []
        for name, value in (fields or {}).items():
            parts.append((
                f"--{boundary}\r\n"
                f'Content-Disposition: form-data; name="{name}"\r\n\r\n'
                f"{value}\r\n"
            ).encode("utf-8"))
        for name, (filename, content, content_type) in (files or {}).items():
            parts.append((
                f"--{boundary}\r\n"
                f'Content-Disposition: form-data; name="{name}"; filename="{filename}"\r\n'
                f"Content-Type: {content_type}\r\n\r\n"
            ).encode("utf-8") + content + b"\r\n")
        parts.append(f"--{boundary}--\r\n".encode("utf-8"))
        return self.request(
            "POST",
            path,
            token=token,
            data=b"".join(parts),
            headers={"Content-Type": f"multipart/form-data; boundary={boundary}"},
        )
