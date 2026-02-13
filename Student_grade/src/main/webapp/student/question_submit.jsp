<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.SubjectDAO, dao.StudentDAO, dao.ScoreQuestionDAO, entity.Subject, entity.Student, entity.ScoreQuestion, java.util.List, java.sql.Connection, java.sql.PreparedStatement, util.DBUtil" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>提交成绩疑问 | 查看回复</title>
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- 1. 引入Bootstrap基础样式（仅一次） -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- 2. 引入Bootstrap图标（退出登录图标用） -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <!-- 3. 仅引入学生端专属CSS（和教师端样式一致） -->
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_student.css">
    <style>
        /* 回复列表样式优化 */
        .reply-card {
            border-left: 4px solid #198754;
            margin-bottom: 1rem;
        }
        .unreplied-card {
            border-left: 4px solid #dc3545;
            margin-bottom: 1rem;
        }
        .reply-content {
            background-color: #f8f9fa;
            padding: 0.8rem;
            border-radius: 0.3rem;
            margin-top: 0.5rem;
        }
    </style>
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
        
        // 查询当前学生的所有疑问及老师回复
        ScoreQuestionDAO questionDAO = new ScoreQuestionDAO();
        List<ScoreQuestion> myQuestionList = questionDAO.getQuestionsByStuId(sId); // 需在ScoreQuestionDAO新增该方法
    %>

    <!-- 新增：统一页眉（和教师端/学生端其他页面一致） -->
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
                        <a href="score_view.jsp" class="nav-link menu-item">查看成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="question_submit.jsp" class="nav-link menu-item active">提交成绩疑问</a>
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

            <!-- 右侧提交疑问 + 查看回复（优化布局，移除冗余内联样式） -->
            <div class="col-md-10 bg-light p-4">
                <!-- 提交疑问卡片 -->
                <div class="card mb-4">
                    <div class="card-header">
                        <h4>提交成绩疑问</h4>
                    </div>
                    <div class="card-body">
                        <!-- 表单适配style_student.css的question-form样式 -->
                        <form action="" method="post" class="question-form">
                            <div class="mb-3">
                                <label class="form-label">科目</label>
                                <select class="form-select" name="subId" required>
                                    <%
                                        SubjectDAO subDAO = new SubjectDAO();
                                        List<Subject> subList = subDAO.getAllSubjects();
                                        for (Subject sub : subList) {
                                    %>
                                    <option value="<%= sub.getSubId() %>"><%= sub.getSubName() %></option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="mb-3">
                                <label class="form-label">疑问描述</label>
                                <!-- 适配style_student.css的question-textarea样式 -->
                                <textarea class="form-control question-textarea" name="question" required placeholder="请详细描述您的成绩疑问（如：分数计算错误、漏录成绩等）"></textarea>
                            </div>
                            <button type="submit" class="btn btn-primary w-100">提交疑问</button>
                        </form>

                        <%
                            // 处理提交逻辑（优化异常处理，避免页面错乱）
                            request.setCharacterEncoding("UTF-8");
                            String subIdStr = request.getParameter("subId");
                            String question = request.getParameter("question");
                            
                            if (subIdStr != null && question != null && !question.trim().isEmpty()) {
                                int subId = 0;
                                try {
                                    subId = Integer.parseInt(subIdStr);
                                    String sql = "INSERT INTO score_question(s_id, sub_id, question, create_time, is_replied) VALUES (?,?,?,NOW(),0)";
                                    Connection conn = DBUtil.getConnection();
                                    PreparedStatement pstmt = null;
                                    try {
                                        pstmt = conn.prepareStatement(sql);
                                        pstmt.setString(1, sId);
                                        pstmt.setInt(2, subId);
                                        pstmt.setString(3, question.trim());
                                        if (pstmt.executeUpdate() > 0) {
                                            out.print("<script>alert('提交成功！老师将尽快处理您的疑问');window.location.reload();</script>");
                                        } else {
                                            out.print("<script>alert('提交失败！请稍后重试');window.scrollTo(0,0);</script>");
                                        }
                                    } catch (Exception e) {
                                        e.printStackTrace();
                                        out.print("<script>alert('提交失败！系统异常：" + e.getMessage().replace("'", "\\'") + "');window.scrollTo(0,0);</script>");
                                    } finally {
                                        DBUtil.close(conn, pstmt, null);
                                    }
                                } catch (NumberFormatException e) {
                                    out.print("<script>alert('提交失败！科目选择异常');window.scrollTo(0,0);</script>");
                                }
                            }
                        %>
                    </div>
                </div>

                <!-- 查看我的疑问及回复卡片 -->
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4>我的疑问及老师回复</h4>
                        <span class="badge bg-secondary"><%= myQuestionList.size() %> 条疑问</span>
                    </div>
                    <div class="card-body">
                        <% if (myQuestionList.isEmpty()) { %>
                            <div class="text-center text-muted py-4">
                                <i class="bi bi-inbox" style="font-size: 2rem;"></i>
                                <p class="mt-2">暂无提交的成绩疑问</p>
                            </div>
                        <% } else { %>
                            <div class="row">
                                <% for (ScoreQuestion q : myQuestionList) { %>
                                    <div class="col-12">
                                        <div class="card <%= q.isReplied() ? "reply-card" : "unreplied-card" %>">
                                            <div class="card-body">
                                                <div class="d-flex justify-content-between align-items-start">
                                                    <h6 class="card-title mb-0">
                                                        <%= q.getSubName() %> 
                                                        <span class="badge <%= q.isReplied() ? "bg-success" : "bg-danger" %> ms-2">
                                                            <%= q.isReplied() ? "已回复" : "待回复" %>
                                                        </span>
                                                    </h6>
                                                    <small class="text-muted"><%= q.getCreateTime() %></small>
                                                </div>
                                                <p class="card-text mt-2">
                                                    <strong>我的疑问：</strong><%= q.getQuestion() %>
                                                </p>
                                                
                                                <% if (q.isReplied()) { %>
                                                    <div class="reply-content">
                                                        <small class="text-primary"><i class="bi bi-chat-dots"></i> 老师回复：</small>
                                                        <p class="mb-1"><%= q.getReply() %></p>
                                                        <div class="d-flex justify-content-between">
                                                            <small class="text-muted">回复时间：<%= q.getReplyTime() %></small>
                                                            <small class="text-muted">回复老师：<%= q.getTName() %></small>
                                                        </div>
                                                    </div>
                                                <% } %>
                                            </div>
                                        </div>
                                    </div>
                                <% } %>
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