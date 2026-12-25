package com.example.usermgmt.entity;

/** 分页 / 条件查询入参（进阶：分页检索） */
public class UserQuery {
    private int pageNum = 1;
    private int pageSize = 5;
    private String keyword;
    private String sex;

    public UserQuery() {
    }

    public UserQuery(int pageNum, int pageSize, String keyword, String sex) {
        this.pageNum = pageNum < 1 ? 1 : pageNum;
        this.pageSize = pageSize < 1 ? 5 : (pageSize > 100 ? 100 : pageSize);
        this.keyword = keyword == null ? null : keyword.trim();
        this.sex = sex == null ? null : sex.trim();
    }

    public int getOffset() {
        return (pageNum - 1) * pageSize;
    }

    public int getPageNum() {
        return pageNum;
    }

    public void setPageNum(int pageNum) {
        this.pageNum = pageNum;
    }

    public int getPageSize() {
        return pageSize;
    }

    public void setPageSize(int pageSize) {
        this.pageSize = pageSize;
    }

    public String getKeyword() {
        return keyword;
    }

    public void setKeyword(String keyword) {
        this.keyword = keyword;
    }

    public String getSex() {
        return sex;
    }

    public void setSex(String sex) {
        this.sex = sex;
    }
}
