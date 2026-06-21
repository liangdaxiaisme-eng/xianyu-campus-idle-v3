package com.campus.idle.service;

import com.campus.idle.dto.ProductRequest;
import com.campus.idle.entity.Favorite;
import com.campus.idle.entity.Product;
import com.campus.idle.repository.FavoriteRepository;
import com.campus.idle.repository.ProductRepository;
import com.campus.idle.repository.UserRepository;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
public class ProductService {

    @Autowired
    private ProductRepository productRepo;

    @Autowired
    private UserRepository userRepo;

    @Autowired
    private FavoriteRepository favoriteRepo;

    private final ObjectMapper mapper = new ObjectMapper();

    /**
     * 商品列表查询
     */
    public Map<String, Object> list(String category, String keyword, String sort, int page, int size) {
        Sort s = Sort.by(Sort.Direction.DESC, "createdAt");
        if ("price_asc".equals(sort)) {
            s = Sort.by(Sort.Direction.ASC, "price");
        } else if ("price_desc".equals(sort)) {
            s = Sort.by(Sort.Direction.DESC, "price");
        } else if ("views".equals(sort)) {
            s = Sort.by(Sort.Direction.DESC, "viewCount");
        }

        Page<Product> products = productRepo.findProducts(category, keyword, PageRequest.of(page - 1, size, s));
        List<Map<String, Object>> list = new ArrayList<>();
        for (Product p : products) {
            list.add(toMap(p));
        }

        Map<String, Object> data = new HashMap<>();
        data.put("list", list);
        data.put("total", products.getTotalElements());
        data.put("page", page);
        data.put("size", size);
        data.put("totalPages", products.getTotalPages());

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "ok");
        r.put("data", data);
        return r;
    }

    /**
     * 我发布的商品
     */
    public Map<String, Object> my(Long userId, int page, int size) {
        Page<Product> products = productRepo.findBySellerIdOrderByCreatedAtDesc(userId, PageRequest.of(page - 1, size));
        List<Map<String, Object>> list = new ArrayList<>();
        for (Product p : products) {
            list.add(toMap(p));
        }

        Map<String, Object> data = new HashMap<>();
        data.put("list", list);
        data.put("total", products.getTotalElements());
        data.put("page", page);
        data.put("size", size);
        data.put("totalPages", products.getTotalPages());

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", data);
        return r;
    }

    /**
     * 我的收藏
     */
    public Map<String, Object> favorites(Long userId, int page, int size) {
        Page<Product> products = favoriteRepo.findByUserIdOrderByCreatedAtDesc(userId, PageRequest.of(page - 1, size));
        List<Map<String, Object>> list = new ArrayList<>();
        for (Product p : products) {
            list.add(toMap(p));
        }

        Map<String, Object> data = new HashMap<>();
        data.put("list", list);
        data.put("total", products.getTotalElements());
        data.put("page", page);
        data.put("size", size);
        data.put("totalPages", products.getTotalPages());

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", data);
        return r;
    }

    /**
     * 添加/取消收藏
     */
    @Transactional
    public Map<String, Object> toggleFavorite(Long userId, Long productId) {
        Optional<Favorite> existing = favoriteRepo.findByUserIdAndProductId(userId, productId);

        if (existing.isPresent()) {
            // 取消收藏
            favoriteRepo.delete(existing.get());
            Map<String, Object> r = new HashMap<>();
            r.put("code", 200);
            r.put("message", "已取消收藏");
            r.put("data", Map.of("isFavorited", false));
            return r;
        } else {
            // 添加收藏
            Favorite favorite = new Favorite();
            favorite.setUserId(userId);
            favorite.setProductId(productId);
            favoriteRepo.save(favorite);

            Map<String, Object> r = new HashMap<>();
            r.put("code", 200);
            r.put("message", "已收藏");
            r.put("data", Map.of("isFavorited", true));
            return r;
        }
    }

    /**
     * 商品详情
     */
    public Map<String, Object> detail(Long id) {
        Optional<Product> opt = productRepo.findById(id);
        if (opt.isEmpty()) {
            Map<String, Object> r = new HashMap<>();
            r.put("code", 404);
            r.put("message", "商品不存在");
            r.put("data", null);
            return r;
        }

        Product p = opt.get();
        // 增加浏览量
        p.setViewCount(p.getViewCount() + 1);
        productRepo.save(p);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", toMap(p));
        return r;
    }

    /**
     * 发布商品
     */
    public Map<String, Object> create(Long userId, ProductRequest req) {
        Product p = new Product();
        p.setSellerId(userId);
        p.setTitle(req.getTitle());
        p.setDescription(req.getDescription() != null ? req.getDescription() : "");
        p.setCategory(req.getCategory());
        p.setPrice(req.getPrice());
        p.setOriginalPrice(req.getOriginalPrice() != null ? req.getOriginalPrice() : java.math.BigDecimal.ZERO);
        try {
            p.setImages(mapper.writeValueAsString(req.getImages() != null ? req.getImages() : List.of()));
        } catch (Exception e) {
            p.setImages("[]");
        }
        p.setQuality(req.getQuality() != null ? req.getQuality() : "");
        productRepo.save(p);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "发布成功");
        Map<String, Object> d = new HashMap<>();
        d.put("id", p.getId());
        r.put("data", d);
        return r;
    }

    /**
     * 更新商品
     */
    @Transactional
    public Map<String, Object> update(Long id, ProductRequest req) {
        Optional<Product> opt = productRepo.findById(id);
        if (opt.isEmpty()) {
            Map<String, Object> r = new HashMap<>();
            r.put("code", 404);
            r.put("message", "商品不存在");
            return r;
        }

        Product p = opt.get();

        // 更新字段
        if (req.getTitle() != null) {
            p.setTitle(req.getTitle());
        }
        if (req.getDescription() != null) {
            p.setDescription(req.getDescription());
        }
        if (req.getCategory() != null) {
            p.setCategory(req.getCategory());
        }
        if (req.getPrice() != null) {
            p.setPrice(req.getPrice());
        }
        if (req.getOriginalPrice() != null) {
            p.setOriginalPrice(req.getOriginalPrice());
        }
        if (req.getQuality() != null) {
            p.setQuality(req.getQuality());
        }
        if (req.getImages() != null) {
            try {
                p.setImages(mapper.writeValueAsString(req.getImages()));
            } catch (Exception e) {
                // 保持原值
            }
        }

        productRepo.save(p);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "更新成功");
        r.put("data", Map.of("id", p.getId()));
        return r;
    }

    /**
     * 分类列表
     */
    public List<Map<String, Object>> categories() {
        return List.of(
            Map.of("name", "教材书籍", "icon", "📚"),
            Map.of("name", "数码电子", "icon", "📱"),
            Map.of("name", "生活用品", "icon", "🏠"),
            Map.of("name", "服饰鞋包", "icon", "👟"),
            Map.of("name", "美妆护肤", "icon", "💄"),
            Map.of("name", "运动户外", "icon", "⚽"),
            Map.of("name", "食品饮料", "icon", "🍜"),
            Map.of("name", "其他", "icon", "📦")
        );
    }

    /**
     * 转换为Map
     */
    public Map<String, Object> toMap(Product p) {
        Map<String, Object> m = new HashMap<>();
        m.put("id", p.getId());
        m.put("seller_id", p.getSellerId());
        m.put("title", p.getTitle());
        m.put("description", p.getDescription());
        m.put("category", p.getCategory());
        m.put("price", p.getPrice());
        m.put("original_price", p.getOriginalPrice());
        m.put("quality", p.getQuality());
        m.put("status", p.getStatus());
        m.put("buyer_id", p.getBuyerId());
        m.put("view_count", p.getViewCount());
        m.put("created_at", p.getCreatedAt().toString());

        try {
            m.put("images", mapper.readValue(p.getImages(), List.class));
        } catch (Exception e) {
            m.put("images", List.of());
        }

        // 卖家信息
        if (p.getSeller() != null) {
            m.put("seller_name", p.getSeller().getNickname());
            m.put("seller_avatar", p.getSeller().getAvatar());
            m.put("seller_phone", p.getSeller().getPhone());
            m.put("seller_campus", p.getSeller().getCampus());
        } else {
            userRepo.findById(p.getSellerId()).ifPresent(u -> {
                m.put("seller_name", u.getNickname());
                m.put("seller_avatar", u.getAvatar());
                m.put("seller_phone", u.getPhone());
                m.put("seller_campus", u.getCampus());
            });
        }

        // 收藏数
        m.put("favorite_count", favoriteRepo.countByProductId(p.getId()));

        return m;
    }
}
