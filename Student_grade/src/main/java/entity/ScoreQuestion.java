package entity;

import java.sql.Timestamp;
import java.util.Objects;

/**
 * 成绩疑问实体类
 * 适配 score_question 表结构，包含疑问基础信息、回复信息、关联信息
 */
public class ScoreQuestion {
    // 基础疑问字段（对应表中核心字段）
    private int qId;          // 疑问ID（q_id）
    private String sId;       // 学生学号（s_id）
    private int subId;        // 科目ID（sub_id）
    private String question;  // 疑问内容（question）
    private Timestamp createTime; // 提交时间（create_time）

    // 回复相关字段（对应表中回复字段）
    private String reply;     // 回复内容（reply_content）
    private Timestamp replyTime; // 回复时间（reply_time）
    private String replyTId;  // 回复教师ID（reply_t_id）
    private String status;    // 回复状态（未处理/已处理，对应is_replied转换）

    // 关联信息字段（非表中字段，用于页面展示）
    private String sName;     // 学生姓名（关联student表）
    private String subName;   // 科目名称（关联subject表）
    private String tName;     // 回复教师姓名（关联teacher表）

    // 无参构造器（必须保留，适配反射实例化）
    public ScoreQuestion() {}

    // 全参构造器（用于手动创建对象）
    public ScoreQuestion(int qId, String sId, int subId, String question, Timestamp createTime,
                         String reply, Timestamp replyTime, String replyTId, String status,
                         String sName, String subName, String tName) {
        this.qId = qId;
        this.sId = sId;
        this.subId = subId;
        this.question = question;
        this.createTime = createTime;
        this.reply = reply;
        this.replyTime = replyTime;
        this.replyTId = replyTId;
        this.status = status;
        this.sName = sName;
        this.subName = subName;
        this.tName = tName;
    }

    // ==================== 基础字段 Getter/Setter ====================
    public int getqId() {
        return qId;
    }

    public void setqId(int qId) {
        // 校验：疑问ID不能为负数
        if (qId < 0) {
            throw new IllegalArgumentException("疑问ID不能为负数");
        }
        this.qId = qId;
    }

    public String getsId() {
        return sId;
    }

    public void setsId(String sId) {
        // 校验：学号不能为空
        if (sId == null || sId.trim().isEmpty()) {
            throw new IllegalArgumentException("学生学号不能为空");
        }
        this.sId = sId.trim();
    }

    public int getSubId() {
        return subId;
    }

    public void setSubId(int subId) {
        // 校验：科目ID不能为负数
        if (subId < 0) {
            throw new IllegalArgumentException("科目ID不能为负数");
        }
        this.subId = subId;
    }

    public String getQuestion() {
        return question;
    }

    public void setQuestion(String question) {
        // 校验：疑问内容不能为空
        if (question == null || question.trim().isEmpty()) {
            throw new IllegalArgumentException("疑问内容不能为空");
        }
        this.question = question.trim();
    }

    public Timestamp getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Timestamp createTime) {
        this.createTime = createTime;
    }

    // ==================== 回复相关字段 Getter/Setter ====================
    public String getReply() {
        return reply;
    }

    public void setReply(String reply) {
        // 回复内容可为空（未回复时）
        this.reply = reply == null ? "" : reply.trim();
    }

    public Timestamp getReplyTime() {
        return replyTime;
    }

    public void setReplyTime(Timestamp replyTime) {
        this.replyTime = replyTime;
    }

    public String getReplyTId() {
        return replyTId;
    }

    public void setReplyTId(String replyTId) {
        this.replyTId = replyTId == null ? "" : replyTId.trim();
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        // 校验：状态只能是“未处理”或“已处理”
        if (status == null || (!"未处理".equals(status) && !"已处理".equals(status))) {
            throw new IllegalArgumentException("状态只能是'未处理'或'已处理'");
        }
        this.status = status;
    }

    // ==================== 关联信息字段 Getter/Setter ====================
    public String getSName() {
        return sName;
    }

    public void setSName(String sName) {
        this.sName = sName == null ? "" : sName.trim();
    }

    public String getSubName() {
        return subName;
    }

    public void setSubName(String subName) {
        this.subName = subName == null ? "" : subName.trim();
    }

    public String getTName() {
        return tName;
    }

    public void setTName(String tName) {
        this.tName = tName == null ? "" : tName.trim();
    }

    // ==================== 辅助方法 ====================
    /**
     * 根据is_replied（0/1）设置状态
     * @param isReplied 0=未回复，1=已回复
     */
    public void setStatusByIsReplied(int isReplied) {
        this.status = isReplied == 1 ? "已处理" : "未处理";
    }

    /**
     * 判断是否已回复
     * @return true=已回复，false=未回复
     */
    public boolean isReplied() {
        return "已处理".equals(this.status);
    }

    // ==================== 重写Object方法 ====================
    @Override
    public String toString() {
        return "ScoreQuestion{" +
                "qId=" + qId +
                ", sId='" + sId + '\'' +
                ", subId=" + subId +
                ", question='" + question + '\'' +
                ", createTime=" + createTime +
                ", reply='" + reply + '\'' +
                ", replyTime=" + replyTime +
                ", replyTId='" + replyTId + '\'' +
                ", status='" + status + '\'' +
                ", sName='" + sName + '\'' +
                ", subName='" + subName + '\'' +
                ", tName='" + tName + '\'' +
                '}';
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        ScoreQuestion that = (ScoreQuestion) o;
        return qId == that.qId; // 以疑问ID作为唯一标识
    }

    @Override
    public int hashCode() {
        return Objects.hash(qId);
    }
}