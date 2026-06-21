package com.campus.idle.controller;

import com.campus.idle.dto.MessageRequest;
import com.campus.idle.service.MessageService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/messages")
public class MessageController {
    @Autowired private MessageService msgService;

    @GetMapping("/{userId}")
    public Object conversation(Authentication auth, @PathVariable Long userId) {
        Long myId = (Long) auth.getPrincipal();
        Map<String, Object> r = new java.util.HashMap<>();
        r.put("code", 200); r.put("data", msgService.conversation(myId, userId));
        return r;
    }

    @PostMapping
    public Object send(Authentication auth, @RequestBody MessageRequest req) {
        Long userId = (Long) auth.getPrincipal();
        return msgService.send(userId, req);
    }
}
