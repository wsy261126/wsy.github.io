<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page import="entity.Teacher,dao.TeacherDAO" %>
<html>
<head>
    <title>成绩疑问管理</title>
    <!-- Favicon配置（路径正确） -->
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- 1. 引入Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- 2. 引入外部style.css（核心：样式抽离到这里） -->
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_teacher.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        /* 回复弹窗样式 */
        .reply-modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 9999;
            justify-content: center;
            align-items: center;
        }
        .reply-modal-content {
            background: white;
            padding: 2rem;
            border-radius: 0.5rem;
            width: 90%;
            max-width: 600px;
        }
        /* 已回复状态样式 */
        .replied-tag {
            color: #198754;
            font-weight: 600;
        }
        .unreplied-tag {
            color: #dc3545;
            font-weight: 600;
        }
    </style>
</head>
<body>
<%
    String tId = (String) session.getAttribute("teacherId");
    if (tId == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    TeacherDAO teacherDAO = new TeacherDAO();
    Teacher teacher = teacherDAO.getTeacherById(tId);
    
    // 处理回复提交
    String replyContent = request.getParameter("replyContent");
    String qIdStr = request.getParameter("qId");
    if (replyContent != null && qIdStr != null && !replyContent.trim().isEmpty()) {
        String url = "jdbc:mysql://localhost:3306/score_management?useUnicode=true&characterEncoding=UTF-8&useSSL=false&serverTimezone=Asia/Shanghai";
        String user = "root";
        String password = "123456";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, user, password);
            // 更新回复内容和回复时间、回复教师ID
            String sql = "UPDATE score_question SET reply_content = ?, reply_time = NOW(), reply_t_id = ?, is_replied = 1 WHERE q_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, replyContent.trim());
            pstmt.setString(2, tId);
            pstmt.setInt(3, Integer.parseInt(qIdStr));
            pstmt.executeUpdate();
            // 刷新页面
            response.sendRedirect(request.getRequestURI());
        } catch (Exception e) {
            e.printStackTrace();
            out.print("<script>alert('回复提交失败：" + e.getMessage() + "');</script>");
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }

    // ========== 关键修复1：提前定义questionList变量 ==========
    List<Object[]> questionList = new ArrayList<>();
    // 数据库连接参数（替换为你的实际配置）
    String url = "jdbc:mysql://localhost:3306/score_management?useUnicode=true&characterEncoding=UTF-8&useSSL=false&serverTimezone=Asia/Shanghai";
    String user = "root";
    String password = "123456"; // 你的数据库密码
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        // 加载驱动（MySQL 8.0+ 可省略，但保留更兼容）
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, user, password);

        // 查询疑问及关联的学生、科目信息（含回复状态）
        String sql = "SELECT " +
                    "q.q_id, q.s_id, q.sub_id, q.question, q.create_time, " +
                    "q.reply_content, q.reply_time, q.is_replied, q.reply_t_id, " +
                    "s.s_name, sub.sub_name, t.t_name " +
                    "FROM score_question q " +
                    "JOIN student s ON q.s_id = s.s_id " +
                    "JOIN subject sub ON q.sub_id = sub.sub_id " +
                    "LEFT JOIN teacher t ON q.reply_t_id = t.t_id " +
                    "ORDER BY q.is_replied ASC, q.create_time DESC";
        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();

        // 存储查询结果
        while (rs.next()) {
            Object[] q = {
                rs.getInt("q_id"),
                rs.getString("s_id"),
                rs.getString("s_name"),
                rs.getInt("sub_id"),
                rs.getString("sub_name"),
                rs.getString("question"),
                rs.getTimestamp("create_time"),
                rs.getString("reply_content"),
                rs.getTimestamp("reply_time"),
                rs.getInt("is_replied"),
                rs.getString("t_name")
            };
            questionList.add(q);
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        // 关闭资源
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>

<!-- 页眉（样式已移到style.css） -->
<div class="header-bar">
    <div class="header-logo">
        <img src="../logo/logo.png" alt="成绩管理系统 Logo">
        <h1 class="header-title">学生成绩管理系统</h1>
    </div>
    <p class="header-welcome">欢迎 <span><%= teacher.gettName() %></span> 老师，祝您工作顺利！</p>
</div>

<div class="container-fluid">
    <div class="row" style="height: 100%;"> <!-- 行高100%，铺满容器 -->
        <!-- 侧边菜单（样式已移到style.css） -->
        <div class="col-md-2 bg-dark text-white p-0">
            <div class="bg-primary text-center">
                <h5>教师功能菜单</h5>
            </div>
            <ul class="nav flex-column p-0" style="flex: 1;"> <!-- flex:1 铺满剩余高度 -->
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
                    <a href="score_rank.jsp" class="nav-link menu-item">成绩排名</a>
                </li>
                <li class="nav-item">
                    <a href="questions.jsp" class="nav-link menu-item active">成绩疑问</a>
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

        <!-- 主内容区（样式已移到style.css） -->
        <div class="col-md-10 p-4">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h5>学生成绩疑问列表</h5>
                    <!-- ========== 现在变量已定义，此处引用不再报错 ========== -->
                    <span class="text-muted">共 <span id="questionCount"><%= questionList.size() %></span> 条疑问</span>
                </div>
                <div class="card-body">
                    <div class="table-responsive"> <!-- 适配小屏幕，表格横向滚动 -->
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>序号</th>
                                    <th>学生姓名（学号）</th>
                                    <th>涉及科目</th>
                                    <th>疑问内容</th>
                                    <th>提交时间</th>
                                    <th>状态</th>
                                    <th>操作</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    // 展示数据
                                    if (questionList.isEmpty()) {
                                %>
                                    <tr>
                                        <td colspan="7" class="text-center text-muted py-3">暂无学生提交的成绩疑问</td>
                                    </tr>
                                <% } else {
                                    for (int i = 0; i < questionList.size(); i++) {
                                        Object[] q = questionList.get(i);
                                        int qId = (int)q[0];
                                        int isReplied = (int)q[9];
                                %>
                                    <tr>
                                        <td><%= i + 1 %></td>
                                        <td><%= q[2] %>（<%= q[1] %>）</td> <!-- 学生姓名(学号) -->
                                        <td><%= q[4] %></td> <!-- 科目名称 -->
                                        <td>
                                            <%= q[5] %>
                                            <% if (isReplied == 1) { %>
                                                <div class="mt-2 p-2 bg-light rounded">
                                                    <small class="text-muted">教师回复：</small>
                                                    <p class="mb-1"><%= q[7] %></p>
                                                    <small class="text-muted">回复时间：<%= q[8] %> 回复人：<%= q[10] %></small>
                                                </div>
                                            <% } %>
                                        </td> <!-- 疑问内容 + 回复（如有） -->
                                        <td><%= q[6] %></td> <!-- 提交时间 -->
                                        <td>
                                            <% if (isReplied == 1) { %>
                                                <span class="replied-tag"><i class="bi bi-check-circle"></i> 已回复</span>
                                            <% } else { %>
                                                <span class="unreplied-tag"><i class="bi bi-exclamation-circle"></i> 未回复</span>
                                            <% } %>
                                        </td>
                                        <td>
                                            <% if (isReplied == 0) { %>
                                                <!-- 回复按钮（打开弹窗） -->
                                                <button class="btn btn-sm btn-primary" onclick="openReplyModal(<%= qId %>)">
                                                    <i class="bi bi-reply"></i> 回复
                                                </button>
                                            <% } else { %>
                                                <!-- 已回复则显示查看按钮 -->
                                                <button class="btn btn-sm btn-secondary" onclick="openReplyModal(<%= qId %>)">
                                                    <i class="bi bi-eye"></i> 查看回复
                                                </button>
                                            <% } %>
                                        </td>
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
        </div>
    </div>
</div>

<!-- 回复弹窗 -->
<div class="reply-modal" id="replyModal">
    <div class="reply-modal-content">
        <h5 class="mb-3" id="modalTitle">回复成绩疑问</h5>
        <form id="replyForm" method="post">
            <input type="hidden" name="qId" id="qIdInput">
            <div class="mb-3">
                <label class="form-label">回复内容</label>
                <textarea class="form-control" name="replyContent" id="replyContentInput" rows="4" placeholder="请输入回复内容..." required></textarea>
            </div>
            <div class="d-flex justify-content-end gap-2">
                <button type="button" class="btn btn-secondary" onclick="closeReplyModal()">取消</button>
                <button type="submit" class="btn btn-primary">提交回复</button>
            </div>
        </form>
    </div>
</div>

<!-- 引入Bootstrap JS（版本统一） -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // 打开回复弹窗
    function openReplyModal(qId) {
        document.getElementById("qIdInput").value = qId;
        document.getElementById("replyModal").style.display = "flex";
        // 清空回复框
        document.getElementById("replyContentInput").value = "";
    }

    // 关闭回复弹窗
    function closeReplyModal() {
        document.getElementById("replyModal").style.display = "none";
    }

    // 点击弹窗外部关闭
    window.onclick = function(event) {
        const modal = document.getElementById("replyModal");
        if (event.target === modal) {
            closeReplyModal();
        }
    }

    // ========== 关键修复2：简化JS中的变量引用（可选，避免二次判断） ==========
    document.getElementById("questionCount").textContent = <%= questionList.size() %>;
</script>
</body>
</html>