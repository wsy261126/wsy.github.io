package dao;

import util.DBUtil;
import entity.ScoreQuestion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ScoreQuestionDAO {
    // 获取所有成绩疑问（关联学生/科目/教师信息，适配完善后的表结构）
    public List<ScoreQuestion> getAllQuestions() {
        // 优化SQL：关联学生、科目、教师表，获取完整信息；使用原生is_replied字段，而非自定义status
        String sql = "SELECT " +
                "q.q_id, q.s_id, q.sub_id, q.question, q.create_time, " +
                "q.reply_content, q.reply_time, q.is_replied, q.reply_t_id, " +
                "s.s_name, sub.sub_name, t.t_name " +
                "FROM score_question q " +
                "JOIN student s ON q.s_id = s.s_id " +
                "JOIN subject sub ON q.sub_id = sub.sub_id " +
                "LEFT JOIN teacher t ON q.reply_t_id = t.t_id " +
                "ORDER BY q.is_replied ASC, q.create_time DESC";

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<ScoreQuestion> questionList = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                ScoreQuestion question = new ScoreQuestion();
                // 基础字段赋值（适配实体类setter命名规范）
                question.setqId(rs.getInt("q_id"));
                question.setsId(rs.getString("s_id"));
                question.setSubId(rs.getInt("sub_id"));
                question.setQuestion(rs.getString("question"));
                question.setCreateTime(rs.getTimestamp("create_time"));
                
                // 回复相关字段（适配完善后的表结构）
                question.setReply(rs.getString("reply_content")); // 回复内容
                question.setReplyTime(rs.getTimestamp("reply_time")); // 回复时间
                question.setReplyTId(rs.getString("reply_t_id")); // 回复教师ID
                // 状态转换：is_replied(0/1) → 未处理/已处理
                question.setStatus(rs.getInt("is_replied") == 1 ? "已处理" : "未处理");
                
                // 关联信息（可选，若实体类扩展了这些字段）
                question.setSName(rs.getString("s_name")); // 学生姓名
                question.setSubName(rs.getString("sub_name")); // 科目名称
                question.setTName(rs.getString("t_name")); // 回复教师姓名

                questionList.add(question);
            }
        } catch (SQLException e) {
            System.err.println("查询成绩疑问列表失败：" + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs); // 确保资源关闭
        }
        return questionList;
    }

    // 回复疑问（优化：支持回复时间、回复教师ID，适配新表结构）
    public boolean replyQuestion(int qId, String replyContent, String replyTId) {
        // 移除自动加字段逻辑：建议手动执行建表语句，避免DAO运行时修改表结构
        String sql = "UPDATE score_question SET " +
                "reply_content = ?, " +
                "reply_time = NOW(), " + // 数据库自动生成回复时间
                "reply_t_id = ?, " +
                "is_replied = 1 " + // 标记为已回复
                "WHERE q_id = ?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            // 设置参数：回复内容、回复教师ID、疑问ID
            pstmt.setString(1, replyContent);
            pstmt.setString(2, replyTId);
            pstmt.setInt(3, qId);
            
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0; // 有更新则返回true
        } catch (SQLException e) {
            System.err.println("回复成绩疑问失败（qId=" + qId + "）：" + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }

    // 【可选】重载方法：兼容仅传回复内容的场景（默认回复教师ID为空）
    public boolean replyQuestion(int qId, String replyContent) {
        return replyQuestion(qId, replyContent, null);
    }

 // 在ScoreQuestionDAO类中添加以下方法
    /**
     * 根据学生学号查询该生的所有成绩疑问（含老师回复）
     * @param stuId 学生学号
     * @return 疑问列表
     */
    public List<ScoreQuestion> getQuestionsByStuId(String stuId) {
        String sql = "SELECT " +
                "q.q_id, q.s_id, q.sub_id, q.question, q.create_time, " +
                "q.reply_content, q.reply_time, q.is_replied, q.reply_t_id, " +
                "sub.sub_name, t.t_name " +
                "FROM score_question q " +
                "JOIN subject sub ON q.sub_id = sub.sub_id " +
                "LEFT JOIN teacher t ON q.reply_t_id = t.t_id " +
                "WHERE q.s_id = ? " +
                "ORDER BY q.create_time DESC";
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<ScoreQuestion> questionList = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, stuId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                ScoreQuestion question = new ScoreQuestion();
                question.setqId(rs.getInt("q_id"));
                question.setsId(rs.getString("s_id"));
                question.setSubId(rs.getInt("sub_id"));
                question.setQuestion(rs.getString("question"));
                question.setCreateTime(rs.getTimestamp("create_time"));
                question.setReply(rs.getString("reply_content"));
                question.setReplyTime(rs.getTimestamp("reply_time"));
                question.setReplyTId(rs.getString("reply_t_id"));
                question.setStatusByIsReplied(rs.getInt("is_replied"));
                // 关联字段
                question.setSubName(rs.getString("sub_name"));
                question.setTName(rs.getString("t_name"));
                
                questionList.add(question);
            }
        } catch (SQLException e) {
            System.err.println("查询学生疑问失败（stuId=" + stuId + "）：" + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return questionList;
    }
}