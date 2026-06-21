package com.campus.idle.dto;

public class ProfileRequest {
    private String nickname;
    private String phone;
    private String campus;
    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getCampus() { return campus; }
    public void setCampus(String campus) { this.campus = campus; }
}
