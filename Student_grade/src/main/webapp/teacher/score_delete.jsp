<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.ScoreDAO, dao.SubjectDAO, entity.Score, entity.Subject, java.util.List, java.util.ArrayList" %>
<%@ page import="entity.Teacher, dao.TeacherDAO" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>删除成绩 - 学生成绩管理系统</title>
    <!-- Favicon配置（和其他页面统一） -->
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- Bootstrap CSS（版本统一） -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- 外部样式（复用教师端通用样式） -->
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_teacher.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        /* 批量删除区域样式优化 */
        .batch-delete-card {
            margin-bottom: 20px;
            border: 1px solid #dee2e6;
            border-radius: 0.375rem;
        }
        .batch-delete-card .card-body {
            padding: 1.25rem;
        }
        /* 选择框样式 */
        .form-check-input {
            cursor: pointer;
        }
        /* 加载提示样式 */
        .loading-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(255,255,255,0.8);
            z-index: 9999;
            justify-content: center;
            align-items: center;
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
    %>

    <!-- 页眉（补全，和其他教师页面统一） -->
    <div class="header-bar">
        <div class="header-logo">
            <img src="../logo/logo.png" alt="成绩管理系统 Logo">
            <h1 class="header-title">学生成绩管理系统</h1>
        </div>
        <p class="header-welcome">欢迎 <span><%= teacher.gettName() %></span> 老师，祝您工作顺利！</p>
    </div>

    <!-- 加载遮罩层 -->
    <div class="loading-overlay" id="loadingOverlay">
        <div class="spinner-border text-primary" role="status">
            <span class="visually-hidden">处理中...</span>
        </div>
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
                        <a href="score_delete.jsp" class="nav-link menu-item active">删除成绩</a>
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
                            <i class="bi bi-box-arrow-right"></i>退出登录</a>
                    </li>
                </ul>
            </div>

            <!-- 右侧删除成绩（新增批量删除功能） -->
            <div class="col-md-10 p-4 bg-light">
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4 class="mb-0">删除学生成绩</h4>
                        <span class="text-muted">温馨提示：删除后数据不可恢复，请谨慎操作</span>
                    </div>
                    <div class="card-body">
                        <!-- 新增：批量删除区域 -->
                        <div class="batch-delete-card">
                            <div class="card-header bg-light">
                                <h5 class="mb-0"><i class="bi bi-clipboard2-x"></i> 批量删除</h5>
                            </div>
                            <div class="card-body">
                                <form id="batchDeleteForm" method="post" onsubmit="return confirmBatchDelete()">
                                    <div class="row g-3">
                                        <!-- 选择删除类型：按学号/按科目 -->
                                        <div class="col-md-4">
                                            <label class="form-label fw-bold">删除类型</label>
                                            <div class="d-flex gap-3">
                                                <div class="form-check">
                                                    <input class="form-check-input" type="radio" name="deleteType" id="deleteByStuId" value="stuId" checked>
                                                    <label class="form-check-label" for="deleteByStuId">
                                                        按学号
                                                    </label>
                                                </div>
                                                <div class="form-check">
                                                    <input class="form-check-input" type="radio" name="deleteType" id="deleteBySubId" value="subId">
                                                    <label class="form-check-label" for="deleteBySubId">
                                                        按科目
                                                    </label>
                                                </div>
                                            </div>
                                        </div>
                                        
                                        <!-- 学号输入框 -->
                                        <div class="col-md-4" id="stuIdInputGroup">
                                            <label for="stuId" class="form-label">学号</label>
                                            <input type="text" class="form-control" id="stuId" name="stuId" placeholder="请输入学生学号（如：2023001）">
                                        </div>
                                        
                                        <!-- 科目选择框（动态加载科目） -->
                                        <div class="col-md-4" id="subIdInputGroup" style="display: none;">
                                            <label for="subId" class="form-label">科目</label>
                                            <select class="form-select" id="subId" name="subId">
                                                <option value="">请选择科目</option>
                                                <%
                                                    // 加载所有科目
                                                    try {
                                                        SubjectDAO subDAO = new SubjectDAO();
                                                        List<Subject> subList = subDAO.getAllSubjects(); // 需确保SubjectDAO有该方法
                                                        for (Subject sub : subList) {
                                                %>
                                                            <option value="<%= sub.getSubId() %>"><%= sub.getSubName() %></option>
                                                <%
                                                        }
                                                    } catch (Exception e) {
                                                        e.printStackTrace();
                                                %>
                                                            <option value="">科目加载失败</option>
                                                <%
                                                    }
                                                %>
                                            </select>
                                        </div>
                                        
                                        <!-- 提交按钮 -->
                                        <div class="col-md-12 d-flex align-items-end">
                                            <button type="submit" class="btn btn-warning me-3">
                                                <i class="bi bi-trash3"></i> 执行批量删除
                                            </button>
                                            <button type="button" class="btn btn-secondary" onclick="resetBatchForm()">
                                                <i class="bi bi-arrow-counterclockwise"></i> 重置
                                            </button>
                                        </div>
                                    </div>
                                </form>
                            </div>
                        </div>

                        <!-- 表格响应式封装，适配小屏幕 -->
                        <div class="table-responsive">
                            <table class="table table-striped table-hover table-bordered">
                                <thead class="table-light">
                                    <tr>
                                        <th>成绩ID</th>
                                        <th>学号</th>
                                        <th>科目</th>
                                        <th>分数</th>
                                        <th>操作</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        // 异常捕获，避免查询失败导致页面崩溃
                                        try {
                                            ScoreDAO scoreDAO = new ScoreDAO();
                                            SubjectDAO subDAO = new SubjectDAO();
                                            List<Score> scoreList = scoreDAO.getAllScores();
                                            
                                            if (scoreList.isEmpty()) {
                                    %>
                                                <tr>
                                                    <td colspan="5" class="text-center text-muted py-3">暂无成绩数据</td>
                                                </tr>
                                    <%
                                            } else {
                                                for (Score score : scoreList) {
                                                    Subject sub = subDAO.getSubjectById(score.getSubId());
                                    %>
                                                    <tr>
                                                        <td><%= score.getScoreId() %></td>
                                                        <td><%= score.getsId() %></td>
                                                        <td><%= sub != null ? sub.getSubName() : "科目数据缺失" %></td>
                                                        <td><%= score.getScore() %></td>
                                                        <td>
                                                            <!-- 优化删除按钮：确认提示更友好，样式统一 -->
                                                            <a href="score_delete.jsp?scoreId=<%= score.getScoreId() %>" 
                                                               class="btn btn-sm btn-danger" 
                                                               onclick="return confirm('确定要删除【<%= score.getsId() %> - <%= sub != null ? sub.getSubName() : "未知科目" %>】的成绩吗？删除后不可恢复！')">
                                                                删除
                                                            </a>
                                                        </td>
                                                    </tr>
                                    <%
                                                }
                                            }
                                        } catch (Exception e) {
                                            e.printStackTrace();
                                    %>
                                            <tr>
                                                <td colspan="5" class="text-center text-danger py-3">数据加载失败，请刷新页面重试</td>
                                            </tr>
                                    <%
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>

                        <%
                            // 处理单条删除逻辑（原有逻辑保留）
                            String scoreIdStr = request.getParameter("scoreId");
                            if (scoreIdStr != null && !scoreIdStr.trim().isEmpty()) {
                                try {
                                    int scoreId = Integer.parseInt(scoreIdStr);
                                    ScoreDAO scoreDAO2 = new ScoreDAO();
                                    
                                    // 先校验成绩ID是否存在，避免删除不存在的数据
                                    Score checkScore = scoreDAO2.getScoreById(scoreId); // 需确保ScoreDAO有该方法
                                    if (checkScore == null) {
                                        out.print("<script>alert('删除失败！该成绩不存在');</script>");
                                    } else if (scoreDAO2.deleteScore(scoreId)) {
                            %>
                                        <script>
                                            alert('删除成功！【<%= checkScore.getsId() %>】的成绩已移除');
                                            window.location.href = 'score_delete.jsp';
                                        </script>
                            <%
                                    } else {
                                        out.print("<script>alert('删除失败！系统异常，请重试');</script>");
                                    }
                                } catch (NumberFormatException e) {
                                    out.print("<script>alert('删除失败！参数错误');</script>");
                                } catch (Exception e) {
                                    e.printStackTrace();
                                    out.print("<script>alert('删除失败！数据库异常，请联系管理员');</script>");
                                }
                            }

                            // 新增：处理批量删除逻辑
                            String deleteType = request.getParameter("deleteType");
                            String stuId = request.getParameter("stuId");
                            String subIdStr = request.getParameter("subId");
                            if (deleteType != null && !deleteType.trim().isEmpty()) {
                                ScoreDAO batchScoreDAO = new ScoreDAO();
                                int deleteCount = 0;
                                String deleteMsg = "";
                                try {
                                    if ("stuId".equals(deleteType)) {
                                        // 按学号删除
                                        if (stuId == null || stuId.trim().isEmpty()) {
                                            out.print("<script>alert('批量删除失败！请输入学号');</script>");
                                        } else {
                                            // 先查询该学号是否有成绩
                                            List<Score> stuScores = batchScoreDAO.getScoresByStuId(stuId); // 需新增该方法
                                            if (stuScores.isEmpty()) {
                                                out.print("<script>alert('批量删除失败！该学号暂无成绩数据');</script>");
                                            } else {
                                                deleteCount = batchScoreDAO.deleteScoresByStuId(stuId); // 需新增该方法
                                                deleteMsg = "学号【" + stuId + "】的" + deleteCount + "条成绩数据";
                                            }
                                        }
                                    } else if ("subId".equals(deleteType)) {
                                        // 按科目删除
                                        if (subIdStr == null || subIdStr.trim().isEmpty()) {
                                            out.print("<script>alert('批量删除失败！请选择科目');</script>");
                                        } else {
                                            int subId = Integer.parseInt(subIdStr);
                                            // 先查询该科目是否有成绩
                                            List<Score> subScores = batchScoreDAO.getScoresBySubId(subId); // 需新增该方法
                                            if (subScores.isEmpty()) {
                                                out.print("<script>alert('批量删除失败！该科目暂无成绩数据');</script>");
                                            } else {
                                                deleteCount = batchScoreDAO.deleteScoresBySubId(subId); // 需新增该方法
                                                // 获取科目名称
                                                SubjectDAO subDAO = new SubjectDAO();
                                                Subject sub = subDAO.getSubjectById(subId);
                                                String subName = sub != null ? sub.getSubName() : "未知科目";
                                                deleteMsg = "科目【" + subName + "】的" + deleteCount + "条成绩数据";
                                            }
                                        }
                                    }

                                    // 批量删除结果提示
                                    if (deleteCount > 0) {
                            %>
                                        <script>
                                            alert('批量删除成功！已删除<%= deleteMsg %>');
                                            window.location.href = 'score_delete.jsp';
                                        </script>
                            <%
                                    } else if (deleteCount == 0 && !deleteMsg.isEmpty()) {
                                        out.print("<script>alert('批量删除失败！系统异常，请重试');</script>");
                                    }
                                } catch (NumberFormatException e) {
                                    out.print("<script>alert('批量删除失败！参数错误');</script>");
                                } catch (Exception e) {
                                    e.printStackTrace();
                                    out.print("<script>alert('批量删除失败！数据库异常，请联系管理员');</script>");
                                }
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
    <script>
        // 切换删除类型：显示/隐藏对应输入框
        document.querySelectorAll('input[name="deleteType"]').forEach(radio => {
            radio.addEventListener('change', function() {
                const stuIdGroup = document.getElementById('stuIdInputGroup');
                const subIdGroup = document.getElementById('subIdInputGroup');
                
                if (this.value === 'stuId') {
                    stuIdGroup.style.display = 'block';
                    subIdGroup.style.display = 'none';
                } else if (this.value === 'subId') {
                    stuIdGroup.style.display = 'none';
                    subIdGroup.style.display = 'block';
                }
            });
        });

        // 批量删除确认提示
        function confirmBatchDelete() {
            const deleteType = document.querySelector('input[name="deleteType"]:checked').value;
            let confirmMsg = "";
            
            if (deleteType === 'stuId') {
                const stuId = document.getElementById('stuId').value.trim();
                if (!stuId) {
                    alert('请输入要删除的学号！');
                    return false;
                }
                confirmMsg = `确定要删除当前学号的所有成绩吗？删除后不可恢复！`;
            } else if (deleteType === 'subId') {
                const subSelect = document.getElementById('subId');
                const subId = subSelect.value;
                const subName = subSelect.options[subSelect.selectedIndex].text;
                
                if (!subId) {
                    alert('请选择要删除的科目！');
                    return false;
                }
                confirmMsg = `确定要删除当前科目的所有成绩吗？删除后不可恢复！`;
            }
            
            // 显示加载遮罩
            document.getElementById('loadingOverlay').style.display = 'flex';
            return confirm(confirmMsg);
        }

        // 重置批量删除表单
        function resetBatchForm() {
            document.getElementById('batchDeleteForm').reset();
            // 重置输入框显示状态
            document.getElementById('stuIdInputGroup').style.display = 'block';
            document.getElementById('subIdInputGroup').style.display = 'none';
            // 选中默认的按学号
            document.getElementById('deleteByStuId').checked = true;
        }

        // 页面加载完成后隐藏加载遮罩（防止异常显示）
        window.onload = function() {
            document.getElementById('loadingOverlay').style.display = 'none';
        };
    </script>
</body>
</html>