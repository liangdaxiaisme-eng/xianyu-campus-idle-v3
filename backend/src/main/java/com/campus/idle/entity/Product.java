package com.campus.idle.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import com.fasterxml.jackson.annotation.JsonRawValue;
import com.fasterxml.jackson.annotation.JsonSetter;
import com.fasterxml.jackson.databind.JsonNode;

@Entity
@Table(name = "product")
public class Product {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(name = "seller_id", nullable = false)
    private Long sellerId;
    @Column(nullable = false, length = 200)
    private String title;
    @Column(columnDefinition = "TEXT")
    private String description;
    private String category = "";
    @Column(nullable = false, precision = 10, scale = 2)
    private BigDecimal price;
    @Column(name = "original_price", precision = 10, scale = 2)
    private BigDecimal originalPrice = BigDecimal.ZERO;
    @Column(columnDefinition = "TEXT")
    private String images;
    private String quality = "";
    private Integer status = 1; // 0=下架 1=在售 2=锁定 3=已售
    @Column(name = "buyer_id")
    private Long buyerId;
    @Column(name = "locked_at")
    private LocalDateTime lockedAt;
    @Column(name = "view_count")
    private Integer viewCount = 0;
    @Column(name = "created_at")
    private LocalDateTime createdAt = LocalDateTime.now();
    @Column(name = "updated_at")
    private LocalDateTime updatedAt = LocalDateTime.now();

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "seller_id", insertable = false, updatable = false)
    private User seller;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Long getSellerId() { return sellerId; }
    public void setSellerId(Long sellerId) { this.sellerId = sellerId; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }
    public BigDecimal getOriginalPrice() { return originalPrice; }
    public void setOriginalPrice(BigDecimal originalPrice) { this.originalPrice = originalPrice; }

    // 核心改造点 1：出站时撕掉包裹的字符串双引号，直接输出底层 JSON 结构，给前端喂真正的 Array
    @JsonRawValue
    public String getImages() {
        return (images == null || images.trim().isEmpty()) ? "[]" : images;
    }

    // 保留给后端内部 Java 代码调用的 setter
    public void setImages(String images) {
        this.images = images;
    }

    // 核心改造点 2：入站时拦截前端发来的 Array 结构，将其序列化并写回数据库的 TEXT 字段
    @JsonSetter("images")
    public void setImagesFromJson(JsonNode imagesNode) {
        if (imagesNode != null) {
            this.images = imagesNode.toString();
        } else {
            this.images = "[]";
        }
    }

    public String getQuality() { return quality; }
    public void setQuality(String quality) { this.quality = quality; }
    public Integer getStatus() { return status; }
    public void setStatus(Integer status) { this.status = status; }
    public Long getBuyerId() { return buyerId; }
    public void setBuyerId(Long buyerId) { this.buyerId = buyerId; }
    public LocalDateTime getLockedAt() { return lockedAt; }
    public void setLockedAt(LocalDateTime lockedAt) { this.lockedAt = lockedAt; }
    public Integer getViewCount() { return viewCount; }
    public void setViewCount(Integer viewCount) { this.viewCount = viewCount; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
    public User getSeller() { return seller; }
    public void setSeller(User seller) { this.seller = seller; }
}