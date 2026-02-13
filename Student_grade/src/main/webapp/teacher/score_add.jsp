<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.ScoreDAO, dao.SubjectDAO, dao.StudentDAO, entity.Score, entity.Subject, entity.Student, java.util.List, java.util.ArrayList" %>
<%@ page import="entity.Teacher, dao.TeacherDAO" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>添加成绩 - 学生成绩管理系统</title>
    <!-- Favicon配置（和其他页面统一） -->
    <link rel="icon" type="image/png" sizes="96x96" href="../logo/favicon-96x96.png">
    <!-- Bootstrap CSS（版本统一） -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- 外部样式（复用教师端通用样式） -->
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="../css/style_teacher.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        /* 批量添加区域样式 */
        .batch-add-card {
            margin-bottom: 20px;
            border: 1px solid #dee2e6;
            border-radius: 0.375rem;
        }
        /* 批量输入框样式 */
        #batchScoreText {
            min-height: 150px;
            font-family: monospace;
        }
        /* 提示文本样式 */
        .tip-text {
            font-size: 0.875rem;
            color: #6c757d;
            margin-top: 0.5rem;
        }
        /* 加载遮罩 */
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
        /* 批量结果提示 */
        .batch-result {
            margin-top: 1rem;
            padding: 1rem;
            border-radius: 0.375rem;
            display: none;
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
                        <a href="score_add.jsp" class="nav-link menu-item active">添加成绩</a>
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

            <!-- 右侧添加成绩（新增批量添加功能） -->
            <div class="col-md-10 p-4 bg-light">
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4>添加学生成绩</h4>
                        <span class="text-muted">支持单条添加/批量添加，重复数据可选择覆盖</span>
                    </div>
                    <div class="card-body">
                        <!-- 批量添加区域 -->
                        <div class="batch-add-card">
                            <div class="card-header bg-light">
                                <h5 class="mb-0"><i class="bi bi-clipboard-plus"></i> 批量添加成绩</h5>
                            </div>
                            <div class="card-body">
                                <form id="batchScoreForm" method="post" onsubmit="return submitBatchScore()">
                                    <input type="hidden" name="batchAdd" value="true">
                                    <div class="row g-3">
                                        <!-- 批量输入区域 -->
                                        <div class="col-md-12">
                                            <label class="form-label fw-bold">批量成绩数据</label>
                                            <textarea class="form-control" id="batchScoreText" name="batchScoreText" 
                                                      placeholder="格式要求：每行一条数据，字段用英文逗号分隔（学号,科目ID,分数）
示例：
240312100,1,95
240312101,1,88
240312102,2,92
注意：分数必须是0-100之间的整数，科目ID可在下方科目列表查看"></textarea>
                                            <div class="tip-text">
                                                <strong>格式说明：</strong>每行一条，字段为【学号,科目ID,分数】，请勿包含空格；
                                                <strong>覆盖规则：</strong>若学号+科目已存在成绩，将自动覆盖原有分数
                                            </div>
                                        </div>
                                        
                                        <!-- 科目列表提示 -->
                                        <div class="col-md-12">
                                            <label class="form-label fw-bold">科目ID对照表</label>
                                            <div class="border p-2 rounded bg-white">
                                                <%
                                                    // 显示科目ID和名称对照表
                                                    try {
                                                        SubjectDAO subDAO = new SubjectDAO();
                                                        List<Subject> subList = subDAO.getAllSubjects();
                                                        if (subList.isEmpty()) {
                                                %>
                                                            <span class="text-muted">暂无科目数据</span>
                                                <%
                                                        } else {
                                                            for (Subject sub : subList) {
                                                                out.print(sub.getSubId() + " : " + sub.getSubName() + "　");
                                                            }
                                                        }
                                                    } catch (Exception e) {
                                                        e.printStackTrace();
                                                %>
                                                        <span class="text-danger">科目数据加载失败</span>
                                                <%
                                                    }
                                                %>
                                            </div>
                                        </div>
                                        
                                        <!-- 批量操作按钮 -->
                                        <div class="col-md-12">
                                            <button type="submit" class="btn btn-success me-3">
                                                <i class="bi bi-file-earmark-plus"></i> 执行批量添加
                                            </button>
                                            <button type="button" class="btn btn-secondary" onclick="clearBatchText()">
                                                <i class="bi bi-eraser"></i> 清空内容
                                            </button>
                                            <button type="button" class="btn btn-info text-white ms-2" onclick="showBatchExample()">
                                                <i class="bi bi-lightbulb"></i> 显示示例
                                            </button>
                                        </div>
                                    </div>
                                </form>
                                
                                <!-- 批量添加结果提示 -->
                                <div id="batchResult" class="batch-result"></div>
                            </div>
                        </div>

                        <!-- 单条添加区域（原有功能保留） -->
                        <div class="single-add-card border-top pt-4">
                            <h5 class="mb-4"><i class="bi bi-plus-circle"></i> 单条添加成绩</h5>
                            <!-- 新增隐藏域：标记是否确认覆盖 -->
                            <form id="scoreForm" action="score_add.jsp" method="post" class="col-md-6 mx-auto">
                                <input type="hidden" id="isCover" name="isCover" value="false">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">学号</label>
                                    <input type="text" class="form-control" name="sId" id="sId" placeholder="请输入学生学号（如：240312100）" required>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label fw-bold">科目</label>
                                    <select class="form-select" name="subId" id="subId" required>
                                        <option value="" disabled selected>请选择科目</option>
                                        <%
                                            // 异常捕获，避免科目查询失败导致页面崩溃
                                            try {
                                                SubjectDAO subDAO = new SubjectDAO();
                                                List<Subject> subList = subDAO.getAllSubjects();
                                                if (subList.isEmpty()) {
                                        %>
                                                    <option value="" disabled>暂无科目数据</option>
                                        <%
                                                } else {
                                                    for (Subject sub : subList) {
                                        %>
                                                        <option value="<%= sub.getSubId() %>"><%= sub.getSubName() %></option>
                                        <%
                                                    }
                                                }
                                            } catch (Exception e) {
                                                e.printStackTrace();
                                        %>
                                                <option value="" disabled>科目数据加载失败</option>
                                        <%
                                            }
                                        %>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label fw-bold">分数</label>
                                    <input type="number" class="form-control" name="score" id="score" min="0" max="100" 
                                           placeholder="请输入0-100之间的整数分数（如85、90）" required>
                                </div>
                                <div class="d-flex gap-2">
                                    <button type="button" id="submitBtn" class="btn btn-primary flex-grow-1">添加成绩</button>
                                    <button type="reset" class="btn btn-secondary flex-grow-1">重置表单</button>
                                </div>
                            </form>
                        </div>

                        <%
                            // 处理批量添加逻辑
                            String batchAddFlag = request.getParameter("batchAdd");
                            if ("true".equals(batchAddFlag)) {
                                String batchScoreText = request.getParameter("batchScoreText");
                                if (batchScoreText == null || batchScoreText.trim().isEmpty()) {
                        %>
                                    <script>
                                        showBatchResult('请输入批量成绩数据！', 'danger');
                                    </script>
                        <%
                                } else {
                                    // 初始化统计变量
                                    int totalCount = 0; // 总行数
                                    int successCount = 0; // 成功数
                                    int failCount = 0; // 失败数
                                    List<String> failMessages = new ArrayList<>(); // 失败原因
                                    
                                    ScoreDAO scoreDAO = new ScoreDAO();
                                    SubjectDAO subDAO = new SubjectDAO();
                                    StudentDAO stuDAO = new StudentDAO(); // 需确保有该DAO
                                    
                                    // 按行处理数据
                                    String[] lines = batchScoreText.split("\\r?\\n");
                                    totalCount = lines.length;
                                    
                                    try {
                                        for (int i = 0; i < lines.length; i++) {
                                            String line = lines[i].trim();
                                            if (line.isEmpty()) continue; // 跳过空行
                                            
                                            String[] fields = line.split(",");
                                            // 校验字段数量
                                            if (fields.length != 3) {
                                                failCount++;
                                                failMessages.add("第" + (i+1) + "行：格式错误（字段数量不为3）");
                                                continue;
                                            }
                                            
                                            String sId = fields[0].trim();
                                            String subIdStr = fields[1].trim();
                                            String scoreStr = fields[2].trim();
                                            
                                            // 校验学号
                                            if (sId.isEmpty()) {
                                                failCount++;
                                                failMessages.add("第" + (i+1) + "行：学号为空");
                                                continue;
                                            }
                                            // 校验学号是否存在
                                            Student stu = stuDAO.getStudentById(sId); // 需确保有该方法
                                            if (stu == null) {
                                                failCount++;
                                                failMessages.add("第" + (i+1) + "行：学号【" + sId + "】不存在");
                                                continue;
                                            }
                                            
                                            // 校验科目ID
                                            int subId;
                                            try {
                                                subId = Integer.parseInt(subIdStr);
                                            } catch (NumberFormatException e) {
                                                failCount++;
                                                failMessages.add("第" + (i+1) + "行：科目ID【" + subIdStr + "】不是有效数字");
                                                continue;
                                            }
                                            // 校验科目是否存在
                                            Subject sub = subDAO.getSubjectById(subId);
                                            if (sub == null) {
                                                failCount++;
                                                failMessages.add("第" + (i+1) + "行：科目ID【" + subId + "】不存在");
                                                continue;
                                            }
                                            
                                            // 校验分数
                                            int score;
                                            try {
                                                score = Integer.parseInt(scoreStr);
                                            } catch (NumberFormatException e) {
                                                failCount++;
                                                failMessages.add("第" + (i+1) + "行：分数【" + scoreStr + "】不是有效数字");
                                                continue;
                                            }
                                            if (score < 0 || score > 100) {
                                                failCount++;
                                                failMessages.add("第" + (i+1) + "行：分数【" + score + "】超出0-100范围");
                                                continue;
                                            }
                                            
                                            // 处理成绩：存在则更新，不存在则新增
                                            Score existScore = scoreDAO.getScoreByStuAndSub(sId, subId);
                                            Score scoreObj = new Score();
                                            scoreObj.setsId(sId);
                                            scoreObj.setSubId(subId);
                                            scoreObj.setScore(score);
                                            
                                            boolean result;
                                            if (existScore != null) {
                                                // 存在则更新（覆盖）
                                                scoreObj.setScoreId(existScore.getScoreId()); // 设置主键
                                                result = scoreDAO.updateScore(scoreObj);
                                            } else {
                                                // 不存在则新增
                                                result = scoreDAO.addScore(scoreObj);
                                            }
                                            
                                            if (result) {
                                                successCount++;
                                            } else {
                                                failCount++;
                                                failMessages.add("第" + (i+1) + "行：数据库操作失败");
                                            }
                                        }
                                        
                                        // 输出批量处理结果
                        %>
                                        <script>
                                            let resultHtml = `
                                                <div class="alert alert-success">
                                                    <strong>批量添加完成！</strong><br>
                                                    总计：<%= totalCount %> 行数据<br>
                                                    成功：<%= successCount %> 条<br>
                                                    失败：<%= failCount %> 条
                                                </div>`;
                    
                                            <% if (failCount > 0) { %>
                                                resultHtml += `
                                                    <div class="alert alert-danger mt-2">
                                                        <strong>失败详情：</strong><br>
                                                        <%= String.join("<br>", failMessages) %>
                                                    </div>
                                                `;
                                            <% } %>
                    
                                            showBatchResult(resultHtml, 'success');
                                            // 3秒后清空批量输入框
                                            setTimeout(() => {
                                                document.getElementById('batchScoreText').value = '';
                                            }, 3000);
                                        </script>
                        <%
                                    } catch (Exception e) {
                                        e.printStackTrace();
                        %>
                                        <script>
                                            showBatchResult('批量处理异常：' + '<%= e.getMessage() %>', 'danger');
                                        </script>
                        <%
                                    }
                                }
                            }

                            // 处理单条添加/覆盖逻辑（原有逻辑保留）
                            request.setCharacterEncoding("UTF-8");
                            String sId = request.getParameter("sId");
                            String subIdStr = request.getParameter("subId");
                            String scoreStr = request.getParameter("score");
                            String isCover = request.getParameter("isCover"); // 是否覆盖标记
                            
                            if (sId != null && subIdStr != null && scoreStr != null 
                                && !sId.trim().isEmpty() && !subIdStr.trim().isEmpty() && !scoreStr.trim().isEmpty()
                                && batchAddFlag == null) { // 排除批量添加的情况
                                try {
                                    int subId = Integer.parseInt(subIdStr);
                                    int score = Integer.parseInt(scoreStr); 
                                    
                                    // 校验分数范围
                                    if (score < 0 || score > 100) {
                        %>
                                            <div class="alert alert-danger mt-4 col-md-6 mx-auto text-center" role="alert">
                                                输入错误！分数必须是0-100之间的整数
                                            </div>
                        <%
                                    } else {
                                        ScoreDAO scoreDAO = new ScoreDAO();
                                        SubjectDAO subDAO = new SubjectDAO();
                                        String subName = subDAO.getSubjectById(subId).getSubName();
                                        
                                        // 1. 查询是否存在该学生该科目的成绩
                                        Score existScore = scoreDAO.getScoreByStuAndSub(sId.trim(), subId);
                                        
                                        if (existScore != null) {
                                            // 存在重复成绩：判断是否确认覆盖
                                            if ("true".equals(isCover)) {
                                                // 执行覆盖（更新）操作
                                                Score updateScore = new Score();
                                                updateScore.setsId(sId.trim());
                                                updateScore.setSubId(subId);
                                                updateScore.setScore(score);
                                                updateScore.setScoreId(existScore.getScoreId());
                                                boolean updateResult = scoreDAO.updateScore(updateScore);
                                                
                                                if (updateResult) {
                        %>
                                                    <div class="alert alert-success mt-4 col-md-6 mx-auto text-center" role="alert">
                                                        覆盖成功！学号<%= sId %>的<%= subName %>成绩已更新为<%= score %>分
                                                    </div>
                        <%
                                                } else {
                        %>
                                                    <div class="alert alert-danger mt-4 col-md-6 mx-auto text-center" role="alert">
                                                        覆盖失败！系统异常，请重试
                                                    </div>
                        <%
                                                }
                                            }
                                            // 未确认覆盖则不处理（前端已弹窗拦截）
                                        } else {
                                            // 无重复成绩：直接新增
                                            Score scoreObj = new Score();
                                            scoreObj.setsId(sId.trim());
                                            scoreObj.setSubId(subId);
                                            scoreObj.setScore(score); 
                                            
                                            if (scoreDAO.addScore(scoreObj)) {
                        %>
                                                    <div class="alert alert-success mt-4 col-md-6 mx-auto text-center" role="alert">
                                                        添加成功！学号<%= sId %>的<%= subName %>成绩（<%= score %>分）已录入
                                                    </div>
                                                    <script>
                                                        setTimeout(() => {
                                                            document.querySelector('#scoreForm').reset();
                                                            document.querySelector('.alert-success').remove();
                                                        }, 3000);
                                                    </script>
                        <%
                                            } else {
                        %>
                                                    <div class="alert alert-danger mt-4 col-md-6 mx-auto text-center" role="alert">
                                                        添加失败！学号错误或系统异常
                                                    </div>
                        <%
                                            }
                                        }
                                    }
                                } catch (NumberFormatException e) {
                        %>
                                    <div class="alert alert-danger mt-4 col-md-6 mx-auto text-center" role="alert">
                                        输入错误！分数请输入0-100之间的整数（如85、90）
                                    </div>
                        <%
                                } catch (Exception e) {
                                    e.printStackTrace();
                        %>
                                    <div class="alert alert-danger mt-4 col-md-6 mx-auto text-center" role="alert">
                                        系统异常！操作失败，请重试
                                    </div>
                        <%
                                }
                            }
                        %>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
    <script>
        // 显示批量添加结果
        function showBatchResult(html, type) {
            const resultDiv = document.getElementById('batchResult');
            resultDiv.innerHTML = html;
            resultDiv.style.display = 'block';
            // 滚动到结果区域
            resultDiv.scrollIntoView({ behavior: 'smooth' });
        }
        
        // 清空批量输入框
        function clearBatchText() {
            if (confirm('确定要清空批量输入框内容吗？')) {
                document.getElementById('batchScoreText').value = '';
                document.getElementById('batchResult').style.display = 'none';
            }
        }
        
        // 显示批量示例
        function showBatchExample() {
            const exampleText = `240312100,1,95
240312101,1,88
240312102,2,92
240312103,3,85`;
            document.getElementById('batchScoreText').value = exampleText;
        }
        
        // 批量提交前校验
        function submitBatchScore() {
            const batchText = document.getElementById('batchScoreText').value.trim();
            if (!batchText) {
                alert('请输入批量成绩数据！');
                return false;
            }
            
            // 显示加载遮罩
            document.getElementById('loadingOverlay').style.display = 'flex';
            
            // 确认提交
            return confirm('确定要执行批量添加吗？重复的学号+科目组合将覆盖原有成绩！');
        }

        // 单条提交前查重并确认是否覆盖（原有逻辑保留）
        document.getElementById('submitBtn').addEventListener('click', async function() {
            const sId = document.getElementById('sId').value.trim();
            const subId = document.getElementById('subId').value;
            const score = document.getElementById('score').value.trim();
            
            // 先校验表单必填项（兼容前端校验）
            if (!sId || !subId || !score) {
                alert('请完整填写学号、科目和分数！');
                return;
            }
            if (score < 0 || score > 100) {
                alert('分数必须在0-100之间！');
                return;
            }

            // 1. 异步查询是否存在该成绩（避免页面刷新）
            let isExist = false;
            try {
                const response = await fetch('<%= request.getContextPath() %>/checkScoreExist?sId=' + sId + '&subId=' + subId);
                isExist = await response.json();
            } catch (e) {
                alert('查重失败！请重试');
                return;
            }

            // 2. 存在重复成绩：弹窗确认是否覆盖
            if (isExist) {
                const confirmCover = confirm(`学号${sId}的该科目成绩已存在，是否覆盖原有成绩？`);
                if (confirmCover) {
                    document.getElementById('isCover').value = 'true'; // 标记确认覆盖
                    document.getElementById('scoreForm').submit(); // 提交表单执行更新
                } else {
                    return; // 取消提交
                }
            } else {
                // 无重复：直接提交新增
                document.getElementById('scoreForm').submit();
            }
        });
        
        // 页面加载完成后隐藏加载遮罩
        window.onload = function() {
            document.getElementById('loadingOverlay').style.display = 'none';
        };
    </script>
</body>
</html>