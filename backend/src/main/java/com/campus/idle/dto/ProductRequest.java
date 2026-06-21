package com.campus.idle.dto;

import java.math.BigDecimal;
import java.util.List;

public class ProductRequest {
    private String title;
    private String description;
    private String category;
    private BigDecimal price;
    private BigDecimal originalPrice;
    private String quality;
    private String contact;
    private List<String> images;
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
    public String getQuality() { return quality; }
    public void setQuality(String quality) { this.quality = quality; }
    public String getContact() { return contact; }
    public void setContact(String contact) { this.contact = contact; }
    public List<String> getImages() { return images; }
    public void setImages(List<String> images) { this.images = images; }
}
