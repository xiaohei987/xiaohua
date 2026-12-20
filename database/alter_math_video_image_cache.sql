CREATE TABLE IF NOT EXISTS math_video_image_cache (
    id            BIGINT PRIMARY KEY AUTO_INCREMENT,
    cache_key     CHAR(64) NOT NULL UNIQUE COMMENT '题目和图片提示词的缓存哈希',
    video_id      VARCHAR(50) NOT NULL COMMENT '数学视频ID',
    question_hash CHAR(64) NOT NULL COMMENT '题干哈希',
    prompt_hash   CHAR(64) NOT NULL COMMENT '最终图片提示词哈希',
    model         VARCHAR(64) NOT NULL DEFAULT 'gpt-image-2',
    image_path    VARCHAR(500) NOT NULL COMMENT '文件下载相对路径',
    mime_type     VARCHAR(64) NOT NULL DEFAULT 'image/png',
    expires_at    DATETIME NOT NULL,
    created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_math_video_image_expire (expires_at),
    INDEX idx_math_video_image_video (video_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数学视频闯关题图片缓存';
