package entity;

public class Subject {
    private int subId;      // 科目ID
    private String subName; // 科目名称

    public Subject() {}

    public Subject(int subId, String subName) {
        this.subId = subId;
        this.subName = subName;
    }

    // Getter & Setter
    public int getSubId() { return subId; }
    public void setSubId(int subId) { this.subId = subId; }
    public String getSubName() { return subName; }
    public void setSubName(String subName) { this.subName = subName; }
}