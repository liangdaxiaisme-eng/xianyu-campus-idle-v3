package com.campus.idle.repository;

import com.campus.idle.entity.Favorite;
import com.campus.idle.entity.Product;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface FavoriteRepository extends JpaRepository<Favorite, Long> {

    /**
     * 查询用户收藏的商品
     */
    @Query("SELECT p FROM Product p JOIN Favorite f ON p.id = f.productId WHERE f.userId = :userId ORDER BY f.createdAt DESC")
    Page<Product> findByUserIdOrderByCreatedAtDesc(@Param("userId") Long userId, Pageable pageable);

    /**
     * 查询用户的收藏记录
     */
    Optional<Favorite> findByUserIdAndProductId(Long userId, Long productId);

    /**
     * 统计用户收藏数
     */
    long countByUserId(Long userId);

    /**
     * 统计商品被收藏数
     */
    long countByProductId(Long productId);

    /**
     * 检查是否已收藏
     */
    boolean existsByUserIdAndProductId(Long userId, Long productId);

    /**
     * 删除收藏
     */
    void deleteByUserIdAndProductId(Long userId, Long productId);
}
