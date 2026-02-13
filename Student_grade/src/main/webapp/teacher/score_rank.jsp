<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.ScoreDAO, dao.SubjectDAO, dao.StudentDAO, entity.Score, entity.Subject, entity.Student, java.util.List" %>
<%@ page import="entity.Teacher, dao.TeacherDAO" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>成绩排名 - 学生成绩管理系统</title>
    <!-- Favicon配置（和其他页面统一） -->
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- Bootstrap CSS（版本统一） -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- 外部样式（复用教师端通用样式） -->
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_teacher.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        /* 排名专属样式：前三名高亮 */
        .rank-1 { background-color: #fff3cd !important; }
        .rank-2 { background-color: #e2e3e5 !important; }
        .rank-3 { background-color: #fff8e1 !important; }
    </style>
</head>
<body>
    <%
        // 1. 验证教师登录状态（和其他教师页面逻辑一致）
        String tId = (String) session.getAttribute("teacherId");
        if (tId == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }
        TeacherDAO teacherDAO = new TeacherDAO();
        Teacher teacher = teacherDAO.getTeacherById(tId);
    %>

    <!-- 页眉（补全，和其他教师页面统一） -->
    <div class="header-bar">
        <div class="header-logo">
            <img src="../logo/logo.png" alt="成绩管理系统 Logo">
            <h1 class="header-title">学生成绩管理系统</h1>
        </div>
        <p class="header-welcome">欢迎 <span><%= teacher.gettName() %></span> 老师，祝您工作顺利！</p>
    </div>

    <!-- 主体容器（修复布局，适配页眉高度） -->
    <div class="container-fluid">
        <div class="row" style="height: 100%;">
            <!-- 左侧菜单（样式复用，布局优化） -->
            <div class="col-md-2 bg-dark text-white p-0">
                <div class="p-3 bg-primary text-center">
                    <h5>教师功能菜单</h5>
                </div>
                <ul class="nav flex-column p-0" style="flex: 1;">
                    <li class="nav-item">
                        <a href="score_add.jsp" class="nav-link menu-item">添加成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="score_edit.jsp" class="nav-link menu-item">修改成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="score_delete.jsp" class="nav-link menu-item">删除成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="score_rank.jsp" class="nav-link menu-item active">成绩排名</a>
                    </li>
                    <li class="nav-item">
                        <a href="questions.jsp" class="nav-link menu-item">成绩疑问</a>
                    </li>
                    <li class="nav-item">
                        <a href="teacher_index.jsp" class="nav-link menu-item">教师端首页</a>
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

            <!-- 右侧成绩排名（样式优化，交互提升） -->
            <div class="col-md-10 p-4 bg-light">
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4 class="mb-0">科目成绩排名</h4>
                        <span class="text-muted">按分数从高到低排序，前三名高亮显示</span>
                    </div>
                    <div class="card-body">
                        <%
                            // 异常捕获，避免查询失败导致页面崩溃
                            try {
                                SubjectDAO subDAO = new SubjectDAO();
                                List<Subject> subList = subDAO.getAllSubjects();
                                
                                if (subList.isEmpty()) {
                        %>
                                    <div class="alert alert-warning text-center py-5" role="alert">
                                        <h5 class="alert-heading">暂无科目数据</h5>
                                        <p>请先添加科目信息后再查看排名</p>
                                    </div>
                        <%
                                } else {
                                    for (Subject sub : subList) {
                                        ScoreDAO scoreDAO = new ScoreDAO();
                                        List<Score> rankList = scoreDAO.getRankBySubject(sub.getSubId());
                        %>
                                        <!-- 科目排名卡片，增加分隔和样式 -->
                                        <div class="card mb-4 border-0 shadow-sm">
                                            <div class="card-header bg-primary text-white">
                                                <h5 class="mb-0"><%= sub.getSubName() %>成绩排名</h5>
                                            </div>
                                            <div class="card-body p-0">
                                                <!-- 表格响应式封装，适配小屏幕 -->
                                                <div class="table-responsive">
                                                    <table class="table table-striped table-hover table-bordered mb-0">
                                                        <thead class="table-light">
                                                            <tr>
                                                                <th width="80px">排名</th>
                                                                <th width="120px">学号</th>
                                                                <th width="100px">姓名</th>
                                                                <th width="80px">分数</th>
                                                            </tr>
                                                        </thead>
                                                        <tbody>
                                                            <%
                                                                if (rankList.isEmpty()) {
                                                            %>
                                                                <tr>
                                                                    <td colspan="4" class="text-center text-muted py-3">暂无该科目成绩数据</td>
                                                                </tr>
                                                            <%
                                                                } else {
                                                                    for (int i = 0; i < rankList.size(); i++) {
                                                                        Score score = rankList.get(i);
                                                                        StudentDAO stuDAO = new StudentDAO();
                                                                        Student stu = stuDAO.getStudentById(score.getsId());
                                                                        // 空值判断，避免stu为null时报错
                                                                        String stuName = (stu != null) ? stu.getsName() : "未知学生";
                                                                        // 前三名添加高亮样式
                                                                        String rankClass = "";
                                                                        if (i == 0) rankClass = "rank-1";
                                                                        else if (i == 1) rankClass = "rank-2";
                                                                        else if (i == 2) rankClass = "rank-3";
                                                            %>
                                                                        <tr class="<%= rankClass %>">
                                                                            <td>
                                                                                <%= i + 1 %>
                                                                                <%-- 前三名添加标识 --%>
                                                                                <% if (i == 0) { %> <span class="badge bg-danger">第一名</span> <% } %>
                                                                                <% if (i == 1) { %> <span class="badge bg-secondary">第二名</span> <% } %>
                                                                                <% if (i == 2) { %> <span class="badge bg-warning text-dark">第三名</span> <% } %>
                                                                            </td>
                                                                            <td><%= score.getsId() %></td>
                                                                            <td><%= stuName %></td>
                                                                            <td><%= score.getScore() %></td>
                                                                        </tr>
                                                            <%
                                                                    }
                                                                }
                                                            %>
                                                        </tbody>
                                                    </table>
                                                </div>
                                            </div>
                                        </div>
                        <%
                                    }
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                        %>
                                <div class="alert alert-danger text-center py-5" role="alert">
                                    <h5 class="alert-heading">数据加载失败</h5>
                                    <p>排名数据加载出错，请刷新页面重试</p>
                                </div>
                        <%
                            }
                        %>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS（版本统一） -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>