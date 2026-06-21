package com.campus.idle.repository;

import com.campus.idle.entity.Order;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;

public interface OrderRepository extends JpaRepository<Order, Long> {

    /**
     * 查询用户的订单（作为买家或卖家）
     */
    @Query("SELECT o FROM Order o WHERE o.buyerId = :userId OR o.sellerId = :userId ORDER BY o.createdAt DESC")
    List<Order> findByUserId(@Param("userId") Long userId);

    /**
     * 查询买家的订单
     */
    List<Order> findByBuyerIdOrderByCreatedAtDesc(Long buyerId);

    /**
     * 查询卖家的订单
     */
    List<Order> findBySellerIdOrderByCreatedAtDesc(Long sellerId);

    /**
     * 统计买家已完成的订单数
     */
    long countByBuyerIdAndStatus(Long buyerId, Integer status);

    /**
     * 统计卖家已完成的订单数
     */
    long countBySellerIdAndStatus(Long sellerId, Integer status);

    /**
     * 查询超时订单
     */
    @Query("SELECT o FROM Order o WHERE o.status = :status AND o.createdAt < :threshold")
    List<Order> findTimeoutOrders(@Param("status") Integer status, @Param("threshold") LocalDateTime threshold);

    /**
     * 删除指定状态和时间之前的订单
     */
    @Modifying
    @Transactional
    @Query("DELETE FROM Order o WHERE o.status = :status AND o.createdAt < :before")
    int deleteCancelledOrdersBefore(@Param("status") Integer status, @Param("before") LocalDateTime before);

    /**
     * 检查商品是否有指定状态的订单
     */
    boolean existsByProductIdAndStatusIn(Long productId, Collection<Integer> statuses);

    /**
     * 查询商品的订单
     */
    List<Order> findByProductIdOrderByCreatedAtDesc(Long productId);

    /**
     * 统计各状态订单数
     */
    @Query("SELECT o.status, COUNT(o) FROM Order o WHERE o.buyerId = :userId OR o.sellerId = :userId GROUP BY o.status")
    List<Object[]> countByStatusForUser(@Param("userId") Long userId);

    /**
     * 统计指定状态的订单数
     */
    long countByStatus(Integer status);
}
