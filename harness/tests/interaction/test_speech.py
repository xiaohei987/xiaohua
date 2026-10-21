"""语音识别守卫：缺 audio 参数的请求应被拒绝，且不启动 Python 识别子进程。

AI/子进程红线：真实音频会加载 SenseVoice 模型（重 CPU），联调绝不发送音频。
"""

from xharness.base import BackendTest


class SpeechGuardTest(BackendTest):

    def test_recognize_requires_audio_part(self):
        """不带 audio 的 multipart 请求 → Spring 参数校验拒绝（非 2xx）。"""
        resp = self.client.post_multipart("/api/speech/recognize", token=self.token)
        self.assertGreaterEqual(resp.status, 400, resp)
