package servlet;

//CheckScoreExistServlet.java
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.fasterxml.jackson.databind.ObjectMapper;

import dao.ScoreDAO;

@WebServlet("/checkScoreExist")
public class CheckScoreExistServlet extends HttpServlet {
 @Override
 protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
     request.setCharacterEncoding("UTF-8");
     response.setContentType("application/json;charset=UTF-8");
     
     // 获取参数
     String sId = request.getParameter("sId");
     int subId = Integer.parseInt(request.getParameter("subId"));
     
     // 调用DAO查重
     ScoreDAO scoreDAO = new ScoreDAO();
     boolean isExist = scoreDAO.getScoreByStuAndSub(sId, subId) != null;
     
     // 返回JSON结果
     ObjectMapper mapper = new ObjectMapper();
     mapper.writeValue(response.getWriter(), isExist);
 }
}
