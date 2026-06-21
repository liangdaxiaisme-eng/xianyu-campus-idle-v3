package com.campus.idle.service;

import com.campus.idle.dto.OrderRequest;
import com.campus.idle.entity.Notification;
import com.campus.idle.entity.Order;
import com.campus.idle.entity.Product;
import com.campus.idle.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDateTime;
import java.util.*;

@Service
public class OrderService {
    @Autowired private OrderRepository orderRepo;
    @Autowired private ProductRepository productRepo;
    @Autowired private UserRepository userRepo;
    @Autowired private NotificationRepository notifRepo;

    /**
     * 买家下单
     * 商品在售(1) -> 锁定(2), 订单待确认(0)
     */
    @Transactional
    public Map<String, Object> create(Long userId, OrderRequest req) {
        Optional<Product> opt = productRepo.findById(req.getProductId());
        if (opt.isEmpty() || opt.get().getStatus() != 1) {
            return error("商品不可购买");
        }
        Product p = opt.get();
        if (p.getSellerId().equals(userId)) {
            return error("不能购买自己的商品");
        }

        // 创建订单
        String orderNo = "ORD" + System.currentTimeMillis() + (int)(Math.random() * 1000);
        Order o = new Order();
        o.setOrderNo(orderNo);
        o.setProductId(p.getId());
        o.setProductTitle(p.getTitle());
        o.setProductPrice(p.getPrice());
        o.setProductImage(p.getImages() != null ? p.getImages() : "");
        o.setBuyerId(userId);
        o.setSellerId(p.getSellerId());
        o.setStatus(0); // 待卖家确认
        o.setRemark(req.getRemark() != null ? req.getRemark() : "");
        orderRepo.save(o);

        // 商品锁定
        p.setStatus(2);
        p.setBuyerId(userId);
        p.setLockedAt(LocalDateTime.now());
        productRepo.save(p);

        // 通知卖家
        notify(p.getSellerId(), "新订单", "有人想购买你的商品：" + p.getTitle(), "order");

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "下单成功");
        Map<String, Object> d = new HashMap<>();
        d.put("order_no", orderNo);
        r.put("data", d);
        return r;
    }

    /**
     * 卖家确认订单
     * 待确认(0) -> 线下交易(1)
     */
    @Transactional
    public Map<String, Object> sellerConfirm(Long orderId, Long sellerId) {
        Optional<Order> opt = orderRepo.findById(orderId);
        if (opt.isEmpty()) return error("订单不存在");

        Order o = opt.get();
        if (!o.getSellerId().equals(sellerId)) return error("无权操作");
        if (o.getStatus() != 0) return error("订单状态不正确");

        o.setStatus(1); // 线下交易中
        orderRepo.save(o);

        notify(o.getBuyerId(), "卖家已确认", "卖家已确认你的订单，请线下交易", "order");

        return success("已确认，请线下交易");
    }

    /**
     * 卖家解除锁定/完成交易
     * 待确认(0)/线下交易(1) -> 交易完成(2), 商品恢复在售(1)或标记已售(3)
     */
    @Transactional
    public Map<String, Object> sellerRelease(Long orderId, Long sellerId, boolean sold) {
        Optional<Order> opt = orderRepo.findById(orderId);
        if (opt.isEmpty()) return error("订单不存在");

        Order o = opt.get();
        if (!o.getSellerId().equals(sellerId)) return error("无权操作");
        if (o.getStatus() == 2 || o.getStatus() == 3 || o.getStatus() == 4) return error("订单已结束");

        o.setStatus(2); // 交易完成(卖家解除)
        orderRepo.save(o);

        // 商品状态处理
        productRepo.findById(o.getProductId()).ifPresent(p -> {
            if (sold) {
                p.setStatus(3); // 已售
            } else {
                p.setStatus(1); // 恢复在售
                p.setBuyerId(null);
                p.setLockedAt(null);
            }
            productRepo.save(p);
        });

        notify(o.getBuyerId(), "订单已处理", "卖家已处理你的订单", "order");

        return success("操作成功");
    }

    /**
     * 卖家取消订单
     * 待确认(0)/线下交易(1) -> 取消(4), 商品恢复在售(1)
     */
    @Transactional
    public Map<String, Object> sellerCancel(Long orderId, Long sellerId) {
        Optional<Order> opt = orderRepo.findById(orderId);
        if (opt.isEmpty()) return error("订单不存在");

        Order o = opt.get();
        if (!o.getSellerId().equals(sellerId)) return error("无权操作");
        if (o.getStatus() == 2 || o.getStatus() == 3 || o.getStatus() == 4) return error("订单已结束");

        o.setStatus(4); // 取消
        orderRepo.save(o);

        // 解除商品锁定
        productRepo.findById(o.getProductId()).ifPresent(p -> {
            p.setStatus(1);
            p.setBuyerId(null);
            p.setLockedAt(null);
            productRepo.save(p);
        });

        notify(o.getBuyerId(), "订单已取消", "卖家已取消订单：" + o.getOrderNo(), "order");

        return success("已取消订单，商品已解除锁定");
    }

    /**
     * 买家确认收货
     * 线下交易(1)/交易完成(2) -> 买家确认收货(3), 商品标记已售(3)
     */
    @Transactional
    public Map<String, Object> buyerConfirm(Long orderId, Long buyerId) {
        Optional<Order> opt = orderRepo.findById(orderId);
        if (opt.isEmpty()) return error("订单不存在");

        Order o = opt.get();
        if (!o.getBuyerId().equals(buyerId)) return error("无权操作");
        if (o.getStatus() != 1 && o.getStatus() != 2) return error("订单状态不正确");

        o.setStatus(3); // 买家确认收货
        orderRepo.save(o);

        // 商品标记已售
        productRepo.findById(o.getProductId()).ifPresent(p -> {
            p.setStatus(3);
            productRepo.save(p);
        });

        notify(o.getSellerId(), "交易完成", "买家已确认收货，交易完成", "order");

        return success("确认收货，交易完成");
    }

    /**
     * 买家取消订单
     * 待确认(0) -> 取消(4), 商品恢复在售(1)
     */
    @Transactional
    public Map<String, Object> buyerCancel(Long orderId, Long buyerId) {
        Optional<Order> opt = orderRepo.findById(orderId);
        if (opt.isEmpty()) return error("订单不存在");

        Order o = opt.get();
        if (!o.getBuyerId().equals(buyerId)) return error("无权操作");
        if (o.getStatus() != 0) return error("只能取消待确认的订单");

        o.setStatus(4); // 取消
        orderRepo.save(o);

        // 解除商品锁定
        productRepo.findById(o.getProductId()).ifPresent(p -> {
            p.setStatus(1);
            p.setBuyerId(null);
            p.setLockedAt(null);
            productRepo.save(p);
        });

        notify(o.getSellerId(), "订单已取消", "买家已取消订单：" + o.getOrderNo(), "order");

        return success("已取消订单");
    }

    public Map<String, Object> updateStatus(Long id, Integer status) {
        Optional<Order> opt = orderRepo.findById(id);
        if (opt.isEmpty()) return error("订单不存在");

        Order o = opt.get();
        o.setStatus(status);
        orderRepo.save(o);

        if (status == 3) {
            productRepo.findById(o.getProductId()).ifPresent(p -> {
                p.setStatus(3);
                productRepo.save(p);
            });
        }
        if (status == 4) {
            productRepo.findById(o.getProductId()).ifPresent(p -> {
                p.setStatus(1);
                p.setBuyerId(null);
                p.setLockedAt(null);
                productRepo.save(p);
            });
        }

        return success("状态更新成功");
    }

    public List<Map<String, Object>> list(Long userId) {
        List<Order> orders = orderRepo.findByUserId(userId);
        List<Map<String, Object>> list = new ArrayList<>();
        for (Order o : orders) list.add(toMap(o));
        return list;
    }

    public Map<String, Object> detail(Long id) {
        Optional<Order> opt = orderRepo.findById(id);
        if (opt.isEmpty()) return error("订单不存在");
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", toMap(opt.get()));
        return r;
    }

    private void notify(Long userId, String title, String content, String type) {
        Notification n = new Notification();
        n.setUserId(userId);
        n.setTitle(title);
        n.setContent(content);
        n.setType(type);
        notifRepo.save(n);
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

    private Map<String, Object> toMap(Order o) {
        Map<String, Object> m = new HashMap<>();
        m.put("id", o.getId());
        m.put("order_no", o.getOrderNo());
        m.put("product_id", o.getProductId());
        m.put("product_title", o.getProductTitle());
        m.put("product_price", o.getProductPrice());
        m.put("product_image", o.getProductImage());
        m.put("buyer_id", o.getBuyerId());
        m.put("seller_id", o.getSellerId());
        m.put("status", o.getStatus());
        m.put("remark", o.getRemark());
        m.put("created_at", o.getCreatedAt() != null ? o.getCreatedAt().toString() : "");

        userRepo.findById(o.getBuyerId()).ifPresent(u -> m.put("buyer_name", u.getNickname()));
        userRepo.findById(o.getSellerId()).ifPresent(u -> m.put("seller_name", u.getNickname()));
        return m;
    }
}
