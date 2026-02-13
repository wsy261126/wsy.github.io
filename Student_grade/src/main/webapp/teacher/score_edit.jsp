<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.ScoreDAO, dao.SubjectDAO, entity.Score, entity.Subject, java.util.List" %>
<%@ page import="dao.StudentDAO, entity.Student" %>
<%@ page import="entity.Teacher, dao.TeacherDAO" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>修改成绩 - 学生成绩管理系统</title>
    <!-- Favicon配置（和其他页面统一） -->
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- Bootstrap CSS（版本统一） -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- 外部样式（复用教师端通用样式） -->
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_teacher.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        /* 补充模态框样式优化 */
        .modal-sm {
            max-width: 400px;
        }
        .modal-header {
            border-bottom: none;
        }
        .modal-footer {
            border-top: none;
        }
        /* 搜索框样式优化（核心修复） */
        .search-container {
            max-width: 600px;
            margin: 0 0 20px 0;
            padding: 15px;
            background-color: #f8f9fa;
            border-radius: 8px;
            border: 1px solid #e9ecef;
        }
        .search-input-group {
            display: flex;
            gap: 10px;
            align-items: stretch; /* 按钮和输入框高度一致 */
        }
        .search-input-group .form-control {
            flex: 1; /* 输入框占满剩余宽度 */
            height: 40px;
            border-radius: 6px;
            border: 1px solid #ced4da;
        }
        .search-input-group .btn {
            width: 100px;
            height: 40px;
            border-radius: 6px;
            font-size: 14px;
            font-weight: 500;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 5px; /* 图标和文字间距 */
        }
        .search-tip {
            margin-top: 8px;
            font-size: 13px;
            color: #6c757d;
            padding-left: 5px;
        }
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
        if (teacher == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        // 2. 获取搜索学号参数
        String searchSId = request.getParameter("searchSId");
        // 处理搜索框空值（去空格）
        searchSId = (searchSId != null && !searchSId.trim().isEmpty()) ? searchSId.trim() : "";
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
        <div class="row" style="height: calc(100vh - 80px);">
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
                        <a href="score_edit.jsp" class="nav-link menu-item active">修改成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="score_delete.jsp" class="nav-link menu-item">删除成绩</a>
                    </li>
                    <li class="nav-item">
                        <a href="score_rank.jsp" class="nav-link menu-item">成绩排名</a>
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
                            <i class="bi bi-box-arrow-right"></i>退出登录
                        </a>
                    </li>
                </ul>
            </div>

            <!-- 右侧修改成绩（优化搜索按钮样式） -->
            <div class="col-md-10 p-4 bg-light overflow-auto">
                <div class="card shadow-sm">
                    <div class="card-header d-flex justify-content-between align-items-center bg-light border-bottom">
                        <h4 class="mb-0 text-primary">修改学生成绩</h4>
                        <span class="text-muted">支持修改0-100之间的整数分数</span>
                    </div>
                    <div class="card-body">
                        <!-- 优化：搜索区域样式重构 -->
                        <div class="search-container">
                            <form action="score_edit.jsp" method="get" class="search-input-group">
                                <input type="text" name="searchSId" class="form-control" 
                                       placeholder="请输入学生学号搜索（如：2024312100）" value="<%= searchSId %>">
                                <button type="submit" class="btn btn-primary">
                                    <i class="bi bi-search"></i> 搜索
                                </button>
                                <button type="button" class="btn btn-outline-secondary" onclick="clearSearch()">
                                    <i class="bi bi-x"></i> 清空
                                </button>
                            </form>
                            <%
                                // 搜索提示
                                if (!searchSId.isEmpty()) {
                                    StudentDAO studentDAO = new StudentDAO();
                                    Student student = studentDAO.getStudentById(searchSId);
                                    String studentName = student != null ? student.getsName() : "未知学生";
                            %>
                                    <div class="search-tip">
                                        🔍 正在查看：<span class="text-primary fw-bold"><%= studentName %>（<%= searchSId %>）</span> 的成绩
                                    </div>
                            <%
                                }
                            %>
                        </div>

                        <!-- 表格响应式封装，适配小屏幕 -->
                        <div class="table-responsive">
                            <table class="table table-striped table-hover table-bordered align-middle">
                                <thead class="table-primary text-white">
                                    <tr>
                                        <th width="10%">成绩ID</th>
                                        <th width="15%">学号</th>
                                        <th width="15%">学生姓名</th>
                                        <th width="15%">科目</th>
                                        <th width="15%">当前分数</th>
                                        <th width="30%">操作</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        // 异常捕获，避免查询失败导致页面崩溃
                                        try {
                                            ScoreDAO scoreDAO = new ScoreDAO();
                                            SubjectDAO subDAO = new SubjectDAO();
                                            StudentDAO studentDAO = new StudentDAO(); // 初始化学生DAO
                                            List<Score> scoreList = null;

                                            // 3. 根据搜索条件查询成绩
                                            if (!searchSId.isEmpty()) {
                                                // 搜索学号：只显示该学生的成绩
                                                scoreList = scoreDAO.getScoreByStudentId(searchSId);
                                            } else {
                                                // 无搜索：显示所有成绩
                                                scoreList = scoreDAO.getAllScores();
                                            }
                                            
                                            if (scoreList == null || scoreList.isEmpty()) {
                                                String emptyTip = searchSId.isEmpty() ? "暂无成绩数据" : "该学生暂无成绩数据";
                                    %>
                                                <tr>
                                                    <td colspan="6" class="text-center text-muted py-3"><%= emptyTip %></td>
                                                </tr>
                                    <%
                                            } else {
                                                // 循环遍历成绩列表
                                                for (Score score : scoreList) {
                                                    Subject sub = subDAO.getSubjectById(score.getSubId());
                                                    // 根据学号查询学生姓名
                                                    Student student = studentDAO.getStudentById(score.getsId());
                                                    String studentName = student != null ? student.getsName() : "未知学生";
                                    %>
                                                    <tr>
                                                        <td><%= score.getScoreId() %></td>
                                                        <td><%= score.getsId() %></td>
                                                        <td><%= studentName %></td>
                                                        <td><%= sub != null ? sub.getSubName() : "科目数据缺失" %></td>
                                                        <td><%= score.getScore() %></td>
                                                        <td>
                                                            <!-- 优化修改按钮样式，保持统一 -->
                                                            <button type="button" class="btn btn-sm btn-primary shadow-sm" 
                                                                    data-bs-toggle="modal" 
                                                                    data-bs-target="#editModal<%= score.getScoreId() %>">
                                                                <i class="bi bi-pencil-square me-1"></i>修改
                                                            </button>

                                                            <!-- 模态框（标题显示学生姓名+学号+科目） -->
                                                            <div class="modal fade" id="editModal<%= score.getScoreId() %>" tabindex="-1" 
                                                                 aria-labelledby="editModalLabel<%= score.getScoreId() %>" aria-hidden="true">
                                                                <div class="modal-dialog modal-sm">
                                                                    <div class="modal-content shadow-sm">
                                                                        <div class="modal-header bg-primary text-white">
                                                                            <h5 class="modal-title" id="editModalLabel<%= score.getScoreId() %>">
                                                                                修改 <%= studentName %>（<%= score.getsId() %>）<%= sub != null ? sub.getSubName() : "未知科目" %> 分数
                                                                            </h5>
                                                                            <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                                                                        </div>
                                                                        <form action="score_edit.jsp" method="post">
                                                                            <!-- 保留搜索条件，修改后返回搜索结果 -->
                                                                            <input type="hidden" name="searchSId" value="<%= searchSId %>">
                                                                            <div class="modal-body p-4">
                                                                                <input type="hidden" name="scoreId" value="<%= score.getScoreId() %>">
                                                                                <div class="mb-3">
                                                                                    <label class="form-label fw-bold text-secondary">当前分数</label>
                                                                                    <input type="number" class="form-control" value="<%= score.getScore() %>" disabled readonly>
                                                                                </div>
                                                                                <div class="mb-3">
                                                                                    <label class="form-label fw-bold text-secondary">新分数</label>
                                                                                    <input type="number" class="form-control" name="newScore" 
                                                                                           value="<%= score.getScore() %>" min="0" max="100" 
                                                                                           placeholder="请输入0-100之间的整数" required>
                                                                                </div>
                                                                            </div>
                                                                            <div class="modal-footer border-top-0 p-3">
                                                                                <button type="button" class="btn btn-secondary shadow-sm" data-bs-dismiss="modal">取消</button>
                                                                                <button type="submit" class="btn btn-primary shadow-sm">保存修改</button>
                                                                            </div>
                                                                        </form>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </td>
                                                    </tr>
                                    <%
                                                }
                                            }
                                        } catch (Exception e) {
                                            e.printStackTrace();
                                    %>
                                            <tr>
                                                <td colspan="6" class="text-center text-danger py-3">数据加载失败，请刷新页面重试</td>
                                            </tr>
                                    <%
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>

                        <%
                            // 处理修改逻辑（保留搜索条件，优化提示）
                            String scoreIdStr = request.getParameter("scoreId");
                            String newScoreStr = request.getParameter("newScore");
                            if (scoreIdStr != null && newScoreStr != null 
                                && !scoreIdStr.trim().isEmpty() && !newScoreStr.trim().isEmpty()) {
                                try {
                                    int scoreId = Integer.parseInt(scoreIdStr);
                                    int newScore = Integer.parseInt(newScoreStr);
                                    
                                    // 校验分数范围
                                    if (newScore < 0 || newScore > 100) {
                            %>
                                        <script>alert('修改失败！分数必须是0-100之间的整数');</script>
                            <%
                                    } else {
                                        ScoreDAO scoreDAO = new ScoreDAO();
                                        // 先校验成绩ID是否存在
                                        Score checkScore = scoreDAO.getScoreById(scoreId); 
                                        if (checkScore == null) {
                            %>
                                            <script>alert('修改失败！该成绩不存在');</script>
                            <%
                                        } else {
                                            // 执行成绩更新
                                            boolean updateResult = scoreDAO.updateScore(scoreId, newScore);
                                            if (updateResult) {
                                                // 查询学生姓名用于提示
                                                StudentDAO studentDAO = new StudentDAO();
                                                Student student = studentDAO.getStudentById(checkScore.getsId());
                                                String studentName = student != null ? student.getsName() : "该学生";
                                                // 拼接跳转URL，保留搜索条件
                                                String redirectUrl = "score_edit.jsp";
                                                if (!searchSId.isEmpty()) {
                                                    redirectUrl += "?searchSId=" + searchSId;
                                                }
                            %>
                                                <script>
                                                    alert('修改成功！<%= studentName %>（<%= checkScore.getsId() %>）的成绩已更新为<%= newScore %>分');
                                                    window.location.href = '<%= redirectUrl %>';
                                                </script>
                            <%
                                            } else {
                            %>
                                                <script>alert('修改失败！系统异常，请重试');</script>
                            <%
                                            }
                                        }
                                    }
                                } catch (NumberFormatException e) {
                            %>
                                    <script>alert('修改失败！请输入有效的数字分数');</script>
                            <%
                                } catch (Exception e) {
                                    e.printStackTrace();
                            %>
                                    <script>alert('修改失败！数据库异常，请联系管理员');</script>
                            <%
                                }
                            }
                        %>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 清空搜索JS -->
    <script>
        // 清空搜索框并刷新页面
        function clearSearch() {
            window.location.href = 'score_edit.jsp';
        }
    </script>
    <!-- Bootstrap JS（版本统一） -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>