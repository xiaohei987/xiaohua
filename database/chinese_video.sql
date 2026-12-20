-- 语文闯关视频表
CREATE TABLE IF NOT EXISTS chinese_videos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    video_id VARCHAR(64) NOT NULL UNIQUE COMMENT '业务ID，如 ch-zh-01',
    title VARCHAR(255) NOT NULL COMMENT '视频标题',
    chapter VARCHAR(64) NOT NULL COMMENT '章节名',
    chapter_no INT NOT NULL COMMENT '章节序号',
    order_no INT NOT NULL COMMENT '全局排序（按B站P编号）',
    video_url VARCHAR(512) NOT NULL COMMENT '视频文件URL',
    transcript LONGTEXT COMMENT '视频文字稿（用于AI出题）',
    subtitle_json LONGTEXT COMMENT '字幕时间轴JSON [{start,end,text}]',
    pdf_material LONGTEXT COMMENT '配套PDF教辅资料文本（用于AI出题）',
    duration_sec INT DEFAULT NULL COMMENT '视频时长（秒）',
    status TINYINT NOT NULL DEFAULT 1 COMMENT '1上架 0下架',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='语文闯关视频';

-- 灌数据见 chinese_video_seed.sql
