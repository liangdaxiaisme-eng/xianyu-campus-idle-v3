package com.campus.idle.repository;

import com.campus.idle.entity.ChatMessage;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

public interface ChatMessageRepository extends JpaRepository<ChatMessage, Long> {

    /**
     * 查询两个用户之间的聊天记录
     */
    @Query("SELECT m FROM ChatMessage m WHERE " +
           "(m.senderId = :userId AND m.receiverId = :otherId) OR " +
           "(m.senderId = :otherId AND m.receiverId = :userId) " +
           "ORDER BY m.createdAt ASC")
    List<ChatMessage> findConversation(@Param("userId") Long userId, @Param("otherId") Long otherId);

    /**
     * 分页查询聊天记录
     */
    @Query("SELECT m FROM ChatMessage m WHERE " +
           "(m.senderId = :userId AND m.receiverId = :otherId) OR " +
           "(m.senderId = :otherId AND m.receiverId = :userId) " +
           "ORDER BY m.createdAt DESC")
    Page<ChatMessage> findConversationPaged(@Param("userId") Long userId, @Param("otherId") Long otherId, Pageable pageable);

    /**
     * 查询用户的所有会话列表（最新消息）
     */
    @Query("SELECT m FROM ChatMessage m WHERE m.id IN (" +
           "SELECT MAX(m2.id) FROM ChatMessage m2 WHERE " +
           "m2.senderId = :userId OR m2.receiverId = :userId " +
           "GROUP BY CASE WHEN m2.senderId = :userId THEN m2.receiverId ELSE m2.senderId END" +
           ") ORDER BY m.createdAt DESC")
    List<ChatMessage> findConversations(@Param("userId") Long userId);

    /**
     * 统计未读消息数
     */
    @Query("SELECT COUNT(m) FROM ChatMessage m WHERE m.receiverId = :userId AND m.isRead = false")
    long countUnread(@Param("userId") Long userId);

    /**
     * 统计与某个用户的未读消息数
     */
    @Query("SELECT COUNT(m) FROM ChatMessage m WHERE m.receiverId = :userId AND m.senderId = :senderId AND m.isRead = false")
    long countUnreadFromSender(@Param("userId") Long userId, @Param("senderId") Long senderId);

    /**
     * 标记消息为已读
     */
    @Modifying
    @Transactional
    @Query("UPDATE ChatMessage m SET m.isRead = true WHERE m.senderId = :senderId AND m.receiverId = :receiverId AND m.isRead = false")
    int markAsRead(@Param("senderId") Long senderId, @Param("receiverId") Long receiverId);

    /**
     * 查询与某个用户最近的聊天记录
     */
    @Query("SELECT m FROM ChatMessage m WHERE " +
           "(m.senderId = :userId AND m.receiverId = :otherId) OR " +
           "(m.senderId = :otherId AND m.receiverId = :userId) " +
           "ORDER BY m.createdAt DESC LIMIT 1")
    ChatMessage findLastMessage(@Param("userId") Long userId, @Param("otherId") Long otherId);

    /**
     * 删除指定时间之前的消息
     */
    @Modifying
    @Transactional
    @Query("DELETE FROM ChatMessage m WHERE m.createdAt < :before")
    int deleteMessagesBefore(@Param("before") LocalDateTime before);
}
