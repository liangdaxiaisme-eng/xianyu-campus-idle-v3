package com.campus.idle.controller;

import com.campus.idle.entity.Product;
import com.campus.idle.entity.User;
import com.campus.idle.entity.Order;
import com.campus.idle.repository.UserRepository;
import com.campus.idle.repository.ProductRepository;
import com.campus.idle.repository.OrderRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.*;

@RestController
@RequestMapping("/api/admin")
public class AdminController {
    @Autowired private UserRepository userRepo;
    @Autowired private ProductRepository productRepo;
    @Autowired private OrderRepository orderRepo;

    /**
     * 仪表盘统计
     */
    @GetMapping("/dashboard")
    public Object dashboard() {
        Map<String, Object> data = new HashMap<>();
        data.put("totalUsers", userRepo.count());
        data.put("totalProducts", productRepo.count());
        data.put("totalOrders", orderRepo.count());
        data.put("activeProducts", productRepo.countByStatus(1));
        data.put("pendingOrders", orderRepo.countByStatus(0));
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", data);
        return r;
    }

    /**
     * 用户列表
     */
    @GetMapping("/users")
    public Object users() {
        List<User> list = userRepo.findAll();
        List<Map<String, Object>> result = new ArrayList<>();
        for (User u : list) {
            Map<String, Object> m = new HashMap<>();
            m.put("id", u.getId());
            m.put("username", u.getUsername());
            m.put("nickname", u.getNickname());
            m.put("phone", u.getPhone());
            m.put("campus", u.getCampus());
            m.put("role", u.getRole());
            m.put("status", u.getStatus());
            m.put("created_at", u.getCreatedAt().toString());
            result.add(m);
        }
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", result);
        return r;
    }

    /**
     * 禁用/启用用户
     */
    @PutMapping("/users/{id}/status")
    public Object updateUserStatus(@PathVariable Long id, @RequestBody Map<String, Integer> body) {
        Optional<User> opt = userRepo.findById(id);
        if (opt.isEmpty()) return error("用户不存在");

        User u = opt.get();
        u.setStatus(body.get("status"));
        userRepo.save(u);
        return success("操作成功");
    }

    /**
     * 商品列表（全部）
     */
    @GetMapping("/products")
    public Object products() {
        List<Product> list = productRepo.findAll();
        List<Map<String, Object>> result = new ArrayList<>();
        for (Product p : list) {
            Map<String, Object> m = new HashMap<>();
            m.put("id", p.getId());
            m.put("title", p.getTitle());
            m.put("price", p.getPrice());
            m.put("category", p.getCategory());
            m.put("status", p.getStatus());
            m.put("view_count", p.getViewCount());
            userRepo.findById(p.getSellerId()).ifPresent(u -> m.put("seller_name", u.getNickname()));
            m.put("created_at", p.getCreatedAt().toString());
            result.add(m);
        }
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", result);
        return r;
    }

    /**
     * 下架商品
     */
    @PutMapping("/products/{id}/offline")
    public Object offlineProduct(@PathVariable Long id) {
        Optional<Product> opt = productRepo.findById(id);
        if (opt.isEmpty()) return error("商品不存在");

        Product p = opt.get();
        p.setStatus(0); // 下架
        productRepo.save(p);
        return success("已下架");
    }

    /**
     * 上架商品
     */
    @PutMapping("/products/{id}/online")
    public Object onlineProduct(@PathVariable Long id) {
        Optional<Product> opt = productRepo.findById(id);
        if (opt.isEmpty()) return error("商品不存在");

        Product p = opt.get();
        p.setStatus(1); // 在售
        productRepo.save(p);
        return success("已上架");
    }

    /**
     * 删除商品
     */
    @DeleteMapping("/products/{id}")
    public Object deleteProduct(@PathVariable Long id) {
        if (!productRepo.existsById(id)) return error("商品不存在");
        productRepo.deleteById(id);
        return success("已删除");
    }

    /**
     * 订单列表（全部）
     */
    @GetMapping("/orders")
    public Object orders() {
        List<Order> list = orderRepo.findAll();
        List<Map<String, Object>> result = new ArrayList<>();
        for (Order o : list) {
            Map<String, Object> m = new HashMap<>();
            m.put("id", o.getId());
            m.put("order_no", o.getOrderNo());
            m.put("status", o.getStatus());
            productRepo.findById(o.getProductId()).ifPresent(p -> m.put("product_title", p.getTitle()));
            userRepo.findById(o.getBuyerId()).ifPresent(u -> m.put("buyer_name", u.getNickname()));
            userRepo.findById(o.getSellerId()).ifPresent(u -> m.put("seller_name", u.getNickname()));
            m.put("created_at", o.getCreatedAt().toString());
            result.add(m);
        }
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", result);
        return r;
    }

    private Map<String, Object> success(String msg) {
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", msg);
        return r;
    }

    private Map<String, Object> error(String msg) {
        Map<String, Object> r = new HashMap<>();
        r.put("code", 400);
        r.put("message", msg);
        return r;
    }
}
