package entity;  // 包名必须和目录一致，否则导入失败

/**
 * 成绩实体类，对应数据库score表
 */
public class Score {
    // 字段和数据库表列名对应
    private int scoreId;   // 成绩ID（score_id）
    private String sId;    // 学生学号（s_id）
    private int subId;     // 科目ID（sub_id）
    private int score;     // 分数（score）

    // 无参构造（必须有，否则JDBC反射赋值可能报错）
    public Score() {}

    // 全参构造（可选）
    public Score(int scoreId, String sId, int subId, int score) {
        this.scoreId = scoreId;
        this.sId = sId;
        this.subId = subId;
        this.score = score;
    }

    // Getter和Setter方法（必须有，否则无法获取/设置属性值）
    public int getScoreId() {
        return scoreId;
    }

    public void setScoreId(int scoreId) {
        this.scoreId = scoreId;
    }

    public String getsId() {
        return sId;
    }

    public void setsId(String sId) {
        this.sId = sId;
    }

    public int getSubId() {
        return subId;
    }

    public void setSubId(int subId) {
        this.subId = subId;
    }

    public int getScore() {
        return score;
    }

    public void setScore(int score) {
        this.score = score;
    }
}