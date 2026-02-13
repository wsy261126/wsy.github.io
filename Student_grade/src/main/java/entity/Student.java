package entity;

public class Student {
    private String sId;     // 学号
    private String sName;   // 学生姓名
    private String password;// 密码

    public Student() {}

    public Student(String sId, String sName, String password) {
        this.sId = sId;
        this.sName = sName;
        this.password = password;
    }

    // Getter & Setter
    public String getsId() { return sId; }
    public void setsId(String sId) { this.sId = sId; }
    public String getsName() { return sName; }
    public void setsName(String sName) { this.sName = sName; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
}