package com.campus.idle.repository;

import com.campus.idle.entity.Review;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ReviewRepository extends JpaRepository<Review, Long> {

    /**
     * 查询用户收到的评价
     */
    Page<Review> findByRevieweeIdOrderByCreatedAtDesc(Long revieweeId, Pageable pageable);

    /**
     * 查询用户发出的评价
     */
    Page<Review> findByReviewerIdOrderByCreatedAtDesc(Long reviewerId, Pageable pageable);

    /**
     * 查询订单的评价
     */
    List<Review> findByOrderId(Long orderId);

    /**
     * 查询订单的买家评价
     */
    Optional<Review> findByOrderIdAndReviewType(Long orderId, String reviewType);

    /**
     * 检查是否已评价
     */
    boolean existsByOrderIdAndReviewerId(Long orderId, Long reviewerId);

    /**
     * 统计用户平均评分
     */
    @Query("SELECT AVG(r.rating) FROM Review r WHERE r.revieweeId = :userId")
    Double getAverageRating(@Param("userId") Long userId);

    /**
     * 统计用户各评分数量
     */
    @Query("SELECT r.rating, COUNT(r) FROM Review r WHERE r.revieweeId = :userId GROUP BY r.rating")
    List<Object[]> getRatingDistribution(@Param("userId") Long userId);

    /**
     * 统计用户好评率（4-5分为好评）
     */
    @Query("SELECT COUNT(r) FROM Review r WHERE r.revieweeId = :userId AND r.rating >= 4")
    long countGoodReviews(@Param("userId") Long userId);

    /**
     * 统计用户总评价数
     */
    long countByRevieweeId(Long revieweeId);

    /**
     * 查询商品的评价
     */
    Page<Review> findByProductIdOrderByCreatedAtDesc(Long productId, Pageable pageable);
}
