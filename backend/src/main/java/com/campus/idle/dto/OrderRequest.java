package com.campus.idle.dto;

public class OrderRequest {
    private Long productId;
    private String remark;
    public Long getProductId() { return productId; }
    public void setProductId(Long productId) { this.productId = productId; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
}
