package com.campus.idle.controller;

import com.campus.idle.dto.ProductRequest;
import com.campus.idle.entity.Product;
import com.campus.idle.repository.FavoriteRepository;
import com.campus.idle.repository.ProductRepository;
import com.campus.idle.service.ProductService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/products")
public class ProductController {

    @Autowired
    private ProductService productService;

    @Autowired
    private ProductRepository productRepo;

    @Autowired
    private FavoriteRepository favoriteRepo;

    /**
     * 获取分类列表
     */
    @GetMapping("/meta/categories")
    public Object categories() {
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "ok");
        r.put("data", productService.categories());
        return r;
    }

    /**
     * 商品列表（支持分页、分类、搜索、排序）
     */
    @GetMapping
    public Object list(@RequestParam(defaultValue = "1") int page,
                       @RequestParam(defaultValue = "20") int size,
                       @RequestParam(required = false) String category,
                       @RequestParam(required = false) String keyword,
                       @RequestParam(required = false) String sort) {
        return productService.list(category, keyword, sort, page, size);
    }

    /**
     * 我发布的商品
     */
    @GetMapping("/my")
    public Object my(Authentication auth,
                     @RequestParam(defaultValue = "1") int page,
                     @RequestParam(defaultValue = "20") int size) {
        Long userId = (Long) auth.getPrincipal();
        return productService.my(userId, page, size);
    }

    /**
     * 我的收藏
     */
    @GetMapping("/favorites")
    public Object favorites(Authentication auth,
                            @RequestParam(defaultValue = "1") int page,
                            @RequestParam(defaultValue = "20") int size) {
        Long userId = (Long) auth.getPrincipal();
        return productService.favorites(userId, page, size);
    }

    /**
     * 添加/取消收藏
     */
    @PostMapping("/{id}/favorite")
    public Object toggleFavorite(Authentication auth, @PathVariable Long id) {
        Long userId = (Long) auth.getPrincipal();
        return productService.toggleFavorite(userId, id);
    }

    /**
     * 检查是否已收藏
     */
    @GetMapping("/{id}/favorite/status")
    public Object checkFavorite(Authentication auth, @PathVariable Long id) {
        Long userId = (Long) auth.getPrincipal();
        boolean isFavorited = favoriteRepo.existsByUserIdAndProductId(userId, id);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", Map.of("isFavorited", isFavorited));
        return r;
    }

    /**
     * 商品详情
     */
    @GetMapping("/{id}")
    public Object detail(@PathVariable Long id, Authentication auth) {
        Map<String, Object> result = productService.detail(id);

        // 如果用户已登录，检查是否已收藏
        if (auth != null) {
            Long userId = (Long) auth.getPrincipal();
            boolean isFavorited = favoriteRepo.existsByUserIdAndProductId(userId, id);
            @SuppressWarnings("unchecked")
            Map<String, Object> data = (Map<String, Object>) result.get("data");
            if (data != null) {
                data.put("isFavorited", isFavorited);
            }
        }

        return result;
    }

    /**
     * 发布商品
     */
    @PostMapping
    public Object create(Authentication auth, @RequestBody ProductRequest req) {
        Long userId = (Long) auth.getPrincipal();
        return productService.create(userId, req);
    }

    /**
     * 编辑商品
     */
    @PutMapping("/{id}")
    public Object update(Authentication auth, @PathVariable Long id, @RequestBody ProductRequest req) {
        Long userId = (Long) auth.getPrincipal();

        // 验证商品存在且属于当前用户
        var productOpt = productRepo.findById(id);
        if (productOpt.isEmpty()) {
            return error(404, "商品不存在");
        }

        Product product = productOpt.get();
        if (!product.getSellerId().equals(userId)) {
            return error(403, "无权编辑此商品");
        }

        // 只有在售商品可以编辑
        if (product.getStatus() != 1) {
            return error(400, "只能编辑在售商品");
        }

        return productService.update(id, req);
    }

    /**
     * 下架商品
     */
    @PutMapping("/{id}/offline")
    public Object offline(Authentication auth, @PathVariable Long id) {
        Long userId = (Long) auth.getPrincipal();

        var productOpt = productRepo.findById(id);
        if (productOpt.isEmpty()) {
            return error(404, "商品不存在");
        }

        Product product = productOpt.get();
        if (!product.getSellerId().equals(userId)) {
            return error(403, "无权操作此商品");
        }

        product.setStatus(0); // 下架
        productRepo.save(product);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "商品已下架");
        return r;
    }

    /**
     * 重新上架商品
     */
    @PutMapping("/{id}/online")
    public Object online(Authentication auth, @PathVariable Long id) {
        Long userId = (Long) auth.getPrincipal();

        var productOpt = productRepo.findById(id);
        if (productOpt.isEmpty()) {
            return error(404, "商品不存在");
        }

        Product product = productOpt.get();
        if (!product.getSellerId().equals(userId)) {
            return error(403, "无权操作此商品");
        }

        if (product.getStatus() != 0) {
            return error(400, "只能上架已下架的商品");
        }

        product.setStatus(1); // 在售
        productRepo.save(product);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "商品已重新上架");
        return r;
    }

    /**
     * 删除商品（仅限下架状态）
     */
    @DeleteMapping("/{id}")
    public Object delete(Authentication auth, @PathVariable Long id) {
        Long userId = (Long) auth.getPrincipal();

        var productOpt = productRepo.findById(id);
        if (productOpt.isEmpty()) {
            return error(404, "商品不存在");
        }

        Product product = productOpt.get();
        if (!product.getSellerId().equals(userId)) {
            return error(403, "无权删除此商品");
        }

        // 只有下架商品可以删除
        if (product.getStatus() != 0) {
            return error(400, "请先下架商品再删除");
        }

        productRepo.delete(product);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "商品已删除");
        return r;
    }

    private Map<String, Object> error(int code, String msg) {
        Map<String, Object> r = new HashMap<>();
        r.put("code", code);
        r.put("message", msg);
        return r;
    }
}
