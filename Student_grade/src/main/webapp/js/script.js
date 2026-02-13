// 切换登录角色标签
document.addEventListener('DOMContentLoaded', function() {
    const teacherRadio = document.getElementById('teacher');
    const studentRadio = document.getElementById('student');
    const idLabel = document.getElementById('idLabel');
    
    if (teacherRadio && studentRadio && idLabel) {
        teacherRadio.addEventListener('change', function() {
            idLabel.textContent = '教师编号';
        });
        
        studentRadio.addEventListener('change', function() {
            idLabel.textContent = '学号';
        });
    }

    // 菜单选中样式
    const menuItems = document.querySelectorAll('.menu-item');
    if (menuItems.length > 0) {
        menuItems.forEach(item => {
            item.addEventListener('click', function() {
                menuItems.forEach(mi => mi.classList.remove('active'));
                this.classList.add('active');
            });
        });
    }
});

// 核心逻辑：根据密码长度/组合判断强度
if (pwd.length >= 6) strength++; // 长度达标
if (pwd.match(/[0-9]/) && pwd.match(/[a-zA-Z]/)) strength++; // 数字+字母
if (pwd.length >= 10) strength++; // 长度优秀