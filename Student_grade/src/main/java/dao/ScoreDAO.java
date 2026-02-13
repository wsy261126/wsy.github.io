package dao;

import util.DBUtil;
import entity.Score;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ScoreDAO {
    // 添加成绩
    public boolean addScore(Score score) {
        String sql = "INSERT INTO score(s_id, sub_id, score) VALUES (?,?,?)";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, score.getsId());
            pstmt.setInt(2, score.getSubId());
            pstmt.setInt(3, score.getScore());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }

    // 修改成绩
    public boolean updateScore(Score score) {
        String sql = "UPDATE score SET score=? WHERE score_id=?";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, score.getScore());
            pstmt.setInt(2, score.getScoreId());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
    /**
     * 更新成绩分数
     */
    public boolean updateScore(int scoreId, int newScore) {
        String sql = "UPDATE score SET score = ? WHERE score_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, newScore);
            pstmt.setInt(2, scoreId);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }


    // 删除成绩
    public boolean deleteScore(int scoreId) {
        String sql = "DELETE FROM score WHERE score_id=?";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, scoreId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }

    // 根据学号查询成绩
    public List<Score> getScoreByStudentId(String sId) {
        String sql = "SELECT * FROM score WHERE s_id=?";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Score> scoreList = new ArrayList<>();
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, sId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Score score = new Score();
                score.setScoreId(rs.getInt("score_id"));
                score.setsId(rs.getString("s_id"));
                score.setSubId(rs.getInt("sub_id"));
                score.setScore(rs.getInt("score"));
                scoreList.add(score);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return scoreList;
    }

    // 根据科目查询排名（降序）
    public List<Score> getRankBySubject(int subId) {
        String sql = "SELECT s_id, score FROM score WHERE sub_id=? ORDER BY score DESC";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Score> rankList = new ArrayList<>();
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, subId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Score score = new Score();
                score.setsId(rs.getString("s_id"));
                score.setScore(rs.getInt("score"));
                rankList.add(score);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return rankList;
    }

    // 查询所有成绩
    public List<Score> getAllScores() {
        String sql = "SELECT * FROM score";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Score> scoreList = new ArrayList<>();
        try {
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Score score = new Score();
                score.setScoreId(rs.getInt("score_id"));
                score.setsId(rs.getString("s_id"));
                score.setSubId(rs.getInt("sub_id"));
                score.setScore(rs.getInt("score"));
                scoreList.add(score);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return scoreList;
    }
    
    public Score getScoreById(int scoreId) {
        String sql = "SELECT * FROM score WHERE score_id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, scoreId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                Score score = new Score();
                score.setScoreId(rs.getInt("score_id"));
                score.setsId(rs.getString("s_id"));
                score.setSubId(rs.getInt("sub_id"));
                score.setScore(rs.getInt("score")); // 匹配你的int类型分数
                return score;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
    /**
     * 查询是否存在该学生该科目的成绩（查重核心方法）
     */
    public Score getScoreByStuAndSub(String sId, int subId) {
        Score score = null;
        String sql = "SELECT * FROM score WHERE s_id = ? AND sub_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, sId);
            pstmt.setInt(2, subId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                score = new Score();
                score.setScoreId(rs.getInt("score_id"));
                score.setsId(sId);
                score.setSubId(subId);
                score.setScore(rs.getInt("score"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return score;
    }
 // 根据学号查询成绩列表
    public List<Score> getScoresByStuId(String stuId) throws Exception {
        List<Score> scoreList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            // 1. 获取数据库连接（BaseDAO封装的getConnection方法）
            conn = DBUtil.getConnection();
            // 2. 预编译SQL
            String sql = "SELECT * FROM score WHERE s_id = ?";
            pstmt = conn.prepareStatement(sql);
            // 3. 设置参数（防SQL注入）
            pstmt.setString(1, stuId);
            // 4. 执行查询
            rs = pstmt.executeQuery();
            // 5. 解析结果集封装为Score对象
            while (rs.next()) {
                Score score = new Score();
                score.setScoreId(rs.getInt("score_id")); // 成绩ID（主键）
                score.setsId(rs.getString("s_id")); // 学号
                score.setSubId(rs.getInt("sub_id")); // 科目ID
                score.setScore(rs.getInt("score")); // 分数
                // 若有其他字段（如录入时间），按需补充
                scoreList.add(score);
            }
        } finally {
            // 6. 关闭资源（BaseDAO封装的close方法）
        	DBUtil.close(conn, pstmt, rs);
        }
        return scoreList;
    }

    // 根据科目ID查询成绩列表
    public List<Score> getScoresBySubId(int subId) throws Exception {
        List<Score> scoreList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            // 1. 获取数据库连接
            conn = DBUtil.getConnection();
            // 2. 预编译SQL
            String sql = "SELECT * FROM score WHERE sub_id = ?";
            pstmt = conn.prepareStatement(sql);
            // 3. 设置参数
            pstmt.setInt(1, subId);
            // 4. 执行查询
            rs = pstmt.executeQuery();
            // 5. 解析结果集
            while (rs.next()) {
                Score score = new Score();
                score.setScoreId(rs.getInt("score_id"));
                score.setsId(rs.getString("s_id"));
                score.setSubId(rs.getInt("sub_id"));
                score.setScore(rs.getInt("score"));
                scoreList.add(score);
            }
        } finally {
            // 6. 关闭资源
        	DBUtil.close(conn, pstmt, rs);
        }
        return scoreList;
    }

    // 按学号批量删除成绩
    public int deleteScoresByStuId(String stuId) throws Exception {
        String sql = "DELETE FROM score WHERE s_id = ?";
        int affectedRows = 0; // 先定义变量并初始化
        // 数据库连接与PreparedStatement执行逻辑
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection(); // 假设存在数据库连接工具类
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, stuId);
            affectedRows = pstmt.executeUpdate(); // 赋值受影响行数
        } finally {
            DBUtil.close(pstmt, conn); // 关闭资源
        }
        return affectedRows;
    }

    // 按科目ID批量删除成绩
    public int deleteScoresBySubId(int subId) throws Exception {
        String sql = "DELETE FROM score WHERE sub_id = ?";
        int affectedRows = 0;
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, subId); // 修正变量名+匹配参数类型
            affectedRows = pstmt.executeUpdate(); // 补充赋值受影响行数
        } finally {
            DBUtil.close(conn, pstmt, null); // 修正close方法参数
        }
        return affectedRows;
    }
}