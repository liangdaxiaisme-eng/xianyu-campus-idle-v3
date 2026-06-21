package com.campus.idle.task;

import com.campus.idle.entity.Notification;
import com.campus.idle.entity.Order;
import com.campus.idle.entity.Product;
import com.campus.idle.repository.NotificationRepository;
import com.campus.idle.repository.OrderRepository;
import com.campus.idle.repository.ProductRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Component
public class OrderTimeoutTask {

    private static final Logger log = LoggerFactory.getLogger(OrderTimeoutTask.class);

    @Autowired
    private OrderRepository orderRepo;

    @Autowired
    private ProductRepository productRepo;

    @Autowired
    private NotificationRepository notifRepo;

    /**
     * 订单超时时间（小时），默认24小时
     */
    @Value("${order.timeout.hours:24}")
    private int timeoutHours;

    /**
     * 每10分钟检查一次超时订单
     * 释放锁定超过指定时间的待确认订单
     */
    @Scheduled(fixedRate = 600000) // 10分钟
    @Transactional
    public void releaseTimeoutOrders() {
        LocalDateTime threshold = LocalDateTime.now().minusHours(timeoutHours);

        // 查找超时的待确认订单（状态为0，且创建时间早于阈值）
        List<Order> timeoutOrders = orderRepo.findTimeoutOrders(0, threshold);

        if (timeoutOrders.isEmpty()) {
            return;
        }

        log.info("发现 {} 个超时订单，开始自动释放", timeoutOrders.size());

        for (Order order : timeoutOrders) {
            try {
                // 更新订单状态为取消
                order.setStatus(4); // 取消
                orderRepo.save(order);

                // 释放商品锁定
                productRepo.findById(order.getProductId()).ifPresent(product -> {
                    product.setStatus(1); // 恢复在售
                    product.setBuyerId(null);
                    product.setLockedAt(null);
                    productRepo.save(product);
                });

                // 通知买家
                notify(order.getBuyerId(), "订单超时取消",
                    "您的订单 " + order.getOrderNo() + " 因超时未被卖家确认，已自动取消",
                    "order");

                // 通知卖家
                notify(order.getSellerId(), "订单超时取消",
                    "订单 " + order.getOrderNo() + " 因超时未确认，已自动取消并释放商品",
                    "order");

                log.info("已释放超时订单: {}", order.getOrderNo());
            } catch (Exception e) {
                log.error("释放超时订单失败: {}", order.getOrderNo(), e);
            }
        }
    }

    /**
     * 每天凌晨2点清理超过7天的已取消订单
     */
    @Scheduled(cron = "0 0 2 * * ?")
    @Transactional
    public void cleanupCancelledOrders() {
        LocalDateTime threshold = LocalDateTime.now().minusDays(7);
        int deleted = orderRepo.deleteCancelledOrdersBefore(4, threshold);
        if (deleted > 0) {
            log.info("清理了 {} 个已取消订单", deleted);
        }
    }

    /**
     * 释放长时间锁定的商品（无订单关联的锁定）
     * 每小时检查一次
     */
    @Scheduled(fixedRate = 3600000) // 1小时
    @Transactional
    public void releaseOrphanLockedProducts() {
        LocalDateTime threshold = LocalDateTime.now().minusHours(timeoutHours);

        // 查找锁定超过阈值且没有有效订单的商品
        List<Product> lockedProducts = productRepo.findOrphanLockedProducts(2, threshold);

        for (Product product : lockedProducts) {
            // 检查是否有未完成的订单
            boolean hasActiveOrder = orderRepo.existsByProductIdAndStatusIn(
                product.getId(), List.of(0, 1)
            );

            if (!hasActiveOrder) {
                product.setStatus(1);
                product.setBuyerId(null);
                product.setLockedAt(null);
                productRepo.save(product);
                log.info("释放孤立锁定商品: {}", product.getTitle());
            }
        }
    }

    private void notify(Long userId, String title, String content, String type) {
        Notification n = new Notification();
        n.setUserId(userId);
        n.setTitle(title);
        n.setContent(content);
        n.setType(type);
        notifRepo.save(n);
    }
}
