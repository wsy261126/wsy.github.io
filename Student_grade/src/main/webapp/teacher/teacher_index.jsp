<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.TeacherDAO, entity.Teacher" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>教师管理首页</title>
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_teacher.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
</head>
<body>
    <%
        String tId = (String) session.getAttribute("teacherId");
        if (tId == null) {
            response.sendRedirect("../index.jsp");
        }
        TeacherDAO teacherDAO = new TeacherDAO();
        Teacher teacher = teacherDAO.getTeacherById(tId);
    %>
    <!-- 顶部通栏页眉（无多余空白） -->
    <div class="header-bar">
        <div class="header-logo">
            <img src="../logo/logo.png" alt="成绩管理系统 Logo">
            <h1 class="header-title">学生成绩管理系统</h1>
        </div>
        <p class="header-welcome">欢迎 <%= teacher.gettName() %> 老师，祝您工作顺利！</p>
    </div>

    <div class="container-fluid">
        <div class="row">
            <!-- 左侧菜单 -->
            <div class="col-md-2 bg-dark text-white">
                <div class="bg-primary text-center">
                    <h5>功能菜单</h5>
                </div>
                <ul class="nav flex-column">
                    <li class="nav-item">
                        <a href="score_add.jsp" class="nav-link menu-item" id="menu-add">添加成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="score_edit.jsp" class="nav-link menu-item" id="menu-edit">修改成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="score_delete.jsp" class="nav-link menu-item" id="menu-delete">删除成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="score_rank.jsp" class="nav-link menu-item" id="menu-rank">成绩排名</a>
                    </li>
                    <li class="nav-item">
                        <a href="questions.jsp" class="nav-link menu-item">成绩疑问</a>
                    </li>
                    <li class="nav-item">
                        <a href="teacher_index.jsp" class="nav-link menu-item active">教师端首页</a>
                    </li>
                    <li class="nav-item">
    					<a href="modify_pwd.jsp" class="nav-link menu-item">修改密码</a>
					</li>
                    <li class="nav-item logout-item">
    				<a href="../index.jsp" class="nav-link menu-item logout-link" onclick="return confirm('确定要退出登录吗？');">
        				<i class="bi bi-box-arrow-right"></i>退出登录</a>
					</li>
                </ul>
            </div>

            <!-- 右侧内容（无空白行） -->
            <div class="col-md-10 bg-light">
                <div class="card">
                    <div class="card-header">
                        <h4>教师管理中心</h4>
                    </div>
                    <div class="card-body text-center">
                        <p class="fs-5" style="color: #2d3748; font-weight: 500; margin: 0;">请从左侧菜单选择需要执行的操作</p>
                    </div>
                </div>
                <div class="card">
                    <div class="card-header">
                        <h4>系统功能介绍</h4>
                    </div>
                    <div class="card-body">
                        <ul class="list-group list-group-flush fs-5">
                            <li class="list-group-item text-center">添加成绩：添加指定学号学生的指定科目成绩</li>
                            <li class="list-group-item text-center">修改成绩：修改所有学生的所有科目成绩</li>
                            <li class="list-group-item text-center">删除成绩：删除所有学生的所有科目成绩</li>
                            <li class="list-group-item text-center">成绩排名：查看学生所有科目的成绩排名</li>
                            <li class="list-group-item text-center">成绩疑问：查看学生对成绩的反馈与疑问</li>
                            <li class="list-group-item text-center">退出登录：安全退出系统，返回登录页面</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>