<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.ScoreDAO, dao.SubjectDAO, dao.StudentDAO, entity.Score, entity.Subject, entity.Student, java.util.List" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>我的成绩排名</title>
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- 1. 引入Bootstrap基础样式（仅引入一次，避免重复） -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- 2. 引入Bootstrap图标（退出登录图标用） -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <!-- 3. 仅引入学生端专属CSS（和教师端样式一致） -->
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_student.css">
</head>
<body>
    <%
        String sId = (String) session.getAttribute("studentId");
        if (sId == null) {
            response.sendRedirect("../index.jsp");
            return; // 终止执行，避免后续报错
        }
        // 获取学生信息（用于页眉欢迎语）
        StudentDAO studentDAO = new StudentDAO();
        Student student = studentDAO.getStudentById(sId);
        String sName = student != null ? student.getsName() : "同学";
    %>

    <!-- 新增：和教师端样式一致的页眉 -->
    <div class="header-bar">
        <div class="header-logo">
            <img src="../logo/logo.png" alt="成绩管理系统 Logo">
            <h1 class="header-title">学生成绩管理系统</h1>
        </div>
        <p class="header-welcome">欢迎 <span><%= sName %></span> 同学</p>
    </div>

    <div class="container-fluid">
        <div class="row">
            <!-- 左侧菜单（统一class，匹配style_student.css） -->
            <div class="col-md-2 bg-dark text-white">
                <div class="bg-primary text-center">
                    <h5>学生功能菜单</h5>
                </div>
                <ul class="nav flex-column">
                    <li class="nav-item">
                        <a href="score_view.jsp" class="nav-link menu-item">查看成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="question_submit.jsp" class="nav-link menu-item">提交成绩疑问</a>
                    </li>
                    <li class="nav-item">
                        <a href="my_rank.jsp" class="nav-link menu-item active">我的成绩排名</a>
                    </li>
                    <li class="nav-item">
                        <a href="student_index.jsp" class="nav-link menu-item">学生端首页</a>
                    </li>
                    <li class="nav-item">
                    	<a href="modify_pwd.jsp" class="nav-link menu-item">修改密码</a>
                    </li>
                    <!-- 统一退出登录样式（匹配教师端） -->
                    <li class="nav-item logout-item">
                        <a href="../index.jsp" class="nav-link menu-item logout-link" onclick="return confirm('确定要退出登录吗？');">
                            <i class="bi bi-box-arrow-right"></i>退出登录
                        </a>
                    </li>
                </ul>
            </div>

            <!-- 右侧个人排名（统一class，匹配style_student.css） -->
            <div class="col-md-10 bg-light">
                <div class="card">
                    <div class="card-header">
                        <h4>我的成绩排名</h4>
                    </div>
                    <div class="card-body">
                        <%
                            SubjectDAO subDAO = new SubjectDAO();
                            List<Subject> subList = subDAO.getAllSubjects();
                            ScoreDAO scoreDAO = new ScoreDAO();
                            
                            for (Subject sub : subList) {
                                List<Score> rankList = scoreDAO.getRankBySubject(sub.getSubId());
                                int myRank = -1;
                                int myScore = 0;
                                
                                // 查找当前学生的排名和分数
                                for (int i = 0; i < rankList.size(); i++) {
                                    Score score = rankList.get(i);
                                    if (sId.equals(score.getsId())) {
                                        myRank = i + 1;
                                        myScore = score.getScore();
                                        break;
                                    }
                                }
                        %>
                        <div class="card mb-3">
                            <div class="card-body">
                                <h5 class="card-title"><%= sub.getSubName() %></h5>
                                <% if (myRank != -1) { %>
                                <p class="card-text">我的分数：<%= myScore %> | 班级排名：<%= myRank %></p>
                                <% } else { %>
                                <p class="card-text">暂无该科目成绩</p>
                                <% } %>
                            </div>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>