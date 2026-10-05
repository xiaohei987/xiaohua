package com.xiaohua.classapp.common;

/**
 * 背诵学科枚举：history / geography / politics / biology 四科共用同一套
 * 背诵数据模型与端点形状，差异只在表名前缀。
 *
 * <p>表名只从这里取值（枚举常量），作为 SQL 中 ${} 占位的唯一来源，
 * 不接受任何用户输入，因此不存在注入面。
 */
public enum ReciteSubject {
    HISTORY("history", "历史", "history_recite_points", "history_recite_records"),
    GEOGRAPHY("geography", "地理", "geography_recite_points", "geography_recite_records"),
    POLITICS("politics", "政治", "politics_recite_points", "politics_recite_records"),
    BIOLOGY("biology", "生物", "biology_recite_points", "biology_recite_records");

    private final String id;
    private final String label;
    private final String pointTable;
    private final String recordTable;

    ReciteSubject(String id, String label, String pointTable, String recordTable) {
        this.id = id;
        this.label = label;
        this.pointTable = pointTable;
        this.recordTable = recordTable;
    }

    public String id() {
        return id;
    }

    public String label() {
        return label;
    }

    public String pointTable() {
        return pointTable;
    }

    public String recordTable() {
        return recordTable;
    }

    /** 按 id 解析；未知 id 返回 null。 */
    public static ReciteSubject byId(String id) {
        for (ReciteSubject subject : values()) {
            if (subject.id.equals(id)) return subject;
        }
        return null;
    }
}
