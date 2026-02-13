package dao;  // 包名对应目录，必须一致

import util.DBUtil;
import entity.Teacher;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * 教师数据访问层：处理教师相关数据库操作
 */
public class TeacherDAO {

    /**
     * 教师登录验证：根据教师编号和密码查询
     * @param tId 教师编号
     * @param password 密码
     * @return 验证成功返回true，失败返回false
     */
    public boolean checkLogin(String tId, String password) {
        // SQL语句：根据教师编号和密码查询
        String sql = "SELECT * FROM teacher WHERE t_id = ? AND password = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            // 获取数据库连接
            conn = DBUtil.getConnection();
            // 预编译SQL，防止SQL注入
            pstmt = conn.prepareStatement(sql);
            // 设置参数（?占位符）
            pstmt.setString(1, tId);
            pstmt.setString(2, password);
            // 执行查询
            rs = pstmt.executeQuery();
            // 若有结果集，说明账号密码正确
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            // 关闭资源（逆序关闭）
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    /**
     * 根据教师编号查询教师信息
     * @param tId 教师编号
     * @return 教师对象（null表示不存在）
     */
    public Teacher getTeacherById(String tId) {
        String sql = "SELECT * FROM teacher WHERE t_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Teacher teacher = null;

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, tId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                // 封装为Teacher实体对象
                teacher = new Teacher();
                teacher.settId(rs.getString("t_id"));
                teacher.settName(rs.getString("t_name"));
                teacher.setPassword(rs.getString("password"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            // 关闭资源
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return teacher;
    }
 // 新增：验证原密码是否正确
    public boolean checkOldPassword(String tId, String oldPwd) {
        String sql = "SELECT * FROM teacher WHERE t_id=? AND password=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, tId);
            pstmt.setString(2, oldPwd);
            ResultSet rs = pstmt.executeQuery();
            return rs.next(); // 存在则返回true
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 新增：修改教师密码
    public boolean updatePassword(String tId, String newPwd) {
        String sql = "UPDATE teacher SET password=? WHERE t_id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, newPwd);
            pstmt.setString(2, tId);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
