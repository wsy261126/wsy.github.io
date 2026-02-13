package dao;

import util.DBUtil;
import entity.Student;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class StudentDAO {
    // 学生登录验证
    public boolean checkLogin(String sId, String password) {
        String sql = "SELECT * FROM student WHERE s_id = ? AND password = ?";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, sId);
            pstmt.setString(2, password);
            rs = pstmt.executeQuery();
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
    }

    // 根据学号查询学生信息
    public Student getStudentById(String sId) {
        String sql = "SELECT * FROM student WHERE s_id = ?";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Student student = null;
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, sId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                student = new Student();
                student.setsId(rs.getString("s_id"));
                student.setsName(rs.getString("s_name"));
                student.setPassword(rs.getString("password"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return student;
    }
    /**
     * 验证学生原密码是否正确
     */
    public boolean checkOldPassword(String sId, String oldPwd) {
        String sql = "SELECT s_id FROM student WHERE s_id = ? AND password = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, sId);
            pstmt.setString(2, oldPwd); // 注意：如果密码加密存储，需先加密再对比
            ResultSet rs = pstmt.executeQuery();
            return rs.next();
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * 更新学生密码
     */
    public boolean updatePassword(String sId, String newPwd) {
        String sql = "UPDATE student SET password =? WHERE s_id =?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, newPwd); // 注意：如果密码加密存储，需先加密再更新
            pstmt.setString(2, sId);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}