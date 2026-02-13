<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.ScoreDAO, dao.SubjectDAO, dao.StudentDAO, entity.Score, entity.Subject, entity.Student, java.util.List" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>查看我的成绩</title>
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- 1. 引入Bootstrap基础样式（仅一次，避免重复） -->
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
            return; // 终止执行，避免后续空指针报错
        }
        // 获取学生信息（用于页眉欢迎语）
        StudentDAO studentDAO = new StudentDAO();
        Student student = studentDAO.getStudentById(sId);
        String sName = student != null ? student.getsName() : "同学";
    %>

    <!-- 新增：统一页眉（和教师端/学生端其他页面样式一致） -->
    <div class="header-bar">
        <div class="header-logo">
            <img src="../logo/logo.png" alt="成绩管理系统 Logo">
            <h1 class="header-title">学生成绩管理系统</h1>
        </div>
        <p class="header-welcome">欢迎 <span><%= sName %></span> 同学</p>
    </div>

    <div class="container-fluid">
        <div class="row">
            <!-- 左侧菜单（统一class，移除冗余内联样式） -->
            <div class="col-md-2 bg-dark text-white">
                <div class="bg-primary text-center">
                    <h5>学生功能菜单</h5>
                </div>
                <ul class="nav flex-column">
                    <li class="nav-item">
                        <a href="score_view.jsp" class="nav-link menu-item active">查看成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="question_submit.jsp" class="nav-link menu-item">提交成绩疑问</a>
                    </li>
                    <li class="nav-item">
                        <a href="my_rank.jsp" class="nav-link menu-item">我的成绩排名</a>
                    </li>
                    <li class="nav-item">
                        <a href="student_index.jsp" class="nav-link menu-item">学生端首页</a>
                    </li>
                   <li class="nav-item">
                    	<a href="modify_pwd.jsp" class="nav-link menu-item">修改密码</a>
                    </li>
                    <li class="nav-item logout-item">
                        <a href="../index.jsp" class="nav-link menu-item logout-link" onclick="return confirm('确定要退出登录吗？');">
                            <i class="bi bi-box-arrow-right"></i>退出登录
                        </a>
                    </li>
                </ul>
            </div>

            <!-- 右侧成绩展示（优化布局，移除冗余内联样式） -->
            <div class="col-md-10 bg-light">
                <div class="card">
                    <div class="card-header">
                        <h4>我的成绩</h4>
                    </div>
                    <div class="card-body">
                        <!-- 适配style_student.css的score-table样式 -->
                        <table class="table table-striped score-table">
                            <thead>
                                <tr>
                                    <th width="50%">科目</th>
                                    <th width="50%">成绩</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    ScoreDAO scoreDAO = new ScoreDAO();
                                    SubjectDAO subjectDAO = new SubjectDAO();
                                    List<Score> scoreList = scoreDAO.getScoreByStudentId(sId);
                                    
                                    if (scoreList != null && !scoreList.isEmpty()) {
                                        for (Score score : scoreList) {
                                            Subject subject = subjectDAO.getSubjectById(score.getSubId());
                                            if (subject == null) continue; // 避免科目为空报错
                                %>
                                <tr>
                                    <td><%= subject.getSubName() %></td>
                                    <td><%= score.getScore() %></td>
                                </tr>
                                <%
                                        }
                                    } else {
                                %>
                                <tr>
                                    <td colspan="2" class="text-center text-muted">暂无成绩数据</td>
                                </tr>
                                <%
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>