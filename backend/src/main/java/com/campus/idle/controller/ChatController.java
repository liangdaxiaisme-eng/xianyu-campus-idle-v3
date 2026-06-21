package com.campus.idle.controller;

import com.campus.idle.entity.ChatMessage;
import com.campus.idle.repository.ChatMessageRepository;
import com.campus.idle.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.messaging.handler.annotation.MessageMapping;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.time.LocalDateTime;
import java.util.*;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    @Autowired
    private ChatMessageRepository chatMessageRepo;

    @Autowired
    private UserRepository userRepo;

    @Autowired
    private SimpMessagingTemplate messagingTemplate;

    /**
     * HTTP 发送消息（兼容前端）
     */
    @PostMapping("/messages")
    public Map<String, Object> sendMessageHttp(@RequestBody ChatMessagePayload payload, Authentication auth) {
        if (auth == null) {
            Map<String, Object> r = new HashMap<>();
            r.put("code", 401);
            r.put("message", "未登录");
            return r;
        }

        Long senderId = (Long) auth.getPrincipal();
        ChatMessage message = new ChatMessage();
        message.setSenderId(senderId);
        message.setReceiverId(payload.getReceiverId());
        message.setContent(payload.getContent());
        message.setMsgType(payload.getMsgType() != null ? payload.getMsgType() : "TEXT");
        message.setProductId(payload.getProductId());
        chatMessageRepo.save(message);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("message", "发送成功");
        r.put("data", Map.of(
            "id", message.getId(),
            "content", payload.getContent(),
            "createdAt", message.getCreatedAt().toString()
        ));
        return r;
    }

    /**
     * WebSocket 发送消息
     * 客户端发送到 /app/chat.send
     */
    @MessageMapping("/chat.send")
    public void sendMessage(@Payload ChatMessagePayload payload, Authentication auth) {
        if (auth == null) return;

        Long senderId = (Long) auth.getPrincipal();
        ChatMessage message = new ChatMessage();
        message.setSenderId(senderId);
        message.setReceiverId(payload.getReceiverId());
        message.setContent(payload.getContent());
        message.setMsgType(payload.getMsgType() != null ? payload.getMsgType() : "TEXT");
        message.setProductId(payload.getProductId());
        chatMessageRepo.save(message);

        // 构建响应
        Map<String, Object> response = new HashMap<>();
        response.put("id", message.getId());
        response.put("senderId", senderId);
        response.put("receiverId", payload.getReceiverId());
        response.put("content", payload.getContent());
        response.put("msgType", message.getMsgType());
        response.put("productId", payload.getProductId());
        response.put("isRead", false);
        response.put("createdAt", message.getCreatedAt().toString());

        // 发送给接收者
        messagingTemplate.convertAndSendToUser(
            payload.getReceiverId().toString(),
            "/queue/messages",
            response
        );

        // 发送确认给发送者
        messagingTemplate.convertAndSendToUser(
            senderId.toString(),
            "/queue/messages",
            response
        );
    }

    /**
     * WebSocket 标记已读
     * 客户端发送到 /app/chat.read
     */
    @MessageMapping("/chat.read")
    public void markAsRead(@Payload ReadPayload payload, Authentication auth) {
        if (auth == null) return;

        Long userId = (Long) auth.getPrincipal();
        chatMessageRepo.markAsRead(payload.getSenderId(), userId);

        // 通知发送者消息已读
        Map<String, Object> notification = new HashMap<>();
        notification.put("type", "READ_RECEIPT");
        notification.put("senderId", payload.getSenderId());
        notification.put("readerId", userId);

        messagingTemplate.convertAndSendToUser(
            payload.getSenderId().toString(),
            "/queue/messages",
            notification
        );
    }

    /**
     * HTTP 获取聊天记录
     */
    @GetMapping("/messages/{otherId}")
    public Map<String, Object> getMessages(
            Authentication auth,
            @PathVariable Long otherId,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "50") int size) {

        Long userId = (Long) auth.getPrincipal();

        // 标记消息为已读
        chatMessageRepo.markAsRead(otherId, userId);

        Page<ChatMessage> messages = chatMessageRepo.findConversationPaged(
            userId, otherId, PageRequest.of(page - 1, size)
        );

        List<Map<String, Object>> list = new ArrayList<>();
        for (ChatMessage m : messages.getContent()) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", m.getId());
            map.put("senderId", m.getSenderId());
            map.put("receiverId", m.getReceiverId());
            map.put("content", m.getContent());
            map.put("msgType", m.getMsgType());
            map.put("productId", m.getProductId());
            map.put("isRead", m.getIsRead());
            map.put("createdAt", m.getCreatedAt().toString());

            // 添加发送者信息
            userRepo.findById(m.getSenderId()).ifPresent(u -> {
                map.put("senderName", u.getNickname());
                map.put("senderAvatar", u.getAvatar());
            });

            list.add(map);
        }

        Map<String, Object> data = new HashMap<>();
        data.put("list", list);
        data.put("total", messages.getTotalElements());
        data.put("page", page);
        data.put("hasMore", messages.hasNext());

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", data);
        return r;
    }

    /**
     * HTTP 获取会话列表
     */
    @GetMapping("/conversations")
    public Map<String, Object> getConversations(Authentication auth) {
        Long userId = (Long) auth.getPrincipal();

        List<ChatMessage> conversations = chatMessageRepo.findConversations(userId);
        long totalUnread = chatMessageRepo.countUnread(userId);

        List<Map<String, Object>> list = new ArrayList<>();
        for (ChatMessage m : conversations) {
            Map<String, Object> map = new HashMap<>();

            // 确定对方用户ID
            Long otherId = m.getSenderId().equals(userId) ? m.getReceiverId() : m.getSenderId();

            map.put("lastMessage", m.getContent());
            map.put("lastMessageType", m.getMsgType());
            map.put("lastTime", m.getCreatedAt().toString());
            map.put("unreadCount", chatMessageRepo.countUnreadFromSender(userId, otherId));

            // 添加对方用户信息
            userRepo.findById(otherId).ifPresent(u -> {
                map.put("userId", u.getId());
                map.put("userName", u.getNickname());
                map.put("userAvatar", u.getAvatar());
                map.put("userCampus", u.getCampus());
            });

            list.add(map);
        }

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", Map.of(
            "conversations", list,
            "totalUnread", totalUnread
        ));
        return r;
    }

    /**
     * HTTP 获取未读消息数
     */
    @GetMapping("/unread")
    public Map<String, Object> getUnreadCount(Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        long count = chatMessageRepo.countUnread(userId);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200);
        r.put("data", Map.of("unreadCount", count));
        return r;
    }

    // 内部 DTO 类
    public static class ChatMessagePayload {
        private Long receiverId;
        private String content;
        private String msgType;
        private Long productId;

        public Long getReceiverId() { return receiverId; }
        public void setReceiverId(Long receiverId) { this.receiverId = receiverId; }
        public String getContent() { return content; }
        public void setContent(String content) { this.content = content; }
        public String getMsgType() { return msgType; }
        public void setMsgType(String msgType) { this.msgType = msgType; }
        public Long getProductId() { return productId; }
        public void setProductId(Long productId) { this.productId = productId; }
    }

    public static class ReadPayload {
        private Long senderId;

        public Long getSenderId() { return senderId; }
        public void setSenderId(Long senderId) { this.senderId = senderId; }
    }
}
