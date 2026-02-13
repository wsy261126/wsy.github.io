package dao;

import util.DBUtil;
import entity.Subject;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class SubjectDAO {
    // 根据ID查询科目
    public Subject getSubjectById(int subId) {
        String sql = "SELECT * FROM subject WHERE sub_id=?";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Subject subject = null;
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, subId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                subject = new Subject();
                subject.setSubId(rs.getInt("sub_id"));
                subject.setSubName(rs.getString("sub_name"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return subject;
    }

    // 查询所有科目
    public List<Subject> getAllSubjects() {
        String sql = "SELECT * FROM subject";
        Connection conn = DBUtil.getConnection();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Subject> subList = new ArrayList<>();
        try {
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Subject subject = new Subject();
                subject.setSubId(rs.getInt("sub_id"));
                subject.setSubName(rs.getString("sub_name"));
                subList.add(subject);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return subList;
    }
}
