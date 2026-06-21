package com.campus.idle.service;

import com.campus.idle.entity.Notification;
import com.campus.idle.repository.NotificationRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.*;

@Service
public class NotificationService {
    @Autowired private NotificationRepository notifRepo;

    public List<Map<String, Object>> list(Long userId) {
        List<Notification> list = notifRepo.findByUserIdOrderByCreatedAtDesc(userId);
        List<Map<String, Object>> result = new ArrayList<>();
        for (Notification n : list) {
            Map<String, Object> m = new HashMap<>();
            m.put("id", n.getId()); m.put("user_id", n.getUserId());
            m.put("title", n.getTitle()); m.put("content", n.getContent());
            m.put("type", n.getType()); m.put("is_read", n.getIsRead());
            m.put("created_at", n.getCreatedAt().toString());
            result.add(m);
        }
        return result;
    }

    public void readAll(Long userId) {
        List<Notification> list = notifRepo.findByUserIdOrderByCreatedAtDesc(userId);
        for (Notification n : list) { n.setIsRead(1); }
        notifRepo.saveAll(list);
    }
}
