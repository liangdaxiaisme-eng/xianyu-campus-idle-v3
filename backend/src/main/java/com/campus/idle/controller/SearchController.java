package com.campus.idle.controller;

import com.campus.idle.entity.Product;
import com.campus.idle.entity.SearchHistory;
import com.campus.idle.repository.ProductRepository;
import com.campus.idle.repository.SearchHistoryRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.*;

@RestController
@RequestMapping("/api/search")
public class SearchController {

    @Autowired
    private SearchHistoryRepository searchHistoryRepo;

    @Autowired
    private ProductRepository productRepo;

    /**
     * 搜索商品并记录历史
     */
    @GetMapping
    public Map<String, Object> search(
            Authentication auth,
            @RequestParam String keyword,
            @RequestParam(required = false) String category,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size) {

        if (keyword == null || keyword.trim().isEmpty()) {
            return error("请输入搜索关键词");
        }

        keyword = keyword.trim();

        // 执行搜索
        Page<Product> products;
        if (category != null && !category.isEmpty()) {
            // 带分类的搜索
            products = productRepo.findProducts(category, keyword, PageRequest.of(page - 1, size));
        } else {
            products = productRepo.searchProducts(keyword, PageRequest.of(page - 1, size));
        }

        // 记录搜索历史（仅登录用户）
        if (auth != null) {
            Long userId = (Long) auth.getPrincipal();
            SearchHistory history = new SearchHistory();
            history.setUserId(userId);
            history.setKeyword(keyword);
            history.setCategory(category);
            history.setResultCount((int) products.getTotalElements());
            searchHistoryRepo.save(history);
        }

        List<Map<String, Object>> list = new ArrayList<>();
        for (Product p : products) {
            list.add(productToMap(p));
        }

        Map<String, Object> data = new HashMap<>();
        data.put("list", list);
        data.put("total", products.getTotalElements());
        data.put("page", page);
        data.put("size", size);
        data.put("keyword", keyword);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", data);
        return r;
    }

    /**
     * 获取用户搜索历史
     */
    @GetMapping("/history")
    public Map<String, Object> getHistory(Authentication auth,
                                          @RequestParam(defaultValue = "1") int page,
                                          @RequestParam(defaultValue = "20") int size) {
        Long userId = (Long) auth.getPrincipal();

        Page<SearchHistory> history = searchHistoryRepo.findByUserIdOrderByCreatedAtDesc(
            userId, PageRequest.of(page - 1, size)
        );

        List<Map<String, Object>> list = new ArrayList<>();
        for (SearchHistory h : history.getContent()) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", h.getId());
            map.put("keyword", h.getKeyword());
            map.put("category", h.getCategory());
            map.put("resultCount", h.getResultCount());
            map.put("createdAt", h.getCreatedAt().toString());
            list.add(map);
        }

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", Map.of("list", list));
        return r;
    }

    /**
     * 清空搜索历史
     */
    @DeleteMapping("/history")
    public Map<String, Object> clearHistory(Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        searchHistoryRepo.deleteByUserId(userId);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "已清空搜索历史");
        return r;
    }

    /**
     * 获取热门搜索词
     */
    @GetMapping("/hot-keywords")
    public Map<String, Object> getHotKeywords(Authentication auth,
                                              @RequestParam(defaultValue = "10") int limit) {
        List<Object[]> hotKeywords;

        if (auth != null) {
            Long userId = (Long) auth.getPrincipal();
            // 优先返回用户的热门搜索
            hotKeywords = searchHistoryRepo.findHotKeywords(
                userId,
                LocalDateTime.now().minusDays(30),
                PageRequest.of(0, limit)
            );
        } else {
            // 全局热门搜索
            hotKeywords = searchHistoryRepo.findGlobalHotKeywords(
                LocalDateTime.now().minusDays(7),
                PageRequest.of(0, limit)
            );
        }

        List<String> keywords = new ArrayList<>();
        for (Object[] row : hotKeywords) {
            keywords.add((String) row[0]);
        }

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", Map.of("keywords", keywords));
        return r;
    }

    /**
     * 获取推荐商品
     */
    @GetMapping("/recommend")
    public Map<String, Object> getRecommendations(Authentication auth,
                                                  @RequestParam(defaultValue = "1") int page,
                                                  @RequestParam(defaultValue = "20") int size) {
        Page<Product> products;

        if (auth != null) {
            Long userId = (Long) auth.getPrincipal();

            // 获取用户偏好的分类
            List<Object[]> preferredCategories = searchHistoryRepo.findPreferredCategories(
                userId,
                LocalDateTime.now().minusDays(30),
                PageRequest.of(0, 5)
            );

            if (!preferredCategories.isEmpty()) {
                List<String> categories = new ArrayList<>();
                for (Object[] row : preferredCategories) {
                    categories.add((String) row[0]);
                }

                // 基于偏好分类推荐
                products = productRepo.findRecommended(userId, categories, PageRequest.of(page - 1, size));
            } else {
                // 无偏好时推荐热门商品
                products = productRepo.findHotProducts(PageRequest.of(page - 1, size));
            }
        } else {
            // 未登录用户推荐热门商品
            products = productRepo.findHotProducts(PageRequest.of(page - 1, size));
        }

        List<Map<String, Object>> list = new ArrayList<>();
        for (Product p : products) {
            list.add(productToMap(p));
        }

        Map<String, Object> data = new HashMap<>();
        data.put("list", list);
        data.put("total", products.getTotalElements());
        data.put("page", page);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", data);
        return r;
    }

    private Map<String, Object> productToMap(Product p) {
        Map<String, Object> m = new HashMap<>();
        m.put("id", p.getId());
        m.put("title", p.getTitle());
        m.put("description", p.getDescription());
        m.put("category", p.getCategory());
        m.put("price", p.getPrice());
        m.put("original_price", p.getOriginalPrice());
        m.put("quality", p.getQuality());
        m.put("status", p.getStatus());
        m.put("view_count", p.getViewCount());
        m.put("created_at", p.getCreatedAt().toString());
        try {
            com.fasterxml.jackson.databind.ObjectMapper mapper = new com.fasterxml.jackson.databind.ObjectMapper();
            m.put("images", mapper.readValue(p.getImages(), List.class));
        } catch (Exception e) {
            m.put("images", List.of());
        }
        return m;
    }

    private Map<String, Object> error(String msg) {
        Map<String, Object> r = new HashMap<>();
        r.put("code", 400);
        r.put("message", msg);
        return r;
    }
}
