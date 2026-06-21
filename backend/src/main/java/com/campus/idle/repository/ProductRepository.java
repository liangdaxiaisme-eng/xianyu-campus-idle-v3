package com.campus.idle.repository;

import com.campus.idle.entity.Product;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface ProductRepository extends JpaRepository<Product, Long> {

    Page<Product> findBySellerIdOrderByCreatedAtDesc(Long sellerId, Pageable pageable);

    @Query("SELECT p FROM Product p WHERE p.status = 1 " +
           "AND (:category IS NULL OR :category = '' OR :category = '全部' OR p.category = :category) " +
           "AND (:keyword IS NULL OR :keyword = '' OR p.title LIKE %:keyword% OR p.description LIKE %:keyword%)")
    Page<Product> findProducts(@Param("category") String category, @Param("keyword") String keyword, Pageable pageable);

    long countBySellerId(Long sellerId);
    long countBySellerIdAndStatus(Long sellerId, Integer status);
    long countByBuyerIdAndStatus(Long buyerId, Integer status);
    long countByStatus(Integer status);

    /**
     * 查询分类商品数量
     */
    @Query("SELECT p.category, COUNT(p) FROM Product p WHERE p.status = 1 GROUP BY p.category")
    List<Object[]> countByCategory();

    /**
     * 查询热门商品（按浏览量排序）
     */
    @Query("SELECT p FROM Product p WHERE p.status = 1 ORDER BY p.viewCount DESC")
    Page<Product> findHotProducts(Pageable pageable);

    /**
     * 查询最新商品
     */
    @Query("SELECT p FROM Product p WHERE p.status = 1 ORDER BY p.createdAt DESC")
    Page<Product> findLatestProducts(Pageable pageable);

    /**
     * 查询指定分类的热门商品
     */
    @Query("SELECT p FROM Product p WHERE p.status = 1 AND p.category = :category ORDER BY p.viewCount DESC")
    Page<Product> findHotByCategory(@Param("category") String category, Pageable pageable);

    /**
     * 查询用户可能感兴趣的商品（基于浏览历史的分类偏好）
     * 这里简化为推荐浏览量高的商品
     */
    @Query("SELECT p FROM Product p WHERE p.status = 1 AND p.category IN :categories AND p.sellerId != :userId ORDER BY p.viewCount DESC")
    Page<Product> findRecommended(@Param("userId") Long userId, @Param("categories") List<String> categories, Pageable pageable);

    /**
     * 查询孤立的锁定商品
     */
    @Query("SELECT p FROM Product p WHERE p.status = :status AND p.lockedAt < :threshold")
    List<Product> findOrphanLockedProducts(@Param("status") Integer status, @Param("threshold") LocalDateTime threshold);

    /**
     * 搜索商品（标题和描述）
     */
    @Query("SELECT p FROM Product p WHERE p.status = 1 AND (p.title LIKE %:keyword% OR p.description LIKE %:keyword%) ORDER BY p.createdAt DESC")
    Page<Product> searchProducts(@Param("keyword") String keyword, Pageable pageable);
}
