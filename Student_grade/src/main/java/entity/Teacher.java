package entity;  // 包名对应目录

/**
 * 教师实体类：对应数据库teacher表
 */
public class Teacher {
    // 字段与数据库表列名一一对应
    private String tId;     // 教师编号（t_id）
    private String tName;   // 教师姓名（t_name）
    private String password;// 密码（password）

    // 无参构造（必须有，反射创建对象需要）
    public Teacher() {}

    // 全参构造（可选，方便快速创建对象）
    public Teacher(String tId, String tName, String password) {
        this.tId = tId;
        this.tName = tName;
        this.password = password;
    }

    // Getter和Setter方法（必须有，用于获取/设置属性值）
    public String gettId() {
        return tId;
    }

    public void settId(String tId) {
        this.tId = tId;
    }

    public String gettName() {
        return tName;
    }

    public void settName(String tName) {
        this.tName = tName;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }
}
