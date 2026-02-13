<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.StudentDAO, entity.Student" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>学生个人中心</title>
    <!-- 网页标签页 Logo（Favicon） -->
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- 1. 引入Bootstrap基础样式（底层） -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- 2. 引入Bootstrap图标（仅用于退出登录图标） -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <!-- 3. 核心：仅引入学生端专属CSS（所有样式统一在这里） -->
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_student.css">
    
    <!-- 公共脚本（放底部更佳，这里暂保留） -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</head>
<body>
    <%
        String sId = (String) session.getAttribute("studentId");
        // 1. 先判断session是否有studentId
        if (sId == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return; // 终止后续代码执行
        }
        StudentDAO studentDAO = new StudentDAO();
        Student student = studentDAO.getStudentById(sId);
        // 2. 判断student是否为null
        if (student == null) {
            out.print("<script>alert('当前学生信息不存在！');window.location.href='../index.jsp';</script>");
            return;
        }
    %>

    <!-- 页眉代码（仅保留结构，样式由style_student.css控制） -->
    <div class="header-bar">
        <div class="header-logo">
            <img src="../logo/logo.png" alt="成绩管理系统 Logo">
            <h1 class="header-title">学生成绩管理系统</h1>
        </div>
        <p class="header-welcome">欢迎 <span><%= student.getsName() %></span> 同学，祝你学习进步！</p>
    </div>

    <div class="container-fluid">
        <div class="row">
            <!-- 左侧菜单（仅保留结构+class，样式由外部CSS控制） -->
            <div class="col-md-2 bg-dark text-white">
                <div class="bg-primary text-center">
                    <h5>学生功能菜单</h5>
                </div>
                <ul class="nav flex-column">
                    <li class="nav-item">
                        <a href="score_view.jsp" class="nav-link menu-item" id="menu-view">查看成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="question_submit.jsp" class="nav-link menu-item" id="menu-question">提交成绩疑问</a>
                    </li>
                    <li class="nav-item">
                        <a href="my_rank.jsp" class="nav-link menu-item" id="menu-myrank">我的成绩排名</a>
                    </li>
                    <li class="nav-item">
                        <a href="student_index.jsp" class="nav-link menu-item active">学生端首页</a>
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

            <!-- 右侧内容（仅保留结构+class，样式由外部CSS控制） -->
            <div class="col-md-10 bg-light">
                <!-- 核心提示卡片 -->
                <div class="card">
                    <div class="card-header">
                        <h4>学生个人中心</h4>
                    </div>
                    <div class="card-body">
                        <p class="fs-5 card-tip-text">请从左侧菜单选择需要执行的操作</p>
                    </div>
                </div>

                <!-- 学生功能介绍卡片 -->
                <div class="card">
                    <div class="card-header">
                        <h4>学生功能介绍</h4>
                    </div>
                    <div class="card-body">
                        <ul class="func-list fs-5">
                            <li><span>📊</span>查看成绩：查询本人所有科目成绩、总分及平均分</li>
                            <li><span>❓</span>提交成绩疑问：对成绩有异议时，在线提交疑问及佐证材料</li>
                            <li><span>🏆</span>我的成绩排名：查看本人在班级/年级的单科及总分排名</li>
                            <li><span>🔐</span>退出登录：安全退出系统，保护个人成绩信息不泄露</li>
                        </ul>
                    </div>
                </div>

                <!-- 温馨提示卡片 -->
                <div class="card">
                    <div class="card-header">
                        <h4>温馨提示</h4>
                    </div>
                    <div class="card-body">
                        <ul class="func-list fs-5 tips-list">
                            <li><span>💡</span>成绩疑问提交后，老师将在1-3个工作日内处理</li>
                            <li><span>📱</span>建议定期查看成绩，及时了解学习情况</li>
                            <li><span>🔒</span>请勿将账号密码告知他人，保护个人信息安全</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>