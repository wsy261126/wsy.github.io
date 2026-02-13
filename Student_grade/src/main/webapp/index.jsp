<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.TeacherDAO, dao.StudentDAO" %>
<%-- 退出登录页面（如logout.jsp，或在index.jsp开头添加） --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>学生成绩管理系统 - 登录</title>
    <link rel="icon" type="image/png" sizes="96x96" href="logo/favicon-96x96.png">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        /* 全局样式重置与基础设置 */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', 'Microsoft YaHei', sans-serif;
        }

        /* 页面背景：渐变+背景图片+轻微噪点纹理 */
        body {
            /* 背景图片 + 渐变叠加，调整透明度让图片更柔和 */
            background: 
                linear-gradient(135deg, rgba(245, 247, 250, 0.95), rgba(228, 234, 245, 0.95)),
                url("https://picsum.photos/id/1076/1920/1080") center/cover no-repeat fixed;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            position: relative;
        }

        /* 背景装饰元素（增加层次感） */
        body::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: url("data:image/svg+xml,%3Csvg width='60' height='60' viewBox='0 0 60 60' xmlns='http://www.w3.org/2000/svg'%3E%3Cg fill='none' fill-rule='evenodd'%3E%3Cg fill='%239C92AC' fill-opacity='0.05'%3E%3Cpath d='M36 34v-4h-2v4h-4v2h4v4h2v-4h4v-2h-4zm0-30V0h-2v4h-4v2h4v4h2V6h4V4h-4zM6 34v-4H4v4H0v2h4v4h2v-4h4v-2H6zM6 4V0H4v4H0v2h4v4h2V6h4V4H6z'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E");
            opacity: 0.5;
            pointer-events: none;
        }

        /* Logo 图标样式 - 放在背景蒙版上层 */
        /* Logo 图标样式 - 最优版（圆形+阴影+悬浮效果） */
        .page-logo {
            position: absolute;
            top: 30px;
            left: 30px;
            width: 80px;
            height: 80px;
            z-index: 0;
            opacity: 0.85;
            transition: all 0.3s ease;
            border-radius: 50%;
            box-shadow: 0 4px 15px rgba(22, 93, 255, 0.12);
            border: 2px solid rgba(255, 255, 255, 0.9);
            overflow: hidden;
        }
        
        .page-logo:hover {
            opacity: 1;
            transform: scale(1.08);
            box-shadow: 0 6px 20px rgba(22, 93, 255, 0.18);
        }
        
        .page-logo img {
            width: 100%;
            height: 100%;
            object-fit: cover; /* 适配圆形裁剪 */
        }

        /* 登录卡片：更圆润+精致阴影+悬浮效果 */
        .login-card {
            width: 100%;
            max-width: 450px;
            background: rgba(255, 255, 255, 0.98);
            border-radius: 16px;
            box-shadow: 0 10px 40px rgba(56, 125, 255, 0.15);
            overflow: hidden;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            position: relative;
            z-index: 1; /* 高于 Logo */
            backdrop-filter: blur(8px);
            border: 1px solid rgba(255, 255, 255, 0.8);
        }

        /* 卡片悬浮效果 */
        .login-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 45px rgba(56, 125, 255, 0.2);
        }

        /* 卡片头部：高端蓝色渐变+细微光影 */
        .card-header {
            background: linear-gradient(135deg, #165DFF 0%, #0F48CC 100%);
            color: #ffffff;
            padding: 20px 0;
            text-align: center;
            font-size: 22px;
            font-weight: 600;
            position: relative;
            letter-spacing: 0.8px;
            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        /* 头部装饰线条 */
        .card-header::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 4px;
            background: linear-gradient(90deg, rgba(255,255,255,0.1) 0%, rgba(255,255,255,0.3) 50%, rgba(255,255,255,0.1) 100%);
        }

        /* 卡片内容区：更舒适的内边距 */
        .card-body {
            padding: 35px 30px;
        }

        /* 表单元素间距优化 */
        .form-group {
            margin-bottom: 22px;
        }

        /* 标签样式：更精致的排版 */
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #2d3748;
            font-size: 15px;
            font-weight: 500;
            letter-spacing: 0.3px;
            line-height: 1.4;
        }

        /* 登录角色容器：美化布局和样式 */
        .role-container {
            background: #f8fafc;
            border-radius: 12px;
            padding: 16px 20px;
            border: 1px solid #e2e8f0;
            margin-bottom: 8px;
        }
        
        .role-container .title {
            color: #4a5568;
            font-size: 15px;
            font-weight: 600;
            margin-bottom: 12px;
            letter-spacing: 0.4px;
        }

        /* 单选按钮区域：美化自定义单选按钮 */
        .role-group {
            display: flex;
            align-items: center;
            gap: 25px;
            flex-wrap: wrap;
        }
        
        .role-option {
            display: flex;
            align-items: center;
            cursor: pointer;
            position: relative;
            padding-left: 28px;
            height: 24px;
            line-height: 24px;
            color: #4a5568;
            font-size: 14px;
            font-weight: 500;
            transition: color 0.2s ease;
        }
        
        /* 隐藏原生单选按钮 */
        .role-option input {
            position: absolute;
            opacity: 0;
            cursor: pointer;
        }
        
        /* 自定义单选按钮样式 */
        .role-option .custom-radio {
            position: absolute;
            left: 0;
            top: 0;
            width: 20px;
            height: 20px;
            border-radius: 50%;
            border: 2px solid #cbd5e0;
            background: #ffffff;
            transition: all 0.2s ease;
        }
        
        /* 选中状态样式 - 匹配蓝色主调 */
        .role-option input:checked + .custom-radio {
            border-color: #165DFF;
            background: #165DFF;
        }
        
        /* 选中状态内部圆点 */
        .role-option input:checked + .custom-radio::after {
            content: '';
            position: absolute;
            top: 50%;
            left: 50%;
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: #ffffff;
            transform: translate(-50%, -50%);
        }
        
        /* 悬停效果 */
        .role-option:hover {
            color: #165DFF;
        }
        
        .role-option:hover .custom-radio {
            border-color: #94a3b8;
        }

        /* 输入框样式：更现代的设计+流畅过渡 */
        .form-control {
            width: 100%;
            padding: 12px 16px;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            background-color: #f8fafc;
            font-size: 14px;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            color: #2d3748;
            letter-spacing: 0.2px;
        }
        
        .form-control::placeholder {
            color: #a0aec0;
            font-size: 13px;
            letter-spacing: 0.1px;
        }
        
        .form-control:focus {
            border-color: #165DFF;
            background-color: #ffffff;
            box-shadow: 0 0 0 4px rgba(22, 93, 255, 0.1);
            outline: none;
            transform: translateY(-1px);
        }

        /* 登录按钮：高端蓝色渐变 */
        .login-btn {
            width: 100%;
            padding: 14px 0;
            background: linear-gradient(90deg, #165DFF 0%, #0F48CC 100%);
            color: #ffffff;
            border: none;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.25s ease;
            margin-top: 10px;
            letter-spacing: 0.3px;
            box-shadow: 0 4px 12px rgba(22, 93, 255, 0.2);
            text-shadow: 0 1px 2px rgba(0, 0, 0, 0.1);
        }
        
        .login-btn:hover {
            background: linear-gradient(90deg, #296EFF 0%, #165DFF 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 18px rgba(22, 93, 255, 0.25);
        }
        
        .login-btn:active {
            transform: translateY(0);
            box-shadow: 0 2px 8px rgba(22, 93, 255, 0.2);
            opacity: 0.98;
        }

        /* 响应式适配：小屏幕隐藏 Logo，避免遮挡 */
        @media (max-width: 768px) {
            .page-logo {
                display: none;
            }
        }
        
        @media (max-width: 480px) {
            .login-card {
                border-radius: 12px;
            }
            
            .card-body {
                padding: 25px 20px;
            }
            
            .form-control {
                padding: 10px 14px;
            }
            
            .login-btn {
                padding: 12px 0;
                font-size: 15px;
            }
            
            .role-group {
                gap: 20px;
            }
        }
    </style>
</head>
<body>
    <!-- Logo 图标容器 - 放在背景上层 -->
    <div class="page-logo">
        <!-- 替换 src 为你的 Logo 图片链接 -->
        <img src="logo/logo.png" alt="学生成绩管理系统 Logo">
    </div>

    <!-- 登录卡片 -->
    <div class="login-card">
        <!-- 标题栏 -->
        <div class="card-header">
            学生成绩管理系统
        </div>
        <!-- 表单内容 -->
        <div class="card-body">
            <form action="" method="post">
                <!-- 登录角色容器 -->
                <div class="form-group">
                    <div class="role-container">
                        <div class="title">选择身份</div>
                        <div class="role-group">
                            <label class="role-option">
                                <input type="radio" name="role" id="teacher" value="teacher" checked>
                                <span class="custom-radio"></span>
                                教师
                            </label>
                            <label class="role-option">
                                <input type="radio" name="role" id="student" value="student">
                                <span class="custom-radio"></span>
                                学生
                            </label>
                        </div>
                    </div>
                </div>

                <!-- 教师编号/学生学号 -->
                <div class="form-group">
                    <label id="idLabel">教师编号</label>
                    <input type="text" class="form-control" id="id" name="id" required placeholder="请输入教师编号">
                </div>

                <!-- 密码 -->
                <div class="form-group">
                    <label>密码</label>
                    <input type="password" class="form-control" id="password" name="password" required placeholder="请输入密码(初始密码为123456)">
                </div>

                <!-- 登录按钮 -->
                <button type="submit" class="login-btn">登录</button>
            </form>
        </div>
    </div>

    <script>
        // 切换角色时修改编号标签和占位符
        document.querySelectorAll('input[name="role"]').forEach(radio => {
            radio.addEventListener('change', function() {
                const idLabel = document.getElementById('idLabel');
                const idInput = document.getElementById('id');
                
                if (this.value === 'teacher') {
                    idLabel.textContent = '教师编号';
                    idInput.placeholder = '请输入教师编号';
                } else {
                    idLabel.textContent = '学生学号';
                    idInput.placeholder = '请输入学生学号';
                }
            });
        });
    </script>
    <%
        // 登录逻辑保留
        request.setCharacterEncoding("UTF-8");
        String role = request.getParameter("role");
        String id = request.getParameter("id");
        String password = request.getParameter("password");
        
        if (role != null && id != null && password != null) {
            boolean loginSuccess = false;
            if ("teacher".equals(role)) {
                TeacherDAO teacherDAO = new TeacherDAO();
                loginSuccess = teacherDAO.checkLogin(id, password);
                if (loginSuccess) {
                    session.setAttribute("teacherId", id);
                    response.sendRedirect("teacher/teacher_index.jsp");
                }
            } else if ("student".equals(role)) {
                StudentDAO studentDAO = new StudentDAO();
                loginSuccess = studentDAO.checkLogin(id, password);
                if (loginSuccess) {
                    session.setAttribute("studentId", id);
                    response.sendRedirect("student/student_index.jsp");
                }
            }
            
            if (!loginSuccess) {
                out.print("<script>alert('账号或密码错误！');</script>");
            }
        }
    %>
</body>
</html>