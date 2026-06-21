package com.campus.idle.service;

import com.campus.idle.dto.MessageRequest;
import com.campus.idle.entity.Message;
import com.campus.idle.repository.MessageRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.*;

@Service
public class MessageService {
    @Autowired private MessageRepository msgRepo;

    public List<Map<String, Object>> conversation(Long userId, Long otherId) {
        List<Message> list = msgRepo.findConversation(userId, otherId);
        List<Map<String, Object>> result = new ArrayList<>();
        for (Message m : list) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", m.getId()); map.put("sender_id", m.getSenderId());
            map.put("receiver_id", m.getReceiverId()); map.put("content", m.getContent());
            map.put("is_read", m.getIsRead()); map.put("created_at", m.getCreatedAt().toString());
            result.add(map);
        }
        return result;
    }

    public Map<String, Object> send(Long userId, MessageRequest req) {
        Message m = new Message();
        m.setSenderId(userId); m.setReceiverId(req.getReceiverId());
        m.setContent(req.getContent());
        msgRepo.save(m);
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200); r.put("message", "发送成功");
        return r;
    }
}
