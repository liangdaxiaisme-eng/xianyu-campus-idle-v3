package com.campus.idle.controller;

import com.campus.idle.entity.Order;
import com.campus.idle.entity.Review;
import com.campus.idle.repository.OrderRepository;
import com.campus.idle.repository.ReviewRepository;
import com.campus.idle.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/api/reviews")
public class ReviewController {

    @Autowired
    private ReviewRepository reviewRepo;

    @Autowired
    private OrderRepository orderRepo;

    @Autowired
    private UserRepository userRepo;

    /**
     * 买家评价卖家
     */
    @PostMapping
    public Map<String, Object> createReview(Authentication auth, @RequestBody ReviewRequest req) {
        Long userId = (Long) auth.getPrincipal();

        // 验证订单
        Optional<Order> orderOpt = orderRepo.findById(req.getOrderId());
        if (orderOpt.isEmpty()) {
            return error("订单不存在");
        }

        Order order = orderOpt.get();

        // 只有买家能评价卖家，且订单状态必须是已完成(2)或已确认收货(3)
        if (!order.getBuyerId().equals(userId)) {
            return error("只有买家可以评价");
        }
        if (order.getStatus() != 2 && order.getStatus() != 3) {
            return error("订单状态不允许评价");
        }

        // 检查是否已评价
        if (reviewRepo.existsByOrderIdAndReviewerId(order.getId(), userId)) {
            return error("您已评价过该订单");
        }

        // 验证评分
        if (req.getRating() == null || req.getRating() < 1 || req.getRating() > 5) {
            return error("评分必须在1-5之间");
        }

        Review review = new Review();
        review.setOrderId(order.getId());
        review.setProductId(order.getProductId());
        review.setReviewerId(userId);
        review.setRevieweeId(order.getSellerId());
        review.setRating(req.getRating());
        review.setContent(req.getContent() != null ? req.getContent() : "");
        review.setTags(req.getTags() != null ? req.getTags() : "[]");
        review.setReviewType("BUYER_TO_SELLER");
        reviewRepo.save(review);

        return success("评价成功", Map.of("id", review.getId()));
    }

    /**
     * 卖家评价买家
     */
    @PostMapping("/seller")
    public Map<String, Object> createSellerReview(Authentication auth, @RequestBody ReviewRequest req) {
        Long userId = (Long) auth.getPrincipal();

        Optional<Order> orderOpt = orderRepo.findById(req.getOrderId());
        if (orderOpt.isEmpty()) {
            return error("订单不存在");
        }

        Order order = orderOpt.get();

        if (!order.getSellerId().equals(userId)) {
            return error("只有卖家可以评价买家");
        }
        if (order.getStatus() != 2 && order.getStatus() != 3) {
            return error("订单状态不允许评价");
        }

        // 检查是否已评价
        Optional<Review> existing = reviewRepo.findByOrderIdAndReviewType(order.getId(), "SELLER_TO_BUYER");
        if (existing.isPresent()) {
            return error("您已评价过该订单");
        }

        if (req.getRating() == null || req.getRating() < 1 || req.getRating() > 5) {
            return error("评分必须在1-5之间");
        }

        Review review = new Review();
        review.setOrderId(order.getId());
        review.setProductId(order.getProductId());
        review.setReviewerId(userId);
        review.setRevieweeId(order.getBuyerId());
        review.setRating(req.getRating());
        review.setContent(req.getContent() != null ? req.getContent() : "");
        review.setTags(req.getTags() != null ? req.getTags() : "[]");
        review.setReviewType("SELLER_TO_BUYER");
        reviewRepo.save(review);

        return success("评价成功", Map.of("id", review.getId()));
    }

    /**
     * 查询用户收到的评价
     */
    @GetMapping("/user/{userId}")
    public Map<String, Object> getUserReviews(
            @PathVariable Long userId,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size) {

        Page<Review> reviews = reviewRepo.findByRevieweeIdOrderByCreatedAtDesc(
            userId, PageRequest.of(page - 1, size)
        );

        List<Map<String, Object>> list = new ArrayList<>();
        for (Review r : reviews.getContent()) {
            list.add(toMap(r));
        }

        // 统计信息
        Double avgRating = reviewRepo.getAverageRating(userId);
        long totalReviews = reviewRepo.countByRevieweeId(userId);
        long goodReviews = reviewRepo.countGoodReviews(userId);

        Map<String, Object> data = new HashMap<>();
        data.put("list", list);
        data.put("total", totalReviews);
        data.put("page", page);
        data.put("averageRating", avgRating != null ? Math.round(avgRating * 10) / 10.0 : 0);
        data.put("goodRate", totalReviews > 0 ? Math.round(goodReviews * 100.0 / totalReviews) : 0);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", data);
        return r;
    }

    /**
     * 查询商品的评价
     */
    @GetMapping("/product/{productId}")
    public Map<String, Object> getProductReviews(
            @PathVariable Long productId,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size) {

        Page<Review> reviews = reviewRepo.findByProductIdOrderByCreatedAtDesc(
            productId, PageRequest.of(page - 1, size)
        );

        List<Map<String, Object>> list = new ArrayList<>();
        for (Review r : reviews.getContent()) {
            list.add(toMap(r));
        }

        Map<String, Object> data = new HashMap<>();
        data.put("list", list);
        data.put("total", reviews.getTotalElements());
        data.put("page", page);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", data);
        return r;
    }

    /**
     * 查询订单是否已评价
     */
    @GetMapping("/order/{orderId}/status")
    public Map<String, Object> getOrderReviewStatus(Authentication auth, @PathVariable Long orderId) {
        Long userId = (Long) auth.getPrincipal();

        boolean buyerReviewed = reviewRepo.existsByOrderIdAndReviewerId(orderId, userId);
        Optional<Review> sellerReview = reviewRepo.findByOrderIdAndReviewType(orderId, "SELLER_TO_BUYER");
        boolean sellerReviewed = sellerReview.isPresent();

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", Map.of(
            "buyerReviewed", buyerReviewed,
            "sellerReviewed", sellerReviewed
        ));
        return r;
    }

    private Map<String, Object> toMap(Review review) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", review.getId());
        map.put("orderId", review.getOrderId());
        map.put("productId", review.getProductId());
        map.put("reviewerId", review.getReviewerId());
        map.put("revieweeId", review.getRevieweeId());
        map.put("rating", review.getRating());
        map.put("content", review.getContent());
        map.put("tags", review.getTags());
        map.put("reviewType", review.getReviewType());
        map.put("createdAt", review.getCreatedAt().toString());

        // 添加评价者信息
        userRepo.findById(review.getReviewerId()).ifPresent(u -> {
            map.put("reviewerName", u.getNickname());
            map.put("reviewerAvatar", u.getAvatar());
        });

        return map;
    }

    private Map<String, Object> success(String msg, Map<String, Object> data) {
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", msg);
        r.put("data", data);
        return r;
    }

    private Map<String, Object> error(String msg) {
        Map<String, Object> r = new HashMap<>();
        r.put("code", 400);
        r.put("message", msg);
        return r;
    }

    // 请求DTO
    public static class ReviewRequest {
        private Long orderId;
        private Integer rating;
        private String content;
        private String tags;

        public Long getOrderId() { return orderId; }
        public void setOrderId(Long orderId) { this.orderId = orderId; }
        public Integer getRating() { return rating; }
        public void setRating(Integer rating) { this.rating = rating; }
        public String getContent() { return content; }
        public void setContent(String content) { this.content = content; }
        public String getTags() { return tags; }
        public void setTags(String tags) { this.tags = tags; }
    }
}
