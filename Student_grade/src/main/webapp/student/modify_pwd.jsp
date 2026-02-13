<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.StudentDAO, entity.Student" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>修改密码 - 学生成绩管理系统</title>
    <!-- 1. Favicon -->
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- 2. 先引入Bootstrap（底层样式） -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- 3. 再引入自定义外联CSS（学生端专属样式） -->
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_student.css">
    <!-- 4. 最后引入图标库 -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <!-- 5. 仅保留页面专属样式（无冲突） -->
    <style>
        /* 页面专属样式（低权重，仅当前页面用） */
        .pwd-form {
            max-width: 500px;
            margin: 0 auto;
        }
        .btn-group {
            display: flex;
            gap: 10px;
            justify-content: center;
            margin-top: 20px;
        }
        .pwd-strength {
            height: 8px;
            display: flex;
            gap: 2px;
            margin-top: 5px;
        }
        .strength-item {
            flex: 1;
            background-color: #eee;
            border-radius: 4px;
        }
        .strength-weak { background-color: #dc3545; }
        .strength-medium { background-color: #ffc107; }
        .strength-strong { background-color: #198754; }
        
    </style>
</head>
<body>
    <%
        // 学生登录验证逻辑
        String sId = (String) session.getAttribute("studentId");
        if (sId == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }
        StudentDAO studentDAO = new StudentDAO();
        Student student = studentDAO.getStudentById(sId);
        if (student == null) {
    %>
            <script>alert('学生信息不存在！');window.location.href='../index.jsp';</script>
    <%
            return;
        }

        // 密码修改逻辑（适配学生DAO）
        String msg = "";
        String msgType = "danger";
        if ("POST".equals(request.getMethod())) {
            request.setCharacterEncoding("UTF-8");
            String oldPwd = request.getParameter("oldPwd") != null ? request.getParameter("oldPwd").trim() : "";
            String newPwd = request.getParameter("newPwd") != null ? request.getParameter("newPwd").trim() : "";
            String confirmPwd = request.getParameter("confirmPwd") != null ? request.getParameter("confirmPwd").trim() : "";

            if (oldPwd.isEmpty()) msg = "原密码不能为空！";
            else if (newPwd.isEmpty()) msg = "新密码不能为空！";
            else if (newPwd.length() < 6 || newPwd.length() > 20) msg = "新密码长度必须为6-20位！";
            else if (!confirmPwd.equals(newPwd)) msg = "两次输入的新密码不一致！";
            else if (oldPwd.equals(newPwd)) msg = "新密码不能和原密码相同！";
            else {
                // 调用学生DAO验证原密码
                boolean checkResult = studentDAO.checkOldPassword(sId, oldPwd);
                if (!checkResult) msg = "原密码输入错误！";
                else {
                    // 调用学生DAO更新密码
                    boolean updateResult = studentDAO.updatePassword(sId, newPwd);
                    if (updateResult) {
                        msg = "密码修改成功！请重新登录";
                        msgType = "success";
                        session.invalidate();
    %>
                        <script>alert('密码修改成功！请重新登录');window.location.href='../index.jsp';</script>
    <%
                        return;
                    } else msg = "密码修改失败，请重试！";
                }
            }
        }
    %>

    <!-- 页眉（适配学生端欢迎语） -->
    <div class="header-bar">
        <div class="header-logo">
            <img src="../logo/logo.png" alt="成绩管理系统 Logo">
            <h1 class="header-title">学生成绩管理系统</h1>
        </div>
        <p class="header-welcome">欢迎 <span><%= student.getsName() %></span> 同学，祝你学习进步！</p>
    </div>

    <!-- 主体布局（仅保留class，样式由外联CSS控制） -->
    <div class="container-fluid">
        <div class="row" style="height: 100%;">
            <!-- 左侧学生功能菜单（替换教师菜单） -->
            <div class="col-md-2 bg-dark text-white p-0">
                <div class="p-3 bg-primary text-center">
                    <h5>学生功能菜单</h5>
                </div>
                <ul class="nav flex-column p-0" style="flex: 1;">
                    <li class="nav-item"><a href="score_view.jsp" class="nav-link menu-item">查看成绩</a></li>
                    <li class="nav-item"><a href="question_submit.jsp" class="nav-link menu-item">提交成绩疑问</a></li>
                    <li class="nav-item"><a href="my_rank.jsp" class="nav-link menu-item">我的成绩排名</a></li>
                    <li class="nav-item"><a href="student_index.jsp" class="nav-link menu-item">学生端首页</a></li>
                    <li class="nav-item"><a href="modify_pwd.jsp" class="nav-link menu-item active">修改密码</a></li>
                    <!-- 退出登录：适配学生端样式 -->
                    <li class="nav-item logout-item">
                        <a href="../index.jsp" class="nav-link menu-item logout-link" onclick="return confirm('确定要退出登录吗？');">
                            <i class="bi bi-box-arrow-right"></i>退出登录
                        </a>
                    </li>
                </ul>
            </div>

            <!-- 右侧密码修改内容（复用教师端逻辑，仅调整文案） -->
            <div class="col-md-10 p-4 bg-light">
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4 class="mb-0">修改登录密码</h4>
                        <span style="color: #c82333; font-weight: 700; font-size: 15px;">密码长度6-20位，建议包含数字和字母</span>
                    </div>
                    <div class="card-body">
                        <% if (!msg.isEmpty()) { %>
                            <div class="alert alert-<%= msgType %> text-center col-md-6 mx-auto mb-4" role="alert"><%= msg %></div>
                        <% } %>

                        <form method="post" class="pwd-form">
                            <div class="mb-3">
                                <label for="oldPwd" class="form-label fw-bold">原密码</label>
                                <input type="password" class="form-control" id="oldPwd" name="oldPwd" placeholder="请输入原登录密码" required>
                            </div>
                            <div class="mb-3">
                                <label for="newPwd" class="form-label fw-bold">新密码</label>
                                <input type="password" class="form-control" id="newPwd" name="newPwd" placeholder="请输入6-20位新密码" minlength="6" maxlength="20" required>
                                <div class="pwd-strength">
                                    <div class="strength-item" id="strength1"></div>
                                    <div class="strength-item" id="strength2"></div>
                                    <div class="strength-item" id="strength3"></div>
                                </div>
                                <div class="form-text text-muted mt-1">建议使用数字+字母组合，提高安全性</div>
                            </div>
                            <div class="mb-3">
                                <label for="confirmPwd" class="form-label fw-bold">确认新密码</label>
                                <input type="password" class="form-control" id="confirmPwd" name="confirmPwd" placeholder="请再次输入新密码" minlength="6" maxlength="20" required>
                            </div>
                            <div class="btn-group">
                                <button type="submit" class="btn btn-primary flex-grow-1">提交修改</button>
                                <button type="reset" class="btn btn-secondary flex-grow-1">重置表单</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- JS部分（完全复用教师端逻辑） -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
    <script>
        // 密码强度检测
        const newPwdInput = document.getElementById('newPwd');
        const strength1 = document.getElementById('strength1');
        const strength2 = document.getElementById('strength2');
        const strength3 = document.getElementById('strength3');

        newPwdInput.addEventListener('input', function() {
            const pwd = this.value;
            strength1.className = 'strength-item';
            strength2.className = 'strength-item';
            strength3.className = 'strength-item';

            if (pwd.length === 0) return;

            let strength = 0;
            if (pwd.length >= 6) strength++;
            if (pwd.match(/[0-9]/) && pwd.match(/[a-zA-Z]/)) strength++;
            if (pwd.length >= 10) strength++;

            if (strength >= 1) strength1.className = 'strength-item strength-weak';
            if (strength >= 2) strength2.className = 'strength-item strength-medium';
            if (strength >= 3) strength3.className = 'strength-item strength-strong';
        });

        document.querySelector('form').addEventListener('reset', function() {
            setTimeout(() => {
                strength1.className = 'strength-item';
                strength2.className = 'strength-item';
                strength3.className = 'strength-item';
            }, 0);
        });
    </script>
</body>
</html>