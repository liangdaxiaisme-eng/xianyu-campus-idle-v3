package com.campus.idle.controller;

import com.campus.idle.service.NotificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {
    @Autowired private NotificationService notifService;

    @GetMapping
    public Object list(Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        Map<String, Object> r = new java.util.HashMap<>();
        r.put("code", 200); r.put("data", notifService.list(userId));
        return r;
    }

    @PostMapping("/read-all")
    public Object readAll(Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        notifService.readAll(userId);
        Map<String, Object> r = new java.util.HashMap<>();
        r.put("code", 200); r.put("message", "ok");
        return r;
    }
}
