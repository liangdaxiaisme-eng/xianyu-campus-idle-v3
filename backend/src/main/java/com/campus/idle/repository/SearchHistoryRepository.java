package com.campus.idle.repository;

import com.campus.idle.entity.SearchHistory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

public interface SearchHistoryRepository extends JpaRepository<SearchHistory, Long> {

    /**
     * 查询用户的搜索历史
     */
    Page<SearchHistory> findByUserIdOrderByCreatedAtDesc(Long userId, Pageable pageable);

    /**
     * 查询用户的热门搜索词
     */
    @Query("SELECT h.keyword, COUNT(h) as cnt FROM SearchHistory h " +
           "WHERE h.userId = :userId AND h.createdAt > :since " +
           "GROUP BY h.keyword ORDER BY cnt DESC")
    List<Object[]> findHotKeywords(@Param("userId") Long userId, @Param("since") LocalDateTime since, Pageable pageable);

    /**
     * 查询全局热门搜索词
     */
    @Query("SELECT h.keyword, COUNT(h) as cnt FROM SearchHistory h " +
           "WHERE h.createdAt > :since " +
           "GROUP BY h.keyword ORDER BY cnt DESC")
    List<Object[]> findGlobalHotKeywords(@Param("since") LocalDateTime since, Pageable pageable);

    /**
     * 查询用户偏好的分类
     */
    @Query("SELECT h.category, COUNT(h) as cnt FROM SearchHistory h " +
           "WHERE h.userId = :userId AND h.category IS NOT NULL AND h.createdAt > :since " +
           "GROUP BY h.category ORDER BY cnt DESC")
    List<Object[]> findPreferredCategories(@Param("userId") Long userId, @Param("since") LocalDateTime since, Pageable pageable);

    /**
     * 删除用户搜索历史
     */
    @Modifying
    @Transactional
    void deleteByUserId(Long userId);

    /**
     * 删除指定时间之前的搜索历史
     */
    @Modifying
    @Transactional
    @Query("DELETE FROM SearchHistory h WHERE h.createdAt < :before")
    int deleteByCreatedAtBefore(@Param("before") LocalDateTime before);

    /**
     * 检查是否已搜索过
     */
    boolean existsByUserIdAndKeyword(Long userId, String keyword);
}
