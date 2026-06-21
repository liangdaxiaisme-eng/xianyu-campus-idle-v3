package com.campus.idle.controller;

import com.campus.idle.dto.ProfileRequest;
import com.campus.idle.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/user")
public class UserController {
    @Autowired private UserService userService;

    @PutMapping("/profile")
    public Object updateProfile(Authentication auth, @RequestBody ProfileRequest req) {
        Long userId = (Long) auth.getPrincipal();
        return userService.updateProfile(userId, req);
    }
}
