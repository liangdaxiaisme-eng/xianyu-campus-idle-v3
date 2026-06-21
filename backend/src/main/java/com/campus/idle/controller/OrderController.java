package com.campus.idle.controller;

import com.campus.idle.dto.OrderRequest;
import com.campus.idle.service.OrderService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/orders")
public class OrderController {
    @Autowired private OrderService orderService;

    /**
     * 买家下单
     */
    @PostMapping
    public Object create(Authentication auth, @RequestBody OrderRequest req) {
        Long userId = (Long) auth.getPrincipal();
        return orderService.create(userId, req);
    }

    /**
     * 订单列表
     */
    @GetMapping
    public Object list(Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        Map<String, Object> r = new java.util.HashMap<>();
        r.put("code", 200);
        r.put("data", orderService.list(userId));
        return r;
    }

    /**
     * 订单详情
     */
    @GetMapping("/{id}")
    public Object detail(@PathVariable Long id) {
        return orderService.detail(id);
    }

    /**
     * 卖家确认订单
     * 待确认(0) -> 线下交易(1)
     */
    @PutMapping("/{id}/seller-confirm")
    public Object sellerConfirm(Authentication auth, @PathVariable Long id) {
        Long userId = (Long) auth.getPrincipal();
        return orderService.sellerConfirm(id, userId);
    }

    /**
     * 卖家解除锁定/完成交易
     * 待确认(0)/线下交易(1) -> 交易完成(2)
     */
    @PutMapping("/{id}/seller-release")
    public Object sellerRelease(Authentication auth, @PathVariable Long id, @RequestParam(defaultValue = "false") boolean sold) {
        Long userId = (Long) auth.getPrincipal();
        return orderService.sellerRelease(id, userId, sold);
    }

    /**
     * 卖家取消订单
     * 待确认(0)/线下交易(1) -> 取消(4)
     */
    @PutMapping("/{id}/seller-cancel")
    public Object sellerCancel(Authentication auth, @PathVariable Long id) {
        Long userId = (Long) auth.getPrincipal();
        return orderService.sellerCancel(id, userId);
    }

    /**
     * 买家确认收货
     * 线下交易(1)/交易完成(2) -> 买家确认收货(3)
     */
    @PutMapping("/{id}/buyer-confirm")
    public Object buyerConfirm(Authentication auth, @PathVariable Long id) {
        Long userId = (Long) auth.getPrincipal();
        return orderService.buyerConfirm(id, userId);
    }

    /**
     * 买家取消订单
     * 待确认(0) -> 取消(4)
     */
    @PutMapping("/{id}/buyer-cancel")
    public Object buyerCancel(Authentication auth, @PathVariable Long id) {
        Long userId = (Long) auth.getPrincipal();
        return orderService.buyerCancel(id, userId);
    }

    /**
     * 通用状态更新（管理员用）
     */
    @PutMapping("/{id}/status")
    public Object updateStatus(@PathVariable Long id, @RequestBody Map<String, Integer> body) {
        return orderService.updateStatus(id, body.get("status"));
    }
}
